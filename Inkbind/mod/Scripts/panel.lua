-- Inkbind - the in-game panel.
--
-- Built from UMG widgets in Lua (no .pak). An ink-coloured panel in the game's own fonts: a vermilion seal, the
-- language switch (EN / FR / ZH) top right, five tabs (Movement, Combat, Exploration, Layouts, Keyboard), and the
-- credits as a second page on the right. Keys are drawn as keycaps, mouse buttons as a small mouse. Choosing a key
-- opens the row (5 s to answer), a key already taken asks inside the row (swap / keep both / cancel), and the Keyboard
-- tab draws the whole keyboard with what each key does.
-- Everything that moves is eased every frame in tick(dt), which main.lua calls about every 16 ms. The keyboard is read
-- by asking the player controller which keys are down, only while the panel is open; the game's input is off meanwhile.

local K = require("keynames")
local i18n = require("i18n")
local layouts = require("layouts")

local M = {}

-- Look -------------------------------------------------------------------------------------------------------------

-- Colours are linear, as UMG expects them.
local INK = { 0.006, 0.0055, 0.005 }          -- panel background
local PAPER = { 0.90, 0.85, 0.76 }            -- main text
local MUTED = { 0.30, 0.285, 0.26 }           -- rows that are not chosen
local FAINT = { 0.115, 0.108, 0.10 }          -- help line, small print
local LINE = { 0.05, 0.046, 0.042 }           -- separators
local ROW = { 0.028, 0.025, 0.022 }           -- chosen row background
local SEAL = { 0.52, 0.035, 0.022 }           -- vermilion
local AMBER = { 0.80, 0.50, 0.20 }            -- key shared with another action
local CAP_FACE = { 0.023, 0.019, 0.016 }      -- keycap top
local CAP_EDGE = { 0.0043, 0.0040, 0.0037 }   -- keycap rim and the thicker bottom edge
local CAP_FREE = { 0.0123, 0.0109, 0.0097 }   -- keyboard tab: a key nothing uses
local CAP_HOT = { 0.042, 0.035, 0.030 }       -- keyboard tab: the key under the cursor
local FLASH = { 0.20, 0.025, 0.015 }          -- a row that just got its new key

local MAIN_WIDTH = 620
local CREDITS_WIDTH = 216
local MAX_ROWS = 12
local CAPTURE_SECONDS = 5

-- The game's own fonts (loaded by the game for its menus). Missing ones fall back to Unreal's default font.
-- "symbol" (arrows) always uses Unreal's default font, which has them.
local FONT_DIR = "/Game/PBZContent/UI/Fonts/"
local GAME_FONTS = {
    latin = {
        brand = "EN_AlverataCYRRegular_Title_Font",
        title = "EN_AlverataCYRRegular_Title_Font",
        body = "EN_FTThymesEXT_Regular_Body_Font",
        key = "EN_Chaco-Regular_Font",
    },
    zh = {
        brand = "EN_AlverataCYRRegular_Title_Font",   -- "INKBIND" stays in Latin letters
        title = "ZH_FZKaiTi_Font",
        body = "ZH_FZKaiTi_Font",
        key = "ZH_FZKaiTi_Font",
    },
}

local CREDITS = {
    author = "lorddisciple",
    links = {
        { key = "G", label = "GitHub", url = "https://github.com/lorddisciple" },
        { key = "N", label = "Nexus Mods", url = "https://www.nexusmods.com/profile/vqw" },
    },
}

-- Plain ASCII for characters a font may lack (plain_text = true).
local PLAIN = { ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["à"] = "a", ["ç"] = "c", ["É"] = "E", ["·"] = "-",
    ["—"] = "-", ["…"] = "...", ["→"] = "->", ["«"] = "\"", ["»"] = "\"", ["“"] = "\"", ["”"] = "\"" }

local ARROW = { Up = "↑", Down = "↓", Left = "←", Right = "→" }

local MOUSE_KIND = { LeftMouseButton = "left", RightMouseButton = "right", MiddleMouseButton = "middle",
    MouseScrollUp = "wheel", MouseScrollDown = "wheel", ThumbMouseButton = "side", ThumbMouseButton2 = "side" }

-- Tabs ---------------------------------------------------------------------------------------------------------------
-- A row name is also its text id in i18n.lua and its setting name in settings.lua.

local function tab(id, names, kind)
    local list = {}
    for _, name in ipairs(names) do
        list[#list + 1] = { name = name, kind = kind or "key" }
    end
    return { id = id, entries = list, kind = kind or "key" }
end

local layout_names = {}
for _, layout in ipairs(layouts.LIST) do
    layout_names[#layout_names + 1] = layout.name
end

local TABS = {
    tab("tab_movement", { "move_forward", "move_back", "move_left", "move_right",
        "move_forward_2", "move_back_2", "move_left_2", "move_right_2" }),
    tab("tab_combat", { "light_attack", "heavy_attack", "execute", "block", "dodge", "power_surge", "phantom_edge",
        "switch_weapon", "switch_phantom_edge", "lock_on", "lock_target_next", "lock_target_previous" }),
    tab("tab_exploration", { "walk", "sprint", "crouch", "jump", "minds_eye", "interact", "use_upper_medicine",
        "use_lower_medicine", "character_menu", "map", "system_menu" }),
    tab("tab_layouts", layout_names, "layout"),
    tab("tab_keyboard", {}, "keyboard"),
}

-- Colour of each key tab on the drawn keyboard.
local CATEGORY = { tab_movement = PAPER, tab_combat = SEAL, tab_exploration = AMBER }

-- The drawn keyboards: { engine key, size } per key; a size is in key widths. nil engine = a key Inkbind can't bind.
local function k(engine, size, label)
    return { engine = engine, size = size or 1, label = label }
end
local AZERTY = {
    { k(nil, 1, "²"), k("Ampersand"), k("E_AccentAigu"), k("Quote"), k("Apostrophe"), k("LeftParantheses"),
      k("Hyphen"), k("E_AccentGrave"), k("Underscore"), k("C_Cedille"), k("A_AccentGrave"), k("RightParantheses"),
      k("Equals"), k("BackSpace", 2) },
    { k("Tab", 1.5), k("A"), k("Z"), k("E"), k("R"), k("T"), k("Y"), k("U"), k("I"), k("O"), k("P"), k("Caret"),
      k("Dollar"), k("Enter", 1.5) },
    { k("CapsLock", 2), k("Q"), k("S"), k("D"), k("F"), k("G"), k("H"), k("J"), k("K"), k("L"), k("M"),
      k(nil, 1, "ù"), k("Asterix") },
    { k("LeftShift", 1.5), k(nil, 1, "<"), k("W"), k("X"), k("C"), k("V"), k("B"), k("N"), k("Comma"),
      k("Semicolon"), k("Colon"), k("Exclamation"), k("RightShift", 2.5) },
    { k("LeftControl", 1.5), k("LeftAlt", 1.5), k("SpaceBar", 7), k("RightAlt", 1.5), k("RightControl", 1.5) },
}
local QWERTY = {
    { k("Tilde"), k("One"), k("Two"), k("Three"), k("Four"), k("Five"), k("Six"), k("Seven"), k("Eight"),
      k("Nine"), k("Zero"), k("Hyphen"), k("Equals"), k("BackSpace", 2) },
    { k("Tab", 1.5), k("Q"), k("W"), k("E"), k("R"), k("T"), k("Y"), k("U"), k("I"), k("O"), k("P"),
      k("LeftBracket"), k("RightBracket"), k("Backslash", 1.5) },
    { k("CapsLock", 2), k("A"), k("S"), k("D"), k("F"), k("G"), k("H"), k("J"), k("K"), k("L"), k("Semicolon"),
      k("Apostrophe"), k("Enter", 1.5) },
    { k("LeftShift", 2.5), k("Z"), k("X"), k("C"), k("V"), k("B"), k("N"), k("M"), k("Comma"), k("Period"),
      k("Slash"), k("RightShift", 2.5) },
    { k("LeftControl", 1.5), k("LeftAlt", 1.5), k("SpaceBar", 7), k("RightAlt", 1.5), k("RightControl", 1.5) },
}
-- Under the keyboard: arrows, side buttons and mouse buttons (the mouse drawing lights up with them).
local EXTRAS = { k("Up"), k("Down"), k("Left"), k("Right"), k("ThumbMouseButton", 1.8), k("ThumbMouseButton2", 1.8),
    k("LeftMouseButton", 1.5), k("RightMouseButton", 1.5), k("MiddleMouseButton", 1.6), k("MouseScrollUp", 1.8),
    k("MouseScrollDown", 1.8) }
local AZERTY_ONLY = { Ampersand = true, E_AccentAigu = true, Quote = true, LeftParantheses = true, E_AccentGrave = true,
    Underscore = true, C_Cedille = true, A_AccentGrave = true, RightParantheses = true, Caret = true, Dollar = true,
    Asterix = true, Colon = true, Exclamation = true }
local KEY_UNIT, KEY_GAP, KEY_HEIGHT = 32, 4, 30

-- The controller sheet (the Keyboard tab in controller mode), laid out like the approved mockup: its coordinates are
-- the mockup's (a 728 x 334 drawing starting at -4, 16), scaled to the panel's 620 px width.
local SHEET_K = 620 / 728
local function sx(x) return (x + 4) * SHEET_K end
local function sy(y) return (y - 16) * SHEET_K end
local SHEET_GL, SHEET_GR = 146, 574          -- the two glyph columns
-- id, side, label row y, controller keys, leader points (mockup space), part box {x, y, w, h} to glow, round part
local SHEET = {
    { id = "VIEW", side = "L", y = 34, keys = { "Gamepad_Special_Left" }, lead = { { 158, 34 }, { 330, 34 }, { 330, 189 } }, part = { 320, 189, 20, 12 } },
    { id = "LB", side = "L", y = 60, keys = { "Gamepad_LeftShoulder" }, lead = { { 158, 60 }, { 302, 60 }, { 302, 126 } }, part = { 194, 126, 126, 13 } },
    { id = "LT", side = "L", y = 86, keys = { "Gamepad_LeftTrigger", "Gamepad_LeftTriggerAxis" }, lead = { { 158, 86 }, { 250, 86 }, { 250, 96 } }, part = { 214, 96, 73, 36 } },
    { id = "MENU", side = "R", y = 34, keys = { "Gamepad_Special_Right" }, lead = { { 562, 34 }, { 390, 34 }, { 390, 189 } }, part = { 380, 189, 20, 12 } },
    { id = "RB", side = "R", y = 60, keys = { "Gamepad_RightShoulder" }, lead = { { 562, 60 }, { 418, 60 }, { 418, 126 } }, part = { 400, 126, 126, 13 } },
    { id = "RT", side = "R", y = 86, keys = { "Gamepad_RightTrigger", "Gamepad_RightTriggerAxis" }, lead = { { 562, 86 }, { 470, 86 }, { 470, 96 } }, part = { 433, 96, 73, 36 } },
    { id = "LS", side = "L", y = 148, keys = { "Gamepad_LeftThumbstick" }, fixed = "pad_move", sub = "L3", lead = { { 158, 148 }, { 262, 148 }, { 262, 166 } }, part = { 232, 166, 60, 60 }, round = true },
    { id = "DU", side = "L", y = 211, keys = { "Gamepad_DPad_Up" }, part = { 302, 224, 12, 18 } },
    { id = "DL", side = "L", y = 237, keys = { "Gamepad_DPad_Left" }, part = { 280, 244, 18, 12 } },
    { id = "DR", side = "L", y = 263, keys = { "Gamepad_DPad_Right" }, part = { 314, 244, 18, 12 } },
    { id = "DD", side = "L", y = 289, keys = { "Gamepad_DPad_Down" }, part = { 302, 258, 12, 18 } },
    { id = "Y", side = "R", y = 151, keys = { "Gamepad_FaceButton_Top" }, part = { 444, 154, 24, 24 }, round = true },
    { id = "B", side = "R", y = 177, keys = { "Gamepad_FaceButton_Right" }, part = { 468, 178, 24, 24 }, round = true },
    { id = "X", side = "R", y = 203, keys = { "Gamepad_FaceButton_Left" }, part = { 420, 178, 24, 24 }, round = true },
    { id = "A", side = "R", y = 229, keys = { "Gamepad_FaceButton_Bottom" }, part = { 444, 202, 24, 24 }, round = true },
    { id = "RS", side = "R", y = 270, keys = { "Gamepad_RightThumbstick" }, fixed = "pad_camera", sub = "R3", lead = { { 562, 270 }, { 432, 270 } }, part = { 384, 222, 56, 56 }, round = true },
}
-- Shared lines: the d-pad and face-button brackets and their leaders (ids that light them).
local SHEET_GROUPS = {
    { ids = { DU = true, DL = true, DR = true, DD = true }, lines = { { { 158, 211 }, { 164, 211 }, { 164, 289 }, { 158, 289 } }, { { 164, 250 }, { 281, 250 } } } },
    { ids = { Y = true, B = true, X = true, A = true }, lines = { { { 562, 151 }, { 556, 151 }, { 556, 229 }, { 562, 229 } }, { { 556, 190 }, { 492, 190 } } } },
}
-- Navigation follows the screen: a left and a right column, top to bottom.
local SHEET_COLS = { { "VIEW", "LB", "LT", "LS", "DU", "DL", "DR", "DD" }, { "MENU", "RB", "RT", "Y", "B", "X", "A", "RS" } }
local SHEET_MAX_CHARS = 21                    -- longer labels are cut with an ellipsis, never past the panel edge
local LEAD = { 0.068, 0.060, 0.051 }          -- leader lines
local HERE = (debug.getinfo(1, "S").source or ""):match("^@?(.*[\\/])") or ""
local CONTROLLER_PNG = (HERE:gsub("[Ss]cripts[\\/]$", "") .. "assets\\controller.png"):gsub("/", "\\")
local controller_texture = nil                -- loaded once, then reused

-- Small helpers ------------------------------------------------------------------------------------------------------

local function rgba(c, a)
    return { R = c[1], G = c[2], B = c[3], A = a or 1 }
end

local function mix(a, b, t)
    return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

local function ease(t)
    local u = 1 - t
    return 1 - u * u * u
end

-- Overshoots a little, then settles: for a key that "drops" into place.
local function ease_back(t)
    local c = 1.9
    local u = t - 1
    return 1 + (c + 1) * u * u * u + c * u * u
end

local function try(fn)
    local ok, value = pcall(fn)
    if ok then
        return value
    end
    return nil
end

local function is_valid(obj)
    return obj ~= nil and try(function() return obj:IsValid() end) == true
end

function M.new(B, log, version, updater)
    local self = { open = false, capturing = false }

    local function language()
        local code = B.settings().language
        return i18n.valid(code) and code or "en"
    end

    local function plain(text)
        if not B.settings().plain_text then
            return text
        end
        for from, to in pairs(PLAIN) do
            text = text:gsub(from, to)
        end
        return text
    end

    local function L(id, ...)
        return plain(i18n.get(language(), id, ...))
    end

    local function key_name(engine_name)
        local glyph = engine_name and K.PAD_GLYPH[engine_name]
        if glyph then
            -- Controller: A, LB, RT... as printed on the pad; the d-pad and View / Menu in words.
            local own = i18n.get(language(), "pad_" .. glyph)
            return plain(own ~= "pad_" .. glyph and own or glyph)
        end
        return plain(i18n.key(language(), engine_name, K.written))
    end

    -- Controller buttons drawn round on the pad (face buttons, sticks, View / Menu); the others are flat keycaps.
    local ROUND = { A = true, B = true, X = true, Y = true, L3 = true, R3 = true }   -- View / Menu: words, so flat

    -- Short label on a drawn key: a kb_ text when there is one, else the key's usual name.
    local function short_name(engine_name)
        local own = i18n.get(language(), "kb_" .. engine_name)
        if own ~= "kb_" .. engine_name then
            return plain(own)
        end
        if engine_name == "LeftControl" or engine_name == "RightControl" then
            return "Ctrl"
        elseif engine_name == "LeftAlt" then
            return "Alt"
        end
        return key_name(engine_name)
    end

    -- State ---------------------------------------------------------------------------------------------------------

    local tab_index, selected = 1, 1
    local capturing = nil           -- entry waiting for a key
    local capture_left = 0          -- seconds before the wait gives up
    local pending = nil             -- { entry, key, other }: the key chosen is used elsewhere, swap or keep both?
    local pops = {}                 -- entry name -> 1 when its new key should "drop" into place
    local ignore, was_down, held = {}, {}, {}
    local status, status_alpha, status_age = "", 0, 0
    local open_t, closing = 0, false
    local switch_t, switch_dir = 1, 1
    local clock = 0
    local widget, ui, tree = nil, nil, nil
    local controller, pawn = nil, nil
    local fonts_listed = false
    local kb_r, kb_c = 2, 3         -- keyboard tab cursor (row, column)
    local settle = 0                -- frames to wait after a build before animating
    local pad_mode = false          -- showing and changing controller buttons (the panel always opens on keyboard)
    local mode_changed = false      -- the device switched: redraw
    local b_held = nil              -- controller capture: seconds B has been held (B can be the new button)
    local sheet_col, sheet_row = 2, 5   -- controller sheet cursor: column (1 left, 2 right), row; starts on B

    -- Panel navigation: each name is a keyboard key, and the controller button that does the same thing.
    local NAV = { "Up", "Down", "Left", "Right", "Tab", "Enter", "BackSpace", "Delete", "Escape", "L", "G", "N", "U",
        "TabPrev", "TabNext" }
    -- The d-pad and the left stick both move; LB / RB change tab; A, X, B as in every console menu; View = language.
    local PAD_OF = { Up = { "Gamepad_DPad_Up", "Gamepad_LeftStick_Up" }, Down = { "Gamepad_DPad_Down", "Gamepad_LeftStick_Down" },
        Left = { "Gamepad_DPad_Left", "Gamepad_LeftStick_Left" }, Right = { "Gamepad_DPad_Right", "Gamepad_LeftStick_Right" },
        Enter = { "Gamepad_FaceButton_Bottom" }, BackSpace = { "Gamepad_FaceButton_Left" },
        Escape = { "Gamepad_FaceButton_Right" }, L = { "Gamepad_Special_Left" }, TabPrev = { "Gamepad_LeftShoulder" },
        TabNext = { "Gamepad_RightShoulder" } }
    local KEYBOARD_OF = { TabPrev = false, TabNext = false }   -- names with no keyboard key
    local current_kind_is_keyboard  -- defined below
    local read_sheet_tab            -- defined with the keyboard input

    -- Key arguments are made once and reused: building an FName every frame for every key was a needless cost.
    local KEY_ARG = setmetatable({}, { __index = function(cache, name)
        local arg = { KeyName = FName(name) }
        cache[name] = arg
        return arg
    end })
    local function key_down(name)
        if not controller then
            return false
        end
        local ok, down = pcall(controller.IsInputKeyDown, controller, KEY_ARG[name])
        return ok and down == true
    end

    -- Down on the keyboard, down on the controller (any of its buttons for that name).
    local function nav_down(name)
        local kb = KEYBOARD_OF[name] ~= false and key_down(name)
        local pd = false
        for _, button in ipairs(PAD_OF[name] or {}) do
            if key_down(button) then
                pd = true
                break
            end
        end
        return kb, pd
    end

    local function pressed(name, dt)
        local kb, pd = nav_down(name)
        local down = kb or pd
        local hit = down and not was_down[name]
        if name == "Up" or name == "Down" or name == "Left" or name == "Right" then
            held[name] = down and ((held[name] or 0) + dt) or 0
            if held[name] > 0.38 then
                held[name] = held[name] - 0.07
                hit = hit or (name == "Up" or name == "Down" or current_kind_is_keyboard())
            end
        end
        was_down[name] = down
        -- The device follows what was used: a controller button switches to controller mode, a key back.
        if hit and (pd and not kb) ~= pad_mode then
            pad_mode = pd and not kb
            mode_changed = true
        end
        return hit
    end

    local function remember_nav()
        for _, name in ipairs(NAV) do
            local kb, pd = nav_down(name)
            was_down[name] = kb or pd
            held[name] = 0
        end
    end

    local function current_tab()
        return TABS[tab_index]
    end

    current_kind_is_keyboard = function()
        return TABS[tab_index].kind == "keyboard"
    end

    local function entries()
        return current_tab().entries
    end

    local function set_status(text, keep)
        status, status_alpha, status_age = text, 1, keep and -1e9 or 0
    end

    -- Same key? On the controller LT and its analog twin (LeftTriggerAxis) are the same button.
    local function same(a, b, pad)
        if not a or not b then
            return false
        end
        if pad then
            return (K.PAD_GLYPH[a] or a) == (K.PAD_GLYPH[b] or b)
        end
        return a == b
    end

    -- The other key entry using the same key (or controller button, in controller mode), if any.
    local function shared_with(entry, key)
        key = key or B.key_of(entry.name, pad_mode)
        if not key or key == K.NONE then
            return nil
        end
        for _, t in ipairs(TABS) do
            if t.kind == "key" then
                for _, other in ipairs(t.entries) do
                    if other.name ~= entry.name and same(B.key_of(other.name, pad_mode), key, pad_mode) then
                        return other
                    end
                end
            end
        end
        return nil
    end

    -- Every key entry using `key`, with the tab it is on: { { entry, tab_index, row } ... }
    local function users_of(key, pad)
        local found = {}
        if not key or key == K.NONE then
            return found
        end
        for t_index, t in ipairs(TABS) do
            if t.kind == "key" then
                for r, entry in ipairs(t.entries) do
                    if same(B.key_of(entry.name, pad), key, pad) then
                        found[#found + 1] = { entry = entry, tab = t_index, row = r, category = t.id }
                    end
                end
            end
        end
        return found
    end

    local function layout_active(entry)
        return B.layout_matches(layouts.BY_NAME[entry.name].translate)
    end

    local function drawn_keyboard()
        local choice = B.settings().keyboard_layout
        if choice == "azerty" then
            return AZERTY
        elseif choice == "qwerty" then
            return QWERTY
        end
        if B.key_of("move_forward") == "Z" or B.key_of("move_left") == "Q" then
            return AZERTY
        end
        for _, t in ipairs(TABS) do
            if t.kind == "key" then
                for _, entry in ipairs(t.entries) do
                    if AZERTY_ONLY[B.key_of(entry.name) or ""] then
                        return AZERTY
                    end
                end
            end
        end
        return language() == "fr" and AZERTY or QWERTY
    end

    -- Fonts -----------------------------------------------------------------------------------------------------------

    local fonts = {}                -- role -> UFont or nil (nil = Unreal's default font)

    local function list_fonts_once()
        if fonts_listed then
            return
        end
        fonts_listed = true
        local names = {}
        for _, font in ipairs(try(function() return FindAllOf("Font") end) or {}) do
            local name = try(function() return font:GetFullName() end)
            name = name and name:gsub("^%S+%s+", "")
            if name and #names < 60 then
                names[#names + 1] = name
            end
        end
        if #names > 0 then
            log("Fonts the game has loaded (for chinese_font in settings.lua): " .. table.concat(names, " | "))
        end
    end

    local function find_font(path)
        local font = try(function() return StaticFindObject(path) end)
        return is_valid(font) and font or nil
    end

    local function choose_fonts()
        fonts = {}
        local zh = language() == "zh"
        if B.settings().font_style == "game" then
            for role, name in pairs(GAME_FONTS[zh and "zh" or "latin"]) do
                local path = FONT_DIR .. name .. "." .. name
                fonts[role] = find_font(path)
                if not fonts[role] then
                    log("Game font " .. name .. " is not loaded; using Unreal's default font for it.")
                end
            end
        end
        if zh then
            local own = (B.settings().chinese_font or ""):gsub("^Font%s+", "")
            if own ~= "" then
                local font = find_font(own)
                if font then
                    fonts.title, fonts.body, fonts.key = font, font, font
                else
                    log("chinese_font: " .. own .. " was not found.")
                end
            end
            if not fonts.body then
                list_fonts_once()
            end
        end
    end

    -- Building blocks -------------------------------------------------------------------------------------------------

    local function new(class)
        return StaticConstructObject(StaticFindObject("/Script/UMG." .. class), tree)
    end

    -- radius: one number, or { top-left, top-right, bottom-right, bottom-left }.
    local function rounded(border, radius)
        pcall(function()
            local brush = border.Background
            brush.DrawAs = 4                -- RoundedBox
            local r = type(radius) == "table" and radius or { radius, radius, radius, radius }
            brush.OutlineSettings.CornerRadii = { X = r[1], Y = r[2], Z = r[3], W = r[4] }
            brush.OutlineSettings.RoundingType = 0
            border:SetBrush(brush)
        end)
    end

    local function box(color, alpha, radius)
        local border = new("Border")
        if radius then
            rounded(border, radius)
        end
        border:SetBrushColor(rgba(color, alpha))
        return border
    end

    -- role: "brand", "title", "body", "key" or "symbol".
    local function text(role, size, color, spacing)
        local block = new("TextBlock")
        local info = block.Font
        local object = fonts[role]
        if object then
            pcall(function() info.FontObject = object end)
            pcall(function() info.TypefaceFontName = FName("None") end)     -- the font's default face
        else
            pcall(function() info.TypefaceFontName = FName("Regular") end)
        end
        info.Size = size
        if spacing then
            pcall(function() info.LetterSpacing = spacing end)
        end
        block:SetFont(info)
        block:SetColorAndOpacity({ SpecifiedColor = rgba(color), ColorUseRule = 0 })
        return block
    end

    local function paint(block, color, alpha)
        block:SetColorAndOpacity({ SpecifiedColor = rgba(color, alpha), ColorUseRule = 0 })
    end

    local function sized(content, width, height)
        local size = new("SizeBox")
        if width then
            size:SetWidthOverride(width)
        end
        if height then
            size:SetHeightOverride(height)
        end
        if content then
            size:SetContent(content)
        end
        return size
    end

    local function pad(slot, l, t, r, b)
        slot:SetPadding({ Left = l, Top = t, Right = r, Bottom = b })
        return slot
    end

    local function fill(slot)
        slot:SetSize({ SizeRule = 1, Value = 1.0 })
        return slot
    end

    local function show(widget_, visible)
        widget_:SetVisibility(visible and 0 or 1)       -- Visible / Collapsed
    end

    -- A keycap: a face on a darker rim that is thicker at the bottom, like a real key seen from above.
    local function keycap(label, opts)
        opts = opts or {}
        local face = box(opts.face or CAP_FACE, 1, opts.round and math.floor((opts.height or 22) / 2) - 1 or 4)
        -- The game fonts sit low in their line: a little more room below lifts the letters to the middle.
        face:SetPadding({ Left = opts.pad_x or 7, Top = 0, Right = opts.pad_x or 7, Bottom = opts.pad_b or 2 })
        face:SetHorizontalAlignment(2)
        face:SetVerticalAlignment(2)
        local is_arrow = opts.arrow == true and ARROW[label] ~= nil
        local t = text(is_arrow and "symbol" or (opts.role or "key"), opts.size or 11, opts.color or PAPER, opts.spacing or 20)
        t:SetText(FText(is_arrow and ARROW[label] or label))
        local inside = t
        local underline = nil
        if opts.underline then
            local column = new("VerticalBox")
            local slot = column:AddChildToVerticalBox(t)
            slot:SetHorizontalAlignment(2)
            fill(slot):SetVerticalAlignment(2)
            underline = box(SEAL, 0, 1)
            pad(column:AddChildToVerticalBox(sized(underline, nil, 2)), 3, 0, 3, 2)
            inside = column
            face:SetHorizontalAlignment(0)
            face:SetVerticalAlignment(0)
        end
        face:SetContent(inside)
        local edge = box(CAP_EDGE, 1, opts.round and math.floor((opts.height or 22) / 2) or 5)
        edge:SetPadding({ Left = 1, Top = 1, Right = 1, Bottom = 3 })
        edge:SetContent(face)
        local size = new("SizeBox")
        if opts.round then
            size:SetWidthOverride(opts.height or 22)
        elseif opts.width then
            size:SetWidthOverride(opts.width)
        else
            size:SetMinDesiredWidth(opts.min_width or 24)
        end
        if opts.exact_height then
            size:SetHeightOverride(opts.exact_height)
        else
            size:SetMinDesiredHeight(opts.height or 22)
        end
        size:SetContent(edge)
        return size, { face = face, edge = edge, text = t, underline = underline }
    end

    -- A fixed-width slot that centres what it holds: glyphs of different widths then share one centre line.
    local function centred(content, width)
        local holder = box(INK, 0)
        holder:SetPadding({ Left = 0, Top = 0, Right = 0, Bottom = 0 })
        holder:SetHorizontalAlignment(2)
        holder:SetVerticalAlignment(2)
        holder:SetContent(content)
        local size = new("SizeBox")
        size:SetMinDesiredWidth(width)
        size:SetContent(holder)
        return size
    end
    -- A mouse: a rounded outline, and inside it, set in from the edges so nothing pokes out of the rounded corners,
    -- two button pads and the wheel between them. UMG does not clip children to rounded corners, hence the margins.
    -- big = the Keyboard tab's drawing; otherwise the small one next to a key name.
    local function mouse_icon(w, h, big)
        local radius = math.floor(w / 2)
        local outline = box(MUTED, 1, radius)
        outline:SetPadding({ Left = 1, Top = 1, Right = 1, Bottom = 1 })
        local inset = big and 3 or 1
        local body = box(INK, 1, radius - 1)
        body:SetPadding({ Left = inset, Top = inset, Right = inset, Bottom = 0 })
        body:SetHorizontalAlignment(0)
        body:SetVerticalAlignment(1)
        outline:SetContent(body)
        local gap = big and 2 or 0
        local wheel_w = big and 5 or 1
        local pad_w = math.max(2, math.floor((w - 2 - 2 * inset - wheel_w - 2 * gap) / 2))
        local pad_h = big and math.floor(h * 0.4) or 8
        -- Each button follows the mouse's curve on its outer top corner, like the two halves of a real mouse.
        local outer = math.min(radius - 1 - inset, pad_w)
        local small = big and 3 or 1
        local top = new("HorizontalBox")
        local left = box(INK, 1, { outer, small, small, big and 4 or 1 })
        local wheel = box(MUTED, 1, big and 2 or 0)
        local right = box(INK, 1, { small, outer, big and 4 or 1, small })
        local left_line, right_line
        if big then
            -- Like a keycap: the button stays neutral, a thin line at its bottom tells what it is used for.
            local function underline_in(button)
                local column = new("VerticalBox")
                fill(column:AddChildToVerticalBox(new("Spacer")))
                local line = box(SEAL, 0, 1)
                pad(column:AddChildToVerticalBox(sized(line, nil, 2)), 5, 0, 5, 4)
                button:SetContent(column)
                return line
            end
            left_line, right_line = underline_in(left), underline_in(right)
        end
        top:AddChildToHorizontalBox(sized(left, pad_w, pad_h))
        pad(top:AddChildToHorizontalBox(sized(wheel, wheel_w, big and 15 or pad_h)), gap, big and 6 or 0, gap, 0)
            :SetVerticalAlignment(1)
        top:AddChildToHorizontalBox(sized(right, pad_w, pad_h))
        body:SetContent(top)
        return sized(outline, w, h), { left = left, right = right, wheel = wheel, outline = outline,
            left_line = left_line, right_line = right_line }
    end

    local function paint_mouse(parts, kind, color)
        parts.left:SetBrushColor(rgba(kind == "left" and color or INK))
        parts.right:SetBrushColor(rgba(kind == "right" and color or INK))
        parts.wheel:SetBrushColor(rgba((kind == "middle" or kind == "wheel") and color or MUTED))
    end
    -- Keycaps + label, for the help line and the conflict question.
    local function hint(keys, label, color)
        local line = new("HorizontalBox")
        for index, key in ipairs(keys) do
            local glyph = K.PAD_GLYPH[key]
            local cap
            if glyph then
                -- A controller button: round for A B X Y..., an arrow keycap for the d-pad, flat for LB RB LT RT.
                cap = keycap(glyph, { size = 9, height = 18, min_width = 18, pad_x = ROUND[glyph] and 0 or 5,
                    color = color or mix(MUTED, PAPER, 0.5), spacing = 0, round = ROUND[glyph], arrow = ARROW[glyph] ~= nil })
            else
                cap = keycap(ARROW[key] and key or key_name(key), { size = 9, height = 18, min_width = 18, pad_x = 5,
                    color = color or mix(MUTED, PAPER, 0.5), spacing = 0, arrow = ARROW[key] ~= nil })
            end
            pad(line:AddChildToHorizontalBox(cap), index == 1 and 0 or 3, 0, 0, 0):SetVerticalAlignment(2)
        end
        local words = text("key", 10, color or FAINT, 10)
        words:SetText(FText(label))
        pad(line:AddChildToHorizontalBox(words), #keys > 0 and 6 or 0, 0, 0, 0):SetVerticalAlignment(2)
        return line
    end

    -- Header, tabs ----------------------------------------------------------------------------------------------------

    local function build_header(main)
        local head = new("HorizontalBox")
        local seal = sized(box(SEAL, 1, 2), 9, 9)
        pad(head:AddChildToHorizontalBox(seal), 0, 0, 14, 0):SetVerticalAlignment(2)
        local title = text("brand", 17, PAPER, 300)
        title:SetText(FText("INKBIND"))
        fill(head:AddChildToHorizontalBox(title)):SetVerticalAlignment(2)
        -- Keyboard · Controller: which device the panel shows; it follows the last device used.
        ui.devices = {}
        for index, id in ipairs({ "device_keyboard", "device_pad" }) do
            if index == 2 then
                local dot = text("key", 10, FAINT)
                dot:SetText(FText("·"))
                pad(head:AddChildToHorizontalBox(dot), 7, 0, 7, 0):SetVerticalAlignment(2)
            end
            local column = new("VerticalBox")
            local label = text("key", 10, FAINT, 40)
            label:SetText(FText(L(id)))
            column:AddChildToVerticalBox(label)
            local underline = box(SEAL, 0, 1)
            pad(column:AddChildToVerticalBox(sized(underline, nil, 1)), 0, 4, 0, 0)
            head:AddChildToHorizontalBox(column):SetVerticalAlignment(2)
            ui.devices[index] = { label = label, underline = underline, pad = index == 2, v = 0, drawn = -1 }
        end
        pad(head:AddChildToHorizontalBox(new("Spacer")), 0, 0, 22, 0)
        for index, code in ipairs(i18n.ORDER) do
            local column = new("VerticalBox")
            local label = text("brand", 10, FAINT, 140)
            label:SetText(FText(i18n.SHORT[code]))
            column:AddChildToVerticalBox(label)
            local underline = box(SEAL, 0, 1)
            pad(column:AddChildToVerticalBox(sized(underline, nil, 1)), 0, 4, 0, 0)
            pad(head:AddChildToHorizontalBox(column), index == 1 and 0 or 14, 0, 0, 0):SetVerticalAlignment(2)
            ui.languages[index] = { code = code, label = label, underline = underline,
                v = (code == language()) and 1 or 0, drawn = -1 }
        end
        main:AddChildToVerticalBox(head)
        pad(main:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 18, 0, 16)
    end

    local function build_tabs(main)
        local tabs = new("HorizontalBox")
        for index, t in ipairs(TABS) do
            local column = new("VerticalBox")
            local label = text("title", 12, MUTED, 40)
            label:SetText(FText(L(t.id)))
            column:AddChildToVerticalBox(label)
            local underline = box(SEAL, 0, 1)
            pad(column:AddChildToVerticalBox(sized(underline, nil, 2)), 0, 7, 0, 0)
            pad(tabs:AddChildToHorizontalBox(column), 0, 0, 24, 0)
            ui.tabs[index] = { label = label, underline = underline, v = (index == tab_index) and 1 or 0, drawn = -1 }
        end
        main:AddChildToVerticalBox(tabs)
    end

    -- Rows ------------------------------------------------------------------------------------------------------------
    -- Each row: a line (bar, label, key area), the conflict question (hidden), and the 5 s timer (hidden).
    -- The key area holds a keycap, a small mouse + its name, or the "press a key" slot; only one shows.

    local function build_rows(main)
        local list = new("VerticalBox")
        ui.list = list
        for i = 1, MAX_ROWS do
            local bg = box(ROW, 0, 7)
            bg:SetPadding({ Left = 12, Top = 5, Right = 6, Bottom = 5 })
            local column = new("VerticalBox")
            bg:SetContent(column)

            local line = new("HorizontalBox")
            column:AddChildToVerticalBox(line)
            local bar = box(SEAL, 0, 1)
            pad(line:AddChildToHorizontalBox(sized(bar, 2, 14)), 0, 0, 14, 0):SetVerticalAlignment(2)
            local label = text("body", 13, MUTED)
            fill(line:AddChildToHorizontalBox(label)):SetVerticalAlignment(2)

            local area = new("HorizontalBox")
            line:AddChildToHorizontalBox(area):SetVerticalAlignment(2)
            local mouse, mouse_parts = mouse_icon(14, 21)
            pad(area:AddChildToHorizontalBox(mouse), 0, 0, 7, 0):SetVerticalAlignment(2)
            local mouse_text = text("key", 11, PAPER, 20)
            area:AddChildToHorizontalBox(mouse_text):SetVerticalAlignment(2)
            local cap, cap_parts = keycap(" ", { min_width = 28 })
            area:AddChildToHorizontalBox(cap):SetVerticalAlignment(2)
            -- Controller mode: a round button (A B X Y, sticks, View / Menu) or a flat one (bumpers, triggers, d-pad).
            local round_cap, pad_round_parts = keycap(" ", { round = true, pad_x = 0, size = 10, spacing = 0 })
            local pad_round = centred(round_cap, 46)
            area:AddChildToHorizontalBox(pad_round):SetVerticalAlignment(2)
            local flat_cap, pad_flat_parts = keycap(" ", { min_width = 34, pad_x = 5, size = 10, spacing = 0 })
            local pad_flat = centred(flat_cap, 46)
            area:AddChildToHorizontalBox(pad_flat):SetVerticalAlignment(2)
            local arrow_cap, pad_arrow_parts = keycap("Up", { min_width = 30, size = 11, spacing = 0, arrow = true })
            local pad_arrow = centred(arrow_cap, 46)
            area:AddChildToHorizontalBox(pad_arrow):SetVerticalAlignment(2)
            local slot_rim = box(LINE, 1, 5)
            slot_rim:SetPadding({ Left = 1, Top = 1, Right = 1, Bottom = 1 })
            local slot_inner = box(INK, 1, 4)
            slot_inner:SetPadding({ Left = 10, Top = 2, Right = 10, Bottom = 2 })
            local slot_text = text("body", 11, MUTED)
            slot_text:SetText(FText(L("press_key")))
            slot_inner:SetContent(slot_text)
            slot_rim:SetContent(slot_inner)
            local slot = sized(slot_rim, nil, 22)
            area:AddChildToHorizontalBox(slot):SetVerticalAlignment(2)

            -- The conflict question, inside the row.
            local ask = new("VerticalBox")
            local ask_text = text("body", 12, AMBER)
            pad(ask:AddChildToVerticalBox(ask_text), 16, 6, 0, 0)
            local actions = new("HorizontalBox")
            actions:AddChildToHorizontalBox(hint({ "Enter" }, L("ask_swap"), PAPER))
            pad(actions:AddChildToHorizontalBox(hint({ "BackSpace" }, L("ask_keep"))), 18, 0, 0, 0)
            pad(actions:AddChildToHorizontalBox(hint({ "Escape" }, L("ask_cancel"))), 18, 0, 0, 0)
            pad(ask:AddChildToVerticalBox(actions), 16, 7, 0, 3)
            local actions_pad = new("HorizontalBox")
            actions_pad:AddChildToHorizontalBox(hint({ "Gamepad_FaceButton_Bottom" }, L("ask_swap"), PAPER))
            pad(actions_pad:AddChildToHorizontalBox(hint({ "Gamepad_FaceButton_Left" }, L("ask_keep"))), 18, 0, 0, 0)
            pad(actions_pad:AddChildToHorizontalBox(hint({ "Gamepad_FaceButton_Right" }, L("ask_cancel"))), 18, 0, 0, 0)
            pad(ask:AddChildToVerticalBox(actions_pad), 16, 7, 0, 3)
            column:AddChildToVerticalBox(ask)

            -- The 5 s timer under the row: a vermilion line that empties.
            local timer = new("HorizontalBox")
            local timer_fill = box(SEAL, 1, 1)
            local timer_rest = box(LINE, 0.5, 1)
            local fill_slot = timer:AddChildToHorizontalBox(sized(timer_fill, nil, 2))
            local rest_slot = timer:AddChildToHorizontalBox(sized(timer_rest, nil, 2))
            pad(column:AddChildToVerticalBox(timer), 16, 5, 0, 0)

            pad(list:AddChildToVerticalBox(bg), 0, 0, 0, 2)
            ui.rows[i] = { bg = bg, bar = bar, label = label, area = area, mouse = mouse, mouse_parts = mouse_parts,
                mouse_text = mouse_text, cap = cap, cap_parts = cap_parts, slot = slot, slot_rim = slot_rim,
                slot_text = slot_text, actions = actions, actions_pad = actions_pad,
                pad_round = pad_round, pad_round_parts = pad_round_parts, pad_flat = pad_flat,
                pad_flat_parts = pad_flat_parts, pad_arrow = pad_arrow, pad_arrow_parts = pad_arrow_parts,
                ask = ask, ask_text = ask_text, timer = timer, fill_slot = fill_slot, rest_slot = rest_slot,
                v = (i == selected) and 1 or 0, drawn = -1, pop = 1, flash = 0 }
        end
        pad(main:AddChildToVerticalBox(list), 0, 16, 0, 0)
    end

    -- Keyboard tab ----------------------------------------------------------------------------------------------------

    local function key_width(size)
        return math.floor(size * KEY_UNIT + (size - 1) * KEY_GAP + 0.5)
    end

    local function build_keyboard(main)
        local holder = new("SizeBox")
        holder:SetMinDesiredHeight(MAX_ROWS * 30)
        local column = new("VerticalBox")
        holder:SetContent(column)
        ui.kb = holder
        ui.kb_rows = {}

        local board = new("HorizontalBox")
        local keys = new("VerticalBox")
        local layout = drawn_keyboard()
        for r, row in ipairs(layout) do
            local line = new("HorizontalBox")
            ui.kb_rows[r] = {}
            for c, key in ipairs(row) do
                local label = key.label or short_name(key.engine)
                local cap, parts = keycap(label, { width = key_width(key.size), exact_height = KEY_HEIGHT, size = 10,
                    underline = true, pad_x = 2, spacing = 0 })
                pad(line:AddChildToHorizontalBox(cap), c == 1 and 0 or KEY_GAP, 0, 0, 0)
                ui.kb_rows[r][c] = { engine = key.engine, label = label, widget = cap, parts = parts, lift = 0, drawn = -1 }
            end
            pad(keys:AddChildToVerticalBox(line), 0, r == 1 and 0 or KEY_GAP, 0, 0)
        end
        board:AddChildToHorizontalBox(keys)
        local mouse, mouse_parts = mouse_icon(64, 100, true)
        pad(board:AddChildToHorizontalBox(mouse), 16, 0, 0, 0):SetVerticalAlignment(1)
        ui.kb_mouse = mouse_parts
        column:AddChildToVerticalBox(board)

        local extras = new("HorizontalBox")
        local r = #layout + 1
        ui.kb_rows[r] = {}
        for c, key in ipairs(EXTRAS) do
            local is_arrow = ARROW[key.engine] ~= nil
            local label = is_arrow and key.engine or short_name(key.engine)
            local cap, parts = keycap(label, { width = key_width(key.size), exact_height = KEY_HEIGHT, size = 10,
                underline = true, pad_x = 2, spacing = 0, arrow = is_arrow })
            pad(extras:AddChildToHorizontalBox(cap), c == 1 and 0 or KEY_GAP, 0, 0, 0)
            ui.kb_rows[r][c] = { engine = key.engine, label = ARROW[key.engine] and key_name(key.engine) or label, widget = cap, parts = parts,
                lift = 0, drawn = -1 }
        end
        pad(column:AddChildToVerticalBox(extras), 0, 10, 0, 0)

        local info = new("HorizontalBox")
        ui.kb_key = text("brand", 18, PAPER, 40)
        local key_box = new("SizeBox")
        key_box:SetMinDesiredWidth(90)              -- room for "Mouse 5" and the like: grows, never overlaps
        key_box:SetContent(ui.kb_key)
        pad(info:AddChildToHorizontalBox(key_box), 0, 0, 16, 0):SetVerticalAlignment(2)
        ui.kb_what = text("body", 15, PAPER)
        pad(info:AddChildToHorizontalBox(ui.kb_what), 0, 0, 14, 0):SetVerticalAlignment(2)
        ui.kb_cat = text("key", 10, FAINT, 80)
        info:AddChildToHorizontalBox(ui.kb_cat):SetVerticalAlignment(2)
        pad(column:AddChildToVerticalBox(info), 0, 16, 0, 0)

        local legend = new("HorizontalBox")
        for index, id in ipairs({ "tab_movement", "tab_combat", "tab_exploration" }) do
            pad(legend:AddChildToHorizontalBox(sized(box(CATEGORY[id], 1, 1), 14, 2)), index == 1 and 0 or 18, 0, 7, 0)
                :SetVerticalAlignment(2)
            local words = text("key", 10, FAINT, 10)
            words:SetText(FText(L(id)))
            legend:AddChildToHorizontalBox(words):SetVerticalAlignment(2)
        end
        local free = text("key", 10, FAINT, 10)
        free:SetText(FText(L("kb_legend_free")))
        pad(legend:AddChildToHorizontalBox(free), 22, 0, 0, 0):SetVerticalAlignment(2)
        pad(column:AddChildToVerticalBox(legend), 0, 8, 0, 0)

        pad(main:AddChildToVerticalBox(holder), 0, 16, 0, 0)
        kb_r = math.min(kb_r, #ui.kb_rows)
        kb_c = math.min(kb_c, #ui.kb_rows[kb_r])
    end

    -- Controller sheet ------------------------------------------------------------------------------------------------
    -- The controller outline is a picture (UMG draws no curves): assets\controller.png, made from the mockup, loaded
    -- once with ImportFileAsTexture2D. Leaders, dots, glyphs, texts and highlights are real widgets on a canvas.

    local function load_controller_texture()
        if controller_texture and is_valid(controller_texture) then
            return controller_texture
        end
        controller_texture = try(function()
            return StaticFindObject("/Script/Engine.Default__KismetRenderingLibrary")
                :ImportFileAsTexture2D(FindFirstOf("GameInstance"), CONTROLLER_PNG)
        end)
        if not is_valid(controller_texture) then
            controller_texture = nil
            log("The controller picture could not be loaded (" .. CONTROLLER_PNG .. "); the sheet shows without it.")
        end
        return controller_texture
    end

    -- A controller button glyph: round, flat or arrow, like in the rows.
    local function pad_glyph(engine, size)
        local glyph = K.PAD_GLYPH[engine] or "?"
        local h = size or 16
        local tone = mix(MUTED, PAPER, 0.6)
        local face_button = glyph == "A" or glyph == "B" or glyph == "X" or glyph == "Y"
        if face_button then
            return keycap(glyph, { round = true, height = h, pad_x = 0, pad_b = 1, size = 8, spacing = 0, color = tone })
        elseif ARROW[glyph] then
            return keycap(glyph, { arrow = true, height = h, min_width = 20, pad_x = 3, pad_b = 1, size = 9, spacing = 0, color = tone })
        end
        return keycap(glyph, { height = h, min_width = 22, pad_x = 4, pad_b = 1, size = 8, spacing = 0, color = tone })
    end

    local function build_sheet(main)
        local holder = new("SizeBox")
        local column = new("VerticalBox")
        holder:SetContent(column)
        ui.sheet = holder
        ui.sheet_items = {}
        local canvas = new("CanvasPanel")
        pad(column:AddChildToVerticalBox(sized(canvas, MAIN_WIDTH, math.floor(334 * SHEET_K))), 0, 4, 0, 0)

        local function place(w, x, y, width, height, ax, ay)
            local slot = canvas:AddChildToCanvas(w)
            slot:SetPosition({ X = x, Y = y })
            if width then
                slot:SetSize({ X = width, Y = height })
            else
                slot:SetAutoSize(true)
            end
            if ax then
                slot:SetAlignment({ X = ax, Y = ay })
            end
            return slot
        end
        -- A leader: straight segments between mockup points (1 px boxes), returned so they can light up.
        local function polyline(points)
            local segs = {}
            for i = 1, #points - 1 do
                local a, b = points[i], points[i + 1]
                local x1, y1, x2, y2 = sx(a[1]), sy(a[2]), sx(b[1]), sy(b[2])
                local line = box(LEAD, 1)
                if math.abs(y1 - y2) < 0.5 then
                    place(line, math.min(x1, x2), y1 - 0.5, math.abs(x2 - x1) + 1, 1)
                else
                    place(line, x1 - 0.5, math.min(y1, y2), 1, math.abs(y2 - y1) + 1)
                end
                segs[#segs + 1] = line
            end
            return segs
        end
        local function dot(point)
            local d = box(SEAL, 1, 4)
            place(d, sx(point[1]) - 3.5, sy(point[2]) - 3.5, 7, 7)
            return d
        end

        -- 1. The controller picture, then the glow of each part (hidden until its button is chosen).
        local texture = load_controller_texture()
        if texture then
            local image = new("Image")
            pcall(function() image:SetBrushFromTexture(texture, false) end)
            place(image, sx(160), sy(88), 400 * SHEET_K, 252 * SHEET_K)
        end
        for _, item in ipairs(SHEET) do
            ui.sheet_items[item.id] = { def = item }
        end
        -- 2. Leaders and dots.
        for _, group in ipairs(SHEET_GROUPS) do
            group.built = {}
            for _, line in ipairs(group.lines) do
                for _, seg in ipairs(polyline(line)) do
                    group.built[#group.built + 1] = seg
                end
            end
            group.dot = dot(group.lines[2][2])
        end
        for _, item in ipairs(SHEET) do
            local it = ui.sheet_items[item.id]
            if item.lead then
                it.segs = polyline(item.lead)
                it.dot = dot(item.lead[#item.lead])
            end
        end
        -- 3. Labels: the chosen one gets the selected-row background, then glyph, text, sub-text.
        for _, item in ipairs(SHEET) do
            local it = ui.sheet_items[item.id]
            local left = item.side == "L"
            local gx = left and SHEET_GL or SHEET_GR
            local y = sy(item.y)
            local tall = item.sub and 30 or 20
            local bg = box(ROW, 0, 5)
            local bar = box(SEAL, 0, 1)
            if left then
                local right_edge = sx(gx) + 17 + 6
                place(bg, sx(0), y - 10, right_edge - sx(0), tall)
                place(bar, sx(0) + 4, y - 6, 2, 12)
            else
                local left_edge = sx(gx) - 17 - 10
                place(bg, left_edge, y - 10, sx(720) - left_edge, tall)
                place(bar, left_edge + 4, y - 6, 2, 12)
            end
            -- Every glyph sits in the same 34 px slot centred on the column; the text starts 6 px past the slot,
            -- whatever the glyph's width (View and Menu are wider than A).
            local glyph, parts = pad_glyph(item.keys[1], 16)
            place(centred(glyph, 34), sx(gx), y, nil, nil, 0.5, 0.5)
            local words = text("body", 10.5, MUTED)
            local subtext = text("body", 8.5, FAINT)
            local gap = 17 + 6
            if left then
                place(words, sx(gx) - gap, y, nil, nil, 1, 0.5)
                place(subtext, sx(gx) - gap, y + 13 * SHEET_K, nil, nil, 1, 0.5)
            else
                place(words, sx(gx) + gap, y, nil, nil, 0, 0.5)
                place(subtext, sx(gx) + gap, y + 13 * SHEET_K, nil, nil, 0, 0.5)
            end
            it.bg, it.bar, it.words, it.subtext, it.glyph_text, it.glyph_edge = bg, bar, words, subtext, parts.text, parts.edge
        end

        -- 4. Legend.
        local legend = new("HorizontalBox")
        for index, id in ipairs({ "tab_movement", "tab_combat", "tab_exploration" }) do
            pad(legend:AddChildToHorizontalBox(sized(box(CATEGORY[id], 1, 3), 6, 6)), index == 1 and 0 or 18, 0, 7, 0)
                :SetVerticalAlignment(2)
            local words = text("key", 10, FAINT, 10)
            words:SetText(FText(L(id)))
            legend:AddChildToHorizontalBox(words):SetVerticalAlignment(2)
        end
        pad(column:AddChildToVerticalBox(legend), 0, 6, 0, 0)
        pad(main:AddChildToVerticalBox(holder), 0, 12, 0, 0)
    end

    -- Footer and credits ----------------------------------------------------------------------------------------------

    local function build_footer(main)
        ui.status = text("body", 12, AMBER)
        pad(main:AddChildToVerticalBox(ui.status), 2, 14, 0, 0)
        pad(main:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 12, 0, 12)
        ui.help = new("WrapBox")
        pcall(function() ui.help:SetInnerSlotPadding({ X = 16, Y = 6 }) end)
        main:AddChildToVerticalBox(ui.help)
        ui.help_mode = nil
    end

    -- The credits: a second page of the same menu, to the right of the key table.
    local function build_credits(column)
        local head = new("HorizontalBox")
        local author = text("brand", 17, mix(MUTED, PAPER, 0.7), 60)
        author:SetText(FText(CREDITS.author))
        fill(head:AddChildToHorizontalBox(author)):SetVerticalAlignment(2)
        column:AddChildToVerticalBox(head)
        pad(column:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 18, 0, 16)

        local tabs = new("HorizontalBox")
        local tab_column = new("VerticalBox")
        local tab_label = text("title", 12, PAPER, 40)
        tab_label:SetText(FText(L("credits")))
        tab_column:AddChildToVerticalBox(tab_label)
        pad(tab_column:AddChildToVerticalBox(sized(box(SEAL, 1, 1), nil, 2)), 0, 7, 0, 0)
        tabs:AddChildToHorizontalBox(tab_column)
        column:AddChildToVerticalBox(tabs)

        local list = new("VerticalBox")
        ui.links = {}
        for index, link in ipairs(CREDITS.links) do
            local bg = box(ROW, 0, 7)
            bg:SetPadding({ Left = 12, Top = 5, Right = 6, Bottom = 5 })
            local line = new("HorizontalBox")
            bg:SetContent(line)
            local bar = box(SEAL, 0, 1)
            pad(line:AddChildToHorizontalBox(sized(bar, 2, 14)), 0, 0, 14, 0):SetVerticalAlignment(2)
            local label = text("body", 13, MUTED)
            label:SetText(FText(link.label))
            fill(line:AddChildToHorizontalBox(label)):SetVerticalAlignment(2)
            local cap = keycap(link.key, { min_width = 24, color = mix(MUTED, PAPER, 0.5) })
            line:AddChildToHorizontalBox(cap):SetVerticalAlignment(2)
            pad(list:AddChildToVerticalBox(bg), 0, 0, 0, 2)
            ui.links[index] = { label = label, bar = bar, bg = bg, flash = 0, drawn = -1 }
        end
        pad(column:AddChildToVerticalBox(list), 0, 16, 0, 0)

        fill(column:AddChildToVerticalBox(new("Spacer")))
        ui.update = text("body", 12, FAINT)
        pad(column:AddChildToVerticalBox(ui.update), 2, 14, 0, 0)
        pad(column:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 12, 0, 12)
        local tag = text("key", 10, FAINT, 20)
        tag:SetText(FText("v" .. tostring(version or "")))
        column:AddChildToVerticalBox(tag)
    end

    local function build()
        choose_fonts()
        widget = StaticConstructObject(StaticFindObject("/Script/UMG.UserWidget"), FindFirstOf("GameInstance"))
        tree = StaticConstructObject(StaticFindObject("/Script/UMG.WidgetTree"), widget)
        widget.WidgetTree = tree
        ui = { rows = {}, tabs = {}, languages = {}, links = {} }

        -- Two cards side by side, same height: the key table, a gap, then the credits.
        local cards = new("HorizontalBox")
        tree.RootWidget = cards

        local panel = box(INK, 0.97, 12)
        panel:SetPadding({ Left = 30, Top = 26, Right = 28, Bottom = 22 })
        cards:AddChildToHorizontalBox(sized(panel, MAIN_WIDTH + 58)):SetVerticalAlignment(1)
        local main = new("VerticalBox")
        panel:SetContent(main)
        build_header(main)
        build_tabs(main)
        build_rows(main)
        build_keyboard(main)
        build_sheet(main)
        build_footer(main)

        local card = box(INK, 0.97, 12)
        card:SetPadding({ Left = 22, Top = 26, Right = 22, Bottom = 22 })
        local credits = new("VerticalBox")
        card:SetContent(credits)
        ui.credits_card = sized(card, CREDITS_WIDTH)
        pad(cards:AddChildToHorizontalBox(ui.credits_card), 16, 0, 0, 0):SetVerticalAlignment(0)
        build_credits(credits)

        local size = try(function()
            return StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary"):GetViewportSize(controller)
        end)
        local width = (size and size.X and size.X > 0) and size.X or 1920
        local height = (size and size.Y and size.Y > 0) and size.Y or 1080
        widget:SetAlignmentInViewport({ X = 0.5, Y = 0.5 })
        widget:SetPositionInViewport({ X = width * 0.5, Y = height * 0.5 }, true)
        pcall(function() widget:SetVisibility(3) end)     -- HitTestInvisible: the mouse goes through
        widget:SetRenderOpacity(0)
        widget:AddToViewport(9000)
    end

    -- Content ---------------------------------------------------------------------------------------------------------

    local HELP = {
        normal = { { { "Up", "Down" }, "h_choose" }, { { "Left", "Right" }, "h_tab" }, { { "Enter" }, "h_change" },
            { { "BackSpace" }, "h_default" }, { { "L" }, "h_language" }, { { "Escape" }, "h_close" } },
        capture = { { {}, "h_press" }, { { "Escape" }, "h_cancel" } },
        conflict = { { { "Enter" }, "h_swap" }, { { "BackSpace" }, "h_keep" }, { { "Escape" }, "h_cancel" } },
        layouts = { { { "Up", "Down" }, "h_choose" }, { { "Left", "Right" }, "h_tab" }, { { "Enter" }, "h_apply" },
            { { "L" }, "h_language" }, { { "Escape" }, "h_close" } },
        keyboard = { { { "Up", "Down", "Left", "Right" }, "h_browse" }, { { "Enter" }, "h_goto" }, { { "Tab" }, "h_tab" },
            { { "Escape" }, "h_close" } },
    }
    -- The same help with controller buttons.
    local P = { up = "Gamepad_DPad_Up", down = "Gamepad_DPad_Down", lb = "Gamepad_LeftShoulder",
        rb = "Gamepad_RightShoulder", a = "Gamepad_FaceButton_Bottom", b = "Gamepad_FaceButton_Right",
        x = "Gamepad_FaceButton_Left", y = "Gamepad_FaceButton_Top", view = "Gamepad_Special_Left" }
    local HELP_PAD = {
        normal = { { { P.up, P.down }, "h_choose" }, { { P.lb, P.rb }, "h_tab" }, { { P.a }, "h_change" },
            { { P.x }, "h_default" }, { { P.view }, "h_language" }, { { P.b }, "h_close" } },
        capture = { { {}, "h_press_pad" }, { { P.b }, "h_hold_cancel" } },
        conflict = { { { P.a }, "h_swap" }, { { P.x }, "h_keep" }, { { P.b }, "h_cancel" } },
        layouts = { { { P.up, P.down }, "h_choose" }, { { P.lb, P.rb }, "h_tab" }, { { P.a }, "h_apply" },
            { { P.view }, "h_language" }, { { P.b }, "h_close" } },
        keyboard = { { { P.up, P.down }, "h_browse_pad" }, { { P.a }, "h_goto" }, { { P.lb, P.rb }, "h_tab" },
            { { P.b }, "h_close" } },
    }

    local function set_help(mode)
        local id = (pad_mode and "pad:" or "kb:") .. mode
        if ui.help_mode == id then
            return
        end
        ui.help_mode = id
        pcall(function() ui.help:ClearChildren() end)
        for _, item in ipairs((pad_mode and HELP_PAD or HELP)[mode]) do
            ui.help:AddChildToWrapBox(hint(item[1], L(item[2])))
        end
    end

    -- The key area of a row shows one of: a keycap, a mouse + name, a controller button (round / flat / arrow).
    local function show_only(row, which)
        if row.shown_part ~= which then
            for _, part in ipairs({ "mouse", "mouse_text", "cap", "slot", "pad_round", "pad_flat", "pad_arrow" }) do
                show(row[part], part == which or (which == "mouse" and part == "mouse_text"))
            end
            row.shown_part = which
        end
        row.key_stamp = nil              -- new text: paint it again next frame
    end

    local function fill_key_area(row, key)
        if pad_mode then
            local glyph = key and K.PAD_GLYPH[key]
            if glyph and ROUND[glyph] then
                show_only(row, "pad_round")
                row.pad_round_parts.text:SetText(FText(glyph))
            elseif glyph and ARROW[glyph] then
                show_only(row, "pad_arrow")
                row.pad_arrow_parts.text:SetText(FText(ARROW[glyph]))
            else
                show_only(row, "pad_flat")
                row.pad_flat_parts.text:SetText(FText(glyph or "—"))
            end
            return
        end
        local kind = MOUSE_KIND[key or ""]
        local mouse = kind and kind ~= "side"
        show_only(row, mouse and "mouse" or "cap")
        if mouse then
            row.mouse_text:SetText(FText(key_name(key)))
            paint_mouse(row.mouse_parts, kind, PAPER)
        else
            row.cap_parts.text:SetText(FText(key and key_name(key) or "…"))
        end
    end

    local function fill_list()
        local list = entries()
        for i, row in ipairs(ui.rows) do
            local entry = list[i]
            row.entry = entry
            row.shared, row.active, row.other, row.no_pad = false, false, false, false
            show(row.ask, false)
            show(row.timer, false)
            if entry then
                row.bg:SetVisibility(0)
                row.label:SetText(FText(L(entry.name)))
                if entry.kind == "layout" then
                    row.active = layout_active(entry)
                    show_only(row, "cap")
                    row.cap_parts.text:SetText(FText(L(row.active and "active" or "apply")))
                elseif capturing and entry.name == capturing.name then
                    show_only(row, "slot")
                    row.slot_text:SetText(FText(L(pad_mode and "press_button" or "press_key")))
                    show(row.timer, true)
                elseif pending and entry.name == pending.entry.name then
                    fill_key_area(row, pending.key)
                    show(row.ask, true)
                    show(row.actions, not pad_mode)
                    show(row.actions_pad, pad_mode)
                    row.ask_text:SetText(FText(L("conflict", key_name(pending.key), L(pending.other.name))))
                else
                    row.no_pad = pad_mode and not B.has_pad(entry.name)
                    if row.no_pad then
                        -- Not changeable on the controller: show what does it in the game, greyed.
                        local fixed = (entry.name:find("^move_") or entry.name == "walk") and "L"
                            or (entry.name:find("^lock_target") and "R") or "Menu"
                        if fixed == "Menu" then
                            show_only(row, "pad_flat")
                            row.pad_flat_parts.text:SetText(FText(key_name("Gamepad_Special_Right")))
                        else
                            show_only(row, "pad_round")
                            row.pad_round_parts.text:SetText(FText(fixed))
                        end
                    else
                        fill_key_area(row, B.key_of(entry.name, pad_mode))
                    end
                    row.shared = not row.no_pad and shared_with(entry) ~= nil
                    row.other = pending ~= nil and pending.other.name == entry.name
                end
                if pops[entry.name] then
                    row.pop, row.flash = 0, 1
                    pops[entry.name] = nil
                end
                row.drawn = -1
            else
                row.bg:SetVisibility(1)
            end
        end
    end
    local function fill_keyboard()
        local hot = ui.kb_rows[kb_r] and ui.kb_rows[kb_r][kb_c]
        for _, row in ipairs(ui.kb_rows) do
            for _, key in ipairs(row) do
                local users = users_of(key.engine)
                key.users = users
                key.drawn = -1
                local color = users[1] and CATEGORY[users[1].category] or nil
                if #users > 1 then
                    color = AMBER
                end
                key.color = color
                key.parts.underline:SetBrushColor(rgba(color or SEAL, color and 1 or 0))
                paint(key.parts.text, color and mix(MUTED, PAPER, 0.75) or FAINT)
            end
        end
        -- The mouse drawing: each part lit in the colour of what it does.
        local function part_color(engine)
            local users = users_of(engine)
            if #users == 0 then
                return nil
            end
            return #users > 1 and AMBER or CATEGORY[users[1].category]
        end
        local parts = ui.kb_mouse
        local hot_engine = hot and hot.engine
        local function lit(engine)
            if hot_engine == engine then
                return PAPER
            end
            local color = part_color(engine)
            return color and mix(CAP_FREE, color, 0.7) or nil      -- softened, so the drawing does not shout
        end
        -- Buttons look like keycaps: neutral face, a line in the colour of what they do, lighter under the cursor.
        local function button(face_part, line_part, engine)
            local color = part_color(engine)
            local is_hot = hot_engine == engine
            face_part:SetBrushColor(rgba(is_hot and CAP_HOT or (color and CAP_FACE or CAP_FREE)))
            line_part:SetBrushColor(rgba(is_hot and PAPER or (color or SEAL), (is_hot or color) and 1 or 0))
        end
        button(parts.left, parts.left_line, "LeftMouseButton")
        button(parts.right, parts.right_line, "RightMouseButton")
        local wheel_hot = hot_engine == "MiddleMouseButton" or hot_engine == "MouseScrollUp" or hot_engine == "MouseScrollDown"
        local wheel_color = part_color("MiddleMouseButton") or part_color("MouseScrollUp") or part_color("MouseScrollDown")
        parts.wheel:SetBrushColor(rgba(wheel_hot and PAPER or (wheel_color and mix(CAP_FREE, wheel_color, 0.8) or MUTED)))

        if hot then
            local users = hot.users or {}
            ui.kb_key:SetText(FText(hot.label))
            if #users == 0 then
                ui.kb_what:SetText(FText(hot.engine and L("kb_free") or " "))
                paint(ui.kb_what, MUTED)
                ui.kb_cat:SetText(FText(" "))
            else
                local names = {}
                for _, user in ipairs(users) do
                    names[#names + 1] = L(user.entry.name)
                end
                ui.kb_what:SetText(FText(table.concat(names, "  ·  ")))
                paint(ui.kb_what, #users > 1 and AMBER or PAPER)
                ui.kb_cat:SetText(FText(#users > 1 and L("kb_many", #users) or L(users[1].category)))
            end
        end
    end

    -- The controller sheet: what each button does right now (read from the game's profile), highlighted one lit.
    -- A short action name for the sheet (an "s_" text when there is one), and a label cut to fit its column.
    local function short_action(name)
        local own = i18n.get(language(), "s_" .. name)
        return plain(own ~= "s_" .. name and own or L(name))
    end
    local function fit(label)
        local ok, count = pcall(utf8.len, label)
        if ok and count and count > SHEET_MAX_CHARS then
            return label:sub(1, utf8.offset(label, SHEET_MAX_CHARS) - 1) .. "…"
        end
        return label
    end

    local function fill_sheet()
        local hot_id = SHEET_COLS[sheet_col][sheet_row]
        local function lit(widgets, on, color)
            for _, w in ipairs(widgets or {}) do
                w:SetBrushColor(rgba(on and PAPER or (color or LEAD)))
            end
        end
        for _, item in ipairs(SHEET) do
            local it = ui.sheet_items[item.id]
            -- Everyone using this button (LT counts its analog twin too), once each.
            local users, seen = {}, {}
            for _, key in ipairs(item.keys) do
                for _, user in ipairs(users_of(key, true)) do
                    if not seen[user.entry.name] then
                        seen[user.entry.name] = true
                        users[#users + 1] = user
                    end
                end
            end
            it.users = users
            -- At most two names, then "+N".
            local names = {}
            for index, user in ipairs(users) do
                if index <= 2 then
                    names[#names + 1] = short_action(user.entry.name)
                end
            end
            local joined = #names > 0 and fit(table.concat(names, " · ") .. (#users > 2 and (" +" .. (#users - 2)) or "")) or nil
            if item.fixed then
                it.words:SetText(FText(L(item.fixed)))
                it.subtext:SetText(FText(item.sub .. " · " .. (joined or L("pad_free"))))
            else
                it.words:SetText(FText(joined or L("pad_free")))
                it.subtext:SetText(FText(" "))
            end
            local hot = item.id == hot_id
            local color = #users > 1 and AMBER or (users[1] and CATEGORY[users[1].category]) or FAINT
            it.color = color
            paint(it.words, hot and PAPER or (#users > 1 and AMBER or (users[1] and MUTED or FAINT)))
            paint(it.glyph_text, hot and PAPER or mix(MUTED, PAPER, 0.6))
            it.bg:SetBrushColor(rgba(ROW, hot and 0.9 or 0))
            it.bar:SetBrushColor(rgba(SEAL, hot and 1 or 0))
            it.glyph_edge:SetBrushColor(rgba(hot and SEAL or CAP_EDGE, 1))
            lit(it.segs, hot)
            if it.dot then
                it.dot:SetBrushColor(rgba(hot and PAPER or color))
            end
        end
        for _, group in ipairs(SHEET_GROUPS) do
            local hot = group.ids[hot_id] == true
            lit(group.built, hot)
            -- The group's dot takes the colour of its first button that does something.
            local color = FAINT
            for _, item in ipairs(SHEET) do
                if group.ids[item.id] and ui.sheet_items[item.id].users[1] then
                    color = ui.sheet_items[item.id].color
                    break
                end
            end
            group.dot:SetBrushColor(rgba(hot and PAPER or color))
        end
    end

    -- The update line at the bottom of the credits column.
    local function update_line()
        local state = updater and updater.state or "off"
        local latest = updater and updater.latest and updater.latest.version or ""
        if state == "available" then
            return L("update_available", latest), AMBER
        elseif state == "installing" then
            return L("updating"), PAPER
        elseif state == "installed" then
            return L("updated", latest), AMBER
        elseif state == "checking" then
            return L("checking"), MUTED
        elseif state == "failed" then
            return L("update_failed"), MUTED
        elseif state == "current" then
            return L("up_to_date"), FAINT
        elseif state == "off" then
            return " ", FAINT
        end
        return L("check_hint"), FAINT
    end

    local function fill_all()
        local kind = current_tab().kind
        show(ui.list, kind ~= "keyboard")
        show(ui.kb, kind == "keyboard" and not pad_mode)
        show(ui.sheet, kind == "keyboard" and pad_mode)
        -- The last tab is the keyboard drawing, or the controller sheet in controller mode.
        ui.tabs[#TABS].label:SetText(FText(L(pad_mode and "tab_controller" or "tab_keyboard")))
        if kind == "keyboard" and pad_mode then
            fill_sheet()
        elseif kind == "keyboard" then
            fill_keyboard()
        else
            fill_list()
        end
        local mode = "normal"
        if capturing then
            mode = "capture"
        elseif pending then
            mode = "conflict"
        elseif kind == "layout" then
            mode = "layouts"
        elseif kind == "keyboard" then
            mode = "keyboard"
        end
        set_help(mode)
        local line, color = update_line()
        ui.update:SetText(FText(line))
        paint(ui.update, color)
        ui.status:SetText(FText(status ~= "" and status or " "))
    end

    local function render()
        if ui then
            local ok, problem = pcall(fill_all)
            if not ok then
                log("Panel text could not be updated: " .. tostring(problem))
            end
        end
    end

    local function report(problem, entry)
        if problem == "no_unbind" then
            set_status(L("no_unbind", L(entry.name)))
        elseif problem == "no_pad" then
            set_status(L("no_pad", L(entry.name)))
        else
            set_status(tostring(problem))
        end
    end

    -- Runs act() (a change through bindings.lua) and says what happened.
    local function change(entry, act)
        local before = key_name(B.key_of(entry.name, pad_mode))
        local problem = act()
        if problem then
            report(problem, entry)
            return
        end
        pops[entry.name] = true
        local line = L(entry.name) .. "   " .. before .. "  →  " .. key_name(B.key_of(entry.name, pad_mode))
        local other = shared_with(entry)
        if other then
            line = line .. "   ·   " .. L("also", L(other.name))
        end
        set_status(plain(line))
    end

    -- A key was pressed for `entry`: set it, or ask first when another entry already uses it.
    local function chosen(entry, key)
        if same(key, B.key_of(entry.name, pad_mode), pad_mode) then
            set_status(L("nothing"))
            return
        end
        local other = shared_with(entry, key)
        if other then
            pending = { entry = entry, key = key, other = other }
            set_status("")                -- the question shows inside the row
            return
        end
        change(entry, function() return B.set(entry.name, key, pad_mode) end)
    end

    local function swap()
        local p = pending
        pending = nil
        local mine = B.key_of(p.entry.name, pad_mode)
        local problem = B.set(p.entry.name, p.key, pad_mode)
        if problem then
            report(problem, p.entry)
            return
        end
        if mine and mine ~= K.NONE then
            problem = B.set(p.other.name, mine, pad_mode)
        elseif not pad_mode and not B.is_action(p.other.name) then
            problem = B.set(p.other.name, K.NONE)
        end
        if problem then
            report(problem, p.other)
            return
        end
        pops[p.entry.name], pops[p.other.name] = true, true
        set_status(L("swapped", L(p.entry.name), L(p.other.name)))
    end

    local function keep_both()
        local p = pending
        pending = nil
        change(p.entry, function() return B.set(p.entry.name, p.key, pad_mode) end)
    end

    local function open_link(index)
        local link = CREDITS.links[index]
        local ok = pcall(function()
            StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"):LaunchURL(link.url)
        end)
        if ok then
            set_status(L("opened"))
        else
            set_status(link.url)
        end
        if ui and ui.links[index] then
            ui.links[index].flash = 1
        end
    end

    -- Animation -------------------------------------------------------------------------------------------------------

    local function animate_rows(dt, k)
        local count = #entries()
        local pulse = 0.5 + 0.5 * math.sin(clock * 5)
        for i, row in ipairs(ui.rows) do
            if i <= count then
                row.v = row.v + (((i == selected) and 1 or 0) - row.v) * k
                row.flash = math.max(0, row.flash - dt / 0.9)
                if math.abs(row.v - row.drawn) > 0.003 or row.flash > 0 or row.other then
                    row.drawn = row.v
                    local glow = math.max(row.v, row.flash)
                    row.bg:SetBrushColor(rgba(mix(ROW, FLASH, row.flash), 0.9 * glow))
                    if row.other then
                        row.bar:SetBrushColor(rgba(AMBER, 1))
                        paint(row.label, mix(MUTED, AMBER, 0.8))
                    else
                        row.bar:SetBrushColor(rgba(SEAL, row.v))
                        paint(row.label, mix(MUTED, PAPER, row.v))
                    end
                end
                -- The new key drops into place: from a little above, slightly bigger, then settles.
                if row.pop < 1 then
                    row.pop = math.min(1, row.pop + dt / 0.45)
                    local e = ease_back(row.pop)
                    row.area:SetRenderTranslation({ X = 0, Y = -8 * (1 - e) })
                    row.area:SetRenderOpacity(math.min(1, row.pop * 2.5))
                    pcall(function() row.area:SetRenderScale({ X = 1.25 - 0.25 * e, Y = 1.25 - 0.25 * e }) end)
                end
                local key_color
                if capturing and i == selected then
                    row.slot_rim:SetBrushColor(rgba(mix(LINE, SEAL, pulse)))
                    local left = math.max(0, capture_left / CAPTURE_SECONDS)
                    row.fill_slot:SetSize({ SizeRule = 1, Value = math.max(0.0001, left) })
                    row.rest_slot:SetSize({ SizeRule = 1, Value = math.max(0.0001, 1 - left) })
                elseif pending and i == selected then
                    key_color = { AMBER, 0.45 + 0.55 * pulse }
                elseif row.shared then
                    key_color = { AMBER, 1 }
                elseif row.active then
                    key_color = { mix(SEAL, PAPER, 0.35), 1 }
                else
                    key_color = { mix(MUTED, PAPER, 0.45 + 0.55 * row.v), 1 }
                end
                if key_color and row.no_pad then
                    key_color = { FAINT, 1 }                -- controller mode: no button to change here
                end
                -- Paint only the part that shows, and only when its colour changed: this runs every frame for every
                -- row, and repainting four hidden variants each time was the panel's main cost.
                if key_color then
                    local c, a = key_color[1], key_color[2]
                    local stamp = string.format("%.3f %.3f %.3f %.2f %s", c[1], c[2], c[3], a, row.shown_part or "")
                    if stamp ~= row.key_stamp then
                        row.key_stamp = stamp
                        local part = row.shown_part
                        if part == "mouse" then
                            paint(row.mouse_text, c, a)
                        elseif part and row[part .. "_parts"] then
                            paint(row[part .. "_parts"].text, c, a)
                        end
                    end
                end
            end
        end
    end

    local function animate_keyboard(k)
        for r, row in ipairs(ui.kb_rows) do
            for c, key in ipairs(row) do
                local target = (r == kb_r and c == kb_c) and 1 or 0
                key.lift = key.lift + (target - key.lift) * k
                if math.abs(key.lift - key.drawn) > 0.003 then
                    key.drawn = key.lift
                    key.widget:SetRenderTranslation({ X = 0, Y = -3 * key.lift })
                    local face = key.color and CAP_FACE or CAP_FREE
                    key.parts.face:SetBrushColor(rgba(mix(face, CAP_HOT, key.lift)))
                    key.parts.edge:SetBrushColor(rgba(mix(CAP_EDGE, key.color or MUTED, 0.6 * key.lift)))
                end
            end
        end
    end

    local function animate(dt)
        local k = 1 - math.exp(-dt * 16)

        -- Just built: stay hidden a few frames while Unreal lays the panel out and centres it, and do not count the
        -- time the build took, so the opening starts from zero instead of jumping half way.
        if settle > 0 then
            settle = settle - 1
            widget:SetRenderOpacity(0)
            return
        end

        open_t = math.max(0, math.min(1, open_t + (closing and -dt / 0.16 or dt / 0.22)))
        local e = ease(open_t)
        widget:SetRenderOpacity(e)
        widget:SetRenderTranslation({ X = 0, Y = (1 - e) * 12 })
        if ui.credits_card then
            ui.credits_card:SetRenderTranslation({ X = (1 - e) * 10, Y = 0 })     -- the card settles a beat after
        end

        switch_t = math.min(1, switch_t + dt / 0.2)
        local s = ease(switch_t)
        local content = current_tab().kind == "keyboard" and (pad_mode and ui.sheet or ui.kb) or ui.list
        content:SetRenderOpacity(s)
        content:SetRenderTranslation({ X = (1 - s) * 14 * switch_dir, Y = 0 })

        for index, t in ipairs(ui.tabs) do
            t.v = t.v + (((index == tab_index) and 1 or 0) - t.v) * k
            if math.abs(t.v - t.drawn) > 0.003 then
                t.drawn = t.v
                paint(t.label, mix(MUTED, PAPER, t.v))
                t.underline:SetBrushColor(rgba(SEAL, t.v))
            end
        end

        for _, item in ipairs(ui.devices) do
            item.v = item.v + (((item.pad == pad_mode) and 1 or 0) - item.v) * k
            if math.abs(item.v - item.drawn) > 0.003 then
                item.drawn = item.v
                paint(item.label, mix(FAINT, PAPER, item.v))
                item.underline:SetBrushColor(rgba(SEAL, item.v))
            end
        end

        for _, item in ipairs(ui.languages) do
            item.v = item.v + (((item.code == language()) and 1 or 0) - item.v) * k
            if math.abs(item.v - item.drawn) > 0.003 then
                item.drawn = item.v
                paint(item.label, mix(FAINT, PAPER, item.v))
                item.underline:SetBrushColor(rgba(SEAL, item.v))
            end
        end

        for _, link in ipairs(ui.links) do
            link.flash = math.max(0, link.flash - dt / 0.6)
            if math.abs(link.flash - link.drawn) > 0.003 then
                link.drawn = link.flash
                paint(link.label, mix(MUTED, PAPER, link.flash))
                link.bar:SetBrushColor(rgba(SEAL, link.flash))
                link.bg:SetBrushColor(rgba(ROW, 0.9 * link.flash))
            end
        end

        if current_tab().kind == "keyboard" then
            if not pad_mode then
                animate_keyboard(k)
            end
        else
            animate_rows(dt, k)
        end

        status_age = status_age + dt
        if status_age > 4 and status_alpha > 0 then
            status_alpha = math.max(0, status_alpha - dt / 0.6)
        end
        ui.status:SetRenderOpacity(status_alpha)
    end

    -- Opening / closing -----------------------------------------------------------------------------------------------

    local function destroy()
        if is_valid(widget) then
            pcall(function() widget:RemoveFromParent() end)
        end
        widget, ui, tree = nil, nil, nil
    end

    local function take_input()
        pcall(function() controller:DisableInput(controller) end)
        pcall(function() pawn:DisableInput(controller) end)
    end

    local function give_back_input()
        if is_valid(controller) then
            pcall(function() controller:EnableInput(controller) end)
            if is_valid(pawn) then
                pcall(function() pawn:EnableInput(controller) end)
            end
        end
    end

    local function close()
        if not self.open or closing then
            return
        end
        closing = true
        capturing, pending = nil, nil
        self.capturing = false
        give_back_input()
    end

    local function finish_close()
        self.open = false
        closing = false
        destroy()
        controller, pawn = nil, nil
        B.sync()
    end

    local function open()
        if self.open then
            if closing then
                closing = false
                take_input()
            end
            return
        end
        controller = try(function() return FindFirstOf("PlayerController") end)
        pawn = is_valid(controller) and try(function() return controller.Pawn end) or nil
        if not is_valid(controller) or not is_valid(pawn) then
            if os.time() - (self.told_wait or 0) >= 5 then      -- once every few seconds, not on every key press
                self.told_wait = os.time()
                log("The panel opens once you are in control of your character.")
            end
            controller, pawn = nil, nil
            return
        end
        -- Keyboard unless it was opened with the controller (L3 + R3).
        pad_mode, mode_changed = self.via_pad == true, false
        self.via_pad = false
        B.sync()
        local ok, problem = pcall(build)
        if not ok then
            log("The panel could not be shown: " .. tostring(problem))
            destroy()
            controller, pawn = nil, nil
            return
        end
        self.open, closing = true, false
        open_t, switch_t, settle = 0, 1, 3
        capturing, pending, status, status_alpha = nil, nil, "", 0
        take_input()
        B.sync()
        remember_nav()
        if updater and updater.state == "available" then
            set_status(L("update_available", updater.latest.version))
        end
        render()
    end

    -- Builds the panel again (language or keyboard layout changed), keeping it open.
    local function rebuild()
        destroy()
        local ok, trouble = pcall(build)
        if not ok then
            log("The panel could not be shown: " .. tostring(trouble))
            destroy()
            give_back_input()
            self.open, closing = false, false
            controller, pawn = nil, nil
            return false
        end
        open_t, settle = 0.55, 3  -- a short fade instead of the full opening, once laid out
        return true
    end

    local function next_language()
        local current = language()
        local index = 1
        for i, code in ipairs(i18n.ORDER) do
            if code == current then
                index = i
            end
        end
        local problem = B.set_option("language", i18n.ORDER[index % #i18n.ORDER + 1])
        if problem then
            set_status(problem)
            return
        end
        if rebuild() then
            set_status(L("language"))
        end
    end

    -- Keyboard input --------------------------------------------------------------------------------------------------

    local function stop_capture(message)
        capturing = nil
        self.capturing = false
        set_status(message)
        remember_nav()
        render()
    end

    local function finish_capture(name)
        local entry = capturing
        capturing = nil
        self.capturing = false
        b_held = nil
        chosen(entry, name)
        remember_nav()
        render()
    end

    -- Controller capture: any button is the new one. B too, so B only cancels when held.
    local function read_pad_capture(dt)
        local b = "Gamepad_FaceButton_Right"
        if b_held then
            if key_down(b) then
                b_held = b_held + dt
                if b_held >= 0.8 then
                    b_held = nil
                    stop_capture(L("nothing"))
                end
            else
                finish_capture(b)            -- a short press: B is the new button
            end
            return
        end
        if key_down("Escape") then
            stop_capture(L("nothing"))
            return
        end
        for _, name in ipairs(K.PAD_LISTEN) do
            local down = key_down(name)
            if not down then
                ignore[name] = nil
            elseif not ignore[name] then
                if name == b then
                    b_held = 0
                else
                    finish_capture(name)
                end
                return
            end
        end
    end

    local function read_capture(dt)
        capture_left = capture_left - dt
        if capture_left <= 0 and not b_held then
            stop_capture(L("timeout"))
            return
        end
        if pad_mode then
            read_pad_capture(dt)
            return
        end
        for _, name in ipairs(K.LISTEN) do
            local down = key_down(name)
            if not down then
                ignore[name] = nil
            elseif not ignore[name] then
                local entry = capturing
                capturing = nil
                self.capturing = false
                if name == "Escape" then
                    set_status(L("nothing"))
                else
                    chosen(entry, name)
                end
                remember_nav()
                render()
                return
            end
        end
    end

    local function read_pending(dt)
        if pressed("Enter", dt) then
            swap()
        elseif pressed("BackSpace", dt) then
            keep_both()
        elseif pressed("Escape", dt) then
            pending = nil
            set_status(L("nothing"))
        else
            return
        end
        render()
    end

    local function go_tab(step)
        tab_index = (tab_index - 1 + step) % #TABS + 1
        local count = #TABS[tab_index].entries
        selected = math.max(1, math.min(selected, count))
        switch_t, switch_dir = 0, step
    end

    -- Keyboard tab: arrows move over the keys (at the edges, Left / Right change tab), Enter jumps to the action.
    local function read_keyboard_tab(dt)
        local rows = ui.kb_rows
        local moved = false
        local up, down = pressed("Up", dt), pressed("Down", dt)
        if up or down then
            local step = up and -1 or 1
            local from = rows[kb_r]
            local position = (kb_c - 0.5) / #from
            kb_r = (kb_r - 1 + step) % #rows + 1
            kb_c = math.max(1, math.min(#rows[kb_r], math.floor(position * #rows[kb_r]) + 1))
            moved = true
        end
        if pressed("Left", dt) then
            if kb_c > 1 then
                kb_c = kb_c - 1
                moved = true
            else
                go_tab(-1)
                return true
            end
        end
        if pressed("Right", dt) then
            if kb_c < #rows[kb_r] then
                kb_c = kb_c + 1
                moved = true
            else
                go_tab(1)
                return true
            end
        end
        if pressed("Enter", dt) then
            local key = rows[kb_r][kb_c]
            local users = key and key.users or {}
            if users[1] then
                tab_index, selected = users[1].tab, users[1].row
                switch_t, switch_dir = 0, -1
            else
                set_status(L("kb_free"))
            end
            return true
        end
        return moved
    end

    -- Controller sheet (the Keyboard tab in controller mode): Up / Down go through the buttons, A jumps to the action.
    read_sheet_tab = function(dt)
        local moved = false
        local column = SHEET_COLS[sheet_col]
        if pressed("Up", dt) then
            sheet_row = (sheet_row - 2) % #column + 1
            moved = true
        end
        if pressed("Down", dt) then
            sheet_row = sheet_row % #column + 1
            moved = true
        end
        -- Left / Right: the other column; past the outer edge, the next tab (like the keyboard drawing).
        if pressed("Left", dt) then
            if sheet_col == 2 then
                sheet_col, moved = 1, true
            else
                go_tab(-1)
                return true
            end
        end
        if pressed("Right", dt) then
            if sheet_col == 1 then
                sheet_col, moved = 2, true
            else
                go_tab(1)
                return true
            end
        end
        sheet_row = math.min(sheet_row, #SHEET_COLS[sheet_col])
        if pressed("Enter", dt) then
            local item = ui.sheet_items and ui.sheet_items[SHEET_COLS[sheet_col][sheet_row]]
            local users = item and item.users or {}
            if users[1] then
                tab_index, selected = users[1].tab, users[1].row
                switch_t, switch_dir = 0, -1
            else
                set_status(L("pad_free"))
            end
            return true
        end
        return moved
    end

    local function read_keys(dt)
        if capturing then
            read_capture(dt)
            return
        end
        if pending then
            read_pending(dt)
            return
        end

        local redraw = false
        local kind = current_tab().kind
        if kind == "keyboard" and pad_mode then
            redraw = read_sheet_tab(dt)
        elseif kind == "keyboard" then
            redraw = read_keyboard_tab(dt)
        else
            local list = entries()
            local entry = list[selected]
            if pressed("Up", dt) then
                selected = (selected - 2) % #list + 1
            end
            if pressed("Down", dt) then
                selected = selected % #list + 1
            end
            if pressed("Left", dt) then
                go_tab(-1)
                redraw = true
            end
            if pressed("Right", dt) then
                go_tab(1)
                redraw = true
            end
            if not redraw and entry and pressed("Enter", dt) then
                if entry.kind == "layout" then
                    local problem = B.apply_layout(layouts.BY_NAME[entry.name].translate)
                    if problem then
                        set_status(tostring(problem))
                    else
                        set_status(L("layout_done", L(entry.name)))
                    end
                elseif pad_mode and not B.has_pad(entry.name) then
                    set_status(L("no_pad", L(entry.name)))
                else
                    capturing = entry
                    capture_left = CAPTURE_SECONDS
                    self.capturing = true
                    b_held = nil
                    ignore = {}
                    for _, name in ipairs(pad_mode and K.PAD_LISTEN or K.LISTEN) do
                        if key_down(name) then
                            ignore[name] = true      -- the key that started the wait does not count
                        end
                    end
                    set_status(L(pad_mode and "waiting_pad" or "waiting", L(entry.name)), true)
                end
                redraw = true
            end
            if not redraw and entry and entry.kind == "key" and pressed("BackSpace", dt) then
                change(entry, function() return B.reset(entry.name, pad_mode) end)
                redraw = true
            end
            if not redraw and entry and entry.kind == "key" and not pad_mode and pressed("Delete", dt) then
                if not B.is_action(entry.name) then
                    change(entry, function() return B.set(entry.name, K.NONE) end)
                else
                    set_status(L("no_unbind", L(entry.name)))
                end
                redraw = true
            end
        end
        if pressed("Tab", dt) or pressed("TabNext", dt) then
            go_tab(1)
            redraw = true
        end
        if pressed("TabPrev", dt) then
            go_tab(-1)
            redraw = true
        end
        if mode_changed then
            mode_changed = false
            redraw = true
        end
        if pressed("G", dt) then
            open_link(1)
            redraw = true
        end
        if pressed("N", dt) then
            open_link(2)
            redraw = true
        end
        if pressed("U", dt) and updater then
            if updater.state == "available" then
                updater.install()
                set_status(L("updating"), true)
            elseif updater.state ~= "checking" and updater.state ~= "installing" and updater.state ~= "installed" then
                updater.check(true)
                set_status(L("checking"))
            end
            redraw = true
        end
        if pressed("L", dt) then
            next_language()
            redraw = true
        end
        if pressed("Escape", dt) then
            close()
            return
        end
        if redraw then
            render()
        end
    end

    -- Called by main.lua every frame (~16 ms), on the game thread.
    function self.tick(dt)
        if not self.open then
            return
        end
        if not is_valid(widget) or not is_valid(controller) then
            give_back_input()
            finish_close()
            return
        end
        clock = clock + dt
        local ok, problem = pcall(function()
            if not closing then
                read_keys(dt)
            end
            if ui then
                animate(dt)
            end
        end)
        if not ok then
            log("Panel closed after a problem: " .. tostring(problem))
            give_back_input()
            finish_close()
            return
        end
        if closing and open_t <= 0 then
            finish_close()
        end
    end

    function self.toggle()
        if self.open and not closing then
            close()
        else
            open()
        end
    end

    function self.redraw()
        render()
    end

    -- L3 + R3 (both sticks pressed together) opens and closes the panel with the controller. Called every frame.
    -- Light on purpose (it runs during play): about 20 checks a second, the player controller looked up again only
    -- when the one kept is gone, and the two key arguments made once.
    local combo_pc, combo_wait, combo_was, combo_find = nil, 0, false, 0
    local L3_ARG, R3_ARG = nil, nil
    function self.poll_pad_combo(dt)
        combo_wait = combo_wait - dt
        if combo_wait > 0 or self.capturing then
            return
        end
        combo_wait = 0.05
        if not is_valid(combo_pc) then
            combo_find = combo_find - 0.05
            if combo_find > 0 then
                return
            end
            combo_find = 2                  -- not in play yet: look again in 2 s, not every frame
            combo_pc = try(function() return FindFirstOf("PlayerController") end)
            if not is_valid(combo_pc) then
                return
            end
        end
        L3_ARG = L3_ARG or { KeyName = FName("Gamepad_LeftThumbstick") }
        R3_ARG = R3_ARG or { KeyName = FName("Gamepad_RightThumbstick") }
        local function down(arg)
            local ok, d = pcall(combo_pc.IsInputKeyDown, combo_pc, arg)
            return ok and d == true
        end
        local both = down(L3_ARG) and down(R3_ARG)
        if both and not combo_was then
            if self.open and not closing then
                close()
            else
                self.via_pad = true
                open()
            end
        end
        combo_was = both
    end

    return self
end

return M
