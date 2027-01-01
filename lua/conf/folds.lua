-- Keep manual folds separate from the user's :mkview slots.
local api, fn = vim.api, vim.fn
local dir = fn.stdpath("state") .. "/manual-folds"
local group = api.nvim_create_augroup("PersistManualFolds", { clear = true })

local function path(buf)
    if buf ~= api.nvim_get_current_buf() or vim.bo[buf].buftype ~= ""
        or vim.wo.foldmethod ~= "manual" or vim.wo.diff
        or api.nvim_win_get_config(0).relative ~= "" then
        return
    end
    local name = api.nvim_buf_get_name(buf)
    if name ~= "" and fn.filereadable(name) == 1 then
        return dir .. "/" .. fn.sha256(name)
    end
end

-- For short, unfolded files a bounded scan is cheaper than writing a view.
-- foldlevel() counts open folds too. Never scan an entire large file.
local function needs_view()
    local count = api.nvim_buf_line_count(0)
    if not vim.wo.foldenable or count > 256 then return true end
    for row = 1, count do
        if fn.foldlevel(row) ~= 0 then return true end
    end
    return false
end

-- Capture Neovim's own ordering of nested folds, including open children.
local function write_view(tmp)
    local previous = vim.o.viewoptions
    vim.o.viewoptions = "folds"
    local ok = pcall(vim.cmd, "silent noautocmd mkview! " .. fn.fnameescape(tmp))
    vim.o.viewoptions = previous
    return ok
end

local function snapshot()
    if not needs_view() then
        return { "silent! normal! zE", "setlocal foldlevel=" .. vim.wo.foldlevel,
            "let &fdl = &fdl", "setlocal foldenable" }
    end
    local tmp = fn.tempname()
    local data = write_view(tmp) and fn.readfile(tmp) or nil
    fn.delete(tmp)
    return data
end

local function save(ev)
    local target = path(ev.buf)
    if not target or vim.bo[ev.buf].modified then return end
    local exists = fn.filereadable(target) == 1
    if not needs_view() then
        if exists then fn.delete(target) end
        return
    end

    -- Write once, in the destination directory, so rename is atomic.
    if fn.isdirectory(dir) == 0 then fn.mkdir(dir, "p", tonumber("700", 8)) end
    local tmp = target .. "." .. fn.getpid()
    if write_view(tmp) then
        local data = fn.readfile(tmp)
        if not table.concat(data, "\n"):find("sil! %d+,%d+fold") then
            fn.delete(tmp)
            if exists then fn.delete(target) end
            return
        end
        local stamp = require("conf.fold_positions").stamp(ev.buf)
        data[#data+1] = stamp
        if exists and vim.deep_equal(fn.readfile(target), data) then
            fn.delete(tmp)
            return
        end
        if fn.writefile({stamp}, tmp, "aS") == 0 and fn.rename(tmp, target) == 0 then return end
    end
    fn.delete(tmp)
    vim.notify_once("Could not save manual folds", vim.log.levels.WARN)
end

local function apply(data)
    -- Read only fold data. Never source a view or replay its buffer/window settings.
    local view = fn.winsaveview()
    local count = api.nvim_buf_line_count(0)
    local pos, enabled, level
    for _, line in ipairs(data) do
        local first, last = line:match("^sil! (%d+),(%d+)fold$")
        local action = line:match("^sil! normal! (z[oc])$")
        if line == "silent! normal! zE" then
            vim.cmd("silent! normal! zE")
        elseif first and tonumber(last) <= count then
            vim.cmd("silent! " .. first .. "," .. last .. "fold")
        elseif line == "let &fdl = &fdl" then
            vim.wo.foldlevel = level or vim.wo.foldlevel
        elseif action and pos and pos >= 1 and pos <= count then
            api.nvim_win_set_cursor(0, { pos, 0 })
            vim.cmd("silent! normal! " .. action)
        elseif line:match("^%d+$") then
            pos = tonumber(line)
        elseif line:match("^setlocal foldlevel=") then
            level = tonumber(line:match("=(%d+)$"))
        elseif line == "setlocal foldenable" or line == "setlocal nofoldenable" then
            enabled = line == "setlocal foldenable"
        end
    end
    if enabled ~= nil then vim.wo.foldenable = enabled end
    fn.winrestview(view)
end

-- Fold state belongs to a window, even when several windows share one buffer.
local function peers(buf)
    local current, result = api.nvim_get_current_win(), {}
    for _, win in ipairs(fn.win_findbuf(buf)) do
        if win ~= current and not vim.wo[win].diff and vim.wo[win].foldmethod == "manual"
            and api.nvim_win_get_config(win).relative == "" then
            result[#result + 1] = win
        end
    end
    return result
end

local pending, syncing
local function sync()
    pending = nil
    local buf = api.nvim_get_current_buf()
    if syncing then return end
    local others = peers(buf)
    if #others == 0 or not path(buf) then return end
    local data = snapshot()
    if not data then return end
    syncing = true
    local ok, err = pcall(function()
        for _, win in ipairs(others) do
            api.nvim_win_call(win, function() apply(data) end)
        end
    end)
    syncing = false
    if not ok then vim.notify_once(tostring(err), vim.log.levels.WARN) end
end

local function restore(ev, reloaded)
    local target = path(ev.buf)
    if not target then return end
    local peer = peers(ev.buf)[1]
    if peer and not reloaded then
        local data = api.nvim_win_call(peer, snapshot)
        if data then apply(data) end
    elseif not vim.bo[ev.buf].modified and fn.filereadable(target) == 1 then
        apply(require("conf.fold_positions").restore(ev.buf, fn.readfile(target)))
        if peer then sync() end
    end
end

-- Wait for complete operators such as zfa{ without remapping any keys.
vim.on_key(function(key)
    if key == "z" and not syncing and fn.mode():match("^[nvV\22]") then
        pending = true
    end
end, api.nvim_create_namespace("ManualFoldKeys"))
api.nvim_create_autocmd("SafeState", {
    group = group,
    callback = function() if pending then sync() end end,
})
api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    callback = function()
        if fn.getcmdtype() == ":" and fn.getcmdline():find("fold") then pending = true end
    end,
})
api.nvim_create_autocmd("WinLeave", { group = group, callback = sync })
-- BufUnload can immediately follow BufWinLeave. A reload via :edit can
-- also trigger BufUnload alone, so retain that fallback.
local unloaded, left = {}, {}
api.nvim_create_autocmd("BufWinLeave", {
    group = group,
    callback = function(ev)
        save(ev)
        left[ev.buf] = true
    end,
})
api.nvim_create_autocmd("BufUnload", {
    group = group,
    callback = function(ev)
        if not left[ev.buf] then save(ev) end
        left[ev.buf] = nil
        unloaded[ev.buf] = true
    end,
})
api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(ev) unloaded[ev.buf], left[ev.buf] = nil, nil end,
})
api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    callback = function(ev)
        local reloaded = unloaded[ev.buf]
        unloaded[ev.buf], left[ev.buf] = nil, nil
        restore(ev, reloaded)
    end,
})
