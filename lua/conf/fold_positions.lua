-- One comment in the private view file. Only line fingerprints, never source text.
local M = {}
local api, fn = vim.api, vim.fn
local prefix = '" manual-folds-v1 '
local cached_buf, cached_tick, cached

function M.stamp(buf)
    local tick = api.nvim_buf_get_changedtick(buf)
    if buf == cached_buf and tick == cached_tick then return cached end
    local lines = api.nvim_buf_get_lines(buf, 0, -1, false)
    local seen = {}
    for i, line in ipairs(lines) do
        local key = vim.trim(line)
        local hash = seen[key] or fn.sha256(key):sub(1, 16)
        seen[key], lines[i] = hash, hash
    end
    cached_buf, cached_tick, cached = buf, tick, prefix .. table.concat(lines, " ")
    return cached
end

-- Match unchanged lines and retain one-for-one edits as tentative matches.
local function align(old, new)
    local same, changed = {}, {}
    local i, j = 1, 1
    local function advance(stop)
        while i < stop do
            same[i] = j
            i, j = i + 1, j + 1
        end
    end
    local hunks = vim.text.diff(table.concat(old, "\n") .. "\n", table.concat(new, "\n") .. "\n",
        { algorithm = "patience", result_type = "indices" })
    for _, h in ipairs(hunks) do
        local a, removed, b, added = unpack(h)
        -- Zero-length hunks point to the line *before* an insertion/deletion.
        advance(removed == 0 and a + 1 or a)
        if removed == added then
            for k = 0, removed - 1 do changed[a+k] = b+k end
        end
        i, j = i + removed, j + added
    end
    advance(#old + 1)
    return same, changed
end

local function index(lines)
    local positions = {}
    for i, key in ipairs(lines) do
        local rows = positions[key] or {}
        rows[#rows+1] = i
        positions[key] = rows
    end
    return positions
end

local function locate(old, new)
    local same, changed = align(old, new)
    local before, after = index(old), index(new)
    return function(a, b)
        if not old[a] or not old[b] or b < a then return end
        -- A moved block may have been classified as deletion plus insertion.
        -- Use its least frequent line to find an exact, unambiguous copy.
        local pivot = a
        for i = a+1, b do
            if #before[old[i]] < #before[old[pivot]] then pivot = i end
        end
        local candidates = after[old[pivot]] or {}
        -- Identical blocks gaining or losing a copy have no reliable identity.
        if #before[old[pivot]] > 1 and #candidates ~= #before[old[pivot]] then return end
        if #before[old[pivot]] == 1 and #candidates <= 32 then
            local match
            for _, row in ipairs(candidates) do
                local start = row - (pivot-a)
                local exact = true
                for i = a,b do
                    if old[i] ~= new[start+i-a] then exact = false; break end
                end
                if exact then
                    if match then return end
                    match = start
                end
            end
            if match then return match, match+b-a end
        end
        local start, stop = same[a] or changed[a], same[b] or changed[b]
        if not start or not stop or start > stop then return end
        -- Never relocate an entirely replaced range based only on its length.
        for i = a,b do
            if same[i] and same[i] >= start and same[i] <= stop then
                if same[a] and same[b] or #before[old[i]] == 1 then return start, stop end
            end
        end
    end
end

function M.restore(buf, data)
    local saved = data[#data] or ""
    if saved:sub(1,#prefix) ~= prefix then return data end -- legacy view
    local current = M.stamp(buf)
    if saved == current then return data end
    local function split(stamp)
        return vim.split(stamp:sub(#prefix+1), " ", { plain = true })
    end
    local find = locate(split(saved), split(current))
    local result, starts, skipped = {}, {}, 0
    for _, line in ipairs(data) do
        local a,b = line:match("^sil! (%d+),(%d+)fold$")
        if a then
            local start, stop = find(tonumber(a), tonumber(b))
            if start then
                starts[a] = start
                result[#result+1] = ("sil! %d,%dfold"):format(start, stop)
            else
                skipped = skipped + 1
            end
        elseif line:match("^%d+$") then
            -- mkview replays zo/zc at the original start of each fold.
            result[#result+1] = tostring(starts[line] or 0)
        else
            result[#result+1] = line
        end
    end
    if skipped > 0 then
        vim.notify(("跳过 %d 个无法准确定位的折叠"):format(skipped), vim.log.levels.WARN)
    end
    return result
end

return M
