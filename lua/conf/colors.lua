-- CSS named colours. Match complete identifiers only.
local names = {
    aliceblue = "f0f8ff", antiquewhite = "faebd7", aqua = "00ffff",
    aquamarine = "7fffd4", azure = "f0ffff", beige = "f5f5dc",
    bisque = "ffe4c4", black = "000000", blanchedalmond = "ffebcd",
    blue = "0000ff", blueviolet = "8a2be2", brown = "a52a2a",
    burlywood = "deb887", cadetblue = "5f9ea0", chartreuse = "7fff00",
    chocolate = "d2691e", coral = "ff7f50", cornflowerblue = "6495ed",
    cornsilk = "fff8dc", crimson = "dc143c", cyan = "00ffff",
    darkblue = "00008b", darkcyan = "008b8b", darkgoldenrod = "b8860b",
    darkgray = "a9a9a9", darkgreen = "006400", darkgrey = "a9a9a9",
    darkkhaki = "bdb76b", darkmagenta = "8b008b", darkolivegreen = "556b2f",
    darkorange = "ff8c00", darkorchid = "9932cc", darkred = "8b0000",
    darksalmon = "e9967a", darkseagreen = "8fbc8f", darkslateblue = "483d8b",
    darkslategray = "2f4f4f", darkslategrey = "2f4f4f", darkturquoise = "00ced1",
    darkviolet = "9400d3", deeppink = "ff1493", deepskyblue = "00bfff",
    dimgray = "696969", dimgrey = "696969", dodgerblue = "1e90ff",
    firebrick = "b22222", floralwhite = "fffaf0", forestgreen = "228b22",
    fuchsia = "ff00ff", gainsboro = "dcdcdc", ghostwhite = "f8f8ff",
    gold = "ffd700", goldenrod = "daa520", gray = "808080",
    green = "008000", greenyellow = "adff2f", grey = "808080",
    honeydew = "f0fff0", hotpink = "ff69b4", indianred = "cd5c5c",
    indigo = "4b0082", ivory = "fffff0", khaki = "f0e68c",
    lavender = "e6e6fa", lavenderblush = "fff0f5", lawngreen = "7cfc00",
    lemonchiffon = "fffacd", lightblue = "add8e6", lightcoral = "f08080",
    lightcyan = "e0ffff", lightgoldenrodyellow = "fafad2", lightgray = "d3d3d3",
    lightgreen = "90ee90", lightgrey = "d3d3d3", lightpink = "ffb6c1",
    lightsalmon = "ffa07a", lightseagreen = "20b2aa", lightskyblue = "87cefa",
    lightslategray = "778899", lightslategrey = "778899", lightsteelblue = "b0c4de",
    lightyellow = "ffffe0", lime = "00ff00", limegreen = "32cd32",
    linen = "faf0e6", magenta = "ff00ff", maroon = "800000",
    mediumaquamarine = "66cdaa", mediumblue = "0000cd", mediumorchid = "ba55d3",
    mediumpurple = "9370db", mediumseagreen = "3cb371", mediumslateblue = "7b68ee",
    mediumspringgreen = "00fa9a", mediumturquoise = "48d1cc", mediumvioletred = "c71585",
    midnightblue = "191970", mintcream = "f5fffa", mistyrose = "ffe4e1",
    moccasin = "ffe4b5", navajowhite = "ffdead", navy = "000080",
    oldlace = "fdf5e6", olive = "808000", olivedrab = "6b8e23",
    orange = "ffa500", orangered = "ff4500", orchid = "da70d6",
    palegoldenrod = "eee8aa", palegreen = "98fb98", paleturquoise = "afeeee",
    palevioletred = "db7093", papayawhip = "ffefd5", peachpuff = "ffdab9",
    peru = "cd853f", pink = "ffc0cb", plum = "dda0dd",
    powderblue = "b0e0e6", purple = "800080", rebeccapurple = "663399",
    red = "ff0000", rosybrown = "bc8f8f", royalblue = "4169e1",
    saddlebrown = "8b4513", salmon = "fa8072", sandybrown = "f4a460",
    seagreen = "2e8b57", seashell = "fff5ee", sienna = "a0522d",
    silver = "c0c0c0", skyblue = "87ceeb", slateblue = "6a5acd",
    slategray = "708090", slategrey = "708090", snow = "fffafa",
    springgreen = "00ff7f", steelblue = "4682b4", tan = "d2b48c",
    teal = "008080", thistle = "d8bfd8", tomato = "ff6347",
    turquoise = "40e0d0", violet = "ee82ee", wheat = "f5deb3",
    white = "ffffff", whitesmoke = "f5f5f5", yellow = "ffff00",
    yellowgreen = "9acd32",
}

local api, floor = vim.api, math.floor
local ns = api.nvim_create_namespace("ColorSwatches")
local groups, bg = {}, nil

local function rgb(r, g, b, a)
    if a and a ~= 1 then
        bg = bg or api.nvim_get_hl(0, { name = "Normal", link = false }).bg or 0
        if a > 1 then a = 0 end
        local function mix(channel, shift)
            return floor(channel * a + (floor(bg / 2^shift) % 256) * (1 - a))
        end
        r, g, b = mix(r, 16), mix(g, 8), mix(b, 0)
    end
    return ("%02x%02x%02x"):format(r, g, b)
end

local function hsl(h, s, l, alpha)
    h, s, l = floor(h) % 360 / 360, floor(s) / 100, floor(l) / 100
    local high = l < .5 and l * (1 + s) or l + s - l * s
    local low = 2 * l - high
    local function channel(t)
        t = t % 1
        if 6*t < 1 then return floor(255 * (low + (high-low)*6*t)) end
        if 2*t < 1 then return floor(255 * high) end
        if 3*t < 2 then return floor(255 * (low + (high-low)*(2/3-t)*6)) end
        return floor(255 * low)
    end
    return rgb(channel(h+1/3), channel(h), channel(h-1/3), alpha)
end

local function component(value)
    local percent = value:match("^(%d%d?%d?%.?%d?%d?)%%$")
    if percent and tonumber(percent) <= 100 then return floor(floor(tonumber(percent))*255/100) end
    local n = tonumber(value:match("^%d+$") or value:match("^%d%d?%d?%.%d%d?$"))
    if n and n < 256 then return floor(n) end
end

local function parse_call(name, args)
    if #args > 256 then return end
    local x, y, z, tail = args:match("^%s*([%d.%%]+)%s*,%s*([%d.%%]+)%s*,%s*([%d.%%]+)%s*(.-)%s*$")
    if not x then return end
    local alpha
    if #name == 4 then
        alpha = tonumber(tail:match("^,%s*([01]?%.?%d?%d?)$"))
        if not alpha then return end
    elseif tail ~= "" then return end
    if name:sub(1, 3) == "rgb" then
        local r, g, b = component(x), component(y), component(z)
        if r and g and b then return rgb(r, g, b, alpha) end
    else
        local h, s, l = tonumber(x), tonumber(y:match("^([%d.]+)%%$")), tonumber(z:match("^([%d.]+)%%$"))
        if h and s and l and s <= 100 and l <= 100 then return hsl(h, s, l, alpha) end
    end
end

local function swatches(line)
    local hits
    local function add(pos, hex)
        if not hex then return end
        hits = hits or {}
        hits[#hits+1] = { pos, hex }
    end
    for pos, word in line:gmatch("()([%w_%-]+)") do
        if #word >= 3 and #word <= 20 then add(pos, names[word:lower()]) end
    end
    if line:find("#", 1, true) or line:find("0x", 1, true) then
        for pos, prefix, hex in line:gmatch("()([#0]x?)(%x%x%x%x%x%x%x?%x?)%f[^%w_%-]") do
            if (prefix == "#" or prefix == "0x") and (pos == 1 or not line:sub(pos-1,pos-1):find("[%w_%-]")) then
                if #hex == 6 then add(pos, hex:lower())
                elseif #hex == 8 then
                    add(pos, rgb(tonumber(hex:sub(1,2),16), tonumber(hex:sub(3,4),16),
                        tonumber(hex:sub(5,6),16), tonumber(hex:sub(7),16)/255))
                end
            end
        end
    end
    if line:find("(", 1, true) then
        for pos, name, args in line:gmatch("()([rh][gs][bl]a?)%(([%d.,%s%%]+)%)") do
            if name == "rgb" or name == "rgba" or name == "hsl" or name == "hsla" then
                add(pos, parse_call(name, args))
            end
        end
    end
    if not hits then return end
    table.sort(hits, function(a,b) return a[1] < b[1] end)
    for i, hit in ipairs(hits) do
        local hex = hit[2]
        if not groups[hex] then
            groups[hex] = "v2hexokinaseHighlight" .. hex
            api.nvim_set_hl(0, groups[hex], { fg = "#" .. hex })
        end
        hits[i] = { "■", groups[hex] }
    end
    return hits
end

-- Render only the viewport. Share parsed lines between windows and bound the cache.
local cache, size = {}, 0
local function refresh(win)
    if not api.nvim_win_is_valid(win) then return end
    local buf = api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype ~= "" or vim.b[buf].hexokinase_is_disabled then return end
    local first, last = unpack(api.nvim_win_call(win, function()
        return { vim.fn.line("w0") - 1, vim.fn.line("w$") }
    end))
    if first < 0 or last <= first then return end
    api.nvim_buf_clear_namespace(buf, ns, first, last)
    -- A collapsed fold can span thousands of lines in a single screen row.
    local lines = {}
    if last - first > 2 * api.nvim_win_get_height(win) then
        api.nvim_win_call(win, function()
            local row = first
            while row < last do
                local bottom = vim.fn.foldclosedend(row + 1)
                if bottom < 0 then
                    lines[row-first+1] = api.nvim_buf_get_lines(buf, row, row+1, false)[1]
                    row = row + 1
                else
                    row = bottom
                end
            end
        end)
    else
        lines = api.nvim_buf_get_lines(buf, first, last, false)
    end
    for i, line in pairs(lines) do
        local colors = cache[line]
        if colors == nil then
            colors = swatches(line) or false
            if #line < 4096 then
                if size >= 512 then cache, size = {}, 0 end
                cache[line], size = colors, size + 1
            end
        end
        if colors then
            api.nvim_buf_set_extmark(buf, ns, first+i-1, 0, { virt_text = colors, priority = 0 })
        end
    end
end
local function update(buf)
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do refresh(win) end
end
local group = api.nvim_create_augroup("ColorSwatches", { clear = true })
api.nvim_create_autocmd({ "BufWinEnter", "InsertLeave", "TextChanged", "WinScrolled", "WinResized" }, {
    group = group, callback = function(ev) update(ev.buf) end,
})
api.nvim_create_autocmd("ColorScheme", {
    group = group, callback = function()
        cache, size, groups, bg = {}, 0, {}, nil
        for _, win in ipairs(api.nvim_list_wins()) do refresh(win) end
    end,
})
local function toggle(disabled)
    vim.b.hexokinase_is_disabled = disabled
    if disabled then api.nvim_buf_clear_namespace(0, ns, 0, -1) else update(api.nvim_get_current_buf()) end
end
api.nvim_create_user_command("HexokinaseToggle", function() toggle(not vim.b.hexokinase_is_disabled) end, {})
api.nvim_create_user_command("HexokinaseTurnOff", function() toggle(true) end, {})
api.nvim_create_user_command("HexokinaseTurnOn", function() toggle(false) end, {})
