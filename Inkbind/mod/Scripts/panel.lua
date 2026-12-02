-- Inkbind - the in-game panel.
--
-- Built from UMG widgets in Lua (no .pak). An ink-coloured panel in the game's own fonts: a vermilion seal, the
-- language switch (EN / FR / ZH) top right, four tabs (Movement, Combat, Exploration, Layouts), and a credits column
-- on the right. Everything that moves (opening, the chosen row, tabs, the key being waited for) is eased every frame
-- in tick(dt), which main.lua calls about every 16 ms. The keyboard is read by asking the player controller which keys
-- are down, only while the panel is open; the game's own input is off meanwhile.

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
local CHIP = { 0.018, 0.016, 0.014 }          -- key chips
local SEAL = { 0.52, 0.035, 0.022 }           -- vermilion
local AMBER = { 0.80, 0.50, 0.20 }            -- key shared with another action

local MAIN_WIDTH = 620
local CREDITS_WIDTH = 160
local CREDITS_REST = 0.6            -- opacity of the credits card at rest (it lights up on G / N / U or an update)
local MAX_ROWS = 12

-- The game's own fonts (loaded by the game for its menus). Missing ones fall back to Unreal's default font.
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
        { key = "G", label = "GitHub", shown = "github.com/lorddisciple", url = "https://github.com/lorddisciple" },
        { key = "N", label = "Nexus Mods", shown = "nexusmods.com/profile/vqw", url = "https://www.nexusmods.com/profile/vqw" },
    },
}

-- Plain ASCII for characters a font may lack (plain_text = true).
local PLAIN = { ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["à"] = "a", ["ç"] = "c", ["É"] = "E", ["·"] = "-",
    ["—"] = "-", ["…"] = "...", ["→"] = "->", ["«"] = "\"", ["»"] = "\"", ["“"] = "\"", ["”"] = "\"" }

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
}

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
        return plain(i18n.key(language(), engine_name, K.written))
    end

    -- State ---------------------------------------------------------------------------------------------------------

    local tab_index, selected = 1, 1
    local capturing = nil           -- entry waiting for a key
    local pending = nil             -- { entry, key, other }: the key chosen is used elsewhere, swap or keep both?
    local ignore, was_down, held = {}, {}, {}
    local status, status_alpha, status_age = "", 0, 0
    local open_t, closing = 0, false
    local switch_t, switch_dir = 1, 1
    local clock = 0
    local widget, ui, tree = nil, nil, nil
    local controller, pawn = nil, nil
    local fonts_listed = false

    local NAV = { "Up", "Down", "Left", "Right", "Tab", "Enter", "BackSpace", "Delete", "Escape", "L", "G", "N", "U" }

    local function key_down(name)
        return try(function() return controller:IsInputKeyDown({ KeyName = FName(name) }) end) == true
    end

    local function pressed(name, dt)
        local down = key_down(name)
        local hit = down and not was_down[name]
        if name == "Up" or name == "Down" then
            held[name] = down and ((held[name] or 0) + dt) or 0
            if held[name] > 0.38 then
                held[name] = held[name] - 0.07
                hit = true
            end
        end
        was_down[name] = down
        return hit
    end

    local function remember_nav()
        for _, name in ipairs(NAV) do
            was_down[name] = key_down(name)
            held[name] = 0
        end
    end

    local function current_tab()
        return TABS[tab_index]
    end

    local function entries()
        return current_tab().entries
    end

    local function set_status(text, keep)
        status, status_alpha, status_age = text, 1, keep and -1e9 or 0
    end

    -- The other key entry using the same key, if any.
    local function shared_with(entry, key)
        key = key or B.key_of(entry.name)
        if not key or key == K.NONE then
            return nil
        end
        for _, t in ipairs(TABS) do
            if t.kind == "key" then
                for _, other in ipairs(t.entries) do
                    if other.name ~= entry.name and B.key_of(other.name) == key then
                        return other
                    end
                end
            end
        end
        return nil
    end

    local function layout_active(entry)
        return B.layout_matches(layouts.BY_NAME[entry.name].translate)
    end

    -- Fonts -----------------------------------------------------------------------------------------------------------

    local fonts = {}                -- role -> UFont or nil (nil = Unreal's default font)
    local update_line               -- defined with the content functions below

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

    -- Building --------------------------------------------------------------------------------------------------------

    local function new(class)
        return StaticConstructObject(StaticFindObject("/Script/UMG." .. class), tree)
    end

    local function rounded(border, radius)
        pcall(function()
            local brush = border.Background
            brush.DrawAs = 4                -- RoundedBox
            brush.OutlineSettings.CornerRadii = { X = radius, Y = radius, Z = radius, W = radius }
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

    -- role: "brand", "title", "body" or "key".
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

    local function chip_with(content, min_width)
        local chip = box(CHIP, 0.9, 5)
        chip:SetPadding({ Left = 9, Top = 3, Right = 9, Bottom = 3 })
        chip:SetHorizontalAlignment(2)
        chip:SetContent(content)
        local size = new("SizeBox")
        size:SetMinDesiredWidth(min_width)
        size:SetContent(chip)
        return size
    end

    local function build_header(main)
        local head = new("HorizontalBox")
        local seal = sized(box(SEAL, 1, 2), 9, 9)
        pad(head:AddChildToHorizontalBox(seal), 0, 0, 14, 0):SetVerticalAlignment(2)
        local title = text("brand", 17, PAPER, 300)
        title:SetText(FText("INKBIND"))
        fill(head:AddChildToHorizontalBox(title)):SetVerticalAlignment(2)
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
            pad(tabs:AddChildToHorizontalBox(column), 0, 0, 26, 0)
            ui.tabs[index] = { label = label, underline = underline, v = (index == tab_index) and 1 or 0, drawn = -1 }
        end
        main:AddChildToVerticalBox(tabs)
    end

    local function build_rows(main)
        local list = new("VerticalBox")
        ui.list = list
        for i = 1, MAX_ROWS do
            local bg = box(ROW, 0, 7)
            bg:SetPadding({ Left = 12, Top = 5, Right = 6, Bottom = 5 })
            local line = new("HorizontalBox")
            bg:SetContent(line)
            local bar = box(SEAL, 0, 1)
            pad(line:AddChildToHorizontalBox(sized(bar, 2, 14)), 0, 0, 14, 0):SetVerticalAlignment(2)
            local label = text("body", 13, MUTED)
            fill(line:AddChildToHorizontalBox(label)):SetVerticalAlignment(2)
            local key = text("key", 11, PAPER, 30)
            line:AddChildToHorizontalBox(chip_with(key, 70)):SetVerticalAlignment(2)
            pad(list:AddChildToVerticalBox(bg), 0, 0, 0, 2)
            ui.rows[i] = { bg = bg, bar = bar, label = label, key = key, v = (i == selected) and 1 or 0, drawn = -1 }
        end
        pad(main:AddChildToVerticalBox(list), 0, 16, 0, 0)
    end

    local function build_footer(main)
        ui.status = text("body", 12, AMBER)
        pad(main:AddChildToVerticalBox(ui.status), 2, 14, 0, 0)
        pad(main:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 12, 0, 12)
        ui.help = text("key", 10, FAINT, 20)
        main:AddChildToVerticalBox(ui.help)
    end

    local function wrap(block)
        pcall(function() block:SetAutoWrapText(true) end)
        return block
    end

    -- The credits: a small card of its own, to the right of the key table.
    local function build_credits(column)
        local head = new("HorizontalBox")
        pad(head:AddChildToHorizontalBox(sized(box(SEAL, 1, 1), 5, 5)), 0, 0, 9, 0):SetVerticalAlignment(2)
        local title = text("title", 10, MUTED, language() == "zh" and 80 or 220)
        title:SetText(FText(L("credits")))
        head:AddChildToHorizontalBox(title):SetVerticalAlignment(2)
        column:AddChildToVerticalBox(head)
        pad(column:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 12, 0, 0)

        local made = wrap(text("body", 10, MUTED))
        made:SetText(FText(L("made_by")))
        pad(column:AddChildToVerticalBox(made), 0, 12, 0, 1)
        local author = text("brand", 13, mix(MUTED, PAPER, 0.45), 40)
        author:SetText(FText(CREDITS.author))
        column:AddChildToVerticalBox(author)

        ui.links = {}
        for index, link in ipairs(CREDITS.links) do
            local line = new("HorizontalBox")
            local letter = text("key", 9, PAPER)
            letter:SetText(FText(link.key))
            line:AddChildToHorizontalBox(chip_with(letter, 22)):SetVerticalAlignment(2)
            local label = text("body", 11, MUTED)
            label:SetText(FText(link.label))
            pad(line:AddChildToHorizontalBox(label), 8, 0, 0, 0):SetVerticalAlignment(2)
            pad(column:AddChildToVerticalBox(line), 0, index == 1 and 14 or 8, 0, 2)
            local shown = text("key", 8, FAINT)
            shown:SetText(FText(link.shown))
            column:AddChildToVerticalBox(shown)
            ui.links[index] = { label = label, flash = 0, drawn = -1 }
        end
        local hint = wrap(text("body", 9, FAINT))
        hint:SetText(FText(L("open_hint")))
        pad(column:AddChildToVerticalBox(hint), 0, 6, 0, 0)

        local thanks = wrap(text("body", 10, MUTED))
        thanks:SetText(FText(L("thanks") .. "  ·  " .. L("ue4ss")))
        pad(column:AddChildToVerticalBox(thanks), 0, 14, 0, 0)

        pad(column:AddChildToVerticalBox(sized(box(LINE, 1), nil, 1)), 0, 12, 0, 0)
        ui.update = wrap(text("body", 9, FAINT))
        pad(column:AddChildToVerticalBox(ui.update), 0, 10, 0, 3)
        local tag = text("key", 8, FAINT, 60)
        tag:SetText(FText("v" .. tostring(version or "")))
        column:AddChildToVerticalBox(tag)
    end

    local function build()
        choose_fonts()
        widget = StaticConstructObject(StaticFindObject("/Script/UMG.UserWidget"), FindFirstOf("GameInstance"))
        tree = StaticConstructObject(StaticFindObject("/Script/UMG.WidgetTree"), widget)
        widget.WidgetTree = tree
        ui = { rows = {}, tabs = {}, languages = {}, links = {} }

        -- Two cards side by side: the key table, and a small gap, then the credits card (top-aligned).
        local cards = new("HorizontalBox")
        tree.RootWidget = cards

        local panel = box(INK, 0.94, 12)
        panel:SetPadding({ Left = 30, Top = 26, Right = 28, Bottom = 22 })
        cards:AddChildToHorizontalBox(sized(panel, MAIN_WIDTH + 58)):SetVerticalAlignment(1)
        local main = new("VerticalBox")
        panel:SetContent(main)
        build_header(main)
        build_tabs(main)
        build_rows(main)
        build_footer(main)

        local card = box(INK, 0.6, 10)
        card:SetPadding({ Left = 16, Top = 16, Right = 16, Bottom = 14 })
        local credits = new("VerticalBox")
        card:SetContent(credits)
        ui.credits_card = sized(card, CREDITS_WIDTH)
        pad(cards:AddChildToHorizontalBox(ui.credits_card), 14, 0, 0, 0):SetVerticalAlignment(1)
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

    local function fill_rows()
        local list = entries()
        for i, row in ipairs(ui.rows) do
            local entry = list[i]
            row.entry = entry
            if entry then
                row.bg:SetVisibility(0)
                row.label:SetText(FText(L(entry.name)))
                row.shared, row.active = false, false
                if entry.kind == "layout" then
                    row.active = layout_active(entry)
                    row.key:SetText(FText(L(row.active and "active" or "apply")))
                elseif capturing and entry.name == capturing.name then
                    row.key:SetText(FText(plain("…")))
                elseif pending and entry.name == pending.entry.name then
                    row.key:SetText(FText(key_name(pending.key)))
                else
                    row.key:SetText(FText(key_name(B.key_of(entry.name))))
                    row.shared = shared_with(entry) ~= nil
                end
                row.drawn = -1
            else
                row.bg:SetVisibility(1)
            end
        end
        local help = "help"
        if capturing then
            help = "help_capture"
        elseif pending then
            help = "help_conflict"
        elseif current_tab().kind == "layout" then
            help = "help_layouts"
        end
        ui.help:SetText(FText(L(help)))
        local line, color = update_line()
        ui.update:SetText(FText(line))
        paint(ui.update, color)
        ui.status:SetText(FText(status ~= "" and status or " "))
    end

    -- The update line at the bottom of the credits column.
    update_line = function()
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

    local function render()
        if ui then
            local ok, problem = pcall(fill_rows)
            if not ok then
                log("Panel text could not be updated: " .. tostring(problem))
            end
        end
    end

    local function report(problem, entry)
        if problem == "no_unbind" then
            set_status(L("no_unbind", L(entry.name)))
        else
            set_status(tostring(problem))
        end
    end

    -- Runs act() (a change through bindings.lua) and says what happened.
    local function change(entry, act)
        local before = key_name(B.key_of(entry.name))
        local problem = act()
        if problem then
            report(problem, entry)
            return
        end
        local line = L(entry.name) .. "   " .. before .. "  →  " .. key_name(B.key_of(entry.name))
        local other = shared_with(entry)
        if other then
            line = line .. "   ·   " .. L("also", L(other.name))
        end
        set_status(plain(line))
    end

    -- A key was pressed for `entry`: set it, or ask first when another entry already uses it.
    local function chosen(entry, key)
        if key == B.key_of(entry.name) then
            set_status(L("nothing"))
            return
        end
        local other = shared_with(entry, key)
        if other then
            pending = { entry = entry, key = key, other = other }
            set_status(L("conflict", key_name(key), L(other.name)), true)
            return
        end
        change(entry, function() return B.set(entry.name, key) end)
    end

    local function swap()
        local p = pending
        pending = nil
        local mine = B.key_of(p.entry.name)
        local problem = B.set(p.entry.name, p.key)
        if problem then
            report(problem, p.entry)
            return
        end
        if mine and mine ~= K.NONE then
            problem = B.set(p.other.name, mine)
        elseif not B.is_action(p.other.name) then
            problem = B.set(p.other.name, K.NONE)
        end
        if problem then
            report(problem, p.other)
            return
        end
        set_status(L("swapped", L(p.entry.name), L(p.other.name)))
    end

    local function keep_both()
        local p = pending
        pending = nil
        change(p.entry, function() return B.set(p.entry.name, p.key) end)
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
            ui.credits_boost = 1
        end
    end

    -- Animation -------------------------------------------------------------------------------------------------------

    local function animate(dt)
        local k = 1 - math.exp(-dt * 16)

        open_t = math.max(0, math.min(1, open_t + (closing and -dt / 0.16 or dt / 0.22)))
        local e = ease(open_t)
        widget:SetRenderOpacity(e)
        widget:SetRenderTranslation({ X = 0, Y = (1 - e) * 12 })
        if ui.credits_card then
            ui.credits_card:SetRenderTranslation({ X = (1 - e) * 10, Y = 0 })     -- the card settles a beat after
            -- Quiet at rest; lit while a link was just opened, U was pressed, or an update is waiting.
            ui.credits_boost = math.max(0, (ui.credits_boost or 0) - dt / 1.5)
            local state = updater and updater.state
            local lit = ui.credits_boost > 0 or state == "available" or state == "installing" or state == "installed"
            ui.credits_v = (ui.credits_v or CREDITS_REST) + ((lit and 1 or CREDITS_REST) - (ui.credits_v or CREDITS_REST)) * k
            ui.credits_card:SetRenderOpacity(ui.credits_v)
        end

        switch_t = math.min(1, switch_t + dt / 0.2)
        local s = ease(switch_t)
        ui.list:SetRenderOpacity(s)
        ui.list:SetRenderTranslation({ X = (1 - s) * 14 * switch_dir, Y = 0 })

        for index, t in ipairs(ui.tabs) do
            t.v = t.v + (((index == tab_index) and 1 or 0) - t.v) * k
            if math.abs(t.v - t.drawn) > 0.003 then
                t.drawn = t.v
                paint(t.label, mix(MUTED, PAPER, t.v))
                t.underline:SetBrushColor(rgba(SEAL, t.v))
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
            end
        end

        local count = #entries()
        for i, row in ipairs(ui.rows) do
            if i <= count then
                row.v = row.v + (((i == selected) and 1 or 0) - row.v) * k
                if math.abs(row.v - row.drawn) > 0.003 then
                    row.drawn = row.v
                    row.bg:SetBrushColor(rgba(ROW, 0.9 * row.v))
                    row.bar:SetBrushColor(rgba(SEAL, row.v))
                    paint(row.label, mix(MUTED, PAPER, row.v))
                end
                local pulse = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(clock * 6))
                if capturing and i == selected then
                    paint(row.key, PAPER, pulse)
                elseif pending and i == selected then
                    paint(row.key, AMBER, pulse)
                elseif row.shared then
                    paint(row.key, AMBER)
                elseif row.active then
                    paint(row.key, mix(SEAL, PAPER, 0.35))
                else
                    paint(row.key, mix(MUTED, PAPER, 0.45 + 0.55 * row.v))
                end
            end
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
        B.sync()
        local ok, problem = pcall(build)
        if not ok then
            log("The panel could not be shown: " .. tostring(problem))
            destroy()
            controller, pawn = nil, nil
            return
        end
        self.open, closing = true, false
        open_t, switch_t = 0, 1
        capturing, pending, status, status_alpha = nil, nil, "", 0
        take_input()
        B.sync()
        remember_nav()
        if updater and updater.state == "available" then
            set_status(L("update_available", updater.latest.version))
        end
        render()
    end

    -- Next language: saved in settings.lua, then the panel is built again in that language and its fonts.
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
        destroy()
        local ok, trouble = pcall(build)
        if not ok then
            log("The panel could not be shown: " .. tostring(trouble))
            destroy()
            give_back_input()
            self.open, closing = false, false
            controller, pawn = nil, nil
            return
        end
        open_t = 0.55             -- a short fade instead of the full opening
        set_status(L("language"))
    end

    -- Keyboard --------------------------------------------------------------------------------------------------------

    local function read_capture()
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

    local function read_keys(dt)
        if capturing then
            read_capture()
            return
        end
        if pending then
            read_pending(dt)
            return
        end

        local list = entries()
        local entry = list[selected]
        local redraw = false
        local function go_tab(step)
            tab_index = (tab_index - 1 + step) % #TABS + 1
            selected = math.min(selected, #TABS[tab_index].entries)
            switch_t, switch_dir = 0, step
            redraw = true
        end
        if pressed("Up", dt) then
            selected = (selected - 2) % #list + 1
        end
        if pressed("Down", dt) then
            selected = selected % #list + 1
        end
        if pressed("Left", dt) then
            go_tab(-1)
        end
        local right = pressed("Right", dt)
        local tab_key = pressed("Tab", dt)
        if right or tab_key then
            go_tab(1)
        end
        if pressed("Enter", dt) then
            if entry.kind == "layout" then
                local problem = B.apply_layout(layouts.BY_NAME[entry.name].translate)
                if problem then
                    set_status(tostring(problem))
                else
                    set_status(L("layout_done", L(entry.name)))
                end
            else
                capturing = entry
                self.capturing = true
                ignore = {}
                for _, name in ipairs(K.LISTEN) do
                    if key_down(name) then
                        ignore[name] = true
                    end
                end
                set_status(L("waiting", L(entry.name)), true)
            end
            redraw = true
        end
        if pressed("BackSpace", dt) and entry.kind == "key" then
            change(entry, function() return B.reset(entry.name) end)
            redraw = true
        end
        if pressed("Delete", dt) and entry.kind == "key" then
            if not B.is_action(entry.name) then
                change(entry, function() return B.set(entry.name, K.NONE) end)
            else
                set_status(L("no_unbind", L(entry.name)))
            end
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
            ui.credits_boost = 1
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

    return self
end

return M
