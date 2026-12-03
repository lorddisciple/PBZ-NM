-- Inkbind - bindings: what the keys should be (settings.lua) and putting them into the game.
--
-- Phantom Blade ZERO uses Unreal's Enhanced Input. Keys live in input mapping contexts (IMCs), lists of
-- (input action, key) pairs. There are two kinds:
--   * Actions from the Controls menu are "player mappable": their key comes from the player's key profile. Inkbind
--     changes them with the profile's MapPlayerKey, like the menu does, and the game saves them with its settings.
--   * Everything the menu does not offer (movement, lock-on switching, the pause key, and hidden copies of some
--     actions) is written straight into the loaded IMC, in memory only, and the engine is asked to rebuild the
--     player's mappings. Nothing on disk is changed, so without Inkbind the game has its own keys again.
-- Every couple of seconds `sync` compares what the game has with what it should have, and fixes the difference.

local K = require("keynames")
local S = require("store")

local B = {}

local function try(fn)
    local ok, value = pcall(fn)
    if ok then
        return value
    end
    return nil
end

local function alive(obj)
    return obj ~= nil and try(function() return obj:IsValid() end) == true
end

local log = function(text) print("[Inkbind] " .. text .. "\n") end

local HERE = (debug.getinfo(1, "S").source or ""):match("^@?(.*[\\/])") or ""
local SETTINGS_PATH = HERE .. "settings.lua"

-- The game ----------------------------------------------------------------------------------------------------------

local IMC = {
    locomotion = "/PBZInput/IMC_Locomotion.IMC_Locomotion",
    only_move = "/PBZInput/IMC_OnlyMove.IMC_OnlyMove",
    default = "/PBZInput/IMC_Default.IMC_Default",
    hud = "/Game/PBZContent/Input/IMC_HUDInput.IMC_HUDInput",
    ship = "/Game/PBZContent/Input/IMC_Ship.IMC_Ship",
    only_option = "/Game/PBZContent/Input/IMC_OnlyOption.IMC_OnlyOption",
    only_weapon = "/Game/PBZContent/Input/IMC_OnlyChangeWeapon.IMC_OnlyChangeWeapon",
    only_map = "/Game/PBZContent/Input/IMC_OnlyMap.IMC_OnlyMap",
    only_sense = "/Game/PBZContent/Input/IMC_OnlySense.IMC_OnlySense",
}

-- Keys the Controls menu locks. Each setting lists the places it lives: { IMC, action, position hint }.
-- The position is only where the pair sits today; if an update moves it, it is found again by action and key.
local MOVE = "IA_KeyboardMoveInput"
local LOCKED = {
    move_forward = { game = "W", at = { { "locomotion", MOVE, 3 }, { "only_move", MOVE, 1 }, { "ship", "IA_ShipForward", 1 } } },
    move_back = { game = "S", at = { { "locomotion", MOVE, 4 }, { "only_move", MOVE, 2 }, { "ship", "IA_ShipBackword", 10 } } },
    move_left = { game = "A", at = { { "locomotion", MOVE, 5 }, { "only_move", MOVE, 3 }, { "ship", "IA_ShipRight", 5 } } },
    move_right = { game = "D", at = { { "locomotion", MOVE, 6 }, { "only_move", MOVE, 4 }, { "ship", "IA_ShipRight", 2 } } },
    move_forward_2 = { game = "Up", at = { { "locomotion", MOVE, 13 }, { "only_move", MOVE, 6 } } },
    move_back_2 = { game = "Down", at = { { "locomotion", MOVE, 14 }, { "only_move", MOVE, 7 } } },
    move_left_2 = { game = "Left", at = { { "locomotion", MOVE, 15 }, { "only_move", MOVE, 8 } } },
    move_right_2 = { game = "Right", at = { { "locomotion", MOVE, 16 }, { "only_move", MOVE, 9 } } },
    lock_target_next = { game = "MouseScrollDown", at = { { "default", "IA_MouseChangeLockTargetNext", 23 } } },
    lock_target_previous = { game = "MouseScrollUp", at = { { "default", "IA_MouseChangeLockTargetPrevious", 24 } } },
    system_menu = { game = "Escape", at = { { "hud", "IA_PushGameSystemMenu", 6 }, { "only_option", "IA_PushGameSystemMenu", 2 } } },
}

-- Hidden copies of menu actions, hard-coded to the default key. With follow_hidden they take the action's key.
local HIDDEN = {
    { "ship", "IA_Sprint", 9, game = "LeftShift", follows = "sprint" },
    { "default", "IA_ShachiAbility_LongPress", 32, game = "LeftControl", follows = "phantom_edge" },
    { "default", "IA_PerfectDodge", 18, game = "LeftShift", follows = "dodge" },
    { "only_option", "IA_PushGameSystemMenu", 3, game = "I", follows = "character_menu" },
    { "only_weapon", "IA_ChangeWeapon", 1, game = "One", follows = "switch_weapon" },
    { "only_map", "IA_Map", 1, game = "M", follows = "map" },
    { "only_sense", "IA_Sense_Default", 2, game = "V", follows = "minds_eye" },
    -- The same hidden copies on the controller (positions from the game's own lists): they follow the controller
    -- button of their action.
    { "default", "IA_PerfectDodge", 19, game = "Gamepad_RightShoulder", follows = "dodge", pad = true },
    { "ship", "IA_Sprint", 8, game = "Gamepad_RightShoulder", follows = "sprint", pad = true },
    { "only_option", "IA_PushGameSystemMenu", 1, game = "Gamepad_Special_Right", follows = "character_menu", pad = true },
    { "only_weapon", "IA_ChangeWeapon", 2, game = "Gamepad_DPad_Left", follows = "switch_weapon", pad = true },
    { "only_map", "IA_Map", 2, game = "Gamepad_Special_Left", follows = "map", pad = true },
    { "only_sense", "IA_Sense_Default", 3, game = "Gamepad_Special_Left", follows = "minds_eye", pad = true },
}

-- Menu actions: setting name -> row name in the player's key profile.
local ROW = {
    light_attack = "IA_LightAttack", heavy_attack = "IA_HeavyAttack", execute = "IA_Execute", block = "IA_Guard",
    dodge = "IA_Dodge", power_surge = "IA_UltimateSkill", phantom_edge = "IA_ShadowArm",
    switch_weapon = "IA_SwitchWeapon", switch_phantom_edge = "IA_SwitchShadowArm", lock_on = "IA_LockTarget",
    walk = "IA_MoveSlow", sprint = "IA_MoveFast", crouch = "IA_Crouch", jump = "IA_Jump",
    minds_eye = "IA_Sense_Default", interact = "IA_Interact", use_upper_medicine = "IA_UseTopItem",
    use_lower_medicine = "IA_UseBottomItem", character_menu = "IA_OpenCharacterMenu", map = "IA_OpenMapMenu",
}

-- Every place gets a small state table: which IMC, action, hint, and what Inkbind found and wrote there.
local places = {}
for name, setting in pairs(LOCKED) do
    for _, at in ipairs(setting.at) do
        places[#places + 1] = { imc = at[1], action = at[2], hint = at[3], game = setting.game, setting = name }
    end
end
for _, copy in ipairs(HIDDEN) do
    places[#places + 1] = { imc = copy[1], action = copy[2], hint = copy[3], game = copy.game, follows = copy.follows,
        pad = copy.pad }
end

-- Settings ----------------------------------------------------------------------------------------------------------

local cfg                   -- the settings in use (engine key names)
local cfg_text = nil        -- settings.lua as last read
local fresh_cfg = false     -- new settings since the last sync

local function defaults()
    local c = { enabled = true, language = "en", open_keys = { "Insert", "F8" }, plain_text = false, font_style = "game", check_updates = true, keyboard_layout = "auto",
        chinese_font = "", follow_hidden = true, log_changes = false, locked = {}, actions = {}, pad_actions = {} }
    for name, setting in pairs(LOCKED) do
        c.locked[name] = setting.game
    end
    for name in pairs(ROW) do
        c.actions[name] = ""
        c.pad_actions[name] = ""
    end
    return c
end

local function from_table(t)
    local c = defaults()
    c.enabled = t.enabled ~= false
    c.language = (type(t.language) == "string" and t.language ~= "") and t.language:lower() or "en"
    c.plain_text = t.plain_text == true
    c.font_style = (t.font_style == "engine") and "engine" or "game"
    c.check_updates = t.check_updates ~= false
    c.keyboard_layout = (t.keyboard_layout == "azerty" or t.keyboard_layout == "qwerty") and t.keyboard_layout or "auto"
    c.chinese_font = type(t.chinese_font) == "string" and t.chinese_font or ""
    c.follow_hidden = t.follow_hidden ~= false
    c.log_changes = t.log_changes == true
    c.open_keys = {}
    for _, field in ipairs({ "open_key", "open_key_2" }) do
        local text = t[field]
        if text == nil then
            text = (field == "open_key") and "Insert" or "F8"
        end
        local key = K.parse(text)
        if key and key ~= K.NONE and K.hotkey(key) then
            c.open_keys[#c.open_keys + 1] = key
        elseif key ~= K.NONE then
            log("settings.lua: " .. field .. " = " .. tostring(text) .. " can't open the panel. Use a letter, a digit, " ..
                "F1-F12, Insert, Delete, Home, End, PageUp or PageDown.")
        end
    end
    for _, group in ipairs({ "movement", "other" }) do
        for name, text in pairs(type(t[group]) == "table" and t[group] or {}) do
            if LOCKED[name] and text ~= "" then
                local key = K.parse(text)
                if key then
                    c.locked[name] = key
                else
                    log("settings.lua: \"" .. tostring(text) .. "\" is not a key (" .. name .. "). Using the game's key.")
                end
            end
        end
    end
    for name, text in pairs(type(t.controller) == "table" and t.controller or {}) do
        if ROW[name] and text ~= "" then
            local key = K.parse(text)
            if key and K.is_pad(key) then
                c.pad_actions[name] = key
            else
                log("settings.lua: \"" .. tostring(text) .. "\" is not a controller button (controller." .. name .. ").")
            end
        end
    end
    for name, text in pairs(type(t.actions) == "table" and t.actions or {}) do
        if ROW[name] and text ~= "" then
            local key = K.parse(text)
            if key and key ~= K.NONE then
                c.actions[name] = key
            else
                log("settings.lua: \"" .. tostring(text) .. "\" can't be used for " .. name .. ".")
            end
        end
    end
    return c
end

local function to_table(c)
    local t = { enabled = c.enabled, language = c.language, plain_text = c.plain_text, font_style = c.font_style,
        check_updates = c.check_updates, keyboard_layout = c.keyboard_layout,
        chinese_font = c.chinese_font,
        follow_hidden = c.follow_hidden, log_changes = c.log_changes, movement = {}, other = {}, actions = {},
        controller = {} }
    t.open_key = c.open_keys[1] and K.written(c.open_keys[1]) or "None"
    t.open_key_2 = c.open_keys[2] and K.written(c.open_keys[2]) or "None"
    for _, name in ipairs(S.MOVEMENT) do
        t.movement[name] = K.written(c.locked[name])
    end
    for _, name in ipairs(S.OTHER) do
        t.other[name] = K.written(c.locked[name])
    end
    for _, name in ipairs(S.ACTIONS) do
        local key = c.actions[name]
        t.actions[name] = (key and key ~= "") and K.written(key) or ""
        local pad = c.pad_actions[name]
        t.controller[name] = (pad and pad ~= "") and K.written(pad) or ""
    end
    return t
end

-- Reads settings.lua when it changed. A missing file is created with the game's keys.
local function load_settings()
    local text = S.read_text(SETTINGS_PATH)
    if not text then
        if not cfg then
            cfg = defaults()
            fresh_cfg = true
            local problem = S.write(SETTINGS_PATH, S.render(to_table(cfg)))
            if problem then
                log(problem)
            else
                cfg_text = S.read_text(SETTINGS_PATH)
                log("settings.lua created with the game's keys.")
            end
        end
        return
    end
    if text == cfg_text then
        return
    end
    cfg_text = text
    local t, problem = S.parse(text)
    if not t then
        log("settings.lua has a mistake, keeping the previous settings: " .. tostring(problem))
        cfg = cfg or defaults()
        return
    end
    cfg = from_table(t)
    fresh_cfg = true
    -- A file from an older version lacks the newer options: write it again (same values) so they show up in it.
    for _, option in ipairs({ "font_style", "check_updates", "keyboard_layout", "plain_text", "chinese_font", "controller" }) do
        if not text:find("%f[%w_]" .. option .. "%s*=") then
            local problem = S.write(SETTINGS_PATH, S.render(to_table(cfg)))
            if problem then
                log(problem)
            else
                cfg_text = S.read_text(SETTINGS_PATH)
                log("settings.lua updated with the options of this version (your keys are kept).")
            end
            break
        end
    end
end

local function save_settings()
    local text = S.render(to_table(cfg))
    local problem = S.write(SETTINGS_PATH, text)
    if not problem then
        cfg_text = text
    end
    fresh_cfg = true
    return problem
end

-- Engine objects ----------------------------------------------------------------------------------------------------

local cache = { imc = {} }

local function input_settings()
    if not alive(cache.settings) then
        cache.settings = try(function() return FindFirstOf("PBZInputUserSettings") end)
    end
    return alive(cache.settings) and cache.settings or nil
end

local function input_library()
    if not alive(cache.library) then
        cache.library = try(function() return StaticFindObject("/Script/EnhancedInput.Default__EnhancedInputLibrary") end)
    end
    return alive(cache.library) and cache.library or nil
end

local function imc(id)
    local object = cache.imc[id]
    if not alive(object) then
        object = try(function() return StaticFindObject(IMC[id]) end)
        cache.imc[id] = object
    end
    return alive(object) and object or nil
end

-- One pair of an IMC, read safely.
local function pair_action(pair)
    return try(function()
        local action = pair.Action
        return (action and action:IsValid()) and action:GetFName():ToString() or nil
    end)
end

local function pair_key(pair)
    return try(function() return pair.Key.KeyName:ToString() end)
end

local function pair_is_mappable(pair)
    return try(function()
        local settings = pair.PlayerMappableKeySettings
        return settings ~= nil and settings:IsValid()
    end) == true
end

-- Finding each place's pair in its IMC. A pair fits a place when its action matches and it is not a menu action;
-- it fits "with its key" when its key is also the game's key or the key Inkbind wrote there. A pair belongs to one
-- place only (claimed), so two places of the same action never take the same pair.
--   pass 1: the pair found earlier this session, or the hinted position with a fitting key
--   pass 2 (the rest): the hinted position if still free (after a script reload Inkbind no longer knows the key it
--           wrote), else any free pair with a fitting key (the game moved it).
local function pairs_of(object)
    local list = try(function() return object.DefaultKeyMappings.Mappings end)
    if not list then
        return nil, 0
    end
    return list, try(function() return #list end) or 0
end

local function fits(list, count, place, index, with_key)
    if not index or index < 1 or index > count then
        return false
    end
    local pair = list[index]
    if pair_action(pair) ~= place.action or pair_is_mappable(pair) then
        return false
    end
    if not with_key then
        return true
    end
    local key = pair_key(pair)
    return key == place.game or (place.wrote ~= nil and key == place.wrote)
end

local function resolve_all()
    local claimed, result, waiting = {}, {}, {}
    local function claim(place, list, index)
        claimed[place.imc] = claimed[place.imc] or {}
        claimed[place.imc][index] = true
        place.index = index
        result[place] = list[index]
    end
    local function free(place, index)
        return not (claimed[place.imc] and claimed[place.imc][index])
    end
    for _, place in ipairs(places) do
        local object = imc(place.imc)
        local list, count = nil, 0
        if object then
            list, count = pairs_of(object)
        end
        if list then
            if place.index and free(place, place.index) and fits(list, count, place, place.index, false) then
                claim(place, list, place.index)
            elseif free(place, place.hint) and fits(list, count, place, place.hint, true) then
                claim(place, list, place.hint)
            else
                waiting[#waiting + 1] = { place = place, list = list, count = count }
            end
        end
    end
    for _, item in ipairs(waiting) do
        local place, list, count = item.place, item.list, item.count
        if free(place, place.hint) and fits(list, count, place, place.hint, false) then
            claim(place, list, place.hint)
        else
            for i = 1, count do
                if free(place, i) and fits(list, count, place, i, true) then
                    claim(place, list, i)
                    break
                end
            end
        end
    end
    return result
end

-- The player's key profile: row name -> { key = current primary key, default = its default key, slots = {...},
-- mixed = true when the slots of that key disagree }. Only keyboard and mouse slots.
local function read_profile(profile)
    local rows = {}
    profile.PlayerMappedKeys:ForEach(function(name_param, row_param)
        local keyboard, pad = {}, {}
        row_param:get().Mappings:ForEach(function(item_param)
            local item = item_param:get()
            local default = item.DefaultKey.KeyName:ToString()
            local entry = { slot = tonumber(tostring(item.Slot)) or 0, default = default,
                key = item.CurrentKey.KeyName:ToString() }
            if K.is_controller(default) then
                pad[#pad + 1] = entry
            else
                keyboard[#keyboard + 1] = entry
            end
        end)
        -- The slots sharing the first slot's default key are "the" key of the row (some rows have several).
        local function group(list)
            if #list == 0 then
                return nil
            end
            table.sort(list, function(a, b) return a.slot < b.slot end)
            local first = list[1]
            local g = { key = first.key, default = first.default, slots = {} }
            for _, item in ipairs(list) do
                if item.default == first.default then
                    g.slots[#g.slots + 1] = item.slot
                    g.mixed = g.mixed or item.key ~= first.key
                end
            end
            return g
        end
        local row = group(keyboard) or { slots = {} }
        row.pad = group(pad)
        if #keyboard > 0 or row.pad then
            rows[name_param:get():ToString()] = row
        end
    end)
    return rows
end

local function map_row(settings, row_name, row, key)
    for _, slot in ipairs(row.slots) do
        settings:MapPlayerKey({
            MappingName = FName(row_name),
            Slot = slot,
            NewKey = { KeyName = FName(key) },
            bCreateMatchingSlotIfNeeded = false,
            bDeferOnSettingsChangedBroadcast = false,
        }, {})
    end
end

-- Sync --------------------------------------------------------------------------------------------------------------

local profile_rows = {}         -- last read profile, for the panel
local attempts = {}             -- row name -> { key, count }: stops retrying a change the game refuses
local reported = {}
local announced = false

B.panel_open = function() return false end

local function report_once(id, text)
    if not reported[id] then
        reported[id] = true
        log(text)
    end
end

local function changed(text)
    if cfg.log_changes then
        log(text)
    end
end

local function wanted(place)
    if not cfg.enabled then
        return place.game
    end
    if place.setting then
        -- While the panel is open, movement is off so the keys pressed there don't walk.
        if B.panel_open() and place.setting:sub(1, 5) == "move_" then
            return K.NONE
        end
        return cfg.locked[place.setting] or place.game
    end
    if not cfg.follow_hidden then
        return place.game
    end
    local row = profile_rows[ROW[place.follows]]
    if place.pad then
        local pad = row and row.pad
        return (pad and pad.key and pad.key ~= "") and pad.key or place.game
    end
    return (row and row.key and row.key ~= "") and row.key or place.game
end

local function apply_actions(settings)
    local any = false
    if not cfg.enabled then
        return false
    end
    for name, key in pairs(cfg.actions) do
        local row_name = ROW[name]
        local row = profile_rows[row_name]
        if key ~= "" and row and (row.key ~= key or row.mixed) then
            local attempt = attempts[row_name]
            if not attempt or attempt.key ~= key then
                attempt = { key = key, count = 0 }
                attempts[row_name] = attempt
            end
            attempt.count = attempt.count + 1
            if attempt.count <= 3 then
                local ok, problem = pcall(map_row, settings, row_name, row, key)
                if ok then
                    changed(name .. ": " .. row.key .. " -> " .. key)
                    any = true
                else
                    log(name .. " could not be set to " .. key .. ": " .. tostring(problem))
                end
            elseif attempt.count == 4 then
                log(name .. ": the game keeps " .. row.key .. " instead of " .. key .. ".")
            end
        end
    end
    for name, key in pairs(cfg.pad_actions) do
        local row_name = ROW[name]
        local pad = profile_rows[row_name] and profile_rows[row_name].pad
        if key ~= "" and pad and (pad.key ~= key or pad.mixed) then
            local id = row_name .. "#pad"
            local attempt = attempts[id]
            if not attempt or attempt.key ~= key then
                attempt = { key = key, count = 0 }
                attempts[id] = attempt
            end
            attempt.count = attempt.count + 1
            if attempt.count <= 3 then
                local ok, problem = pcall(map_row, settings, row_name, pad, key)
                if ok then
                    changed(name .. " (controller): " .. tostring(pad.key) .. " -> " .. key)
                    any = true
                else
                    log(name .. " could not be set to " .. key .. ": " .. tostring(problem))
                end
            elseif attempt.count == 4 then
                log(name .. ": the game keeps " .. tostring(pad.key) .. " instead of " .. key .. " on the controller.")
            end
        end
    end
    return any
end

local function sync()
    load_settings()
    local settings = input_settings()
    local library = input_library()
    if not settings or not library then
        return
    end
    local profile = try(function() return settings:GetActiveKeyProfile() end)
    if not alive(profile) then
        return
    end
    if fresh_cfg then
        fresh_cfg = false
        attempts = {}
    end
    profile_rows = read_profile(profile)
    if apply_actions(settings) then
        profile_rows = read_profile(profile)
    end

    local dirty, found, lost = {}, 0, 0
    local located = resolve_all()
    for n, place in ipairs(places) do
        local object = imc(place.imc)
        if object then
            local pair = located[place]
            if pair then
                found = found + 1
                local want = wanted(place)
                local have = pair_key(pair)
                if have ~= want then
                    pair.Key.KeyName = FName(want)
                    place.wrote = want
                    dirty[place.imc] = object
                    changed(place.action .. ": " .. tostring(have) .. " -> " .. want)
                end
            else
                lost = lost + 1
                report_once("lost" .. n, place.action .. " (" .. place.game .. ") was not found in " .. place.imc ..
                    ". A game update may have moved it; that key is left alone.")
            end
        end
    end
    for _, object in pairs(dirty) do
        library:RequestRebuildControlMappingsUsingContext(object, true)
    end
    if not announced and found > 0 then
        announced = true
        log("Ready: " .. found .. " locked keys handled" .. (lost > 0 and (", " .. lost .. " not found") or "") .. ".")
    end
end

function B.sync()
    local ok, problem = pcall(sync)
    if not ok then
        report_once("sync" .. tostring(problem), "Sync problem: " .. tostring(problem))
    end
end

-- For the panel -----------------------------------------------------------------------------------------------------

function B.settings()
    return cfg
end

function B.is_action(name)
    return ROW[name] ~= nil
end

-- The key a setting has now (engine name), or nil while the game has not loaded the profile yet.
function B.key_of(name, pad)
    if pad then
        local row = ROW[name] and profile_rows[ROW[name]]
        return row and row.pad and row.pad.key or nil
    end
    if LOCKED[name] then
        return cfg.locked[name]
    end
    local row = profile_rows[ROW[name]]
    return row and row.key or nil
end

-- True when a setting has a controller button Inkbind can change (the locked keyboard-only ones have none).
function B.has_pad(name)
    local row = ROW[name] and profile_rows[ROW[name]]
    return row ~= nil and row.pad ~= nil
end

-- Sets a key (engine name, or K.NONE for a locked key). Returns nil, or what went wrong.
function B.set(name, key, pad)
    if pad then
        if not B.has_pad(name) then
            return "no_pad"
        end
        cfg.pad_actions[name] = key
        local problem = save_settings()
        B.sync()
        return problem
    end
    if LOCKED[name] then
        cfg.locked[name] = key
    elseif ROW[name] then
        if key == K.NONE then
            return "no_unbind"
        end
        cfg.actions[name] = key
    else
        return "unknown setting " .. tostring(name)
    end
    local problem = save_settings()
    B.sync()
    return problem
end

-- Back to the game's own key.
function B.reset(name, pad)
    if pad then
        if not B.has_pad(name) then
            return "no_pad"
        end
        cfg.pad_actions[name] = ""
        local problem = save_settings()
        local settings = input_settings()
        local row = profile_rows[ROW[name]].pad
        if settings and (row.key ~= row.default or row.mixed) then
            local ok, trouble = pcall(map_row, settings, ROW[name], row, row.default)
            if not ok then
                problem = problem or tostring(trouble)
            end
        end
        B.sync()
        return problem
    end
    if LOCKED[name] then
        return B.set(name, LOCKED[name].game)
    end
    if not ROW[name] then
        return "unknown setting " .. tostring(name)
    end
    cfg.actions[name] = ""
    local problem = save_settings()
    local settings = input_settings()
    local row = profile_rows[ROW[name]]
    if settings and row and row.key ~= row.default then
        local ok, trouble = pcall(map_row, settings, ROW[name], row, row.default)
        if not ok then
            problem = problem or tostring(trouble)
        end
    end
    B.sync()
    return problem
end

-- Layouts: translate(key) moves one of the game's default keys to the layout's key.

-- True when every key is what the layout gives. Actions whose profile is not read yet are skipped.
function B.layout_matches(translate)
    for name, setting in pairs(LOCKED) do
        if cfg.locked[name] ~= translate(setting.game) then
            return false
        end
    end
    for name, row_name in pairs(ROW) do
        local row = profile_rows[row_name]
        if row and row.key ~= translate(row.default) then
            return false
        end
    end
    return true
end

-- Puts every key where the layout says, in one save. Returns nil, or what went wrong.
function B.apply_layout(translate)
    for name, setting in pairs(LOCKED) do
        cfg.locked[name] = translate(setting.game)
    end
    local settings = input_settings()
    local problem = nil
    for name, row_name in pairs(ROW) do
        local row = profile_rows[row_name]
        if row then
            local key = translate(row.default)
            if key == row.default then
                -- The game's own key: no override, and give it back now if another key is set.
                cfg.actions[name] = ""
                if settings and (row.key ~= row.default or row.mixed) then
                    local ok, trouble = pcall(map_row, settings, row_name, row, row.default)
                    if not ok then
                        problem = problem or tostring(trouble)
                    end
                end
            else
                cfg.actions[name] = key
            end
        end
    end
    problem = save_settings() or problem
    B.sync()
    return problem
end

function B.set_option(field, value)
    cfg[field] = value
    return save_settings()
end

function B.start(logger)
    log = logger or log
    load_settings()
    cfg = cfg or defaults()
end

return B
