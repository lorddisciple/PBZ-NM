-- Inkbind - settings.lua: reading it, and writing it back whole (with its comments) when the panel changes something.
-- Values are written with %q, so any key character (" included) stays valid Lua.

local S = {}

S.MOVEMENT = { "move_forward", "move_back", "move_left", "move_right",
    "move_forward_2", "move_back_2", "move_left_2", "move_right_2" }
S.OTHER = { "lock_target_next", "lock_target_previous", "system_menu" }
S.ACTIONS = { "light_attack", "heavy_attack", "execute", "block", "dodge", "power_surge", "phantom_edge",
    "switch_weapon", "switch_phantom_edge", "lock_on", "walk", "sprint", "crouch", "jump", "minds_eye", "interact",
    "use_upper_medicine", "use_lower_medicine", "character_menu", "map" }

function S.read_text(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local text = file:read("*a")
    file:close()
    return text
end

-- Returns the table settings.lua gives back, or nil and what is wrong.
function S.parse(text)
    local chunk, problem = load(text, "=settings.lua", "t", {})
    if not chunk then
        return nil, problem
    end
    local ok, value = pcall(chunk)
    if not ok then
        return nil, value
    end
    if type(value) ~= "table" then
        return nil, "settings.lua must end with return { ... }"
    end
    return value
end

local function q(value)
    return string.format("%q", value)
end

local function group(lines, list, values, indent)
    for _, name in ipairs(list) do
        lines[#lines + 1] = indent .. name .. " = " .. q(values[name] or "") .. ","
    end
end

-- data: { enabled, language, open_key, open_key_2, font_style, plain_text, chinese_font, follow_hidden, log_changes,
--         movement = {...}, other = {...}, actions = {...} }, all keys already in written form.
function S.render(data)
    local L = {}
    local function add(line)
        L[#L + 1] = line
    end
    add("-- Inkbind settings")
    add("-- The in-game panel (Insert or F8) writes this file. You can also edit it in a text editor: save it and the")
    add("-- change applies in the running game within about 2 seconds.")
    add("--")
    add("-- Key names: A-Z, 0-9, F1-F12, Space, Enter, Tab, Esc, Backspace, CapsLock, LeftShift, RightShift, LeftCtrl,")
    add("-- RightCtrl, LeftAlt, RightAlt, Up, Down, Left, Right, Insert, Delete, Home, End, PageUp, PageDown, Num0-Num9,")
    add("-- Mouse1 (left), Mouse2 (right), Mouse3 (middle), Mouse4, Mouse5, WheelUp, WheelDown, and characters such as")
    add("-- , . / ; ' [ ] - = and, on AZERTY keyboards, & é \" ( è _ ç à ) ^ $ * : !    \"None\" leaves a key empty.")
    add("return {")
    add("    enabled = " .. tostring(data.enabled ~= false) .. ",")
    add("")
    add("    -- Panel language: \"en\", \"fr\" or \"zh\" (press L in the panel).")
    add("    language = " .. q(data.language or "en") .. ",")
    add("")
    add("    -- Keys that open the panel: a letter, a digit, F1-F12, Insert, Delete, Home, End, PageUp, PageDown or")
    add("    -- \"None\". Restart the game after changing them.")
    add("    open_key = " .. q(data.open_key or "Insert") .. ",")
    add("    open_key_2 = " .. q(data.open_key_2 or "F8") .. ",")
    add("")
    add("    -- Panel font: \"game\" (the game's own fonts) or \"engine\" (Unreal's default font).")
    add("    font_style = " .. q(data.font_style or "game") .. ",")
    add("")
    add("    -- Look for a new version on GitHub (at most every 12 hours). Nothing is installed unless you press U in")
    add("    -- the panel. false = never connect.")
    add("    check_updates = " .. tostring(data.check_updates ~= false) .. ",")
    add("")
    add("    -- Keyboard drawn in the Keyboard tab: \"auto\" (AZERTY when you play ZQSD or use & é ...), \"azerty\" or \"qwerty\".")
    add("    keyboard_layout = " .. q(data.keyboard_layout or "auto") .. ",")
    add("")
    add("    -- true writes accented letters without accents, if the panel shows them wrong.")
    add("    plain_text = " .. tostring(data.plain_text == true) .. ",")
    add("")
    add("    -- Only if Chinese shows as empty boxes: a game font with Chinese characters. UE4SS.log lists the loaded")
    add("    -- fonts the first time you switch to Chinese. Example: \"/Game/UI/Fonts/SomeFont.SomeFont\"")
    add("    chinese_font = " .. q(data.chinese_font or "") .. ",")
    add("")
    add("    -- The game keeps hidden copies of some keys (Phantom Edge long press on Left Ctrl, a second Dodge, the boat's")
    add("    -- speed-up, tutorial keys). true makes them follow your own keys.")
    add("    follow_hidden = " .. tostring(data.follow_hidden ~= false) .. ",")
    add("")
    add("    -- Movement: the game locks these to WASD and the arrow keys. They also steer the boat.")
    add("    movement = {")
    group(L, S.MOVEMENT, data.movement or {}, "        ")
    add("    },")
    add("")
    add("    -- Other keys the game locks.")
    add("    other = {")
    group(L, S.OTHER, data.other or {}, "        ")
    add("    },")
    add("")
    add("    -- Actions from the game's Controls menu. \"\" keeps the key set in that menu.")
    add("    actions = {")
    group(L, S.ACTIONS, data.actions or {}, "        ")
    add("    },")
    add("")
    add("    -- Controller buttons for the same actions. \"\" keeps the game's button. Names: PadA PadB PadX PadY PadLB PadRB")
    add("    -- PadLT PadRT PadL3 PadR3 PadUp PadDown PadLeft PadRight PadView PadMenu.")
    add("    controller = {")
    group(L, S.ACTIONS, data.controller or {}, "        ")
    add("    },")
    add("")
    add("    -- true writes every key change to UE4SS.log (for bug reports).")
    add("    log_changes = " .. tostring(data.log_changes == true) .. ",")
    add("}")
    return table.concat(L, "\n") .. "\n"
end

-- Writes through a temporary file so a crash never leaves half a file. Returns nil, or what went wrong.
function S.write(path, text)
    local file = io.open(path .. ".tmp", "wb")
    if not file then
        return "settings.lua could not be written."
    end
    file:write(text)
    file:close()
    os.remove(path)
    if not os.rename(path .. ".tmp", path) then
        return "settings.lua could not be replaced."
    end
    return nil
end

return S
