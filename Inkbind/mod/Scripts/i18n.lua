-- Inkbind - panel texts in English, French and Chinese.
-- To fix or add a translation, edit the tables below. A missing text falls back to English.

local M = {}

M.ORDER = { "en", "fr", "zh" }
M.SHORT = { en = "EN", fr = "FR", zh = "ZH" }

local T = {}

T.en = {
    title = "INKBIND",
    tab_movement = "Movement", tab_combat = "Combat", tab_exploration = "Exploration",
    help = "Up Down  select   ·   Left Right  tab   ·   Enter  change   ·   Backspace  default   ·   L  language   ·   Esc  close",
    help_capture = "Press the new key   ·   Esc  cancel",
    waiting = "Press the new key for “%s”.",
    nothing = "Nothing changed.",
    also = "also used by %s",
    no_unbind = "%s can't be left without a key here.",
    menu_key = "game's Controls menu key",
    language = "English",
    tab_layouts = "Layouts",
    layout_game = "Game default (WASD)", layout_azerty = "AZERTY keyboard (ZQSD)", layout_esdf = "ESDF",
    apply = "Apply", active = "Active",
    layout_done = "Layout applied: %s",
    help_layouts = "Up Down  choose   ·   Left Right  tab   ·   Enter  apply   ·   L  language   ·   Esc  close",
    conflict = "%s is already used by “%s”.",
    help_conflict = "Enter  swap   ·   Backspace  keep both   ·   Esc  cancel",
    swapped = "%s and “%s” swapped keys.",
    credits = "Credits", made_by = "Made by", thanks = "Thanks", ue4ss = "UE4SS team",
    open_hint = "Opens in your browser", opened = "Opened in your browser.",
    update_available = "Update %s available · press U", updating = "Downloading the update…",
    updated = "Updated to %s. Restart the game.", update_failed = "Update failed, see UE4SS.log",
    checking = "Checking for updates…", up_to_date = "Up to date", check_hint = "U  check for updates",
    move_forward = "Move forward", move_back = "Move back", move_left = "Move left", move_right = "Move right",
    move_forward_2 = "Move forward · 2nd key", move_back_2 = "Move back · 2nd key",
    move_left_2 = "Move left · 2nd key", move_right_2 = "Move right · 2nd key",
    light_attack = "Light attack", heavy_attack = "Heavy attack", execute = "Execute", block = "Block",
    dodge = "Dodge", power_surge = "Power Surge", phantom_edge = "Phantom Edge", switch_weapon = "Switch weapon",
    switch_phantom_edge = "Switch Phantom Edge", lock_on = "Lock on",
    lock_target_next = "Next lock-on target", lock_target_previous = "Previous lock-on target",
    walk = "Walk", sprint = "Sprint", crouch = "Crouch", jump = "Jump · special movement",
    minds_eye = "Mind's Eye", interact = "Interact · talk", use_upper_medicine = "Use upper medicine",
    use_lower_medicine = "Use lower medicine", character_menu = "Character menu", map = "Map",
    system_menu = "Pause menu",

    k_SpaceBar = "Space", k_Enter = "Enter", k_Escape = "Esc", k_BackSpace = "Backspace", k_Tab = "Tab",
    k_CapsLock = "Caps Lock", k_LeftShift = "Left Shift", k_RightShift = "Right Shift",
    k_LeftControl = "Left Ctrl", k_RightControl = "Right Ctrl", k_LeftAlt = "Left Alt", k_RightAlt = "Right Alt",
    k_Up = "Up", k_Down = "Down", k_Left = "Left", k_Right = "Right",
    k_Insert = "Insert", k_Delete = "Delete", k_Home = "Home", k_End = "End", k_PageUp = "Page Up",
    k_PageDown = "Page Down",
    k_LeftMouseButton = "Left Mouse", k_RightMouseButton = "Right Mouse", k_MiddleMouseButton = "Middle Mouse",
    k_ThumbMouseButton = "Mouse 4", k_ThumbMouseButton2 = "Mouse 5",
    k_MouseScrollUp = "Wheel Up", k_MouseScrollDown = "Wheel Down",
    numpad = "Num %s", k_None = "—",
}

T.fr = {
    title = "INKBIND",
    tab_movement = "Déplacement", tab_combat = "Combat", tab_exploration = "Exploration",
    help = "Haut Bas  choisir   ·   Gauche Droite  onglet   ·   Entrée  modifier   ·   Retour  par défaut   ·   L  langue   ·   Échap  fermer",
    help_capture = "Appuie sur la nouvelle touche   ·   Échap  annuler",
    waiting = "Appuie sur la nouvelle touche pour « %s ».",
    nothing = "Rien n'a changé.",
    also = "aussi utilisée par %s",
    no_unbind = "%s ne peut pas rester sans touche ici.",
    menu_key = "touche du menu Commandes",
    language = "Français",
    tab_layouts = "Dispositions",
    layout_game = "Touches du jeu (WASD)", layout_azerty = "Clavier AZERTY (ZQSD)", layout_esdf = "ESDF",
    apply = "Appliquer", active = "Active",
    layout_done = "Disposition appliquée : %s",
    help_layouts = "Haut Bas  choisir   ·   Gauche Droite  onglet   ·   Entrée  appliquer   ·   L  langue   ·   Échap  fermer",
    conflict = "%s est déjà utilisée par « %s ».",
    help_conflict = "Entrée  échanger   ·   Retour  garder les deux   ·   Échap  annuler",
    swapped = "%s et « %s » ont échangé leurs touches.",
    credits = "Crédits", made_by = "Créé par", thanks = "Merci", ue4ss = "l'équipe UE4SS",
    open_hint = "S'ouvre dans ton navigateur", opened = "Ouvert dans ton navigateur.",
    update_available = "Mise à jour %s · touche U", updating = "Téléchargement de la mise à jour…",
    updated = "Mis à jour en %s. Relance le jeu.", update_failed = "Échec de la mise à jour, voir UE4SS.log",
    checking = "Recherche de mises à jour…", up_to_date = "À jour", check_hint = "U  chercher une mise à jour",
    move_forward = "Avancer", move_back = "Reculer", move_left = "Aller à gauche", move_right = "Aller à droite",
    move_forward_2 = "Avancer · 2e touche", move_back_2 = "Reculer · 2e touche",
    move_left_2 = "Gauche · 2e touche", move_right_2 = "Droite · 2e touche",
    light_attack = "Attaque légère", heavy_attack = "Attaque lourde", execute = "Exécution", block = "Garde",
    dodge = "Esquive", power_surge = "Power Surge", phantom_edge = "Phantom Edge", switch_weapon = "Changer d'arme",
    switch_phantom_edge = "Changer de Phantom Edge", lock_on = "Verrouiller la cible",
    lock_target_next = "Cible suivante", lock_target_previous = "Cible précédente",
    walk = "Marcher", sprint = "Courir", crouch = "S'accroupir", jump = "Sauter · mouvement spécial",
    minds_eye = "Mind's Eye", interact = "Interagir · parler", use_upper_medicine = "Remède du haut",
    use_lower_medicine = "Remède du bas", character_menu = "Menu du personnage", map = "Carte",
    system_menu = "Menu pause",

    k_SpaceBar = "Espace", k_Enter = "Entrée", k_Escape = "Échap", k_BackSpace = "Retour", k_Tab = "Tab",
    k_CapsLock = "Verr. Maj", k_LeftShift = "Maj gauche", k_RightShift = "Maj droite",
    k_LeftControl = "Ctrl gauche", k_RightControl = "Ctrl droit", k_LeftAlt = "Alt", k_RightAlt = "Alt Gr",
    k_Up = "Flèche haut", k_Down = "Flèche bas", k_Left = "Flèche gauche", k_Right = "Flèche droite",
    k_Insert = "Inser", k_Delete = "Suppr", k_Home = "Début", k_End = "Fin", k_PageUp = "Page préc.",
    k_PageDown = "Page suiv.",
    k_LeftMouseButton = "Clic gauche", k_RightMouseButton = "Clic droit", k_MiddleMouseButton = "Clic molette",
    k_ThumbMouseButton = "Souris 4", k_ThumbMouseButton2 = "Souris 5",
    k_MouseScrollUp = "Molette haut", k_MouseScrollDown = "Molette bas",
    numpad = "Pavé %s", k_None = "—",
}

T.zh = {
    title = "INKBIND",
    tab_movement = "移动", tab_combat = "战斗", tab_exploration = "探索",
    help = "上 下  选择   ·   左 右  切换页   ·   Enter  修改   ·   Backspace  恢复默认   ·   L  语言   ·   Esc  关闭",
    help_capture = "请按下新的按键   ·   Esc  取消",
    waiting = "请为「%s」按下新的按键。",
    nothing = "未作更改。",
    also = "也被「%s」使用",
    no_unbind = "「%s」在这里不能没有按键。",
    menu_key = "游戏按键设置中的按键",
    language = "中文",
    tab_layouts = "键位方案",
    layout_game = "游戏默认 (WASD)", layout_azerty = "AZERTY 键盘 (ZQSD)", layout_esdf = "ESDF",
    apply = "应用", active = "使用中",
    layout_done = "已应用键位方案：%s",
    help_layouts = "上 下  选择   ·   左 右  切换页   ·   Enter  应用   ·   L  语言   ·   Esc  关闭",
    conflict = "%s 已被「%s」使用。",
    help_conflict = "Enter  交换   ·   Backspace  两者都保留   ·   Esc  取消",
    swapped = "%s 与「%s」已交换按键。",
    credits = "制作", made_by = "作者", thanks = "鸣谢", ue4ss = "UE4SS 团队",
    open_hint = "在浏览器中打开", opened = "已在浏览器中打开。",
    update_available = "有新版本 %s · 按 U 安装", updating = "正在下载更新…",
    updated = "已更新到 %s，请重启游戏。", update_failed = "更新失败，详见 UE4SS.log",
    checking = "正在检查更新…", up_to_date = "已是最新版本", check_hint = "U  检查更新",
    move_forward = "向前移动", move_back = "向后移动", move_left = "向左移动", move_right = "向右移动",
    move_forward_2 = "向前移动 · 第二按键", move_back_2 = "向后移动 · 第二按键",
    move_left_2 = "向左移动 · 第二按键", move_right_2 = "向右移动 · 第二按键",
    light_attack = "轻攻击", heavy_attack = "重攻击", execute = "处决", block = "格挡",
    dodge = "闪避", power_surge = "Power Surge", phantom_edge = "Phantom Edge", switch_weapon = "切换武器",
    switch_phantom_edge = "切换 Phantom Edge", lock_on = "锁定目标",
    lock_target_next = "下一个锁定目标", lock_target_previous = "上一个锁定目标",
    walk = "慢走", sprint = "疾跑", crouch = "下蹲", jump = "跳跃 · 特殊移动",
    minds_eye = "Mind's Eye", interact = "互动 · 对话", use_upper_medicine = "使用上方药品",
    use_lower_medicine = "使用下方药品", character_menu = "角色菜单", map = "地图",
    system_menu = "暂停菜单",

    k_SpaceBar = "空格", k_Enter = "回车", k_Escape = "Esc", k_BackSpace = "退格", k_Tab = "Tab",
    k_CapsLock = "大写锁定", k_LeftShift = "左 Shift", k_RightShift = "右 Shift",
    k_LeftControl = "左 Ctrl", k_RightControl = "右 Ctrl", k_LeftAlt = "左 Alt", k_RightAlt = "右 Alt",
    k_Up = "方向键上", k_Down = "方向键下", k_Left = "方向键左", k_Right = "方向键右",
    k_Insert = "Insert", k_Delete = "Delete", k_Home = "Home", k_End = "End", k_PageUp = "Page Up",
    k_PageDown = "Page Down",
    k_LeftMouseButton = "鼠标左键", k_RightMouseButton = "鼠标右键", k_MiddleMouseButton = "鼠标中键",
    k_ThumbMouseButton = "鼠标侧键 4", k_ThumbMouseButton2 = "鼠标侧键 5",
    k_MouseScrollUp = "滚轮上", k_MouseScrollDown = "滚轮下",
    numpad = "小键盘 %s", k_None = "—",
}

local NUMPAD = {
    NumPadZero = "0", NumPadOne = "1", NumPadTwo = "2", NumPadThree = "3", NumPadFour = "4", NumPadFive = "5",
    NumPadSix = "6", NumPadSeven = "7", NumPadEight = "8", NumPadNine = "9",
    Multiply = "*", Add = "+", Subtract = "-", Decimal = ".", Divide = "/",
}

-- Keys shown by their character in every language.
local CHARACTER = {
    Quote = "\"", Apostrophe = "'", Hyphen = "-", Comma = ",", Period = ".", Semicolon = ";", Slash = "/",
    Equals = "=", Tilde = "`", Backslash = "\\", LeftBracket = "[", RightBracket = "]",
}

function M.valid(language)
    return T[language] ~= nil
end

function M.get(language, id, ...)
    local text = (T[language] and T[language][id]) or T.en[id] or id
    if select("#", ...) > 0 then
        text = string.format(text, ...)
    end
    return text
end

-- How a key is written in the panel. display(name) is keys.display: "&", "é", "A", "F5"...
function M.key(language, engine_name, display)
    if not engine_name then
        return "…"
    end
    if NUMPAD[engine_name] then
        return M.get(language, "numpad", NUMPAD[engine_name])
    end
    if CHARACTER[engine_name] then
        return CHARACTER[engine_name]
    end
    local own = (T[language] and T[language]["k_" .. engine_name]) or T.en["k_" .. engine_name]
    return own or display(engine_name)
end

return M
