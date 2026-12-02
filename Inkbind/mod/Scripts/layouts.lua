-- Inkbind - ready-made layouts.
-- A layout does not list keys: it moves each of the game's default keys to another physical key. So it works for
-- every action, and keeps working if the game changes its defaults. Engine key names on both sides.

local M = {}

-- Same physical key on a French AZERTY keyboard. Unreal names AZERTY keys by their character, so the key in the
-- QWERTY "1" position is "&" (Ampersand), the one in the "Q" position is "A", and so on.
local AZERTY = {
    Q = "A", A = "Q", W = "Z", Z = "W", M = "Comma",
    Comma = "Semicolon", Period = "Colon", Slash = "Exclamation", Semicolon = "M",
    LeftBracket = "Caret", RightBracket = "Dollar", Hyphen = "RightParantheses",
    One = "Ampersand", Two = "E_AccentAigu", Three = "Quote", Four = "Apostrophe", Five = "LeftParantheses",
    Six = "Hyphen", Seven = "E_AccentGrave", Eight = "Underscore", Nine = "C_Cedille", Zero = "A_AccentGrave",
}

-- ESDF: the left hand sits one key to the right, so every key of the letter and number rows moves one key right.
local ESDF = {}
local function shift_row(row)
    for i = 1, #row - 1 do
        ESDF[row[i]] = row[i + 1]
    end
end
shift_row({ "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P" })
shift_row({ "A", "S", "D", "F", "G", "H", "J", "K", "L" })
shift_row({ "Z", "X", "C", "V", "B", "N", "M", "Comma" })
shift_row({ "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Zero" })

local function translator(map)
    return function(key)
        return (map and map[key]) or key
    end
end

-- name = text id in i18n.lua (label) and name .. "_about" (description).
M.LIST = {
    { name = "layout_game", translate = translator(nil) },
    { name = "layout_azerty", translate = translator(AZERTY) },
    { name = "layout_esdf", translate = translator(ESDF) },
}

M.BY_NAME = {}
for _, layout in ipairs(M.LIST) do
    M.BY_NAME[layout.name] = layout
end

return M
