-- Inkbind - key names.
-- Every key Inkbind knows: the engine's name for it (FKey), how it is written in settings.lua, and other spellings
-- a player may type. No engine calls in this file.

local K = {}

K.NONE = "None"

local entries = {}      -- ordered list of { engine = ..., written = ... }
local by_text = {}      -- lowered spelling -> engine name
local written_of = {}   -- engine name -> written form

-- ASCII-only lowering: string.lower may touch the bytes of UTF-8 letters such as é in some C locales.
local function lowered(text)
    return (text:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end))
end

local function add(engine, written, ...)
    written = written or engine
    entries[#entries + 1] = { engine = engine, written = written }
    written_of[engine] = written
    by_text[lowered(engine)] = engine
    by_text[lowered(written)] = engine
    for _, other in ipairs({ ... }) do
        by_text[lowered(other)] = engine
    end
end

for byte = string.byte("A"), string.byte("Z") do
    add(string.char(byte))
end
local DIGITS = { "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" }
for value, engine in ipairs(DIGITS) do
    add(engine, tostring(value - 1))
end
for number = 1, 12 do
    add("F" .. number)
end
for value, digit in ipairs(DIGITS) do
    add("NumPad" .. digit, "Num" .. (value - 1), "Numpad" .. (value - 1))
end
add("Multiply", "NumMultiply", "Num*", "NumpadMultiply")
add("Add", "NumAdd", "Num+", "NumpadAdd", "NumpadPlus")
add("Subtract", "NumSubtract", "Num-", "NumpadSubtract", "NumpadMinus")
add("Decimal", "NumDecimal", "Num.", "NumpadDecimal")
add("Divide", "NumDivide", "Num/", "NumpadDivide")

add("SpaceBar", "Space")
add("Enter", "Enter", "Return")
add("Tab")
add("Escape", "Esc")
add("BackSpace", "Backspace")
add("CapsLock", "CapsLock", "Caps")
add("LeftShift", "LeftShift", "Shift", "LShift")
add("RightShift", "RightShift", "RShift")
add("LeftControl", "LeftCtrl", "Ctrl", "Control", "LCtrl")
add("RightControl", "RightCtrl", "RCtrl")
add("LeftAlt", "LeftAlt", "Alt", "LAlt")
add("RightAlt", "RightAlt", "AltGr", "RAlt")
add("Up", "Up", "UpArrow")
add("Down", "Down", "DownArrow")
add("Left", "Left", "LeftArrow")
add("Right", "Right", "RightArrow")
add("Insert", "Insert", "Ins")
add("Delete", "Delete", "Del")
add("Home")
add("End")
add("PageUp", "PageUp", "PgUp")
add("PageDown", "PageDown", "PgDn", "PgDown")

-- Punctuation (QWERTY names) and the keys an AZERTY keyboard reports by their character.
add("Comma", ",")
add("Period", ".")
add("Slash", "/")
add("Semicolon", ";")
add("Apostrophe", "'")
add("LeftBracket", "[")
add("RightBracket", "]")
add("Backslash", "\\")
add("Hyphen", "-", "Minus")
add("Equals", "=", "Equal")
add("Tilde", "`", "Grave")
add("Ampersand", "&")
add("E_AccentAigu", "é", "É")
add("Quote", "\"", "DoubleQuote")
add("LeftParantheses", "(")
add("E_AccentGrave", "è", "È")
add("Underscore", "_")
add("C_Cedille", "ç", "Ç")
add("A_AccentGrave", "à", "À")
add("RightParantheses", ")")
add("Caret", "^")
add("Dollar", "$")
add("Asterix", "*")
add("Colon", ":")
add("Exclamation", "!")
add("Section", "§")

add("LeftMouseButton", "Mouse1", "LeftMouse", "LMB")
add("RightMouseButton", "Mouse2", "RightMouse", "RMB")
add("MiddleMouseButton", "Mouse3", "MiddleMouse", "MMB")
add("ThumbMouseButton", "Mouse4")
add("ThumbMouseButton2", "Mouse5")
add("MouseScrollUp", "WheelUp", "ScrollUp")
add("MouseScrollDown", "WheelDown", "ScrollDown")

-- Controller buttons (Xbox names; the engine's names are the same for every pad).
local PAD = {
    { "Gamepad_FaceButton_Bottom", "PadA", "A" }, { "Gamepad_FaceButton_Right", "PadB", "B" },
    { "Gamepad_FaceButton_Left", "PadX", "X" }, { "Gamepad_FaceButton_Top", "PadY", "Y" },
    { "Gamepad_LeftShoulder", "PadLB", "LB" }, { "Gamepad_RightShoulder", "PadRB", "RB" },
    { "Gamepad_LeftTrigger", "PadLT", "LT" }, { "Gamepad_RightTrigger", "PadRT", "RT" },
    { "Gamepad_LeftTriggerAxis", "PadLTAxis", "LT" }, { "Gamepad_RightTriggerAxis", "PadRTAxis", "RT" },
    { "Gamepad_LeftThumbstick", "PadL3", "L3" }, { "Gamepad_RightThumbstick", "PadR3", "R3" },
    { "Gamepad_DPad_Up", "PadUp", "Up" }, { "Gamepad_DPad_Down", "PadDown", "Down" },
    { "Gamepad_DPad_Left", "PadLeft", "Left" }, { "Gamepad_DPad_Right", "PadRight", "Right" },
    { "Gamepad_Special_Left", "PadView", "View" }, { "Gamepad_Special_Right", "PadMenu", "Menu" },
}
K.PAD_GLYPH = {}        -- engine name -> what the controller glyph shows (A, LB, Up...)
K.PAD_LISTEN = {}       -- buttons the panel listens to when waiting for a new controller button
for _, pad in ipairs(PAD) do
    add(pad[1], pad[2])
    K.PAD_GLYPH[pad[1]] = pad[3]
    if not pad[1]:find("Axis$") then
        K.PAD_LISTEN[#K.PAD_LISTEN + 1] = pad[1]
    end
end

function K.is_pad(engine)
    return K.PAD_GLYPH[engine] ~= nil
end

-- Text from settings.lua -> engine name, K.NONE, or nil when it is not a key.
function K.parse(text)
    if type(text) == "number" then
        text = tostring(text)
    end
    if type(text) ~= "string" then
        return nil
    end
    local clean = lowered((text:gsub("^[ \t]+", ""):gsub("[ \t]+$", "")))
    if clean == "none" or clean == "" then
        return K.NONE
    end
    return by_text[clean] or by_text[(clean:gsub(" ", ""))]
end

-- Engine name -> how settings.lua writes it.
function K.written(engine)
    return written_of[engine] or engine
end

-- Keys the panel listens to while it waits for a new key. The wheel is left out: it is "down" for a single frame.
K.LISTEN = {}
for _, entry in ipairs(entries) do
    if entry.engine ~= "MouseScrollUp" and entry.engine ~= "MouseScrollDown" and not K.PAD_GLYPH[entry.engine] then
        K.LISTEN[#K.LISTEN + 1] = entry.engine
    end
end

-- Keys that are not keyboard or mouse keys (controller buttons, including the game's own PBZ_ ones).
function K.is_controller(engine)
    return engine:sub(1, 7) == "Gamepad" or engine:sub(1, 4) == "PBZ_" or engine:sub(1, 6) == "Mixed_"
end

-- Engine name -> the name in UE4SS's Key table, for keys that can open the panel. nil for other keys.
local HOTKEY = { Insert = "INS", Delete = "DEL", Home = "HOME", End = "END", PageUp = "PAGE_UP",
    PageDown = "PAGE_DOWN" }
for value, engine in ipairs(DIGITS) do
    HOTKEY[engine] = engine:upper()
end
function K.hotkey(engine)
    if HOTKEY[engine] then
        return HOTKEY[engine]
    end
    if engine:match("^%u$") or engine:match("^F%d%d?$") then
        return engine
    end
    return nil
end

return K
