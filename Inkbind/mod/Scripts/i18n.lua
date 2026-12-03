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
    tab_keyboard = "Keyboard", press_key = "press a key…",
    device_keyboard = "Keyboard", device_pad = "Controller", tab_controller = "Controller",
    s_jump = "Jump", s_interact = "Interact", s_use_upper_medicine = "Upper medicine", s_use_lower_medicine = "Lower medicine",
    s_switch_phantom_edge = "Next Phantom Edge", s_character_menu = "Character", s_lock_on = "Lock on",
    s_switch_weapon = "Switch weapon", s_light_attack = "Light attack", s_heavy_attack = "Heavy attack",
    press_button = "press a button…", waiting_pad = "Press the new button for “%s”.",
    h_press_pad = "press the new button", h_hold_cancel = "hold to cancel", no_pad = "%s has no controller button to change.",
    pad_free = "Free button", pad_move = "Move", pad_camera = "Camera",
    pad_Up = "D-pad up", pad_Down = "D-pad down", pad_Left = "D-pad left", pad_Right = "D-pad right",
    pad_View = "View", pad_Menu = "Menu",
    timeout = "Nothing changed (no key within 5 s).",
    ask_swap = "Swap the two keys", ask_keep = "Keep both", ask_cancel = "Cancel",
    h_choose = "choose", h_tab = "tab", h_change = "change", h_default = "default", h_language = "language",
    h_close = "close", h_press = "press the new key", h_cancel = "cancel", h_apply = "apply", h_swap = "swap",
    h_keep = "keep both", h_browse = "browse the keyboard", h_browse_pad = "browse the controller", h_goto = "go to the action",
    kb_free = "Free key", kb_many = "%d actions on this key", kb_legend_free = "Grey keys are free",
    kb_LeftShift = "Shift", kb_RightShift = "Shift", kb_CapsLock = "Caps", kb_Enter = "Enter", kb_BackSpace = "Bksp",
    kb_RightAlt = "Alt Gr", kb_LeftMouseButton = "Left", kb_RightMouseButton = "Right", kb_MiddleMouseButton = "Middle",
    kb_MouseScrollUp = "Wheel up", kb_MouseScrollDown = "Wheel dn", kb_ThumbMouseButton = "Mouse 4", kb_ThumbMouseButton2 = "Mouse 5",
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
    tab_keyboard = "Clavier", press_key = "appuie sur une touche…",
    device_keyboard = "Clavier", device_pad = "Manette", tab_controller = "Manette",
    s_jump = "Sauter", s_interact = "Interagir", s_use_upper_medicine = "Remède haut", s_use_lower_medicine = "Remède bas",
    s_switch_phantom_edge = "Phantom Edge suiv.", s_character_menu = "Personnage", s_lock_on = "Verrouiller",
    s_switch_weapon = "Changer d'arme", s_light_attack = "Attaque légère", s_heavy_attack = "Attaque lourde",
    press_button = "appuie sur un bouton…", waiting_pad = "Appuie sur le nouveau bouton pour « %s ».",
    h_press_pad = "appuie sur le nouveau bouton", h_hold_cancel = "tenir pour annuler", no_pad = "%s n'a pas de bouton de manette à changer.",
    pad_free = "Bouton libre", pad_move = "Se déplacer", pad_camera = "Caméra",
    pad_Up = "Croix haut", pad_Down = "Croix bas", pad_Left = "Croix gauche", pad_Right = "Croix droite",
    pad_View = "Vue", pad_Menu = "Menu",
    timeout = "Rien n'a changé (aucune touche en 5 s).",
    ask_swap = "Échanger les deux touches", ask_keep = "Garder les deux", ask_cancel = "Annuler",
    h_choose = "choisir", h_tab = "onglet", h_change = "modifier", h_default = "par défaut", h_language = "langue",
    h_close = "fermer", h_press = "appuie sur la nouvelle touche", h_cancel = "annuler", h_apply = "appliquer",
    h_swap = "échanger", h_keep = "garder les deux", h_browse = "parcourir le clavier", h_browse_pad = "parcourir la manette", h_goto = "aller à l'action",
    kb_free = "Touche libre", kb_many = "%d actions sur cette touche", kb_legend_free = "Touches grises : libres",
    kb_LeftShift = "Maj", kb_RightShift = "Maj", kb_CapsLock = "Verr.", kb_Enter = "Entrée", kb_BackSpace = "Retour",
    kb_RightAlt = "Alt Gr", kb_LeftMouseButton = "Clic G", kb_RightMouseButton = "Clic D", kb_MiddleMouseButton = "Molette",
    kb_MouseScrollUp = "Mol. haut", kb_MouseScrollDown = "Mol. bas", kb_ThumbMouseButton = "Souris 4", kb_ThumbMouseButton2 = "Souris 5",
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
    tab_keyboard = "键盘", press_key = "请按下按键…",
    device_keyboard = "键盘", device_pad = "手柄", tab_controller = "手柄",
    s_jump = "跳跃", s_interact = "互动", s_use_upper_medicine = "上方药品", s_use_lower_medicine = "下方药品",
    s_switch_phantom_edge = "切换 Phantom Edge", s_character_menu = "角色", s_lock_on = "锁定",
    s_switch_weapon = "切换武器", s_light_attack = "轻攻击", s_heavy_attack = "重攻击",
    press_button = "请按下按钮…", waiting_pad = "请为「%s」按下新的按钮。",
    h_press_pad = "按下新的按钮", h_hold_cancel = "按住取消", no_pad = "「%s」没有可更改的手柄按钮。",
    pad_free = "空闲按钮", pad_move = "移动", pad_camera = "镜头",
    pad_Up = "十字键上", pad_Down = "十字键下", pad_Left = "十字键左", pad_Right = "十字键右",
    pad_View = "视图", pad_Menu = "菜单",
    timeout = "未作更改（5 秒内没有按键）。",
    ask_swap = "交换两个按键", ask_keep = "两者都保留", ask_cancel = "取消",
    h_choose = "选择", h_tab = "切换页", h_change = "修改", h_default = "恢复默认", h_language = "语言",
    h_close = "关闭", h_press = "按下新的按键", h_cancel = "取消", h_apply = "应用", h_swap = "交换",
    h_keep = "都保留", h_browse = "浏览键盘", h_browse_pad = "浏览手柄", h_goto = "跳到该动作",
    kb_free = "空闲按键", kb_many = "此键有 %d 个动作", kb_legend_free = "灰色按键：空闲",
    kb_LeftShift = "Shift", kb_RightShift = "Shift", kb_CapsLock = "大写", kb_Enter = "回车", kb_BackSpace = "退格",
    kb_RightAlt = "Alt Gr", kb_LeftMouseButton = "左键", kb_RightMouseButton = "右键", kb_MiddleMouseButton = "中键",
    kb_MouseScrollUp = "滚轮上", kb_MouseScrollDown = "滚轮下", kb_ThumbMouseButton = "侧键 4", kb_ThumbMouseButton2 = "侧键 5",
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
