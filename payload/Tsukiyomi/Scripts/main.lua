-- tsukiyomi · Hassle Online · @CUMBOL_BLACTI

local MOD = "[tsukiyomi] "

local CheatCore = (function()
    local s = debug.getinfo(1, "S").source or ""
    local dir = s:match("^@(.*[\\/])main%.lua$")
    if dir then
        local chunk, err = loadfile(dir .. "cheat_core.lua")
        if chunk then return chunk() end
        print(MOD .. "cheat_core.lua load error: " .. tostring(err) .. "\n")
    end
    return require("cheat_core")
end)()

local hideAll = false

------------------------------------------------------------------------
-- Базовые утилиты
------------------------------------------------------------------------
local function log(msg) print(MOD .. msg .. "\n") end

local function valid(o)
    if o == nil then return false end
    local ok, r = pcall(function() return o:IsValid() end)
    return ok and r == true
end

local function gameThread(fn)
    ExecuteInGameThread(function()
        local ok, err = pcall(fn)
        if not ok then log("error: " .. tostring(err)) end
    end)
end

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function lerp(a, b, t) return a + (b - a) * t end
local function expAlpha(speed, dt) return 1 - math.exp(-speed * dt) end

local function easeOutCubic(t)
    t = clamp(t, 0, 1)
    local u = 1 - t
    return 1 - u * u * u
end

local function clockNow()
    if os and type(os.clock) == "function" then return os.clock() end
    return nil
end

local cdoCache = {}
local function cdo(path)
    local o = cdoCache[path]
    if valid(o) then return o end
    o = StaticFindObject(path)
    if valid(o) then cdoCache[path] = o; return o end
    return nil
end

local cachedPC
local function playerController()
    if not valid(cachedPC) then cachedPC = FindFirstOf("GamePlayerController") end
    return valid(cachedPC) and cachedPC or nil
end

local function margin(l, t, r, b)
    return { Left = l or 0, top = t or 0, Right = r or 0, bottom = b or 0 }
end

local function setMarginStruct(m, l, t, r, b)
    m.Left = l or 0
    m.Right = r or 0
    pcall(function() m.top = t or 0; m.bottom = b or 0 end)
    pcall(function() m.Top = t or 0; m.Bottom = b or 0 end)
end

------------------------------------------------------------------------
-- Цвета (sRGB -> Linear для UMG)
------------------------------------------------------------------------
local function toLinear(c)
    c = c / 255
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
end

local function rgb(hex, a)
    return {
        R = toLinear(tonumber(hex:sub(1, 2), 16)),
        G = toLinear(tonumber(hex:sub(3, 4), 16)),
        B = toLinear(tonumber(hex:sub(5, 6), 16)),
        A = a == nil and 1.0 or a,
    }
end

local function mixColor(c1, c2, t, a)
    t = clamp(t, 0, 1)
    return {
        R = c1.R + (c2.R - c1.R) * t,
        G = c1.G + (c2.G - c1.G) * t,
        B = c1.B + (c2.B - c1.B) * t,
        A = a ~= nil and a or (c1.A + (c2.A - c1.A) * t),
    }
end

local function withAlpha(c, a)
    return { R = c.R, G = c.G, B = c.B, A = a }
end

local C = {
    window  = "0C1018",
    side    = "080B12",
    card    = "FFFFFF",
    recess  = "05070C",
    text    = "F8FAFF",
    text2   = "D0D8EA",
    muted   = "94A0B8",
    white   = "FFFFFF",
    black   = "000000",
    danger  = "F43F5E",
    ok      = "34D399",
}

local WINDOW_TONES = {
    { key = "wt1", win = "0A0D14", side = "07090F" },
    { key = "wt2", win = "131720", side = "0D1018" },
    { key = "wt3", win = "070B18", side = "050812" },
    { key = "wt4", win = "160A10", side = "10070C" },
}

local THEMES = {
    { key = "a1", hex = "E11D48", activeHex = "F43F5E", pillAlpha = 0.24 },
    { key = "a2", hex = "DCEBFF", activeHex = "60A5FA", pillAlpha = 0.16 },
    { key = "a3", hex = "8B5CF6", activeHex = "8B5CF6", pillAlpha = 0.22 },
    { key = "a4", hex = "3B82F6", activeHex = "3B82F6", pillAlpha = 0.22 },
    { key = "a5", hex = "10B981", activeHex = "10B981", pillAlpha = 0.22 },
    { key = "a6", hex = "F59E0B", activeHex = "F59E0B", pillAlpha = 0.22 },
    { key = "a7", hex = "06B6D4", activeHex = "22D3EE", pillAlpha = 0.22 },
    { key = "a8", hex = "EC4899", activeHex = "EC4899", pillAlpha = 0.22 },
}

local function hsvToLinear(h, sat, val, a)
    local i = math.floor(h * 6) % 6
    local f = h * 6 - math.floor(h * 6)
    local p, q, t = val * (1 - sat), val * (1 - f * sat), val * (1 - (1 - f) * sat)
    local r, g, b
    if i == 0 then r, g, b = val, t, p
    elseif i == 1 then r, g, b = q, val, p
    elseif i == 2 then r, g, b = p, val, t
    elseif i == 3 then r, g, b = p, q, val
    elseif i == 4 then r, g, b = t, p, val
    else r, g, b = val, p, q end
    return {
        R = toLinear(r * 255),
        G = toLinear(g * 255),
        B = toLinear(b * 255),
        A = a == nil and 1.0 or a,
    }
end

------------------------------------------------------------------------
-- Каталог клавиш
------------------------------------------------------------------------
local KEY_LIST = {
    { id = "HOME",   lbl = "HOME",   ue = "Home",              bind = "HOME" },
    { id = "INSERT", lbl = "INS",    ue = "Insert",            bind = "INSERT" },
    { id = "END",    lbl = "END",    ue = "End",               bind = "END" },
    { id = "DELETE", lbl = "DEL",    ue = "Delete",            bind = "DEL" },
    { id = "F1",     lbl = "F1",     ue = "F1",                bind = "F1" },
    { id = "F2",     lbl = "F2",     ue = "F2",                bind = "F2" },
    { id = "F3",     lbl = "F3",     ue = "F3",                bind = "F3" },
    { id = "F4",     lbl = "F4",     ue = "F4",                bind = "F4" },
    { id = "F5",     lbl = "F5",     ue = "F5",                bind = "F5" },
    { id = "F6",     lbl = "F6",     ue = "F6",                bind = "F6" },
    { id = "F7",     lbl = "F7",     ue = "F7",                bind = "F7" },
    { id = "F8",     lbl = "F8",     ue = "F8",                bind = "F8" },
    { id = "F9",     lbl = "F9",     ue = "F9",                bind = "F9" },
    { id = "F10",    lbl = "F10",    ue = "F10",               bind = "F10" },
    { id = "F11",    lbl = "F11",    ue = "F11",               bind = "F11" },
    { id = "F12",    lbl = "F12",    ue = "F12",               bind = "F12" },
    { id = "LMB",    lbl = "LMB",    ue = "LeftMouseButton",   bind = "LEFT_MOUSE_BUTTON" },
    { id = "RMB",    lbl = "RMB",    ue = "RightMouseButton",  bind = "RIGHT_MOUSE_BUTTON" },
    { id = "MMB",    lbl = "MMB",    ue = "MiddleMouseButton", bind = "MIDDLE_MOUSE_BUTTON" },
    { id = "MB4",    lbl = "MB4",    ue = "ThumbMouseButton",  bind = "XBUTTON_ONE" },
    { id = "MB5",    lbl = "MB5",    ue = "ThumbMouseButton2", bind = "XBUTTON_TWO" },
    { id = "LALT",   lbl = "LALT",   ue = "LeftAlt",           bind = "ALT" },
    { id = "LSHIFT", lbl = "LSHIFT", ue = "LeftShift",         bind = "SHIFT" },
    { id = "LCTRL",  lbl = "LCTRL",  ue = "LeftControl",       bind = "CONTROL" },
    { id = "TAB",    lbl = "TAB",    ue = "Tab",               bind = "TAB" },
    { id = "CAPS",   lbl = "CAPS",   ue = "CapsLock",          bind = "CAPS_LOCK" },
    { id = "SPACE",  lbl = "SPACE",  ue = "SpaceBar",          bind = "SPACE_BAR" },
    { id = "A", lbl = "A", ue = "A", bind = "A" }, { id = "B", lbl = "B", ue = "B", bind = "B" },
    { id = "C", lbl = "C", ue = "C", bind = "C" }, { id = "D", lbl = "D", ue = "D", bind = "D" },
    { id = "E", lbl = "E", ue = "E", bind = "E" }, { id = "F", lbl = "F", ue = "F", bind = "F" },
    { id = "G", lbl = "G", ue = "G", bind = "G" }, { id = "H", lbl = "H", ue = "H", bind = "H" },
    { id = "I", lbl = "I", ue = "I", bind = "I" }, { id = "J", lbl = "J", ue = "J", bind = "J" },
    { id = "K", lbl = "K", ue = "K", bind = "K" }, { id = "L", lbl = "L", ue = "L", bind = "L" },
    { id = "M", lbl = "M", ue = "M", bind = "M" }, { id = "N", lbl = "N", ue = "N", bind = "N" },
    { id = "O", lbl = "O", ue = "O", bind = "O" }, { id = "P", lbl = "P", ue = "P", bind = "P" },
    { id = "Q", lbl = "Q", ue = "Q", bind = "Q" }, { id = "R", lbl = "R", ue = "R", bind = "R" },
    { id = "S", lbl = "S", ue = "S", bind = "S" }, { id = "T", lbl = "T", ue = "T", bind = "T" },
    { id = "U", lbl = "U", ue = "U", bind = "U" }, { id = "V", lbl = "V", ue = "V", bind = "V" },
    { id = "W", lbl = "W", ue = "W", bind = "W" }, { id = "X", lbl = "X", ue = "X", bind = "X" },
    { id = "Y", lbl = "Y", ue = "Y", bind = "Y" }, { id = "Z", lbl = "Z", ue = "Z", bind = "Z" },
    { id = "0", lbl = "0", ue = "Zero",  bind = "ZERO" },  { id = "1", lbl = "1", ue = "One",   bind = "ONE" },
    { id = "2", lbl = "2", ue = "Two",   bind = "TWO" },   { id = "3", lbl = "3", ue = "Three", bind = "THREE" },
    { id = "4", lbl = "4", ue = "Four",  bind = "FOUR" },  { id = "5", lbl = "5", ue = "Five",  bind = "FIVE" },
    { id = "6", lbl = "6", ue = "Six",   bind = "SIX" },   { id = "7", lbl = "7", ue = "Seven", bind = "SEVEN" },
    { id = "8", lbl = "8", ue = "Eight", bind = "EIGHT" }, { id = "9", lbl = "9", ue = "Nine",  bind = "NINE" },
}
local KEY_BY_ID = {}
for _, k in ipairs(KEY_LIST) do KEY_BY_ID[k.id] = k end

------------------------------------------------------------------------
-- Настройки
------------------------------------------------------------------------
local S = {
    theme_art    = 1,
    theme_art_on = 1,
    theme_art_a  = 80,
    accent       = 1,
    wintone      = 1,
    blur         = 48,
    opacity      = 72,
    glow         = 78,
    scale        = 100,
    ui_round     = 18,
    ui_rgb       = 0,
    ui_rgb_s     = 18,
    sheen        = 1,
    anim         = 1,
    lang         = 1,
    page         = 1,
    x            = -1,
    y            = -1,
    cfgver       = 12,

    aim_on           = 0,
    aim_preset       = 1,
    aim_mode         = 1,
    aim_on_panic     = 1,
    aim_human        = 1,
    aim_silent_flick = 0,
    aim_wallshot     = 0,
    aim_act          = 1,
    aim_part         = 1,
    aim_prio         = 1,
    aim_vis          = 1,
    aim_smooth       = 6.5,
    aim_dead         = 10,
    aim_switch_ms    = 180,
    aim_pred         = 1,
    aim_pred_ms      = 75,
    aim_target_line  = 0,
    aim_hitbox       = 0,
    aim_hitbox_scale = 1.6,
    wep_norecoil     = 0,
    wep_nospread     = 0,

    fov_draw         = 1,
    fov_hip_inf      = 1,
    fov_hip          = 190,
    fov_ads          = 85,
    fov_alpha        = 65,
    fov_thick        = 1.5,
    fov_autoxh       = 1,
    fov_off_x        = 0,
    fov_off_y        = 0,

    esp_preset     = 1,
    esp_on         = 1,
    esp_style      = 1,
    esp_thick      = 1.6,
    esp_corner_len = 25,
    esp_round      = 6,
    esp_fill_a     = 7,
    esp_glow       = 1,
    esp_glow_str   = 65,
    esp_glow_rad   = 12,
    esp_pulse      = 1,
    esp_tag_style  = 1,
    esp_font       = 10.5,
    esp_name       = 1,
    esp_id         = 1,
    esp_bars       = 1,
    esp_bar_pos    = 1,
    esp_bar_w      = 3,
    esp_hp_col     = 1,
    esp_info       = 1,
    esp_lines      = 0,
    esp_target     = 1,
    esp_arrows     = 1,
    esp_arrow_rad  = 170,
    esp_vis        = 1,
    esp_dist       = 500,
    watermark      = 1,
    wm_pos         = 1,

    key_menu       = "HOME",
    key_panic      = "F6",
    key_car        = "R",
    key_esp        = "NONE",
    key_aim        = "NONE",
    key_aim_hold   = "RMB",
    key_aim_ue     = "RightMouseButton",
}

local function syncAimUeKey()
    local k = KEY_BY_ID[S.key_aim_hold]
    S.key_aim_ue = k and k.ue or "RightMouseButton"
end

local function curTheme() return THEMES[S.accent] or THEMES[1] end
local function curTone() return WINDOW_TONES[S.wintone] or WINDOW_TONES[1] end

local function accent(a)
    if S.ui_rgb == 1 then
        local t = clockNow() or 0
        local spd = clamp((S.ui_rgb_s or 18) / 100.0, 0.05, 1.0)
        return hsvToLinear((t * spd) % 1.0, 0.78, 1.0, a)
    end
    return rgb(curTheme().activeHex, a)
end

local function buildThemePacket()
    local acc = accent(1.0)
    local tone = curTone()
    local winBase = rgb(tone.win, 1.0)
    return {
        accent    = acc,
        bright    = mixColor(acc, rgb(C.white, 1.0), 0.36, 1.0),
        occluded  = mixColor(acc, winBase, 0.56, 0.92),
        hudBg     = rgb(tone.side, 0.84),
        hudBorder = withAlpha(acc, 0.44),
    }
end

local function glowMul() return clamp(S.glow / 100, 0, 1) end

local MOD_DIR = (function()
    local srcPath = debug.getinfo(1, "S").source or ""
    return srcPath:match("^@(.*[\\/])Scripts[\\/]main%.lua$") or "Mods/Tsukiyomi/"
end)()

local function saveSettings()
    local f = io.open(MOD_DIR .. "settings.txt", "w")
    if not f then return end
    for k, v in pairs(S) do f:write(k, "=", tostring(v), "\n") end
    f:close()
end

local function loadSettings()
    local f = io.open(MOD_DIR .. "settings.txt", "r")
    if not f then syncAimUeKey(); return end
    local foundVer = nil
    for line in f:lines() do
        local k, v = line:match("^([%w_]+)=(.-)%s*$")
        if k == "cfgver" then foundVer = tonumber(v) end
        if k and S[k] ~= nil then
            if type(S[k]) == "string" then
                if v == "NONE" or KEY_BY_ID[v] then S[k] = v end
            else
                S[k] = tonumber(v) or S[k]
            end
        end
    end
    f:close()

    if foundVer ~= 12 then
        if S.esp_style == 5 then S.esp_style = 4 end
        S.esp_dist = clamp(S.esp_dist or 500, 50, 1000)
        S.cfgver = 12
        saveSettings()
    end

    S.theme_art      = clamp(math.floor(S.theme_art), 1, 6)
    S.theme_art_a    = clamp(S.theme_art_a, 10, 100)
    S.accent         = clamp(math.floor(S.accent), 1, #THEMES)
    S.wintone        = clamp(math.floor(S.wintone), 1, #WINDOW_TONES)
    S.blur           = clamp(S.blur, 0, 90)
    S.opacity        = clamp(S.opacity, 15, 95)
    S.glow           = clamp(S.glow, 0, 100)
    S.scale          = clamp(S.scale, 75, 125)
    S.ui_round       = clamp(math.floor(S.ui_round), 8, 28)
    S.ui_rgb_s       = clamp(S.ui_rgb_s, 5, 80)
    S.sheen          = (S.sheen >= 0.5) and 1 or 0
    S.anim           = (S.anim >= 0.5) and 1 or 0
    S.lang           = clamp(math.floor(S.lang), 1, 2)
    S.page           = clamp(math.floor(S.page), 1, 5)
    S.aim_preset     = clamp(math.floor(S.aim_preset), 1, 5)
    S.aim_mode       = clamp(math.floor(S.aim_mode), 1, 2)
    S.aim_act        = clamp(math.floor(S.aim_act), 1, 2)
    S.aim_part       = clamp(math.floor(S.aim_part), 1, 3)
    S.aim_prio       = clamp(math.floor(S.aim_prio), 1, 3)
    S.aim_smooth     = clamp(S.aim_smooth, 0.5, 10.0)
    S.aim_dead       = clamp(S.aim_dead, 0, 40)
    S.aim_switch_ms  = clamp(S.aim_switch_ms, 0, 400)
    S.aim_pred_ms    = clamp(S.aim_pred_ms, 0, 300)
    S.aim_hitbox_scale = clamp(S.aim_hitbox_scale, 1.0, 4.0)
    S.esp_preset     = clamp(math.floor(S.esp_preset), 1, 3)
    S.esp_style      = clamp(math.floor(S.esp_style), 1, 4)
    S.esp_thick      = clamp(S.esp_thick, 1.0, 3.5)
    S.esp_corner_len = clamp(math.floor(S.esp_corner_len), 14, 42)
    S.esp_round      = clamp(math.floor(S.esp_round), 2, 18)
    S.esp_glow_str   = clamp(S.esp_glow_str, 10, 100)
    S.esp_glow_rad   = clamp(S.esp_glow_rad, 6, 22)
    S.esp_fill_a     = clamp(S.esp_fill_a, 0, 35)
    S.esp_tag_style  = clamp(math.floor(S.esp_tag_style), 1, 2)
    S.esp_font       = clamp(S.esp_font, 8.0, 15.0)
    S.esp_bar_pos    = clamp(math.floor(S.esp_bar_pos), 1, 2)
    S.esp_bar_w      = clamp(S.esp_bar_w, 2, 6)
    S.esp_hp_col     = clamp(math.floor(S.esp_hp_col), 1, 2)
    S.esp_arrow_rad  = clamp(S.esp_arrow_rad, 90, 340)
    S.esp_dist       = clamp(S.esp_dist, 50, 1000)
    S.fov_hip        = clamp(S.fov_hip, 60, 600)
    S.fov_ads        = clamp(S.fov_ads, 20, 400)
    S.fov_alpha      = clamp(S.fov_alpha, 10, 100)
    S.fov_thick      = clamp(S.fov_thick, 1.0, 3.5)
    S.fov_off_x      = clamp(S.fov_off_x, -300, 300)
    S.fov_off_y      = clamp(S.fov_off_y, -300, 300)
    S.wm_pos         = clamp(math.floor(S.wm_pos), 1, 2)
    if not KEY_BY_ID[S.key_menu] then S.key_menu = "HOME" end
    if not KEY_BY_ID[S.key_aim_hold] then S.key_aim_hold = "RMB" end
    syncAimUeKey()
    S.cfgver = 12
end

------------------------------------------------------------------------
-- Локализация (RU / EN)
------------------------------------------------------------------------
local L = {
    {
        brand = "tsukiyomi", brandSub = "hassle · @CUMBOL_BLACTI",
        footer = "@CUMBOL_BLACTI",
        p1 = "Аимбот",    p1s = "Пресеты, наведение, отдача и круг FOV",
        p2 = "Визуалы",   p2s = "ESP, мягкое свечение, маркер цели и HUD",
        p3 = "Транспорт", p3s = "Починка до 1000 HP и отдельный переворот авто",
        p4 = "Клавиши",   p4s = "Назначение хоткеев",
        p5 = "Стиль",     p5s = "Темы, цвета всего чита и конфиг",

        aimPresetSec = "Аимбот и пресеты",
        aimOnTitle = "Включить аимбот",
        aimPanicTitle = "Аим работает при скрытии",
        aimPresetLbl = "Быстрый пресет",
        apre1 = "Легит", apre2 = "Плавный", apre3 = "Липкий", apre4 = "Рейдж", apre5 = "Сайлент",
        aimModeLbl = "Режим",
        amode1 = "Камера", amode2 = "Silent",
        aimHumanTitle = "Гуманизация",
        aimFlickTitle = "Silent Micro-Flick по ЛКМ",
        aimWallTitle = "Wallshot",

        aimTargetSec = "Наведение и оружие",
        aimActLbl = "Активация", aa1 = "Удержание", aa2 = "Всегда",
        aimHoldKeyLbl = "Клавиша аима",
        aimPartLbl = "Кость", ap1 = "Голова", ap2 = "Грудь", ap3 = "Таз",
        aimPrioLbl = "Приоритет", apr1 = "К прицелу", apr2 = "Ближайший", apr3 = "Слабый HP",
        aimVisTitle = "Только видимые",
        aimSmooth = "Плавность",
        aimDead = "Мёртвая зона",
        aimSwitchMs = "Задержка смены цели",
        aimPredTitle = "Упреждение (Prediction)",
        aimPredMs = "Время упреждения",
        aimHitboxTitle = "Хитбокс цели больше",
        aimHitboxScale = "Размер хитбокса",
        wepNoRecTitle = "No Recoil",
        wepNoSprTitle = "No Spread",

        fovSec = "Круг FOV",
        fovDrawTitle = "Показывать круг FOV",
        fovHipInfTitle = "Только в прицеле",
        fovAds = "Радиус в прицеле",
        fovHip = "Радиус от бедра",
        fovAlpha = "Прозрачность",
        fovThick = "Толщина",
        fovAutoXhTitle = "Авто-центр прицела",
        fovOffX = "Смещение X",
        fovOffY = "Смещение Y",
        fovResetOff = "Сбросить центр",

        espMainSec = "ESP и бокс",
        espOnTitle = "Включить ESP",
        espPreLbl = "Быстрый пресет",
        epre1 = "Чистый", epre2 = "Минимал", epre3 = "Полный",
        espStyleLbl = "Стиль бокса", es1 = "Углы", es2 = "Рамка", es3 = "Неон", es4 = "Выкл",
        espThick = "Толщина линий",
        espCornerLen = "Длина углов",
        espRound = "Скругление (Неон)",
        espVisTitle = "Оттенок за стеной",

        espGlowSec = "Мягкое освещение (Glow)",
        espGlowTitle = "Мягкое свечение и подсветка",
        espGlowStr = "Сила свечения",
        espGlowRad = "Радиус свечения",
        espFillA = "Внутренняя заливка",
        espPulseTitle = "Пульсация",

        espInfoSec = "Информация и HUD",
        espTagStyleLbl = "Стиль подписи", et1 = "Текст", et2 = "Плашка",
        espFont = "Размер шрифта",
        espNameTitle = "Ники игроков",
        espIdTitle = "Серверный ID",
        espBarsTitle = "Полосы HP и брони",
        espBarPosLbl = "Позиция полос", eb1 = "Слева", eb2 = "Снизу",
        espBarW = "Ширина полосы",
        espHpColLbl = "Цвет HP", eh1 = "По HP", eh2 = "Тема",
        espInfoTitle = "Дистанция (метры)",
        espDist = "Дальность ESP",
        espArrowsTitle = "Стрелки за экраном",
        espArrowRad = "Радиус стрелок",
        espTargetTitle = "Анимированный маркер цели",
        aimLineTitle = "Линия к цели",
        espLinesTitle = "Линии к игрокам",
        wmTitle = "Панель HUD (FPS и модули)",
        wp1 = "Слева", wp2 = "Справа",

        vehSec = "Транспорт",
        vehRepairBtn = "Починить авто (1000 HP)",
        vehFlipBtn = "Перевернуть авто",
        vehKeyInline = "Хоткей починки авто (1000 HP + кузов)",
        vehStatusOff = "1000 HP хелпер выключен -> запусти Tools\\StartVehHelper.bat",
        vehStatusWaiting = "Хелпер запущен · подключение к HassleOnline...",
        vehStatusStale = "Найден старый хелпер -> запусти Tools\\StartVehHelper.bat заново",
        vehStatusDenied = "Нет доступа к памяти -> запусти StartVehHelper.bat от Администратора",
        vehStatusNeedScan = "Другой билд игры -> ",
        vehStatusReady = "1000 HP готов (в памяти: ",

        keysSec = "Клик -> любая клавиша · Backspace -> выкл · Esc -> отмена",
        kmMenu = "Открыть / закрыть меню",
        kmPanic = "Скрыть визуалы",
        kmCar = "Починить авто (1000 HP + кузов)",
        kmEsp = "Быстрый тумблер ESP",
        kmAim = "Быстрый тумблер Аимбота",
        kmAimHold = "Удержание Аимбота",
        keysResetBtn = "Сбросить клавиши",
        keyListen = "[ ... ]",
        keyOff = "ВЫКЛ",

        presets = "Темы (применяются ко всему читу)",
        pr1 = "Tsukiyomi", pr2 = "Cyber", pr3 = "Sakura", pr4 = "Gold", pr5 = "Emerald", pr6 = "Frost",
        artOnTitle = "Фоновый арт меню",
        artAlphaSl = "Яркость арта",
        toneLbl = "Оттенок окна", wt1 = "Тёмный", wt2 = "Графит", wt3 = "Ночь", wt4 = "Бордо",
        accent = "Акцент",
        a1 = "Кровь", a2 = "Кристалл", a3 = "Аметист", a4 = "Сапфир",
        a5 = "Изумруд", a6 = "Янтарь", a7 = "Циан", a8 = "Роза",
        rgbTitle = "RGB-перелив",
        rgbSpd = "Скорость RGB",
        optics = "Стекло и конфиг",
        blur = "Размытие", opacity = "Плотность", glow = "Грани", scale = "Масштаб", uiRound = "Скругление",
        animTitle = "Плавные анимации", sheenTitle = "Блик стекла",
        left = "Слева", center = "По центру", right = "Справа",
        saveNow = "Сохранить", resetAll = "Сбросить всё", rebuildHud = "Пересобрать HUD",

        toastSaved = "Сохранено",
        toastPreset = "Тема применена",
        toastAimPreset = "Пресет аимбота применён",
        toastEspPreset = "Пресет визуалов применён",
        toastMoved = "Позиция обновлена",
        toastReset = "Сброшено",
        toastFovReset = "Центр сброшен",
        toastRebuilt = "HUD пересобран",
        toastVehFixed = "Кузов починен (запусти StartVehHelper.bat для 1000 HP)",
        toastVehNeedScan = "Кузов починен · перезапусти Tools\\StartVehHelper.bat",
        toastVehNoHelper = "Сначала запусти Tools\\StartVehHelper.bat",
        toastVehFlipped = "Авто перевёрнуто",
        toastVehNone = "Транспорт не найден",
        toastKeyBound = "Клавиша назначена",
        toastKeyReset = "Клавиши сброшены",
    },
    {
        brand = "tsukiyomi", brandSub = "hassle · @CUMBOL_BLACTI",
        footer = "@CUMBOL_BLACTI",
        p1 = "Aimbot",   p1s = "Presets, targeting, recoil & FOV ring",
        p2 = "Visuals",  p2s = "ESP, soft glow, aim marker & HUD",
        p3 = "Vehicle",  p3s = "1000 HP vehicle repair & separate flip",
        p4 = "Keybinds", p4s = "Rebind hotkeys",
        p5 = "Style",    p5s = "Themes, global palette & config",

        aimPresetSec = "Aimbot & Presets",
        aimOnTitle = "Enable Aimbot",
        aimPanicTitle = "Keep Aim active while hidden",
        aimPresetLbl = "Quick preset",
        apre1 = "Legit", apre2 = "Smooth", apre3 = "Sticky", apre4 = "Rage", apre5 = "Silent",
        aimModeLbl = "Mode",
        amode1 = "Camera", amode2 = "Silent",
        aimHumanTitle = "Humanizer",
        aimFlickTitle = "Silent Micro-Flick on LMB",
        aimWallTitle = "Wallshot",

        aimTargetSec = "Targeting & Weapon",
        aimActLbl = "Activation", aa1 = "Hold key", aa2 = "Always",
        aimHoldKeyLbl = "Aim hold key",
        aimPartLbl = "Bone", ap1 = "Head", ap2 = "Chest", ap3 = "Pelvis",
        aimPrioLbl = "Priority", apr1 = "Crosshair", apr2 = "Closest", apr3 = "Lowest HP",
        aimVisTitle = "Visible only",
        aimSmooth = "Smoothness",
        aimDead = "Deadzone",
        aimSwitchMs = "Switch delay",
        aimPredTitle = "Prediction",
        aimPredMs = "Lead time",
        aimHitboxTitle = "Bigger hitbox on target",
        aimHitboxScale = "Hitbox size",
        wepNoRecTitle = "No Recoil",
        wepNoSprTitle = "No Spread",

        fovSec = "FOV Ring",
        fovDrawTitle = "Show FOV ring",
        fovHipInfTitle = "ADS / hold only",
        fovAds = "ADS radius",
        fovHip = "Hip radius",
        fovAlpha = "Opacity",
        fovThick = "Thickness",
        fovAutoXhTitle = "Auto-center crosshair",
        fovOffX = "Offset X",
        fovOffY = "Offset Y",
        fovResetOff = "Reset center",

        espMainSec = "ESP & Box",
        espOnTitle = "Enable ESP",
        espPreLbl = "Quick preset",
        epre1 = "Clean", epre2 = "Minimal", epre3 = "Full",
        espStyleLbl = "Box style", es1 = "Corners", es2 = "Frame", es3 = "Neon", es4 = "Off",
        espThick = "Line thickness",
        espCornerLen = "Corner length",
        espRound = "Rounding (Neon)",
        espVisTitle = "Dim behind walls",

        espGlowSec = "Soft Glow",
        espGlowTitle = "Soft glow & ambient fill",
        espGlowStr = "Glow strength",
        espGlowRad = "Glow radius",
        espFillA = "Inner fill",
        espPulseTitle = "Pulse",

        espInfoSec = "Info & HUD",
        espTagStyleLbl = "Label style", et1 = "Text", et2 = "Pill",
        espFont = "Font size",
        espNameTitle = "Nicknames",
        espIdTitle = "Server ID",
        espBarsTitle = "HP & Armour bars",
        espBarPosLbl = "Bar side", eb1 = "Left", eb2 = "Bottom",
        espBarW = "Bar width",
        espHpColLbl = "HP color", eh1 = "Dynamic", eh2 = "Theme",
        espInfoTitle = "Distance (m)",
        espDist = "Max distance",
        espArrowsTitle = "Off-screen arrows",
        espArrowRad = "Arrow radius",
        espTargetTitle = "Animated target marker",
        aimLineTitle = "Line to target",
        espLinesTitle = "Snaplines",
        wmTitle = "HUD bar (FPS & active)",
        wp1 = "Left", wp2 = "Right",

        vehSec = "Vehicle",
        vehRepairBtn = "Repair vehicle (1000 HP)",
        vehFlipBtn = "Flip vehicle",
        vehKeyInline = "Repair hotkey (1000 HP + body)",
        vehStatusOff = "1000 HP helper off -> run Tools\\StartVehHelper.bat",
        vehStatusWaiting = "Helper running · attaching to HassleOnline...",
        vehStatusStale = "Old helper running -> re-run Tools\\StartVehHelper.bat",
        vehStatusDenied = "Access denied -> run StartVehHelper.bat as Administrator",
        vehStatusNeedScan = "Different game build -> ",
        vehStatusReady = "1000 HP ready (in memory: ",

        keysSec = "Click -> any key · Backspace -> off · Esc -> cancel",
        kmMenu = "Toggle menu",
        kmPanic = "Hide visuals",
        kmCar = "Repair vehicle (1000 HP + body)",
        kmEsp = "Quick toggle ESP",
        kmAim = "Quick toggle Aimbot",
        kmAimHold = "Aimbot hold key",
        keysResetBtn = "Reset keybinds",
        keyListen = "[ ... ]",
        keyOff = "OFF",

        presets = "Themes (applied globally)",
        pr1 = "Tsukiyomi", pr2 = "Cyber", pr3 = "Sakura", pr4 = "Gold", pr5 = "Emerald", pr6 = "Frost",
        artOnTitle = "Menu background art",
        artAlphaSl = "Art opacity",
        toneLbl = "Window tone", wt1 = "Dark", wt2 = "Graphite", wt3 = "Night", wt4 = "Wine",
        accent = "Accent",
        a1 = "Blood", a2 = "Crystal", a3 = "Amethyst", a4 = "Sapphire",
        a5 = "Emerald", a6 = "Amber", a7 = "Cyan", a8 = "Rose",
        rgbTitle = "RGB cycle",
        rgbSpd = "RGB speed",
        optics = "Glass & Config",
        blur = "Blur", opacity = "Opacity", glow = "Border glow", scale = "Scale", uiRound = "Corner radius",
        animTitle = "Smooth animations", sheenTitle = "Glass sheen",
        left = "Left", center = "Center", right = "Right",
        saveNow = "Save", resetAll = "Reset All", rebuildHud = "Rebuild HUD",

        toastSaved = "Saved",
        toastPreset = "Theme applied",
        toastAimPreset = "Aimbot preset applied",
        toastEspPreset = "Visual preset applied",
        toastMoved = "Position updated",
        toastReset = "Reset",
        toastFovReset = "Center reset",
        toastRebuilt = "HUD rebuilt",
        toastVehFixed = "Body fixed (run StartVehHelper.bat for 1000 HP)",
        toastVehNeedScan = "Body fixed · re-run Tools\\StartVehHelper.bat",
        toastVehNoHelper = "Run Tools\\StartVehHelper.bat first",
        toastVehFlipped = "Vehicle flipped",
        toastVehNone = "No vehicle nearby",
        toastKeyBound = "Key bound",
        toastKeyReset = "Keybinds reset",
    },
}
local function tr(key) return L[S.lang][key] or key end

------------------------------------------------------------------------
-- Геометрия макета
------------------------------------------------------------------------
local W, H = 940, 600
local WIN_PAD = 14
local SIDE_W = 228
local SIDE_IN_PAD = 14
local NAV_W = SIDE_W - SIDE_IN_PAD * 2
local NAV_H, NAV_GAP = 42, 6
local NAV_STRIDE = NAV_H + NAV_GAP

local CONTENT_W = W - WIN_PAD * 2 - SIDE_W - 24 - 16
local CARD_W = 604
local CARD_PAD_X, CARD_PAD_Y = 20, 18
local INNER_W = CARD_W - CARD_PAD_X * 2
local SLIDER_W = INNER_W
local KNOB_BOX = 26
local KNOB_CORE = 20
local CLOSE_SZ = 34

local applyAppearance = function() end
local placeWindow = function() end
local syncAllSliders = function() end
local startLoop = function() end
local doReload = function() end
local lastReloadChk = -10.0
local setInputModeForMenu = function() end
local ensureKeyRegistered = function() end

------------------------------------------------------------------------
-- Состояние виджетов и анимаций
------------------------------------------------------------------------
local ui = { failed = false }
local texCache = {}
local textCache = setmetatable({}, { __mode = "k" })
local i18n, clickables, sliders, toggles, segments, accentHooks = {}, {}, {}, {}, {}, {}
local swatchThemeLabels = {}
local hotkeyWidgets = {}
local rebindField = nil
local rebindCooldown = 0.0
local menuOpen = false

local anim = {
    openT = 0,
    closing = false,
    pageT = 1,
    pillY = 0,
    pillVel = 0,
    dragLift = 0,
    sheenX = 0,
    sheenY = 0,
    toastT = 0,
    toastTimer = 0,
    toastVis = false,
    winTargetX = nil,
    winTargetY = nil,
    phase = 0,
}

------------------------------------------------------------------------
-- Загрузка ассетов (только используемые 23 PNG)
------------------------------------------------------------------------
local function loadAssets(pc)
    local krl = cdo("/Script/Engine.Default__KismetRenderingLibrary")
    if not krl then return end
    local names = {
        "window_lens", "window_shadow", "sidebar_lens", "card_lens",
        "recess_track", "knob_glass", "sheen_overlay",
        "esp_glow", "arrow_hud", "aim_reticle", "aim_reticle_inner",
        "theme_tsukiyomi", "theme_cyber", "theme_sakura",
        "theme_gold", "theme_emerald", "theme_frost",
        "ico_visuals", "ico_ui",
        "ico_glass", "ico_config", "ico_close", "ico_brand",
    }
    local baseDir = MOD_DIR:gsub("\\", "/")
    if baseDir:sub(-1) ~= "/" then baseDir = baseDir .. "/" end

    for _, name in ipairs(names) do
        if not valid(texCache[name]) then
            local path = baseDir .. "Assets/" .. name .. ".png"
            local f = io.open(path, "rb")
            if f then
                f:close()
                pcall(function()
                    local t = krl:ImportFileAsTexture2D(pc, path)
                    if valid(t) then texCache[name] = t end
                end)
            end
        end
    end
end

------------------------------------------------------------------------
-- UMG базовые конструкторы
------------------------------------------------------------------------
local function cls(name)
    local c = StaticFindObject("/Script/UMG." .. name)
    if not valid(c) then error("no UMG." .. name) end
    return c
end

local function new(name, outer) return StaticConstructObject(cls(name), outer) end

local function setText(tb, s)
    if textCache[tb] == s then return end
    textCache[tb] = s
    tb:SetText(FText(s))
end

local function setTextColor(tb, c)
    pcall(function() tb:SetColorAndOpacity({ SpecifiedColor = c, ColorUseRule = 0 }) end)
end

local function setVisible(w, on) pcall(function() w:SetVisibility(on and 0 or 1) end) end
local function setHitTestInvisible(w) pcall(function() w:SetVisibility(3) end) end
local function setClipBounds(w) pcall(function() w:SetClipping(1) end) end

local function label(tree, s, size, bold, color, isKey, spacing, wrap)
    local tb = new("TextBlock", tree)
    pcall(function() tb.Font.Size = size end)
    if bold then pcall(function() tb.Font.TypefaceFontName = FName("Bold") end) end
    if spacing then pcall(function() tb.Font.LetterSpacing = spacing end) end
    if wrap then pcall(function() tb:SetAutoWrapText(true) end) end
    pcall(function()
        tb:SetShadowOffset({ X = 0, Y = 1 })
        tb:SetShadowColorAndOpacity(rgb(C.black, 0.35))
    end)
    if isKey then
        i18n[#i18n + 1] = { tb, s }
        setText(tb, tr(s))
    else
        setText(tb, s)
    end
    setTextColor(tb, color or rgb(C.text))
    return tb
end

local function roundBrush(br, radius, outline, width)
    br.DrawAs = 4
    local t = br.TintColor.SpecifiedColor
    t.R, t.G, t.B, t.A = 1, 1, 1, 1
    local o = br.OutlineSettings
    local r = o.CornerRadii
    r.X, r.Y, r.Z, r.W = radius, radius, radius, radius
    o.RoundingType = 0
    if outline then
        o.Width = width or 1
        local c = o.Color.SpecifiedColor
        c.R, c.G, c.B, c.A = outline.R, outline.G, outline.B, outline.A
    else
        o.Width = 0
    end
end

local function panel(tree, color, radius, outline, pad, width)
    local b = new("Border", tree)
    if radius then pcall(roundBrush, b.Background, radius, outline, width) end
    b:SetBrushColor(color)
    if pad then
        b:SetPadding(margin(pad[1], pad[2], pad[3], pad[4]))
    else
        b:SetPadding(margin(0, 0, 0, 0))
    end
    return b
end

local function lensImage(tree, texName, sliceFrac, alpha)
    local tex = texCache[texName]
    if valid(tex) then
        local img = new("Image", tree)
        setHitTestInvisible(img)
        img:SetBrushFromTexture(tex, false)
        pcall(function()
            local br = img.Brush
            if sliceFrac and sliceFrac > 0 then
                br.DrawAs = 1
                setMarginStruct(br.Margin, sliceFrac, sliceFrac, sliceFrac, sliceFrac)
            end
        end)
        img:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = alpha or 1 })
        return img, true
    end
    local fb = panel(tree, rgb(C.white, 0), 16, rgb(C.white, 0.18 * (alpha or 1)), nil, 1)
    setHitTestInvisible(fb)
    return fb, false
end

local function spriteImage(tree, texName, w, h, color)
    local tex = texCache[texName]
    if valid(tex) then
        local img = new("Image", tree)
        setHitTestInvisible(img)
        img:SetBrushFromTexture(tex, false)
        if color then img:SetColorAndOpacity(color) end
        local sb = new("SizeBox", tree)
        sb:SetWidthOverride(w); sb:SetHeightOverride(h)
        sb:SetContent(img)
        setHitTestInvisible(sb)
        return sb, img
    end
    local fb = panel(tree, color or rgb(C.white, 0.9), math.min(w, h) * 0.5)
    setHitTestInvisible(fb)
    local sb = new("SizeBox", tree)
    sb:SetWidthOverride(w); sb:SetHeightOverride(h)
    sb:SetContent(fb)
    return sb, fb
end

local function sized(tree, child, w, h)
    local sb = new("SizeBox", tree)
    if w then sb:SetWidthOverride(w) end
    if h then sb:SetHeightOverride(h) end
    if child then sb:SetContent(child) end
    return sb
end

local function spacer(tree, w, h)
    local sp = new("Spacer", tree)
    pcall(function() sp:SetSize({ X = w, Y = h }) end)
    return sp
end

local function vgap(tree, vb, px)
    vb:AddChildToVerticalBox(sized(tree, spacer(tree, 1, px), 1, px))
end

local function centered(tree, child)
    local ov = new("Overlay", tree)
    local s = ov:AddChildToOverlay(child)
    pcall(function() s:SetHorizontalAlignment(2); s:SetVerticalAlignment(2) end)
    return ov
end

local function overlayAdd(ov, child, halign, valign, pad)
    local s = ov:AddChildToOverlay(child)
    if halign ~= nil then pcall(function() s:SetHorizontalAlignment(halign) end) end
    if valign ~= nil then pcall(function() s:SetVerticalAlignment(valign) end) end
    if pad then pcall(function() s:SetPadding(margin(pad[1], pad[2], pad[3], pad[4])) end) end
    return s
end

local function hadd(hb, w, fill, padR, valign)
    local s = hb:AddChildToHorizontalBox(w)
    pcall(function() s:SetVerticalAlignment(valign or 2) end)
    if fill then pcall(function() s:SetSize({ SizeRule = 1, Value = 1.0 }) end) end
    if padR and padR ~= 0 then pcall(function() s:SetPadding(margin(0, 0, padR, 0)) end) end
    return s
end

local function vadd(vb, w, top, bottom, fill)
    local s = vb:AddChildToVerticalBox(w)
    if (top and top ~= 0) or (bottom and bottom ~= 0) then
        pcall(function() s:SetPadding(margin(0, top or 0, 0, bottom or 0)) end)
    end
    if fill then pcall(function() s:SetSize({ SizeRule = 1, Value = 1.0 }) end) end
    return s
end

local function button(tree, radius, child)
    local btn = new("Button", tree)
    pcall(function() btn.IsFocusable = false end)
    pcall(function()
        local st = btn.WidgetStyle
        for _, n in ipairs({ "Normal", "Hovered", "Pressed", "Disabled" }) do roundBrush(st[n], radius) end
        setMarginStruct(st.NormalPadding, 0, 0, 0, 0)
        setMarginStruct(st.PressedPadding, 0, 0, 0, 0)
    end)
    btn:SetBackgroundColor(rgb(C.white, 0))
    if child then
        local slot = btn:SetContent(child)
        pcall(function()
            slot:SetPadding(margin(0, 0, 0, 0))
            slot:SetHorizontalAlignment(0)
            slot:SetVerticalAlignment(0)
        end)
    end
    return btn
end

local function clickable(btn, page, onClick, applyAnim, isActiveFn)
    local c = {
        btn = btn,
        page = page,
        onClick = onClick,
        applyAnim = applyAnim,
        isActiveFn = isActiveFn,
        hoverT = 0,
        pressT = 0,
        activeT = isActiveFn and (isActiveFn() and 1 or 0) or 0,
        dirty = true,
    }
    clickables[#clickables + 1] = c
    return c
end

local function showToast(key)
    if not valid(ui.toastText) then return end
    setText(ui.toastText, tr(key))
    anim.toastTimer = 1.6
end

------------------------------------------------------------------------
-- Компоненты UI
------------------------------------------------------------------------
local function glassCard(tree, pad)
    local ov = new("Overlay", tree)
    local p = pad or { CARD_PAD_X, CARD_PAD_Y, CARD_PAD_X, CARD_PAD_Y }

    local base = panel(tree, rgb(C.card, 0.055), 16, nil, p)
    overlayAdd(ov, base, 0, 0)

    local lens, isTex = lensImage(tree, "card_lens", 36 / 256, 0.92)
    overlayAdd(ov, lens, 0, 0, isTex and { -6, -6, -6, -6 } or { 0, 0, 0, 0 })

    local vb = new("VerticalBox", tree)
    base:SetContent(vb)

    accentHooks[#accentHooks + 1] = function()
        local g = glowMul()
        local lift = clamp(0.04 + (S.opacity - 20) * 0.0007, 0.035, 0.095)
        base:SetBrushColor(rgb(C.card, lift))
        if isTex then lens:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0.42 + 0.58 * g }) end
    end

    return sized(tree, ov, CARD_W, nil), vb
end

local function sectionHeader(tree, key, rightWidget)
    local hb = new("HorizontalBox", tree)
    hadd(hb, label(tree, key, 13, true, rgb(C.text), true, 15), true)
    if rightWidget then hadd(hb, rightWidget) end
    return hb
end

local function buildGlassCapsule(tree, w, h, fillAlpha, radius)
    local ov = new("Overlay", tree)
    setHitTestInvisible(ov)
    local fill = panel(tree, rgb(C.white, fillAlpha or 0.16), radius or 9, rgb(C.white, 0.22), nil, 1.0)
    setHitTestInvisible(fill)
    overlayAdd(ov, sized(tree, fill, w, h), 0, 0)
    return ov, fill
end

local function segmentedControl(tree, page, totalW, height, items, getIdx, onSelect)
    local padIn = 3
    local count = #items
    local segW = math.floor((totalW - padIn * 2) / count)
    local exactW = segW * count + padIn * 2
    local segH = height - padIn * 2

    local ov = new("Overlay", tree)

    local trackBase = panel(tree, rgb(C.recess, 0.42), 12, rgb(C.white, 0.09), nil, 1.0)
    overlayAdd(ov, sized(tree, trackBase, exactW, height), 1, 2)

    local cur = clamp(getIdx(), 1, count)
    local capOv, capFill = buildGlassCapsule(tree, segW, segH, 0.16, 9)
    local startX = (cur - 1) * segW
    pcall(function() capOv:SetRenderTranslation({ X = startX, Y = 0 }) end)
    overlayAdd(ov, sized(tree, capOv, segW, segH), 1, 2, { padIn, 0, 0, 0 })

    accentHooks[#accentHooks + 1] = function()
        local th = curTheme()
        local acc = accent(th.pillAlpha + 0.14)
        capFill:SetBrushColor(mixColor(rgb(C.white, 0.10), acc, (S.accent == 2 and S.ui_rgb == 0) and 0.28 or 0.78))
        pcall(function()
            local oc = capFill.Background.OutlineSettings.Color.SpecifiedColor
            local a = accent(0.55)
            oc.R, oc.G, oc.B, oc.A = a.R, a.G, a.B, 0.55
        end)
    end

    local hb = new("HorizontalBox", tree)
    overlayAdd(ov, hb, 1, 2, { padIn, 0, 0, 0 })

    for idx, it in ipairs(items) do
        local txt = label(tree, it.key, 12, true, rgb(C.text2), it.isKey ~= false)
        pcall(function() txt:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
        local btn = button(tree, 9, sized(tree, centered(tree, txt), segW, segH))
        hadd(hb, sized(tree, btn, segW, segH))

        clickable(btn, page, function()
            onSelect(idx)
        end, function(h, pr, a)
            setTextColor(txt, mixColor(rgb(C.muted), rgb(C.text), math.max(a, h * 0.7)))
            local sc = 1.0 - 0.03 * pr
            pcall(function() txt:SetRenderScale({ X = sc, Y = sc }) end)
        end, function() return getIdx() == idx end)
    end

    segments[#segments + 1] = {
        pill = capOv,
        page = page,
        segW = segW,
        count = count,
        getIdx = getIdx,
        x = startX,
        vel = 0,
    }

    return sized(tree, ov, exactW, height)
end

local function colorPickerRow(tree, page, items, getIdx, onSelect)
    local row = new("HorizontalBox", tree)
    for i = 1, #items do
        local hex = items[i].hex
        local ov = new("Overlay", tree)
        setHitTestInvisible(ov)
        local ring = panel(tree, rgb(C.white, 0), 16, rgb(C.white, 0), nil, 2.0)
        setHitTestInvisible(ring)
        local orb  = panel(tree, rgb(hex, 1.0), 11, rgb(C.white, 0.25), nil, 1.0)
        setHitTestInvisible(orb)
        overlayAdd(ov, sized(tree, ring, 32, 32), 2, 2)
        overlayAdd(ov, sized(tree, orb, 22, 22), 2, 2)

        local btn = button(tree, 16, sized(tree, ov, 32, 32))
        pcall(function() btn:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
        hadd(row, sized(tree, btn, 32, 32), false, i < #items and 6 or 0)

        clickable(btn, page, function()
            onSelect(i)
        end, function(h, pr, a)
            pcall(function()
                local oc = ring.Background.OutlineSettings.Color.SpecifiedColor
                oc.R, oc.G, oc.B, oc.A = 1, 1, 1, 0.95 * a + 0.30 * h * (1 - a)
                orb:SetBrushColor(rgb(hex, 0.84 + 0.16 * math.max(a, h)))
                local sc = 1.0 + 0.09 * h + 0.06 * a - 0.08 * pr
                btn:SetRenderScale({ X = sc, Y = sc })
            end)
        end, function() return getIdx() == i end)
    end
    return row
end

local function swatchRow(tree, page)
    local outer = new("HorizontalBox", tree)
    local row = colorPickerRow(tree, page, THEMES,
        function() return S.accent end,
        function(i)
            S.accent = i
            S.ui_rgb = 0
            for _, tg in ipairs(toggles) do tg.dirty = true end
            applyAppearance()
            saveSettings()
            showToast("toastSaved")
        end)
    hadd(outer, row, true)

    local tagBg = panel(tree, rgb(C.white, 0.08), 10, rgb(C.white, 0.16), { 12, 5, 12, 5 }, 1.0)
    local tagTxt = label(tree, tr(curTheme().key), 11.5, true, rgb(C.text))
    tagBg:SetContent(tagTxt)
    swatchThemeLabels[#swatchThemeLabels + 1] = tagTxt
    hadd(outer, tagBg)
    return outer
end

local function keyDisplayText(field)
    if rebindField == field then return tr("keyListen") end
    local id = S[field]
    if not id or id == "NONE" then return tr("keyOff") end
    local k = KEY_BY_ID[id]
    return k and k.lbl or tostring(id)
end

local function refreshAllHotkeyLabels()
    for _, hw in ipairs(hotkeyWidgets) do
        local isCap = (rebindField == hw.field)
        pcall(setText, hw.tb, keyDisplayText(hw.field))
        pcall(function()
            hw.bg:SetBrushColor(isCap and accent(0.30) or rgb(C.white, 0.07))
            local oc = hw.bg.Background.OutlineSettings.Color.SpecifiedColor
            if isCap then
                local a = accent(0.95)
                oc.R, oc.G, oc.B, oc.A = a.R, a.G, a.B, 0.95
            else
                oc.R, oc.G, oc.B, oc.A = 1, 1, 1, 0.16
            end
        end)
    end
end

local function hotkeyRow(tree, page, titleKey, field)
    local hb = new("HorizontalBox", tree)
    hadd(hb, label(tree, titleKey, 12.5, false, rgb(C.text2), true), true, 14)

    local capBg = panel(tree, rgb(C.white, 0.07), 8, rgb(C.white, 0.16), { 10, 4, 10, 4 }, 1.2)
    setHitTestInvisible(capBg)
    local capTb = label(tree, keyDisplayText(field), 11, true, rgb(C.text))
    setHitTestInvisible(capTb)
    capBg:SetContent(centered(tree, capTb))

    local btn = button(tree, 8, sized(tree, capBg, 96, 28))
    hadd(hb, sized(tree, btn, 96, 28))

    hotkeyWidgets[#hotkeyWidgets + 1] = { field = field, bg = capBg, tb = capTb }

    clickable(btn, page, function()
        if rebindField == field then
            rebindField = nil
            setInputModeForMenu(false)
        else
            rebindField = field
            rebindCooldown = (clockNow() or 0.0) + 0.22
            setInputModeForMenu(true)
        end
        refreshAllHotkeyLabels()
    end, function(h, pr)
        if rebindField ~= field then
            capBg:SetBrushColor(mixColor(rgb(C.white, 0.07), rgb(C.white, 0.14), h))
        end
        local sc = 1.0 - 0.04 * pr
        pcall(function() btn:SetRenderScale({ X = sc, Y = sc }) end)
    end)

    local wrap = panel(tree, rgb(C.white, 0), 8, nil, { 4, 3, 4, 3 })
    wrap:SetContent(hb)
    return wrap
end

local function toggleRow(tree, page, titleKey, getOn, setOn)
    local hb = new("HorizontalBox", tree)
    hadd(hb, label(tree, titleKey, 12.5, true, rgb(C.text), true), true, 16)

    local swW, swH = 50, 28
    local swOv = new("Overlay", tree)
    setHitTestInvisible(swOv)
    pcall(function() swOv:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)

    local track = panel(tree, rgb(C.recess, 0.45), 14)
    setHitTestInvisible(track)
    overlayAdd(swOv, sized(tree, track, swW, swH), 0, 0)

    local trackRim = lensImage(tree, "recess_track", 16 / 128, 0.75)
    overlayAdd(swOv, trackRim, 0, 0)

    local knobBox = spriteImage(tree, "knob_glass", 28, 28, rgb(C.white, 1))
    local initT = getOn() and 1 or 0
    pcall(function() knobBox:SetRenderTranslation({ X = initT * 22, Y = 0 }) end)
    overlayAdd(swOv, knobBox, 1, 2)

    hadd(hb, sized(tree, swOv, swW, swH))

    local rowWrap = panel(tree, rgb(C.white, 0), 10, nil, { 4, 4, 4, 4 })
    rowWrap:SetContent(hb)
    local btn = button(tree, 10, rowWrap)

    local item = {
        page = page,
        getOn = getOn,
        track = track,
        knob = knobBox,
        t = initT,
        dirty = true,
    }
    toggles[#toggles + 1] = item
    accentHooks[#accentHooks + 1] = function() item.dirty = true end

    clickable(btn, page, function()
        setOn(not getOn())
        item.dirty = true
    end, function(h, pr)
        rowWrap:SetBrushColor(rgb(C.white, 0.035 * h))
        local sc = 1.0 - 0.04 * pr
        pcall(function() swOv:SetRenderScale({ X = sc, Y = sc }) end)
    end)

    return btn
end

local function styleInvisibleNativeSlider(sl)
    pcall(function()
        local st = sl.WidgetStyle
        st.BarThickness = 6
        for _, n in ipairs({ "NormalBarImage", "HoveredBarImage", "DisabledBarImage" }) do
            roundBrush(st[n], 3)
            st[n].TintColor.SpecifiedColor.A = 0
        end
        for _, n in ipairs({ "NormalThumbImage", "HoveredThumbImage", "DisabledThumbImage" }) do
            roundBrush(st[n], 10)
            st[n].TintColor.SpecifiedColor.A = 0
            st[n].ImageSize.X, st[n].ImageSize.Y = KNOB_CORE, KNOB_CORE
        end
    end)
    pcall(function()
        sl:SetSliderBarColor({ R = 0, G = 0, B = 0, A = 0 })
        sl:SetSliderHandleColor({ R = 0, G = 0, B = 0, A = 0 })
    end)
end

local function sliderRow(tree, page, key, min, max, step, get, set, fmt)
    local vb = new("VerticalBox", tree)

    local top = new("HorizontalBox", tree)
    hadd(top, label(tree, key, 12.5, false, rgb(C.text2), true), true)
    local val = label(tree, "", 12.5, true, rgb(C.text))
    hadd(top, val)
    vadd(vb, top)
    vgap(tree, vb, 6)

    local ov = new("Overlay", tree)

    local groove = panel(tree, rgb(C.recess, 0.48), 3, rgb(C.white, 0.10), nil, 1)
    setHitTestInvisible(groove)
    overlayAdd(ov, sized(tree, groove, SLIDER_W, 6), 0, 2)

    local cur = get()
    local initPct = (max > min) and clamp((cur - min) / (max - min), 0, 1) or 0
    local fillBar = panel(tree, accent(0.92), 3)
    setHitTestInvisible(fillBar)
    local initFillW = math.max(6, initPct * (SLIDER_W - KNOB_CORE) + KNOB_CORE * 0.5)
    local fillBox = sized(tree, fillBar, initFillW, 6)
    setHitTestInvisible(fillBox)
    overlayAdd(ov, fillBox, 1, 2)

    local knobBox = spriteImage(tree, "knob_glass", KNOB_BOX, KNOB_BOX, rgb(C.white, 1))
    pcall(function()
        knobBox:SetRenderTransformPivot({ X = 0.5, Y = 0.5 })
        knobBox:SetRenderTranslation({ X = initPct * (SLIDER_W - KNOB_CORE) - 3, Y = 0 })
    end)
    overlayAdd(ov, knobBox, 1, 2)

    local sl = new("Slider", tree)
    styleInvisibleNativeSlider(sl)
    sl:SetMinValue(min); sl:SetMaxValue(max); sl:SetStepSize(step)
    sl:SetValue(cur)
    overlayAdd(ov, sized(tree, sl, SLIDER_W, 26), 0, 2)

    vadd(vb, sized(tree, ov, SLIDER_W, 26))

    sliders[#sliders + 1] = {
        slider = sl,
        fillBox = fillBox,
        fillBar = fillBar,
        knob = knobBox,
        get = get,
        set = set,
        label = val,
        fmt = fmt,
        page = page,
        min = min,
        max = max,
        last = cur,
        visPct = initPct,
        hoverT = 0,
    }

    accentHooks[#accentHooks + 1] = function()
        fillBar:SetBrushColor((S.accent == 2 and S.ui_rgb == 0) and rgb("E2EEFF", 0.92) or accent(0.92))
    end

    setText(val, fmt(cur))
    return vb
end

local function glassActionBtn(tree, page, key, onClick, isPrimary)
    local ov = new("Overlay", tree)
    local bg = panel(tree, rgb(C.white, isPrimary and 0.12 or 0.06), 11, rgb(C.white, 0.16), { 18, 10, 18, 10 }, 1.0)
    local txt = label(tree, key, 12.5, true, rgb(C.text), true)
    bg:SetContent(centered(tree, txt))
    overlayAdd(ov, bg, 0, 0)

    local btn = button(tree, 11, ov)
    pcall(function() btn:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)

    clickable(btn, page, onClick, function(h, pr)
        local baseCol = isPrimary
            and mixColor(rgb(C.white, 0.12), accent(0.30), S.accent == 2 and 0.25 or 0.72)
            or rgb(C.white, 0.06)
        local hovCol = isPrimary
            and mixColor(rgb(C.white, 0.20), accent(0.44), S.accent == 2 and 0.30 or 0.78)
            or rgb(C.white, 0.14)
        bg:SetBrushColor(mixColor(baseCol, hovCol, h))
        pcall(function()
            local oc = bg.Background.OutlineSettings.Color.SpecifiedColor
            local a = isPrimary and accent(0.55 + 0.35 * h) or rgb(C.white, 0.16 + 0.18 * h)
            oc.R, oc.G, oc.B, oc.A = a.R, a.G, a.B, a.A
        end)
        local sc = 1.0 + 0.015 * h - 0.03 * pr
        pcall(function() btn:SetRenderScale({ X = sc, Y = sc }) end)
    end)

    return btn
end

------------------------------------------------------------------------
-- Страницы меню
------------------------------------------------------------------------
local PAGES = {
    { key = "p1", tex = "ico_ui"      },
    { key = "p2", tex = "ico_visuals" },
    { key = "p3", tex = "ico_brand"   },
    { key = "p4", tex = "ico_config"  },
    { key = "p5", tex = "ico_glass"   },
}

local PRESETS = {
    { key = "pr1", art = "theme_tsukiyomi", accent = 1, wintone = 4, blur = 52, opacity = 74, glow = 82, ui_round = 18 },
    { key = "pr2", art = "theme_cyber",     accent = 7, wintone = 3, blur = 44, opacity = 78, glow = 88, ui_round = 12 },
    { key = "pr3", art = "theme_sakura",    accent = 8, wintone = 1, blur = 58, opacity = 62, glow = 80, ui_round = 22 },
    { key = "pr4", art = "theme_gold",      accent = 6, wintone = 2, blur = 36, opacity = 84, glow = 76, ui_round = 14 },
    { key = "pr5", art = "theme_emerald",   accent = 5, wintone = 1, blur = 46, opacity = 74, glow = 84, ui_round = 16 },
    { key = "pr6", art = "theme_frost",     accent = 2, wintone = 1, blur = 68, opacity = 36, glow = 92, ui_round = 24 },
}

local AIM_PRESETS = {
    -- ladder: legit (safest) -> rage, plus silent. Each preset fully configures the aim.
    { key = "apre1", mode = 1, human = 1, smooth = 8.0, dead = 12, fov = 65,  sw = 220, vis = 1, act = 1, flick = 0, wall = 0, part = 2, prio = 1, pred = 1, pred_ms = 55 },
    { key = "apre2", mode = 1, human = 1, smooth = 5.0, dead = 8,  fov = 100, sw = 140, vis = 1, act = 1, flick = 0, wall = 0, part = 1, prio = 1, pred = 1, pred_ms = 75 },
    { key = "apre3", mode = 1, human = 0, smooth = 2.2, dead = 3,  fov = 150, sw = 60,  vis = 1, act = 1, flick = 0, wall = 0, part = 1, prio = 1, pred = 1, pred_ms = 90 },
    { key = "apre4", mode = 1, human = 0, smooth = 0.5, dead = 0,  fov = 360, sw = 0,   vis = 0, act = 2, flick = 0, wall = 1, part = 1, prio = 2, pred = 1, pred_ms = 110 },
    { key = "apre5", mode = 2, human = 0, smooth = 1.5, dead = 0,  fov = 140, sw = 0,   vis = 0, act = 1, flick = 1, wall = 0, part = 1, prio = 1, pred = 1, pred_ms = 100 },
}

local ESP_PRESETS = {
    { key = "epre1", style = 1, glow = 1, gStr = 65, gRad = 12, pulse = 1, fill = 7,  bars = 1, name = 1, id = 1, info = 1, arrows = 1, target = 1, lines = 0, tag = 1 },
    { key = "epre2", style = 1, glow = 0, gStr = 40, gRad = 10, pulse = 0, fill = 0,  bars = 1, name = 1, id = 0, info = 1, arrows = 0, target = 1, lines = 0, tag = 1 },
    { key = "epre3", style = 3, glow = 1, gStr = 85, gRad = 15, pulse = 1, fill = 12, bars = 1, name = 1, id = 1, info = 1, arrows = 1, target = 1, lines = 1, tag = 2 },
}

local function makeDivider(tree)
    local div = panel(tree, rgb(C.white, 0.07), 0)
    setHitTestInvisible(div)
    return sized(tree, div, nil, 1)
end

-- TAB 1: АИМБОТ + КРУГ FOV
local function buildAimbot(tree, vb, page)
    local c1, v1 = glassCard(tree)
    vadd(v1, sectionHeader(tree, "aimPresetSec"))
    vgap(tree, v1, 8)
    vadd(v1, toggleRow(tree, page, "aimOnTitle",
        function() return S.aim_on == 1 end,
        function(on) S.aim_on = on and 1 or 0; saveSettings(); startLoop() end))
    vgap(tree, v1, 4)
    vadd(v1, toggleRow(tree, page, "aimPanicTitle",
        function() return S.aim_on_panic == 1 end,
        function(on) S.aim_on_panic = on and 1 or 0; saveSettings() end))
    vgap(tree, v1, 10)
    vadd(v1, label(tree, "aimPresetLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v1, 6)
    vadd(v1, segmentedControl(tree, page, INNER_W, 34, AIM_PRESETS,
        function() return S.aim_preset end,
        function(idx)
            local p = AIM_PRESETS[idx]
            S.aim_preset = idx
            S.aim_mode = p.mode; S.aim_human = p.human; S.aim_smooth = p.smooth
            S.aim_dead = p.dead; S.fov_ads = p.fov; S.aim_switch_ms = p.sw
            S.aim_vis = p.vis; S.aim_act = p.act; S.aim_silent_flick = p.flick; S.aim_wallshot = p.wall
            S.aim_part = p.part; S.aim_prio = p.prio; S.aim_pred = p.pred; S.aim_pred_ms = p.pred_ms
            CheatCore.applyWeaponMods(S)
            syncAllSliders()
            for _, tg in ipairs(toggles) do tg.dirty = true end
            saveSettings(); showToast("toastAimPreset")
        end))
    vgap(tree, v1, 10)
    vadd(v1, label(tree, "aimModeLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v1, 6)
    vadd(v1, segmentedControl(tree, page, INNER_W, 32,
        { { key = "amode1" }, { key = "amode2" } },
        function() return S.aim_mode end,
        function(idx) S.aim_mode = idx; saveSettings() end))
    vgap(tree, v1, 8)
    vadd(v1, toggleRow(tree, page, "aimHumanTitle",
        function() return S.aim_human == 1 end,
        function(on) S.aim_human = on and 1 or 0; saveSettings() end))
    vgap(tree, v1, 4)
    vadd(v1, toggleRow(tree, page, "aimFlickTitle",
        function() return S.aim_silent_flick == 1 end,
        function(on) S.aim_silent_flick = on and 1 or 0; saveSettings() end))
    vgap(tree, v1, 4)
    vadd(v1, toggleRow(tree, page, "aimWallTitle",
        function() return S.aim_wallshot == 1 end,
        function(on) S.aim_wallshot = on and 1 or 0; CheatCore.applyWeaponMods(S); saveSettings() end))
    vadd(vb, c1)

    vgap(tree, vb, 14)

    local c2, v2 = glassCard(tree)
    vadd(v2, sectionHeader(tree, "aimTargetSec"))
    vgap(tree, v2, 10)
    vadd(v2, label(tree, "aimActLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v2, 6)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "aa1" }, { key = "aa2" } },
        function() return S.aim_act end,
        function(idx) S.aim_act = idx; saveSettings() end))
    vgap(tree, v2, 6)
    vadd(v2, hotkeyRow(tree, page, "aimHoldKeyLbl", "key_aim_hold"))
    vgap(tree, v2, 10)
    vadd(v2, label(tree, "aimPartLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v2, 6)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "ap1" }, { key = "ap2" }, { key = "ap3" } },
        function() return S.aim_part end,
        function(idx) S.aim_part = idx; saveSettings() end))
    vgap(tree, v2, 10)
    vadd(v2, label(tree, "aimPrioLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v2, 6)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "apr1" }, { key = "apr2" }, { key = "apr3" } },
        function() return S.aim_prio end,
        function(idx) S.aim_prio = idx; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, makeDivider(tree))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "aimSmooth", 0.5, 10.0, 0.5,
        function() return S.aim_smooth end, function(v) S.aim_smooth = v end,
        function(v) return string.format("%.1f", v) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "aimDead", 0, 40, 1,
        function() return S.aim_dead end, function(v) S.aim_dead = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "aimSwitchMs", 0, 400, 20,
        function() return S.aim_switch_ms end, function(v) S.aim_switch_ms = v end,
        function(v) return string.format("%d ms", math.floor(v + 0.5)) end))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "aimVisTitle",
        function() return S.aim_vis == 1 end,
        function(on) S.aim_vis = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "aimPredTitle",
        function() return S.aim_pred == 1 end,
        function(on) S.aim_pred = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "aimPredMs", 0, 300, 5,
        function() return S.aim_pred_ms end, function(v) S.aim_pred_ms = v end,
        function(v) return string.format("%d ms", math.floor(v + 0.5)) end))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "aimHitboxTitle",
        function() return S.aim_hitbox == 1 end,
        function(on) S.aim_hitbox = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 6)
    vadd(v2, sliderRow(tree, page, "aimHitboxScale", 1.0, 4.0, 0.1,
        function() return S.aim_hitbox_scale end, function(v) S.aim_hitbox_scale = v end,
        function(v) return string.format("x%.1f", v) end))
    vgap(tree, v2, 8)
    vadd(v2, makeDivider(tree))
    vgap(tree, v2, 6)
    vadd(v2, toggleRow(tree, page, "wepNoRecTitle",
        function() return S.wep_norecoil == 1 end,
        function(on) S.wep_norecoil = on and 1 or 0; saveSettings(); startLoop() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "wepNoSprTitle",
        function() return S.wep_nospread == 1 end,
        function(on) S.wep_nospread = on and 1 or 0; CheatCore.applyWeaponMods(S); saveSettings(); startLoop() end))
    vadd(vb, c2)

    vgap(tree, vb, 14)

    local c3, v3 = glassCard(tree)
    vadd(v3, sectionHeader(tree, "fovSec"))
    vgap(tree, v3, 8)
    vadd(v3, toggleRow(tree, page, "fovDrawTitle",
        function() return S.fov_draw == 1 end,
        function(on) S.fov_draw = on and 1 or 0; saveSettings(); startLoop() end))
    vgap(tree, v3, 4)
    vadd(v3, toggleRow(tree, page, "fovHipInfTitle",
        function() return S.fov_hip_inf == 1 end,
        function(on) S.fov_hip_inf = on and 1 or 0; saveSettings() end))
    vgap(tree, v3, 10)
    vadd(v3, sliderRow(tree, page, "fovAds", 20, 400, 5,
        function() return S.fov_ads end, function(v) S.fov_ads = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v3, 10)
    vadd(v3, sliderRow(tree, page, "fovHip", 60, 600, 5,
        function() return S.fov_hip end, function(v) S.fov_hip = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v3, 10)
    vadd(v3, sliderRow(tree, page, "fovAlpha", 10, 100, 2,
        function() return S.fov_alpha end, function(v) S.fov_alpha = v end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, v3, 10)
    vadd(v3, sliderRow(tree, page, "fovThick", 1.0, 3.5, 0.2,
        function() return S.fov_thick end, function(v) S.fov_thick = v end,
        function(v) return string.format("%.1f px", v) end))
    vgap(tree, v3, 8)
    vadd(v3, makeDivider(tree))
    vgap(tree, v3, 8)
    vadd(v3, toggleRow(tree, page, "fovAutoXhTitle",
        function() return S.fov_autoxh == 1 end,
        function(on) S.fov_autoxh = on and 1 or 0; saveSettings() end))
    vgap(tree, v3, 8)
    vadd(v3, sliderRow(tree, page, "fovOffX", -300, 300, 1,
        function() return S.fov_off_x end, function(v) S.fov_off_x = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v3, 8)
    vadd(v3, sliderRow(tree, page, "fovOffY", -300, 300, 1,
        function() return S.fov_off_y end, function(v) S.fov_off_y = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v3, 8)
    vadd(v3, glassActionBtn(tree, page, "fovResetOff", function()
        S.fov_off_x, S.fov_off_y = 0, 0
        syncAllSliders(); saveSettings(); showToast("toastFovReset")
    end, false))
    vadd(vb, c3)
end

-- TAB 2: ВИЗУАЛЫ
local function buildEsp(tree, vb, page)
    local c1, v1 = glassCard(tree)
    vadd(v1, sectionHeader(tree, "espMainSec"))
    vgap(tree, v1, 8)
    vadd(v1, toggleRow(tree, page, "espOnTitle",
        function() return S.esp_on == 1 end,
        function(on) S.esp_on = on and 1 or 0; saveSettings(); startLoop() end))
    vgap(tree, v1, 10)
    vadd(v1, label(tree, "espPreLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v1, 6)
    vadd(v1, segmentedControl(tree, page, INNER_W, 34, ESP_PRESETS,
        function() return S.esp_preset end,
        function(idx)
            local p = ESP_PRESETS[idx]
            S.esp_preset = idx
            S.esp_style = p.style; S.esp_glow = p.glow; S.esp_glow_str = p.gStr; S.esp_glow_rad = p.gRad
            S.esp_pulse = p.pulse; S.esp_fill_a = p.fill; S.esp_bars = p.bars
            S.esp_name = p.name; S.esp_id = p.id; S.esp_info = p.info
            S.esp_arrows = p.arrows; S.esp_target = p.target; S.esp_lines = p.lines; S.esp_tag_style = p.tag
            syncAllSliders()
            for _, tg in ipairs(toggles) do tg.dirty = true end
            saveSettings(); showToast("toastEspPreset")
        end))
    vgap(tree, v1, 10)
    vadd(v1, label(tree, "espStyleLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v1, 6)
    vadd(v1, segmentedControl(tree, page, INNER_W, 34,
        { { key = "es1" }, { key = "es2" }, { key = "es3" }, { key = "es4" } },
        function() return S.esp_style end,
        function(idx) S.esp_style = idx; saveSettings() end))
    vgap(tree, v1, 10)
    vadd(v1, sliderRow(tree, page, "espThick", 1.0, 3.5, 0.1,
        function() return S.esp_thick end, function(v) S.esp_thick = v end,
        function(v) return string.format("%.1f px", v) end))
    vgap(tree, v1, 10)
    vadd(v1, sliderRow(tree, page, "espCornerLen", 14, 42, 2,
        function() return S.esp_corner_len end, function(v) S.esp_corner_len = v end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, v1, 10)
    vadd(v1, sliderRow(tree, page, "espRound", 2, 18, 1,
        function() return S.esp_round end, function(v) S.esp_round = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v1, 8)
    vadd(v1, toggleRow(tree, page, "espVisTitle",
        function() return S.esp_vis == 1 end,
        function(on) S.esp_vis = on and 1 or 0; saveSettings() end))
    vadd(vb, c1)

    vgap(tree, vb, 14)

    local cG, vG = glassCard(tree)
    vadd(vG, sectionHeader(tree, "espGlowSec"))
    vgap(tree, vG, 8)
    vadd(vG, toggleRow(tree, page, "espGlowTitle",
        function() return S.esp_glow == 1 end,
        function(on) S.esp_glow = on and 1 or 0; saveSettings() end))
    vgap(tree, vG, 8)
    vadd(vG, sliderRow(tree, page, "espGlowStr", 10, 100, 5,
        function() return S.esp_glow_str end, function(v) S.esp_glow_str = v end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, vG, 8)
    vadd(vG, sliderRow(tree, page, "espGlowRad", 6, 22, 1,
        function() return S.esp_glow_rad end, function(v) S.esp_glow_rad = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, vG, 8)
    vadd(vG, sliderRow(tree, page, "espFillA", 0, 35, 1,
        function() return S.esp_fill_a end, function(v) S.esp_fill_a = v end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, vG, 6)
    vadd(vG, toggleRow(tree, page, "espPulseTitle",
        function() return S.esp_pulse == 1 end,
        function(on) S.esp_pulse = on and 1 or 0; saveSettings() end))
    vadd(vb, cG)

    vgap(tree, vb, 14)

    local c2, v2 = glassCard(tree)
    vadd(v2, sectionHeader(tree, "espInfoSec"))
    vgap(tree, v2, 8)
    vadd(v2, label(tree, "espTagStyleLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v2, 6)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "et1" }, { key = "et2" } },
        function() return S.esp_tag_style end,
        function(idx) S.esp_tag_style = idx; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "espFont", 8.0, 15.0, 0.5,
        function() return S.esp_font end, function(v) S.esp_font = v end,
        function(v) return string.format("%.1f pt", v) end))
    vgap(tree, v2, 6)
    vadd(v2, toggleRow(tree, page, "espNameTitle",
        function() return S.esp_name == 1 end,
        function(on) S.esp_name = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "espIdTitle",
        function() return S.esp_id == 1 end,
        function(on) S.esp_id = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "espInfoTitle",
        function() return S.esp_info == 1 end,
        function(on) S.esp_info = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "espDist", 50, 1000, 10,
        function() return S.esp_dist end, function(v) S.esp_dist = v end,
        function(v) return string.format("%d m", math.floor(v + 0.5)) end))
    vgap(tree, v2, 8)
    vadd(v2, makeDivider(tree))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "espBarsTitle",
        function() return S.esp_bars == 1 end,
        function(on) S.esp_bars = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "eb1" }, { key = "eb2" } },
        function() return S.esp_bar_pos end,
        function(idx) S.esp_bar_pos = idx; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "espBarW", 2, 6, 1,
        function() return S.esp_bar_w end, function(v) S.esp_bar_w = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v2, 8)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "eh1" }, { key = "eh2" } },
        function() return S.esp_hp_col end,
        function(idx) S.esp_hp_col = idx; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, makeDivider(tree))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "espArrowsTitle",
        function() return S.esp_arrows == 1 end,
        function(on) S.esp_arrows = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, sliderRow(tree, page, "espArrowRad", 90, 340, 5,
        function() return S.esp_arrow_rad end, function(v) S.esp_arrow_rad = v end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v2, 6)
    vadd(v2, toggleRow(tree, page, "espTargetTitle",
        function() return S.esp_target == 1 end,
        function(on) S.esp_target = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "aimLineTitle",
        function() return S.aim_target_line == 1 end,
        function(on) S.aim_target_line = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "espLinesTitle",
        function() return S.esp_lines == 1 end,
        function(on) S.esp_lines = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 8)
    vadd(v2, makeDivider(tree))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "wmTitle",
        function() return S.watermark == 1 end,
        function(on) S.watermark = on and 1 or 0; saveSettings(); startLoop() end))
    vgap(tree, v2, 6)
    vadd(v2, segmentedControl(tree, page, INNER_W, 32,
        { { key = "wp1" }, { key = "wp2" } },
        function() return S.wm_pos end,
        function(idx) S.wm_pos = idx; saveSettings() end))
    vadd(vb, c2)
end

-- TAB 3: ТРАНСПОРТ (кнопка починки 1000 HP + отдельная кнопка переворота + хоткей починки)
local function buildVehicle(tree, vb, page)
    local c1, v1 = glassCard(tree)
    vadd(v1, sectionHeader(tree, "vehSec"))
    vgap(tree, v1, 8)

    local stBg = panel(tree, rgb(C.recess, 0.45), 10, rgb(C.white, 0.12), { 12, 8, 12, 8 }, 1.0)
    local stTb = label(tree, tr("vehStatusOff"), 11.5, true, rgb(C.text2), false, nil, true)
    stBg:SetContent(stTb)
    ui.vehStatusTb = stTb
    ui.vehStatusBg = stBg
    vadd(v1, stBg)

    vgap(tree, v1, 12)

    local mainRow = new("HorizontalBox", tree)
    hadd(mainRow, glassActionBtn(tree, page, "vehRepairBtn", function()
        local pc = playerController()
        if not pc then return end
        local ok, mode = CheatCore.repairVehicle(pc, MOD_DIR)
        if not ok then
            showToast("toastVehNone")
            CheatCore.pushToast(tr("toastVehNone"), rgb(C.danger), 2.2)
        elseif mode == "NEED_SCAN" then
            showToast("toastVehNeedScan")
            CheatCore.pushToast(tr("toastVehNeedScan"), accent(1.0), 2.6)
        elseif mode == "VISUAL_ONLY" then
            showToast("toastVehFixed")
            CheatCore.pushToast(tr("toastVehFixed"), accent(1.0), 2.6)
        end
    end, true), true, 10)
    hadd(mainRow, glassActionBtn(tree, page, "vehFlipBtn", function()
        local pc = playerController()
        local ok = pc and CheatCore.flipVehicle(pc)
        showToast(ok and "toastVehFlipped" or "toastVehNone")
        CheatCore.pushToast(tr(ok and "toastVehFlipped" or "toastVehNone"), ok and accent(1.0) or rgb(C.danger), 2.0)
    end, false), true)
    vadd(v1, mainRow)

    vgap(tree, v1, 12)
    vadd(v1, makeDivider(tree))
    vgap(tree, v1, 8)
    vadd(v1, hotkeyRow(tree, page, "vehKeyInline", "key_car"))
    vadd(vb, c1)
end

-- TAB 4: КЛАВИШИ
local function buildKeybinds(tree, vb, page)
    local c1, v1 = glassCard(tree)
    vadd(v1, sectionHeader(tree, "keysSec"))
    vgap(tree, v1, 10)
    vadd(v1, hotkeyRow(tree, page, "kmMenu",    "key_menu"))
    vgap(tree, v1, 4)
    vadd(v1, hotkeyRow(tree, page, "kmPanic",   "key_panic"))
    vgap(tree, v1, 4)
    vadd(v1, hotkeyRow(tree, page, "kmCar",     "key_car"))
    vgap(tree, v1, 8)
    vadd(v1, makeDivider(tree))
    vgap(tree, v1, 8)
    vadd(v1, hotkeyRow(tree, page, "kmEsp",     "key_esp"))
    vgap(tree, v1, 4)
    vadd(v1, hotkeyRow(tree, page, "kmAim",     "key_aim"))
    vgap(tree, v1, 4)
    vadd(v1, hotkeyRow(tree, page, "kmAimHold", "key_aim_hold"))
    vgap(tree, v1, 14)
    vadd(v1, glassActionBtn(tree, page, "keysResetBtn", function()
        rebindField = nil
        setInputModeForMenu(false)
        S.key_menu, S.key_panic, S.key_car = "HOME", "F6", "R"
        S.key_esp, S.key_aim, S.key_aim_hold = "NONE", "NONE", "RMB"
        syncAimUeKey()
        registerBoundHotkeys()
        refreshAllHotkeyLabels(); saveSettings(); showToast("toastKeyReset")
    end, false))
    vadd(vb, c1)
end

-- TAB 5: СТИЛЬ И КОНФИГ
local posIdx = 2
local function buildAppearance(tree, vb, page)
    local c0, v0 = glassCard(tree)
    vadd(v0, sectionHeader(tree, "presets"))
    vgap(tree, v0, 10)
    vadd(v0, segmentedControl(tree, page, INNER_W, 36, PRESETS,
        function() return S.theme_art end,
        function(idx)
            local p = PRESETS[idx]
            S.theme_art = idx
            S.accent, S.wintone, S.blur, S.opacity, S.glow, S.ui_round = p.accent, p.wintone, p.blur, p.opacity, p.glow, p.ui_round
            S.ui_rgb = 0
            syncAllSliders()
            for _, tg in ipairs(toggles) do tg.dirty = true end
            applyAppearance(); saveSettings(); showToast("toastPreset")
        end))
    vgap(tree, v0, 10)
    vadd(v0, toggleRow(tree, page, "artOnTitle",
        function() return S.theme_art_on == 1 end,
        function(on) S.theme_art_on = on and 1 or 0; applyAppearance(); saveSettings() end))
    vgap(tree, v0, 8)
    vadd(v0, sliderRow(tree, page, "artAlphaSl", 10, 100, 5,
        function() return S.theme_art_a end, function(v) S.theme_art_a = v; applyAppearance() end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, v0, 10)
    vadd(v0, label(tree, "toneLbl", 11.5, true, rgb(C.muted), true))
    vgap(tree, v0, 6)
    vadd(v0, segmentedControl(tree, page, INNER_W, 32,
        { { key = "wt1" }, { key = "wt2" }, { key = "wt3" }, { key = "wt4" } },
        function() return S.wintone end,
        function(idx) S.wintone = idx; applyAppearance(); saveSettings() end))
    vgap(tree, v0, 10)
    vadd(v0, label(tree, "accent", 11.5, true, rgb(C.muted), true))
    vgap(tree, v0, 6)
    vadd(v0, swatchRow(tree, page))
    vgap(tree, v0, 8)
    vadd(v0, toggleRow(tree, page, "rgbTitle",
        function() return S.ui_rgb == 1 end,
        function(on) S.ui_rgb = on and 1 or 0; applyAppearance(); saveSettings() end))
    vgap(tree, v0, 8)
    vadd(v0, sliderRow(tree, page, "rgbSpd", 5, 80, 5,
        function() return S.ui_rgb_s end, function(v) S.ui_rgb_s = v end,
        function(v) return string.format("%.2fx", v / 20) end))
    vadd(vb, c0)

    vgap(tree, vb, 14)

    local c2, v2 = glassCard(tree)
    vadd(v2, sectionHeader(tree, "optics"))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "blur", 0, 90, 1,
        function() return S.blur end, function(v) S.blur = v; applyAppearance() end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "opacity", 15, 95, 1,
        function() return S.opacity end, function(v) S.opacity = v; applyAppearance() end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "glow", 0, 100, 1,
        function() return S.glow end, function(v) S.glow = v; applyAppearance() end,
        function(v) return string.format("%d%%", math.floor(v + 0.5)) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "scale", 75, 125, 5,
        function() return S.scale end, function(v) S.scale = v; applyAppearance() end,
        function(v) return string.format("%.2fx", v / 100) end))
    vgap(tree, v2, 10)
    vadd(v2, sliderRow(tree, page, "uiRound", 8, 28, 1,
        function() return S.ui_round end, function(v) S.ui_round = v; applyAppearance() end,
        function(v) return string.format("%d px", math.floor(v + 0.5)) end))
    vgap(tree, v2, 8)
    vadd(v2, toggleRow(tree, page, "animTitle",
        function() return S.anim == 1 end,
        function(on) S.anim = on and 1 or 0; saveSettings() end))
    vgap(tree, v2, 4)
    vadd(v2, toggleRow(tree, page, "sheenTitle",
        function() return S.sheen == 1 end,
        function(on) S.sheen = on and 1 or 0; applyAppearance(); saveSettings() end))
    vgap(tree, v2, 10)
    local posNames = { "left", "center", "right" }
    vadd(v2, segmentedControl(tree, page, INNER_W, 34,
        { { key = "left" }, { key = "center" }, { key = "right" } },
        function() return posIdx end,
        function(idx) posIdx = idx; placeWindow(posNames[idx], true); showToast("toastMoved") end))
    vgap(tree, v2, 12)
    local row = new("HorizontalBox", tree)
    hadd(row, glassActionBtn(tree, page, "saveNow", function()
        saveSettings(); showToast("toastSaved")
    end, true), false, 10)
    hadd(row, glassActionBtn(tree, page, "resetAll", function()
        rebindField = nil
        setInputModeForMenu(false)
        S.theme_art, S.theme_art_on, S.theme_art_a = 1, 1, 80
        S.accent, S.wintone, S.blur, S.opacity, S.glow, S.scale, S.ui_round = 1, 1, 48, 72, 78, 100, 18
        S.ui_rgb, S.ui_rgb_s, S.sheen, S.anim = 0, 18, 1, 1
        S.aim_on, S.aim_preset, S.aim_mode, S.aim_on_panic, S.aim_human = 0, 1, 1, 1, 1
        S.aim_hitbox, S.aim_hitbox_scale = 0, 1.6
        S.aim_silent_flick, S.aim_wallshot, S.aim_act, S.aim_part, S.aim_prio, S.aim_vis, S.aim_target_line = 0, 0, 1, 1, 1, 1, 0
        S.aim_smooth, S.aim_dead, S.aim_switch_ms, S.aim_pred, S.aim_pred_ms = 6.5, 10, 180, 1, 75
        CheatCore.resetWeaponMods(S)
        S.esp_preset, S.esp_on, S.esp_style, S.esp_thick, S.esp_corner_len, S.esp_round = 1, 1, 1, 1.6, 25, 6
        S.esp_glow, S.esp_glow_str, S.esp_glow_rad, S.esp_pulse, S.esp_fill_a = 1, 65, 12, 1, 7
        S.esp_tag_style, S.esp_font, S.esp_name, S.esp_id = 1, 10.5, 1, 1
        S.esp_bars, S.esp_bar_pos, S.esp_bar_w, S.esp_hp_col = 1, 1, 3, 1
        S.esp_info, S.esp_lines, S.esp_target, S.esp_arrows, S.esp_arrow_rad, S.esp_vis, S.esp_dist = 1, 0, 1, 1, 170, 1, 500
        S.fov_draw, S.fov_hip_inf, S.fov_hip, S.fov_ads, S.fov_alpha, S.fov_thick = 1, 1, 190, 85, 65, 1.5
        S.fov_autoxh, S.fov_off_x, S.fov_off_y, S.watermark, S.wm_pos = 1, 0, 0, 1, 1
        S.key_menu, S.key_panic, S.key_car, S.key_esp, S.key_aim, S.key_aim_hold = "HOME", "F6", "R", "NONE", "NONE", "RMB"
        syncAimUeKey()
        syncAllSliders(); refreshAllHotkeyLabels()
        for _, tg in ipairs(toggles) do tg.dirty = true end
        applyAppearance(); saveSettings(); showToast("toastReset")
    end, false), false, 10)
    hadd(row, glassActionBtn(tree, page, "rebuildHud", function()
        local pc = playerController()
        if pc then CheatCore.build(pc, texCache) end
        showToast("toastRebuilt")
    end, false))
    vadd(v2, row)
    vadd(vb, c2)
end

------------------------------------------------------------------------
-- Сайдбар
------------------------------------------------------------------------
local function buildSidebar(tree)
    local sideOv = new("Overlay", tree)

    local sideBase = panel(tree, rgb(C.side, 0.34), 20, nil, { SIDE_IN_PAD, 18, SIDE_IN_PAD, 14 })
    overlayAdd(sideOv, sideBase, 0, 0)

    local sideLens, isTex = lensImage(tree, "sidebar_lens", 44 / 256, 0.92)
    overlayAdd(sideOv, sideLens, 0, 0, isTex and { -6, -6, -6, -6 } or nil)
    ui.sideBase = sideBase
    ui.sideLens = isTex and sideLens or nil

    local svb = new("VerticalBox", tree)
    sideBase:SetContent(svb)

    local logo = new("HorizontalBox", tree)
    local badgeOv = new("Overlay", tree)
    local badgeBg = panel(tree, rgb(C.white, 0.14), 11, rgb(C.white, 0.22), nil, 1.0)
    local brandIco = spriteImage(tree, "ico_brand", 18, 18, rgb(C.white, 0.98))
    overlayAdd(badgeOv, sized(tree, badgeBg, 36, 36), 0, 0)
    overlayAdd(badgeOv, brandIco, 2, 2)
    accentHooks[#accentHooks + 1] = function()
        badgeBg:SetBrushColor(S.accent == 2 and rgb(C.white, 0.18) or accent(0.75))
    end
    hadd(logo, sized(tree, badgeOv, 36, 36), false, 12)

    local lvb = new("VerticalBox", tree)
    vadd(lvb, label(tree, "brand", 14.5, true, rgb(C.text), true))
    vgap(tree, lvb, 2)
    vadd(lvb, label(tree, "brandSub", 9.5, false, rgb(C.muted), true))
    hadd(logo, lvb, true)
    vadd(svb, logo)

    vgap(tree, svb, 20)

    local navOverlay = new("Overlay", tree)

    local pillOv, pillFill = buildGlassCapsule(tree, NAV_W, NAV_H, 0.16, 11)
    ui.navPill = pillOv
    accentHooks[#accentHooks + 1] = function()
        local th = curTheme()
        pillFill:SetBrushColor(mixColor(rgb(C.white, 0.10), accent(th.pillAlpha + 0.12), (S.accent == 2 and S.ui_rgb == 0) and 0.28 or 0.78))
        pcall(function()
            local oc = pillFill.Background.OutlineSettings.Color.SpecifiedColor
            local a = accent(0.55)
            oc.R, oc.G, oc.B, oc.A = a.R, a.G, a.B, 0.55
        end)
    end
    overlayAdd(navOverlay, sized(tree, pillOv, NAV_W, NAV_H), 1, 1)

    local navVb = new("VerticalBox", tree)
    overlayAdd(navOverlay, navVb, 0, 1)

    for i, p in ipairs(PAGES) do
        local hb = new("HorizontalBox", tree)
        local icoBox, icoImg = spriteImage(tree, p.tex, 19, 19, rgb(C.text2, 0.85))
        hadd(hb, icoBox, false, 12)
        local name = label(tree, p.key, 13, true, rgb(C.text2), true)
        hadd(hb, name, true)

        local rowPad = panel(tree, rgb(C.white, 0), 11, nil, { 14, 0, 12, 0 })
        rowPad:SetContent(hb)
        local btn = button(tree, 11, sized(tree, rowPad, NAV_W, NAV_H))
        pcall(function() btn:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)

        navVb:AddChildToVerticalBox(sized(tree, btn, NAV_W, NAV_H))
        if i < #PAGES then vgap(tree, navVb, NAV_GAP) end

        clickable(btn, 0, function()
            if S.page ~= i then
                if rebindField ~= nil then
                    rebindField = nil
                    setInputModeForMenu(false)
                    refreshAllHotkeyLabels()
                end
                S.page = i
                anim.pageT = 0
                saveSettings()
            end
        end, function(h, pr, a)
            local hoverOnly = h * (1 - a)
            rowPad:SetBrushColor(rgb(C.white, 0.055 * hoverOnly))
            local col = mixColor(rgb(C.muted, 0.88), rgb(C.white, 1), math.max(a, h * 0.75))
            pcall(function() icoImg:SetColorAndOpacity(col) end)
            setTextColor(name, mixColor(rgb(C.text2), rgb(C.text), math.max(a, h * 0.75)))
            local sc = 1.0 - 0.025 * pr
            pcall(function() btn:SetRenderScale({ X = sc, Y = sc }) end)
        end, function() return S.page == i end)
    end

    vadd(svb, navOverlay)
    vadd(svb, spacer(tree, 1, 1), 0, 0, true)

    local langItems = { { key = "RU", isKey = false }, { key = "EN", isKey = false } }
    vadd(svb, segmentedControl(tree, 0, NAV_W, 34, langItems,
        function() return S.lang end,
        function(idx) S.lang = idx; saveSettings() end))

    vgap(tree, svb, 10)

    local foot = new("HorizontalBox", tree)
    local dot = panel(tree, accent(0.95), 3)
    ui.statusDot = dot
    accentHooks[#accentHooks + 1] = function()
        dot:SetBrushColor(accent(0.95))
    end
    hadd(foot, sized(tree, dot, 6, 6), false, 8)
    hadd(foot, label(tree, "footer", 10.5, true, rgb(C.muted), true, 20), true)
    local footPad = panel(tree, rgb(C.white, 0), nil, nil, { 6, 2, 6, 2 })
    footPad:SetContent(foot)
    vadd(svb, footPad)

    return sized(tree, sideOv, SIDE_W, H - WIN_PAD * 2)
end

------------------------------------------------------------------------
-- Правая область контента
------------------------------------------------------------------------
local function buildContent(tree)
    local rootOv = new("Overlay", tree)
    local content = panel(tree, rgb(C.white, 0), nil, nil, { 24, 6, 16, 6 })
    overlayAdd(rootOv, content, 0, 0)

    local cvb = new("VerticalBox", tree)
    content:SetContent(cvb)

    local header = new("HorizontalBox", tree)
    local tvb = new("VerticalBox", tree)
    ui.title = label(tree, "", 23, true, rgb(C.text))
    ui.subtitle = label(tree, "", 12, false, rgb(C.muted))
    vadd(tvb, ui.title)
    vgap(tree, tvb, 3)
    vadd(tvb, ui.subtitle)
    ui.headerText = tvb

    ui.drag = button(tree, 10, sized(tree, tvb, CONTENT_W - CLOSE_SZ - 14, nil))
    hadd(header, ui.drag, true, 14)

    local closeOv = new("Overlay", tree)
    local closeBg = panel(tree, rgb(C.white, 0.08), CLOSE_SZ * 0.5, rgb(C.white, 0.16), nil, 1.0)
    local closeIco, closeImg = spriteImage(tree, "ico_close", 12, 12, rgb(C.text2, 0.9))
    overlayAdd(closeOv, sized(tree, closeBg, CLOSE_SZ, CLOSE_SZ), 0, 0)
    overlayAdd(closeOv, closeIco, 2, 2)

    local closeBtn = button(tree, CLOSE_SZ * 0.5, sized(tree, closeOv, CLOSE_SZ, CLOSE_SZ))
    pcall(function() closeBtn:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
    hadd(header, sized(tree, closeBtn, CLOSE_SZ, CLOSE_SZ))

    clickable(closeBtn, 0, function() ui.requestClose = true end, function(h, pr)
        closeBg:SetBrushColor(mixColor(rgb(C.white, 0.08), accent(0.55), h))
        pcall(function() closeImg:SetColorAndOpacity(mixColor(rgb(C.text2, 0.9), rgb(C.white, 1), h)) end)
        local sc = 1.0 + 0.07 * h - 0.09 * pr
        pcall(function() closeBtn:SetRenderScale({ X = sc, Y = sc }) end)
    end)

    vadd(cvb, header)
    vgap(tree, cvb, 12)

    local sep = panel(tree, rgb(C.white, 0.08), 0)
    setHitTestInvisible(sep)
    vadd(cvb, sized(tree, sep, nil, 1))
    vgap(tree, cvb, 14)

    local scroll = new("ScrollBox", tree)
    pcall(function()
        scroll:SetScrollbarThickness({ X = 3, Y = 3 })
        scroll:SetScrollBarPadding(margin(4, 4, 2, 4))
        scroll:SetAnimateWheelScrolling(true)
        scroll:SetScrollAnimationInterpolationSpeed(15.0)
        local sb = scroll.WidgetBarStyle
        for _, n in ipairs({ "NormalThumbImage", "HoveredThumbImage", "DraggedThumbImage" }) do
            roundBrush(sb[n], 1.5)
        end
        sb.NormalThumbImage.TintColor.SpecifiedColor = rgb(C.white, 0.16)
        sb.HoveredThumbImage.TintColor.SpecifiedColor = rgb(C.white, 0.34)
        sb.DraggedThumbImage.TintColor.SpecifiedColor = rgb(C.white, 0.58)
        sb.VerticalBackgroundImage.DrawAs = 0
        sb.HorizontalBackgroundImage.DrawAs = 0
    end)
    vadd(cvb, scroll, 0, 0, true)

    ui.pages = {}
    for i = 1, #PAGES do
        local pvb = new("VerticalBox", tree)
        local padWrap = panel(tree, rgb(C.white, 0), nil, nil, { 8, 8, 12, 18 })
        padWrap:SetContent(pvb)
        if i == 1 then buildAimbot(tree, pvb, i)
        elseif i == 2 then buildEsp(tree, pvb, i)
        elseif i == 3 then buildVehicle(tree, pvb, i)
        elseif i == 4 then buildKeybinds(tree, pvb, i)
        elseif i == 5 then buildAppearance(tree, pvb, i) end
        scroll:AddChild(padWrap)
        ui.pages[i] = padWrap
    end
    ui.scroll = scroll

    -- Тост скрыт через Visibility = 1 (Collapsed) пока неактивен
    local toastOv = new("Overlay", tree)
    setVisible(toastOv, false)
    local toastBg = panel(tree, rgb(C.window, 0.90), 11, rgb(C.white, 0.18), { 14, 8, 16, 8 }, 1.0)
    local thb = new("HorizontalBox", tree)
    local tdot = panel(tree, accent(1.0), 3.5)
    accentHooks[#accentHooks + 1] = function()
        tdot:SetBrushColor(accent(1.0))
        pcall(function()
            local oc = toastBg.Background.OutlineSettings.Color.SpecifiedColor
            local a = accent(0.45)
            oc.R, oc.G, oc.B, oc.A = a.R, a.G, a.B, 0.45
        end)
    end
    hadd(thb, sized(tree, tdot, 7, 7), false, 9)
    ui.toastText = label(tree, "toastSaved", 11.5, true, rgb(C.text))
    hadd(thb, ui.toastText)
    toastBg:SetContent(thb)
    overlayAdd(toastOv, toastBg, 0, 0)
    pcall(function() toastOv:SetRenderOpacity(0) end)
    ui.toast = toastOv
    anim.toastVis = false
    overlayAdd(rootOv, toastOv, 3, 3, { 0, 0, 22, 16 })

    return rootOv
end

------------------------------------------------------------------------
-- Сборка главного окна
------------------------------------------------------------------------
local function viewportSize(pc)
    local wll = cdo("/Script/UMG.Default__WidgetLayoutLibrary")
    local vw, vh = 1920, 1080
    pcall(function()
        local size = wll:GetViewportSize(pc)
        local sc = wll:GetViewportScale(pc)
        if sc and sc > 0 then vw, vh = size.X / sc, size.Y / sc end
    end)
    return vw, vh
end

local function buildUI()
    if ui.failed then return false end
    if valid(ui.widget) and valid(ui.root) then return true end
    local pc = playerController()
    if not pc then return false end

    loadAssets(pc)

    clickables, sliders, toggles, segments, accentHooks, i18n, swatchThemeLabels, hotkeyWidgets = {}, {}, {}, {}, {}, {}, {}, {}
    textCache = setmetatable({}, { __mode = "k" })

    pcall(function()
        local list = FindAllOf("UserWidget")
        if type(list) == "table" then
            for i = 1, math.min(#list, 256) do
                local uw = list[i]
                if valid(uw) then
                    local okN, fn = pcall(function() return uw:GetFullName() end)
                    if okN and type(fn) == "string" and fn:find("TsukiyomiMenu", 1, true) then
                        pcall(function() uw:SetVisibility(1); uw:RemoveFromParent() end)
                    end
                end
            end
        end
    end)

    local ok, err = pcall(function()
        local w = nil
        pcall(function() w = StaticConstructObject(cls("UserWidget"), pc, FName("TsukiyomiMenuWidget")) end)
        if not valid(w) then w = new("UserWidget", pc) end
        local tree = new("WidgetTree", w)
        w.WidgetTree = tree
        local canvas = new("CanvasPanel", tree)
        tree.RootWidget = canvas

        local animWrap = new("Overlay", tree)
        pcall(function() animWrap:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)

        local winShadow, shIsTex = lensImage(tree, "window_shadow", 64 / 256, 0.92)
        if shIsTex then overlayAdd(animWrap, winShadow, 0, 0, { -32, -32, -32, -32 }) end

        local blur = new("BackgroundBlur", tree)
        pcall(function() blur:SetCornerRadius({ X = 22, Y = 22, Z = 22, W = 22 }) end)
        pcall(function() blur:SetApplyAlphaToBlur(true) end)
        overlayAdd(animWrap, blur, 0, 0)

        local glassBase = panel(tree, rgb(C.window, 0.44), 22)
        setClipBounds(glassBase)
        blur:SetContent(glassBase)

        local shellOv = new("Overlay", tree)
        setClipBounds(shellOv)
        glassBase:SetContent(shellOv)

        local artImg = new("Image", tree)
        setHitTestInvisible(artImg)
        artImg:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0 })
        overlayAdd(shellOv, artImg, 0, 0)
        ui.themeArtImg = artImg
        ui.lastArtTex  = nil

        if valid(texCache["sheen_overlay"]) then
            local sheenImg = new("Image", tree)
            setHitTestInvisible(sheenImg)
            sheenImg:SetBrushFromTexture(texCache["sheen_overlay"], false)
            sheenImg:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0.85 })
            overlayAdd(shellOv, sheenImg, 0, 0, { -40, -40, -40, -40 })
            ui.sheenImg = sheenImg
        end

        local innerPad = panel(tree, rgb(C.white, 0), nil, nil, { WIN_PAD, WIN_PAD, WIN_PAD, WIN_PAD })
        local body = new("HorizontalBox", tree)
        innerPad:SetContent(body)
        hadd(body, buildSidebar(tree), false, 0, 0)
        hadd(body, buildContent(tree), true, 0, 0)
        overlayAdd(shellOv, innerPad, 0, 0)

        local winLens, wlIsTex = lensImage(tree, "window_lens", 40 / 256, 0.95)
        overlayAdd(animWrap, winLens, 0, 0)

        local slot = canvas:AddChildToCanvas(animWrap)
        slot:SetAutoSize(false)
        slot:SetSize({ X = W, Y = H })

        w:SetOwningPlayer(pc)
        w:AddToViewport(950)

        ui.widget  = w
        ui.root    = animWrap
        ui.blur    = blur
        ui.frame   = glassBase
        ui.winLens = wlIsTex and winLens or nil
        ui.slot    = slot
    end)
    if not ok then
        ui.failed = true
        log("menu build error: " .. tostring(err))
        return false
    end

    syncAllSliders = function()
        for _, s in ipairs(sliders) do
            local v = s.get()
            s.last = v
            local pct = (s.max > s.min) and clamp((v - s.min) / (s.max - s.min), 0, 1) or 0
            pcall(function() s.slider:SetValue(v) end)
            setText(s.label, s.fmt(v))
            if S.anim == 0 then
                s.visPct = pct
                local fw = math.max(6, pct * (SLIDER_W - KNOB_CORE) + KNOB_CORE * 0.5)
                pcall(function()
                    s.fillBox:SetWidthOverride(fw)
                    s.knob:SetRenderTranslation({ X = pct * (SLIDER_W - KNOB_CORE) - 3, Y = 0 })
                end)
            end
        end
    end

    applyAppearance = function()
        local g = glowMul()
        local winAlpha = clamp((S.opacity / 100) * 0.76, 0.16, 0.84)
        local sideAlpha = clamp((S.opacity / 100) * 0.56, 0.14, 0.72)

        local tone = curTone()
        local rnd = clamp(S.ui_round or 18, 8, 28)
        pcall(function()
            ui.blur:SetBlurStrength(S.blur * anim.openT)
            ui.blur:SetCornerRadius({ X = rnd, Y = rnd, Z = rnd, W = rnd })
        end)
        pcall(function()
            local r = ui.frame.Background.OutlineSettings.CornerRadii
            r.X, r.Y, r.Z, r.W = rnd, rnd, rnd, rnd
            ui.frame:SetBrushColor(rgb(tone.win, winAlpha))
        end)
        pcall(function()
            local sr = math.max(6, rnd - 6)
            local r = ui.sideBase.Background.OutlineSettings.CornerRadii
            r.X, r.Y, r.Z, r.W = sr, sr, sr, sr
            ui.sideBase:SetBrushColor(rgb(tone.side, sideAlpha))
        end)

        if valid(ui.winLens) then
            pcall(function() ui.winLens:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0.35 + 0.65 * g }) end)
        end
        if valid(ui.sideLens) then
            pcall(function() ui.sideLens:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0.38 + 0.62 * g }) end)
        end
        if valid(ui.themeArtImg) then
            local p = PRESETS[S.theme_art] or PRESETS[1]
            local tex = p and texCache[p.art] or nil
            if S.theme_art_on == 1 and valid(tex) then
                if ui.lastArtTex ~= p.art then
                    ui.lastArtTex = p.art
                    pcall(function() ui.themeArtImg:SetBrushFromTexture(tex, false) end)
                end
                setVisible(ui.themeArtImg, true)
                pcall(function() ui.themeArtImg:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = clamp((S.theme_art_a or 80) / 100.0, 0.05, 1.0) }) end)
            else
                setVisible(ui.themeArtImg, false)
            end
        end
        if valid(ui.sheenImg) then
            setVisible(ui.sheenImg, S.sheen == 1)
            pcall(function() ui.sheenImg:SetColorAndOpacity({ R = 1, G = 1, B = 1, A = 0.35 + 0.65 * g }) end)
        end

        for _, tb in ipairs(swatchThemeLabels) do pcall(setText, tb, tr(curTheme().key)) end
        for _, f in ipairs(accentHooks) do pcall(f) end
        for _, c in ipairs(clickables) do c.dirty = true end
    end

    placeWindow = function(where, smooth)
        local vw, vh = viewportSize(pc)
        local tx
        if where == "left" then tx = 44; posIdx = 1
        elseif where == "right" then tx = vw - W - 44; posIdx = 3
        else tx = (vw - W) / 2; posIdx = 2 end
        local ty = math.max(24, (vh - H) / 2)

        if smooth and S.anim == 1 and menuOpen then
            anim.winTargetX, anim.winTargetY = tx, ty
        else
            anim.winTargetX, anim.winTargetY = nil, nil
            S.x, S.y = tx, ty
            ui.slot:SetPosition({ X = S.x, Y = S.y })
        end
        saveSettings()
    end

    applyAppearance()
    if S.x < 0 or S.y < 0 then placeWindow("center", false) else ui.slot:SetPosition({ X = S.x, Y = S.y }) end
    anim.pillY = (S.page - 1) * NAV_STRIDE
    pcall(function() ui.navPill:SetRenderTranslation({ X = 0, Y = anim.pillY }) end)
    if not CheatCore.isAlive() then
        CheatCore.build(pc, texCache)
    end
    setVisible(ui.root, false)
    setVisible(ui.widget, false)
    log("tsukiyomi ready (@CUMBOL_BLACTI)")
    return true
end

------------------------------------------------------------------------
-- Анимации меню
------------------------------------------------------------------------
local lastLang, lastPage

local function refreshStatic()
    if lastLang ~= S.lang then
        lastLang = S.lang
        for _, e in ipairs(i18n) do pcall(setText, e[1], tr(e[2])) end
        for _, tb in ipairs(swatchThemeLabels) do pcall(setText, tb, tr(curTheme().key)) end
        refreshAllHotkeyLabels()
        lastPage = nil
    end
    if lastPage ~= S.page then
        lastPage = S.page
        for i, p in ipairs(ui.pages) do setVisible(p, i == S.page) end
        pcall(function() ui.scroll:ScrollToStart() end)
        local p = PAGES[S.page]
        setText(ui.title, tr(p.key))
        setText(ui.subtitle, tr(p.key .. "s"))
        for _, c in ipairs(clickables) do c.dirty = true end
        for _, tg in ipairs(toggles) do tg.dirty = true end
        anim.pageT = (S.anim == 1) and 0 or 1
        if anim.pageT >= 1 and valid(ui.pages[S.page]) then
            pcall(function()
                ui.pages[S.page]:SetRenderOpacity(1)
                ui.pages[S.page]:SetRenderTranslation({ X = 0, Y = 0 })
                ui.headerText:SetRenderOpacity(1)
                ui.headerText:SetRenderTranslation({ X = 0, Y = 0 })
            end)
        end
    end
end

local function onPage(page) return page == 0 or page == S.page end

local function updateButtons(dt)
    local ah = expAlpha((S.anim == 1) and 18 or 120, dt)
    local aa = expAlpha((S.anim == 1) and 16 or 120, dt)

    for _, c in ipairs(clickables) do
        if onPage(c.page) then
            local hover, pressed = false, false
            pcall(function()
                hover = c.btn:IsHovered()
                pressed = c.btn:IsPressed()
            end)
            local tH = hover and 1 or 0
            local tP = pressed and 1 or 0
            local tA = (c.isActiveFn and c.isActiveFn()) and 1 or 0

            if c.dirty or math.abs(c.hoverT - tH) > 0.004 or math.abs(c.pressT - tP) > 0.004 or math.abs(c.activeT - tA) > 0.004 then
                if S.anim == 1 then
                    c.hoverT  = lerp(c.hoverT, tH, ah)
                    c.pressT  = lerp(c.pressT, tP, math.min(1, ah * 1.5))
                    c.activeT = lerp(c.activeT, tA, aa)
                    if math.abs(c.hoverT - tH) < 0.004 then c.hoverT = tH end
                    if math.abs(c.pressT - tP) < 0.004 then c.pressT = tP end
                    if math.abs(c.activeT - tA) < 0.004 then c.activeT = tA end
                else
                    c.hoverT, c.pressT, c.activeT = tH, tP, tA
                end
                c.dirty = false
                pcall(c.applyAnim, c.hoverT, c.pressT, c.activeT)
            end
        end
    end
end

local function updateTogglesAndSegments(dt)
    local ak = expAlpha((S.anim == 1) and 18 or 120, dt)
    for _, tg in ipairs(toggles) do
        if onPage(tg.page) then
            local target = tg.getOn() and 1 or 0
            if tg.dirty or math.abs(tg.t - target) > 0.003 then
                tg.t = (S.anim == 1) and lerp(tg.t, target, ak) or target
                if math.abs(tg.t - target) < 0.003 then tg.t = target end
                tg.dirty = false
                local onCol = (S.accent == 2 and S.ui_rgb == 0) and rgb("60A5FA", 0.88) or accent(0.88)
                tg.track:SetBrushColor(mixColor(rgb(C.recess, 0.45), onCol, tg.t))
                pcall(function() tg.knob:SetRenderTranslation({ X = tg.t * 22, Y = 0 }) end)
            end
        end
    end

    for _, sg in ipairs(segments) do
        if onPage(sg.page) then
            local tx = (clamp(sg.getIdx(), 1, sg.count or 8) - 1) * sg.segW
            if math.abs(tx - sg.x) > 0.08 or math.abs(sg.vel) > 0.5 then
                if S.anim == 1 then
                    local force = (tx - sg.x) * 340
                    sg.vel = (sg.vel + force * dt) * math.exp(-26 * dt)
                    sg.x = sg.x + sg.vel * dt
                    if math.abs(tx - sg.x) < 0.1 and math.abs(sg.vel) < 0.8 then
                        sg.x, sg.vel = tx, 0
                    end
                else
                    sg.x, sg.vel = tx, 0
                end
                pcall(function() sg.pill:SetRenderTranslation({ X = sg.x, Y = 0 }) end)
            end
        end
    end
end

local function updateSliders(dt)
    local a = expAlpha((S.anim == 1) and 22 or 120, dt)
    for _, s in ipairs(sliders) do
        if s.page == S.page then
            local v, hover = nil, false
            pcall(function() v = s.slider:GetValue(); hover = s.slider:IsHovered() end)
            if v and math.abs(v - s.last) > 1e-4 then
                if hover then
                    s.last = v
                    s.set(v)
                    setText(s.label, s.fmt(v))
                else
                    pcall(function() s.slider:SetValue(s.last) end)
                end
            end

            local targetPct = (s.max > s.min) and clamp((s.last - s.min) / (s.max - s.min), 0, 1) or 0
            local tH = hover and 1 or 0
            if math.abs(s.visPct - targetPct) > 0.0005 or math.abs(s.hoverT - tH) > 0.005 then
                s.visPct = lerp(s.visPct, targetPct, a)
                s.hoverT = lerp(s.hoverT, tH, a)
                if math.abs(s.visPct - targetPct) < 0.0005 then s.visPct = targetPct end
                if math.abs(s.hoverT - tH) < 0.005 then s.hoverT = tH end
                local fw = math.max(6, s.visPct * (SLIDER_W - KNOB_CORE) + KNOB_CORE * 0.5)
                local sc = 1.0 + 0.12 * s.hoverT
                pcall(function()
                    s.fillBox:SetWidthOverride(fw)
                    s.knob:SetRenderTranslation({ X = s.visPct * (SLIDER_W - KNOB_CORE) - 3, Y = 0 })
                    s.knob:SetRenderScale({ X = sc, Y = sc })
                end)
            end
        end
    end
end

local drag
local function updateDrag(pc, dt)
    local pressed = false
    pcall(function() pressed = ui.drag:IsPressed() end)

    local wll = cdo("/Script/UMG.Default__WidgetLayoutLibrary")
    if wll then
        local m = nil
        pcall(function() m = wll:GetMousePositionOnViewport(pc) end)
        if m then
            local nx = clamp((m.X - S.x) / W, 0, 1) - 0.5
            local ny = clamp((m.Y - S.y) / H, 0, 1) - 0.5
            anim.sheenX = lerp(anim.sheenX, -nx * 24, expAlpha(6, dt))
            anim.sheenY = lerp(anim.sheenY, -ny * 18, expAlpha(6, dt))

            if pressed then
                anim.winTargetX, anim.winTargetY = nil, nil
                if not drag then
                    drag = { mx = m.X, my = m.Y, x = S.x, y = S.y }
                else
                    local x = drag.x + (m.X - drag.mx)
                    local y = drag.y + (m.Y - drag.my)
                    if x ~= S.x or y ~= S.y then
                        S.x, S.y = x, y
                        ui.slot:SetPosition({ X = x, Y = y })
                    end
                end
            elseif drag then
                drag = nil
                saveSettings()
            end
        end
    elseif drag and not pressed then
        drag = nil
        saveSettings()
    end

    if anim.winTargetX and anim.winTargetY and not drag then
        local k = expAlpha(14, dt)
        S.x = lerp(S.x, anim.winTargetX, k)
        S.y = lerp(S.y, anim.winTargetY, k)
        if math.abs(S.x - anim.winTargetX) < 0.4 and math.abs(S.y - anim.winTargetY) < 0.4 then
            S.x, S.y = anim.winTargetX, anim.winTargetY
            anim.winTargetX, anim.winTargetY = nil, nil
        end
        ui.slot:SetPosition({ X = S.x, Y = S.y })
    end

    local targetLift = drag and 1 or 0
    anim.dragLift = lerp(anim.dragLift, targetLift, expAlpha(14, dt))
end

local function updateWindowMotion(dt)
    anim.phase = anim.phase + dt

    local targetOpen = anim.closing and 0 or 1
    local openSpeed = anim.closing and 18 or 15
    if S.anim == 0 then
        anim.openT = targetOpen
    else
        anim.openT = lerp(anim.openT, targetOpen, expAlpha(openSpeed, dt))
        if math.abs(anim.openT - targetOpen) < 0.004 then anim.openT = targetOpen end
    end

    local e = easeOutCubic(anim.openT)
    local sc = (S.scale / 100) * (0.94 + 0.06 * e + 0.008 * anim.dragLift)
    local ty = (1 - e) * 14
    pcall(function()
        ui.root:SetRenderOpacity(e)
        ui.root:SetRenderScale({ X = sc, Y = sc })
        ui.root:SetRenderTranslation({ X = 0, Y = ty })
        ui.blur:SetBlurStrength(S.blur * e)
    end)

    local targetPillY = (S.page - 1) * NAV_STRIDE
    if S.anim == 1 then
        local force = (targetPillY - anim.pillY) * 340
        anim.pillVel = (anim.pillVel + force * dt) * math.exp(-26 * dt)
        anim.pillY = anim.pillY + anim.pillVel * dt
        if math.abs(targetPillY - anim.pillY) < 0.1 and math.abs(anim.pillVel) < 0.8 then
            anim.pillY, anim.pillVel = targetPillY, 0
        end
    else
        anim.pillY, anim.pillVel = targetPillY, 0
    end
    pcall(function() ui.navPill:SetRenderTranslation({ X = 0, Y = anim.pillY }) end)

    if anim.pageT < 1 then
        anim.pageT = clamp(anim.pageT + dt * 6.5, 0, 1)
        local pe = easeOutCubic(anim.pageT)
        local activePage = ui.pages[S.page]
        if valid(activePage) then
            pcall(function()
                activePage:SetRenderOpacity(pe)
                activePage:SetRenderTranslation({ X = 0, Y = (1 - pe) * 10 })
            end)
        end
        pcall(function()
            ui.headerText:SetRenderOpacity(0.45 + 0.55 * pe)
            ui.headerText:SetRenderTranslation({ X = 0, Y = (1 - pe) * 5 })
        end)
    end

    if S.sheen == 1 and valid(ui.sheenImg) then
        pcall(function() ui.sheenImg:SetRenderTranslation({ X = anim.sheenX, Y = anim.sheenY }) end)
    end

    local pulse = 0.65 + 0.35 * math.sin(anim.phase * 2.0)
    pcall(function() ui.statusDot:SetRenderOpacity(pulse) end)

    if anim.toastTimer > 0 then
        anim.toastTimer = math.max(0, anim.toastTimer - dt)
        anim.toastT = clamp(anim.toastT + dt * 9, 0, 1)
    elseif anim.toastT > 0 then
        anim.toastT = clamp(anim.toastT - dt * 6, 0, 1)
    end
    if valid(ui.toast) then
        if anim.toastT > 0.01 then
            if not anim.toastVis then
                anim.toastVis = true
                setHitTestInvisible(ui.toast)
            end
            local te = easeOutCubic(anim.toastT)
            pcall(function()
                ui.toast:SetRenderOpacity(te)
                ui.toast:SetRenderTranslation({ X = 0, Y = (1 - te) * 10 })
            end)
        elseif anim.toastVis then
            anim.toastVis = false
            setVisible(ui.toast, false)
        end
    end
end

------------------------------------------------------------------------
-- Покадровый цикл: 1:1 проекция ESP на каждом кадре
------------------------------------------------------------------------
local frameLoop = nil
local setMenu
local statTickCounter = 0

local lastTickExec = 0.0
local lastMenuExec = 0.0
local lastIdleExec = 0.0
local lastFpsRead  = 0.0
local liveFps      = 120.0
local lastWatchdog = 0.0

local function anyHudActive()
    if hideAll then
        return (S.aim_on_panic == 1) and (S.aim_on == 1 or S.wep_norecoil == 1 or S.wep_nospread == 1)
    end
    return S.esp_on == 1 or S.aim_on == 1 or S.fov_draw == 1
        or S.watermark == 1 or S.wep_norecoil == 1 or S.wep_nospread == 1
end

local function sampleRealFps(pc, now)
    if (now - lastFpsRead) < 0.45 then return end
    lastFpsRead = now
    local gs = cdo("/Script/Engine.Default__GameplayStatics")
    if not valid(gs) then return end
    local ok, wdt = pcall(function() return gs:GetWorldDeltaSeconds(pc) end)
    if ok and type(wdt) == "number" and wdt > 0.0002 and wdt < 0.5 then
        liveFps = liveFps + ((1.0 / wdt) - liveFps) * 0.25
    end
end

setInputModeForMenu = function(allowGameKeys)
    local pc = playerController()
    if not pc then return end
    local wbl = cdo("/Script/UMG.Default__WidgetBlueprintLibrary")
    pcall(function() pc.bShowMouseCursor = true end)
    if wbl then
        if allowGameKeys then
            pcall(function() wbl:SetInputMode_GameAndUIEx(pc, nil, 0, false) end)
            pcall(function() wbl:SetFocusToGameViewport() end)
        else
            pcall(function() wbl:SetInputMode_UIOnlyEx(pc, nil, 0, false) end)
        end
    end
end

local function applyCapturedKey(keyId)
    local now = clockNow() or 0.0
    if not rebindField or now < rebindCooldown then return false end

    if keyId == "ESCAPE" then
        rebindField = nil
        rebindCooldown = now + 0.25
        setInputModeForMenu(false)
        refreshAllHotkeyLabels()
        return true
    end

    if keyId == "BACKSPACE" then
        if rebindField == "key_menu" then
            S.key_menu = "HOME"
            ensureKeyRegistered("HOME")
        elseif rebindField == "key_aim_hold" then
            S.key_aim_hold = "RMB"
            syncAimUeKey()
        else
            S[rebindField] = "NONE"
        end
        rebindField = nil
        rebindCooldown = now + 0.28
        setInputModeForMenu(false)
        refreshAllHotkeyLabels()
        saveSettings()
        showToast("toastKeyBound")
        return true
    end

    if not KEY_BY_ID[keyId] then return false end
    if keyId == "LMB" and rebindField ~= "key_aim_hold" then return false end

    S[rebindField] = keyId
    if rebindField == "key_aim_hold" then
        syncAimUeKey()
    else
        ensureKeyRegistered(keyId)
    end
    rebindField = nil
    rebindCooldown = now + 0.30
    setInputModeForMenu(false)
    refreshAllHotkeyLabels()
    saveSettings()
    showToast("toastKeyBound")
    return true
end

local function pollRebindFallback(pc, now)
    if not rebindField or now < rebindCooldown then return end
    local escDown = false
    pcall(function() escDown = (pc:IsInputKeyDown({ KeyName = FName("Escape") }) == true) end)
    if escDown then applyCapturedKey("ESCAPE"); return end

    local bsDown = false
    pcall(function() bsDown = (pc:IsInputKeyDown({ KeyName = FName("BackSpace") }) == true) end)
    if bsDown then applyCapturedKey("BACKSPACE"); return end

    for _, k in ipairs(KEY_LIST) do
        if k.id ~= "LMB" or rebindField == "key_aim_hold" then
            local down = false
            pcall(function() down = (pc:IsInputKeyDown({ KeyName = FName(k.ue) }) == true) end)
            if down then
                applyCapturedKey(k.id)
                return
            end
        end
    end
end

local function frameTick(now)
    local pc = playerController()
    if not pc then return end

    if (now - lastReloadChk) >= 0.7 then
        lastReloadChk = now
        local rf = io.open(MOD_DIR .. "reload.flag", "r")
        if rf then rf:close(); os.remove(MOD_DIR .. "reload.flag"); doReload(); return end
    end

    if not valid(ui.widget) then
        if (now - lastWatchdog) >= 1.5 then
            lastWatchdog = now
            ui.failed = false
            texCache = {}
            CheatCore.destroy()
            buildUI()
            CheatCore.applyWeaponMods(S)
        end
        return
    end

    local dt = (lastTickExec > 0) and clamp(now - lastTickExec, 0.001, 0.05) or 0.008
    lastTickExec = now

    sampleRealFps(pc, now)

    if menuOpen or anim.closing then
        local mdt = now - lastMenuExec
        if mdt >= 0.011 then
            lastMenuExec = now
            mdt = clamp(mdt, 0.002, 0.05)
            if menuOpen then
                pollRebindFallback(pc, now)
                updateDrag(pc, mdt)
                refreshStatic()
                updateButtons(mdt)
                updateTogglesAndSegments(mdt)
                updateSliders(mdt)
                statTickCounter = statTickCounter + 1
                if S.ui_rgb == 1 and (statTickCounter % 3) == 0 then
                    for _, f in ipairs(accentHooks) do pcall(f) end
                    for _, tg in ipairs(toggles) do tg.dirty = true end
                end
            end
            updateWindowMotion(mdt)
            if anim.closing and anim.openT <= 0.005 then
                anim.closing = false
                setVisible(ui.root, false)
                setVisible(ui.widget, false)
            end
        end
    end

    if ui.requestClose then
        ui.requestClose = false
        setMenu(false)
    end

    if not CheatCore.isAlive() then
        CheatCore.build(pc, texCache)
    end
    local wll = cdo("/Script/UMG.Default__WidgetLayoutLibrary")
    local accNow = accent(1.0)
    local resKind, _, resMsg = CheatCore.pollVehHelperResult(MOD_DIR, accNow, now)
    if resMsg and menuOpen and valid(ui.toastText) then
        setText(ui.toastText, resMsg)
        anim.toastTimer = 2.6
    end
    if menuOpen and S.page == 3 and valid(ui.vehStatusTb) then
        local st = CheatCore.getVehHelperStatus(MOD_DIR, false)
        if not st.alive then
            setText(ui.vehStatusTb, tr("vehStatusOff"))
            setTextColor(ui.vehStatusTb, rgb(C.muted))
        elseif st.accessDenied then
            setText(ui.vehStatusTb, tr("vehStatusDenied"))
            setTextColor(ui.vehStatusTb, rgb(C.danger))
        elseif not st.attached then
            setText(ui.vehStatusTb, tr("vehStatusWaiting"))
            setTextColor(ui.vehStatusTb, accNow)
        elseif st.hpCount > 0 then
            setText(ui.vehStatusTb, tr("vehStatusReady") .. tostring(st.offsetStr) .. ")")
            setTextColor(ui.vehStatusTb, rgb(C.ok))
        elseif not st.isV6 then
            setText(ui.vehStatusTb, tr("vehStatusStale"))
            setTextColor(ui.vehStatusTb, rgb(C.danger))
        else
            setText(ui.vehStatusTb, tr("vehStatusNeedScan") .. tostring(st.offsetStr))
            setTextColor(ui.vehStatusTb, rgb(C.danger))
        end
    end
    CheatCore.tick(pc, wll, S, dt, now, menuOpen, hideAll, buildThemePacket(), liveFps)
end

startLoop = function()
    if frameLoop then return end
    lastTickExec = (clockNow() or 0.0) - 0.01
    lastMenuExec = lastTickExec
    if type(LoopInGameThreadAfterFrames) == "function" then
        frameLoop = { kind = "frames", h = LoopInGameThreadAfterFrames(1, function()
            local now = clockNow() or 0.0
            if not menuOpen and not anim.closing and not anyHudActive() then
                if (now - lastIdleExec) < 0.25 then return false end
                lastIdleExec = now
            end
            local ok, err = pcall(frameTick, now)
            if not ok then log("error: " .. tostring(err)) end
            return false
        end) }
    else
        frameLoop = { kind = "async" }
        LoopAsync(6, function()
            gameThread(function() frameTick(clockNow() or 0.0) end)
            return false
        end)
    end
end

------------------------------------------------------------------------
-- Открытие / закрытие меню
------------------------------------------------------------------------
setMenu = function(open)
    local pc = playerController()
    if not pc or not buildUI() then return end
    local wbl = cdo("/Script/UMG.Default__WidgetBlueprintLibrary")

    if open then
        menuOpen = true
        rebindField = nil
        anim.closing = false
        if anim.openT < 0.02 then anim.openT = 0.02 end
        setVisible(ui.widget, true)
        setVisible(ui.root, true)
        refreshStatic()
        refreshAllHotkeyLabels()
        for _, c in ipairs(clickables) do c.dirty = true end
        for _, tg in ipairs(toggles) do tg.dirty = true end
        setInputModeForMenu(false)
        startLoop()
    else
        menuOpen = false
        rebindField = nil
        drag = nil
        saveSettings()
        pcall(function() pc.bShowMouseCursor = false end)
        if wbl then
            pcall(function() wbl:SetInputMode_GameOnly(pc, false) end)
            pcall(function() wbl:SetFocusToGameViewport() end)
        end
        if S.anim == 1 and valid(ui.root) then
            setHitTestInvisible(ui.widget)
            anim.closing = true
            startLoop()
        else
            anim.closing = false
            anim.openT = 0
            setVisible(ui.root, false)
            setVisible(ui.widget, false)
        end
    end
end

------------------------------------------------------------------------
-- Диспетчер клавиш и ребинда
------------------------------------------------------------------------
local function dispatchKey(keyId)
    local now = clockNow() or 0.0

    if menuOpen and rebindField ~= nil then
        if now >= rebindCooldown then
            gameThread(function() applyCapturedKey(keyId) end)
        end
        return
    end

    if now < rebindCooldown then return end

    gameThread(function()
        if S.key_menu == keyId then
            setMenu(not menuOpen)
            return
        end

        if S.key_panic == keyId then
            hideAll = not hideAll
            if hideAll and menuOpen then setMenu(false) end
            if not hideAll then
                CheatCore.pushToast("HUD ON", accent(1.0), 1.5)
            end
            return
        end

        if menuOpen or hideAll then return end

        if S.key_car == keyId then
            local pc = playerController()
            if pc then
                local ok, mode = CheatCore.repairVehicle(pc, MOD_DIR)
                if not ok then
                    CheatCore.pushToast(tr("toastVehNone"), rgb(C.danger), 2.2)
                elseif mode == "NEED_SCAN" then
                    CheatCore.pushToast(tr("toastVehNeedScan"), accent(1.0), 2.6)
                elseif mode == "VISUAL_ONLY" then
                    CheatCore.pushToast(tr("toastVehFixed"), accent(1.0), 2.6)
                end
                -- Если mode == "REPAIR_SENT", тост с реальными HP ("HP: 342 -> 1000") покажет pollVehHelperResult!
            end
        end

        if S.key_esp == keyId then
            S.esp_on = (S.esp_on == 1) and 0 or 1
            saveSettings()
            for _, tg in ipairs(toggles) do tg.dirty = true end
            CheatCore.pushToast("ESP: " .. (S.esp_on == 1 and "ON" or "OFF"), S.esp_on == 1 and accent(1.0) or rgb(C.danger), 1.5)
        end

        if S.key_aim == keyId then
            S.aim_on = (S.aim_on == 1) and 0 or 1
            saveSettings()
            for _, tg in ipairs(toggles) do tg.dirty = true end
            CheatCore.pushToast("Aimbot: " .. (S.aim_on == 1 and "ON" or "OFF"), S.aim_on == 1 and accent(1.0) or rgb(C.danger), 1.5)
        end
    end)
end

local registeredKeys = {}

-- Регистрируем через UE4SS RegisterKeyBind ТОЛЬКО реально назначенные хоткеи действий
-- (НЕ вешаем глобальные хуки на RMB и остальные игровые клавиши — ничего не ломает ввод в игре!)
ensureKeyRegistered = function(keyId)
    if not keyId or keyId == "NONE" or keyId == "LMB" or registeredKeys[keyId] then return end
    local k = KEY_BY_ID[keyId]
    if not k or not Key or Key[k.bind] == nil then return end
    registeredKeys[keyId] = true
    pcall(function()
        RegisterKeyBind(Key[k.bind], function() dispatchKey(keyId) end)
    end)
end

local function registerBoundHotkeys()
    ensureKeyRegistered(S.key_menu)
    ensureKeyRegistered(S.key_panic)
    ensureKeyRegistered(S.key_car)
    ensureKeyRegistered(S.key_esp)
    ensureKeyRegistered(S.key_aim)
end

RegisterKeyBind(Key.ESCAPE, function()
    if not menuOpen then return end
    gameThread(function()
        if rebindField ~= nil then
            applyCapturedKey("ESCAPE")
        else
            setMenu(false)
        end
    end)
end)

RegisterKeyBind(Key.LEFT_MOUSE_BUTTON, function()
    if not menuOpen then return end
    gameThread(function()
        local now = clockNow() or 0.0
        local clickedAny = false
        for _, c in ipairs(clickables) do
            if onPage(c.page) then
                local hover = false
                pcall(function() hover = c.btn:IsHovered() end)
                if hover then
                    clickedAny = true
                    c.onClick()
                    for _, d in ipairs(clickables) do d.dirty = true end
                    break
                end
            end
        end
        if not clickedAny and rebindField == "key_aim_hold" and now >= rebindCooldown then
            applyCapturedKey("LMB")
        end
        refreshStatic()
        if ui.requestClose then
            ui.requestClose = false
            setMenu(false)
        end
    end)
end)

------------------------------------------------------------------------
-- Старт
------------------------------------------------------------------------
doReload = function()
    pcall(function() CheatCore.destroy() end)
    menuOpen = false
    pcall(loadSettings)
    pcall(registerBoundHotkeys)
    pcall(function() CheatCore.applyWeaponMods(S) end)
    pcall(function() CheatCore.pushToast("Reloaded", accent(1.0), 2.0) end)
    log("reloaded by /reload")
end

pcall(function()
    if type(RegisterConsoleCommandGlobalHandler) == "function" then
        RegisterConsoleCommandGlobalHandler("reload", function() gameThread(doReload); return true end)
    end
    if type(RegisterConsoleCommandHandler) == "function" then
        RegisterConsoleCommandHandler("reload", function() gameThread(doReload); return true end)
    end
end)

loadSettings()
registerBoundHotkeys()
startLoop()

log("loaded · hassle · @CUMBOL_BLACTI (menu: " .. tostring(S.key_menu) .. ", hide: " .. tostring(S.key_panic) .. ", repair: " .. tostring(S.key_car) .. ")")
