-- tsukiyomi · skin · Hassle Online · @CUMBOL_BLACTI
-- Визуальный порт меню из trytoget.lua (mimgui) в нативный UMG UE4SS.
-- mimgui/drawlist в UE4SS не исполняется, поэтому вся «обложка» собрана
-- заново на UMG-примитивах (CanvasPanel + Border + TextBlock + Image).
-- Standalone-мод: включается отдельно, рисует меню в игре без cheat_core.

local MOD = "[tsukiyomi-skin] "
local function log(m) print(MOD .. tostring(m) .. "\n") end

------------------------------------------------------------------------
-- Утилиты
------------------------------------------------------------------------
local floor, cos, sin, pi = math.floor, math.cos, math.sin, math.pi
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
local function lerp(a, b, t) return a + (b - a) * t end
local function now() return (os and os.clock and os.clock()) or 0 end
local function approach(cur, target, speed, dt)
    local t = clamp(speed * dt, 0, 1)
    return cur + (target - cur) * t
end

local function valid(o)
    if o == nil then return false end
    local ok, r = pcall(function() return o:IsValid() end)
    return ok and r == true
end

local function gameThread(fn)
    ExecuteInGameThread(function()
        local ok, err = pcall(fn)
        if not ok then log("err: " .. tostring(err)) end
    end)
end

------------------------------------------------------------------------
-- Цвет: sRGB float 0..1 -> Linear (UMG FLinearColor)
------------------------------------------------------------------------
local function sl(c)
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
end
local function lin(t, a)
    return { R = sl(t[1]), G = sl(t[2]), B = sl(t[3]), A = a == nil and (t[4] or 1.0) or a }
end
local function la(c, a) return { R = c.R, G = c.G, B = c.B, A = a } end
local function mix(c1, c2, t)
    t = clamp(t, 0, 1)
    return {
        R = c1.R + (c2.R - c1.R) * t,
        G = c1.G + (c2.G - c1.G) * t,
        B = c1.B + (c2.B - c1.B) * t,
        A = c1.A + (c2.A - c1.A) * t,
    }
end

------------------------------------------------------------------------
-- 5 тем — точные палитры из trytoget.lua
------------------------------------------------------------------------
local THEMES = {
    [0] = { name = "OBSIDIAN",
        base = { 0.035, 0.039, 0.055 }, rail = { 0.027, 0.031, 0.043 },
        card = { 0.059, 0.067, 0.090 }, ctrl = { 0.082, 0.094, 0.129 },
        hov  = { 0.110, 0.125, 0.173 }, text = { 0.949, 0.957, 0.973 },
        muted = { 0.585, 0.620, 0.700 }, border = { 1.000, 1.000, 1.000, 0.075 },
        rim  = { 1.000, 1.000, 1.000, 0.140 }, acc = { 0.370, 0.570, 1.000 } },
    [1] = { name = "LUNAR",
        base = { 0.039, 0.039, 0.043 }, rail = { 0.031, 0.031, 0.035 },
        card = { 0.067, 0.067, 0.075 }, ctrl = { 0.094, 0.094, 0.106 },
        hov  = { 0.133, 0.133, 0.153 }, text = { 0.957, 0.957, 0.965 },
        muted = { 0.610, 0.610, 0.650 }, border = { 1.000, 1.000, 1.000, 0.080 },
        rim  = { 1.000, 1.000, 1.000, 0.160 }, acc = { 0.920, 0.930, 0.960 } },
    [2] = { name = "AMBER",
        base = { 0.047, 0.047, 0.055 }, rail = { 0.035, 0.035, 0.043 },
        card = { 0.075, 0.075, 0.086 }, ctrl = { 0.106, 0.106, 0.125 },
        hov  = { 0.141, 0.141, 0.169 }, text = { 0.961, 0.953, 0.941 },
        muted = { 0.630, 0.618, 0.608 }, border = { 1.000, 0.980, 0.950, 0.075 },
        rim  = { 1.000, 0.980, 0.950, 0.140 }, acc = { 0.950, 0.660, 0.250 } },
    [3] = { name = "FROST",
        base = { 0.031, 0.047, 0.067 }, rail = { 0.024, 0.035, 0.051 },
        card = { 0.055, 0.078, 0.110 }, ctrl = { 0.078, 0.110, 0.153 },
        hov  = { 0.106, 0.149, 0.208 }, text = { 0.933, 0.961, 0.984 },
        muted = { 0.575, 0.650, 0.720 }, border = { 0.800, 0.940, 1.000, 0.085 },
        rim  = { 0.850, 0.960, 1.000, 0.150 }, acc = { 0.300, 0.780, 0.860 } },
    [4] = { name = "SAKURA",
        base = { 0.043, 0.031, 0.035 }, rail = { 0.031, 0.024, 0.027 },
        card = { 0.075, 0.055, 0.063 }, ctrl = { 0.106, 0.078, 0.090 },
        hov  = { 0.145, 0.106, 0.122 }, text = { 0.973, 0.949, 0.953 },
        muted = { 0.645, 0.570, 0.592 }, border = { 1.000, 0.880, 0.900, 0.080 },
        rim  = { 1.000, 0.900, 0.920, 0.140 }, acc = { 0.910, 0.280, 0.360 } },
}

-- Активная палитра в линейном пространстве (перестраивается при смене темы)
local C = {}
local function rebuildPalette(idx)
    local t = THEMES[idx] or THEMES[0]
    C.base   = lin(t.base, 1.0)
    C.rail   = lin(t.rail, 1.0)
    C.card   = lin(t.card, 1.0)
    C.ctrl   = lin(t.ctrl, 1.0)
    C.hov    = lin(t.hov, 1.0)
    C.text   = lin(t.text, 1.0)
    C.muted  = lin(t.muted, 1.0)
    C.border = lin(t.border, t.border[4])
    C.rim    = lin(t.rim, t.rim[4])
    C.acc    = lin(t.acc, 1.0)
    C.name   = t.name
end

local function acc(a) return la(C.acc, a) end
local function onAcc()
    -- контрастный текст на акценте (чёрный на светлых темах, белый на тёмных)
    local l = C.acc.R * 0.299 + C.acc.G * 0.587 + C.acc.B * 0.114
    return l > 0.45 and { R = 0.04, G = 0.04, B = 0.05, A = 1 } or { R = 0.97, G = 0.98, B = 1, A = 1 }
end

------------------------------------------------------------------------
-- Вкладки и группы навигации (как в trytoget)
------------------------------------------------------------------------
local TABS = {
    [0] = { "AIM",       "Наводка и фильтры" },
    [1] = { "FOV",       "Оптика и калибровка" },
    [2] = { "COMBAT",    "Баллистика и патроны" },
    [3] = { "ESP",       "Визуализация игроков" },
    [4] = { "INTERFACE", "Темы, HUD и система" },
    [5] = { "CONFIG",    "Профили и сброс" },
    [6] = { "WORLD",     "Атмосфера, авто и мир" },
}
local NAV_GROUPS = {
    { "COMBAT",  { 0, 1, 2 } },
    { "VISUALS", { 3, 6 } },
    { "SYSTEM",  { 4, 5 } },
}

-- Демо-наполнение контента (по вкладкам) — чтобы вид карточек был настоящим
local CONTENT = {
    [0] = {
        { "Наводка", true, { { "toggle", "Включить aim", true }, { "slider", "Сглаживание", 0.35 }, { "toggle", "Предсказание", true } } },
        { "Фильтры", false, { { "toggle", "Только по видимым", true }, { "slider", "Мёртвая зона", 0.12 }, { "text", "Приоритет", "расстояние" } } },
    },
    [1] = {
        { "FOV-круг", true, { { "slider", "Радиус от бедра", 0.62 }, { "slider", "Радиус ADS", 0.28 }, { "slider", "Толщина", 0.3 } } },
        { "Калибровка", false, { { "toggle", "Авто-прицел по XH", true }, { "text", "Смещение", "0 / 0" } } },
    },
    [2] = {
        { "Баллистика", true, { { "toggle", "Без отдачи", true }, { "toggle", "Без разброса", false } } },
        { "Патроны", false, { { "slider", "Скорострельность", 0.8 }, { "text", "Режим", "авто" } } },
    },
    [3] = {
        { "ESP и бокс", true, { { "toggle", "Включить ESP", true }, { "slider", "Дальность", 0.5 }, { "toggle", "Свечение", true } } },
        { "Теги", false, { { "toggle", "Имя", true }, { "toggle", "ID", true }, { "toggle", "HP-бар", true } } },
    },
    [4] = {
        { "Тема", true, { { "text", "Палитра", "OBSIDIAN" }, { "slider", "Скругление", 0.7 }, { "toggle", "RGB-акцент", false } } },
        { "HUD", false, { { "toggle", "Водяной знак", true }, { "text", "Позиция", "сверху-слева" } } },
    },
    [5] = {
        { "Профили", true, { { "text", "Текущий", "default" }, { "toggle", "Авто-сохранение", true } } },
        { "Сброс", false, { { "toggle", "Подтверждение", true } } },
    },
    [6] = {
        { "Атмосфера", true, { { "toggle", "Фикс погоды", false }, { "slider", "Время суток", 0.45 } } },
        { "Авто и мир", false, { { "toggle", "1000 HP машины", true }, { "toggle", "Перевернуть", false } } },
    },
}

------------------------------------------------------------------------
-- UMG конструкторы
------------------------------------------------------------------------
local function clsOf(n)
    local c = StaticFindObject("/Script/UMG." .. n)
    if not valid(c) then error("no UMG." .. n) end
    return c
end
local function new(n, outer) return StaticConstructObject(clsOf(n), outer) end

local function roundBrush(br, radius, outlineCol, outlineW)
    br.DrawAs = 4
    local t = br.TintColor.SpecifiedColor
    t.R, t.G, t.B, t.A = 1, 1, 1, 1
    local o = br.OutlineSettings
    local r = o.CornerRadii
    r.X, r.Y, r.Z, r.W = radius, radius, radius, radius
    o.RoundingType = 0
    if outlineCol then
        o.Width = outlineW or 1
        local c = o.Color.SpecifiedColor
        c.R, c.G, c.B, c.A = outlineCol.R, outlineCol.G, outlineCol.B, outlineCol.A
    else
        o.Width = 0
    end
end

-- прямоугольник/карточка на canvas
local function rect(tree, canvas, col, radius, x, y, w, h, z, outlineCol, outlineW)
    local b = new("Border", tree)
    pcall(roundBrush, b.Background, radius or 0, outlineCol, outlineW)
    pcall(function() b:SetBrushColor(col) end)
    pcall(function() b:SetPadding({ Left = 0, Top = 0, Right = 0, Bottom = 0 }) end)
    local slot = canvas:AddChildToCanvas(b)
    pcall(function() slot:SetAutoSize(false) end)
    pcall(function() slot:SetAlignment({ X = 0, Y = 0 }) end)
    pcall(function() slot:SetPosition({ X = x, Y = y }) end)
    pcall(function() slot:SetSize({ X = w, Y = h }) end)
    if z then pcall(function() slot:SetZOrder(z) end) end
    return b, slot
end

-- круг = Border с радиусом = d/2
local function circle(tree, canvas, col, d, x, y, z, outlineCol, outlineW)
    return rect(tree, canvas, col, d * 0.5, x, y, d, d, z, outlineCol, outlineW)
end

local function text(tree, canvas, str, size, bold, col, x, y, z)
    local tb = new("TextBlock", tree)
    pcall(function() tb.Font.Size = size end)
    if bold then pcall(function() tb.Font.TypefaceFontName = FName("Bold") end) end
    pcall(function()
        tb:SetShadowOffset({ X = 0, Y = 1 })
        tb:SetShadowColorAndOpacity({ R = 0, G = 0, B = 0, A = 0.35 })
    end)
    pcall(function() tb:SetText(FText(str)) end)
    pcall(function() tb:SetColorAndOpacity({ SpecifiedColor = col or C.text, ColorUseRule = 0 }) end)
    local slot = canvas:AddChildToCanvas(tb)
    pcall(function() slot:SetAutoSize(true) end)
    pcall(function() slot:SetAlignment({ X = 0, Y = 0 }) end)
    pcall(function() slot:SetPosition({ X = x, Y = y }) end)
    if z then pcall(function() slot:SetZOrder(z) end) end
    return tb, slot
end

local function setTxt(tb, s) pcall(function() tb:SetText(FText(s)) end) end
local function setTxtCol(tb, c) pcall(function() tb:SetColorAndOpacity({ SpecifiedColor = c, ColorUseRule = 0 }) end) end
local function setCol(b, c) pcall(function() b:SetBrushColor(c) end) end
local function setPos(slot, x, y) pcall(function() slot:SetPosition({ X = x, Y = y }) end) end
local function setVis(w, on) pcall(function() w:SetVisibility(on and 0 or 2) end) end
local function setAngle(w, deg) pcall(function() w:SetRenderTransformAngle(deg) end) end
local function setPivotC(w) pcall(function() w:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end) end

------------------------------------------------------------------------
-- Состояние
------------------------------------------------------------------------
local DESIGN_W, DESIGN_H = 740, 520
local HDR_H, SIDE_W = 46, 154
local RND = 12

local ui = { built = false }
local state = {
    open      = false,
    tab       = 0,
    theme     = 0,
    scale     = 1.0,
    wx = 0, wy = 0,
    fps       = 0,
    satAng    = 0,
    petalAng  = 0,
    navHov    = -1,
    dynSwitch = {},  -- {b, slot, knob, knobSlot, cardW, target, cur}
    navRects  = {},  -- [tab] = {x,y,w,h}  в дизайн-пикселях (уже со scale)
    closeRect = nil,
    themeRect = nil,
}

local function playerController()
    if not valid(ui.pc) then ui.pc = FindFirstOf("GamePlayerController") end
    return valid(ui.pc) and ui.pc or nil
end

local function viewport()
    local pc = playerController()
    if not pc then return 1920, 1080 end
    local wll = FindFirstOf("GameplayStatics")
    local okV, sz = pcall(function()
        local v = { X = 0, Y = 0 }
        pc:GetViewportSize(v)
        return v
    end)
    if okV and sz and sz.X and sz.X > 0 then return sz.X, sz.Y end
    return 1920, 1080
end

------------------------------------------------------------------------
-- Лунный аватар Tsukuyomi (воссоздан на UMG)
------------------------------------------------------------------------
local function buildAvatar(tree, canvas, cx, cy, size, z)
    local s = state.scale
    local d = size * s
    local x0, y0 = cx - d * 0.5, cy - d * 0.5
    local dark = { R = sl(0.035), G = sl(0.039), B = sl(0.058), A = 0.97 }

    -- фон-плашка (скруглённый квадрат)
    rect(tree, canvas, dark, d * 0.28, x0, y0, d, d, z, acc(0.52), 1 * s)
    -- мягкий акцентный диск
    circle(tree, canvas, acc(0.13), d * 0.82, cx - d * 0.41, cy - d * 0.41, z + 1)
    -- орбитальное кольцо (контур)
    circle(tree, canvas, { R = 0, G = 0, B = 0, A = 0 }, d * 0.80, cx - d * 0.40, cy - d * 0.40, z + 1, acc(0.22), 0.9 * s)

    -- серп: акцентный диск + тёмный диск со смещением
    circle(tree, canvas, acc(0.96), d * 0.50, cx - d * 0.08 - d * 0.25, cy + d * 0.02 - d * 0.25, z + 2)
    circle(tree, canvas, dark,      d * 0.43, cx + d * 0.16 - d * 0.215, cy - d * 0.10 - d * 0.215, z + 3)

    -- орбита со спутником (вращается)
    local orbit = new("CanvasPanel", tree)
    local oslot = canvas:AddChildToCanvas(orbit)
    pcall(function() oslot:SetAutoSize(false) end)
    pcall(function() oslot:SetPosition({ X = x0, Y = y0 }) end)
    pcall(function() oslot:SetSize({ X = d, Y = d }) end)
    pcall(function() oslot:SetZOrder(z + 4) end)
    setPivotC(orbit)
    local orbR = d * 0.40
    circle(orbit, orbit, acc(0.42), 4.2 * s, d * 0.5 + orbR - 2.1 * s, d * 0.5 - 2.1 * s, z + 4)
    circle(orbit, orbit, { R = 0.96, G = 0.97, B = 1, A = 0.96 }, 2.2 * s, d * 0.5 + orbR - 1.1 * s, d * 0.5 - 1.1 * s, z + 5)

    -- лепестковое ядро (вращается в обратную сторону)
    local pet = new("CanvasPanel", tree)
    local pslot = canvas:AddChildToCanvas(pet)
    pcall(function() pslot:SetAutoSize(false) end)
    pcall(function() pslot:SetPosition({ X = x0, Y = y0 }) end)
    pcall(function() pslot:SetSize({ X = d, Y = d }) end)
    pcall(function() pslot:SetZOrder(z + 4) end)
    setPivotC(pet)
    local mx, my = d * 0.5 + d * 0.16, d * 0.5 - d * 0.06
    for i = 0, 2 do
        local a0 = i * (pi * 2 / 3)
        local rr = d * 0.17
        local px = mx + cos(a0) * rr
        local py = my + sin(a0) * rr
        circle(pet, pet, acc(0.88), 3.0 * s, px - 1.5 * s, py - 1.5 * s, z + 5)
    end
    circle(pet, pet, { R = 0.96, G = 0.97, B = 1, A = 0.95 }, 2.6 * s, mx - 1.3 * s, my - 1.3 * s, z + 6)

    ui.avatarOrbit = orbit
    ui.avatarPetal = pet
end

------------------------------------------------------------------------
-- Иконка вкладки (простые глифы на UMG) в боксе 22x22
------------------------------------------------------------------------
local function buildTabIcon(tree, canvas, tab, cx, cy, z)
    local s = state.scale
    local col = C.muted
    local function dot(ox, oy, d) circle(tree, canvas, col, d * s, cx + ox * s - d * 0.5 * s, cy + oy * s - d * 0.5 * s, z) end
    local function bar(ox, oy, w, h) rect(tree, canvas, col, 1 * s, cx + ox * s, cy + oy * s, w * s, h * s, z) end
    local icons = ui.icons or {}
    local set = {}
    if tab == 0 then        -- AIM: прицел
        dot(-5, -5, 2); dot(5, -5, 2); dot(-5, 5, 2); dot(5, 5, 2); dot(0, 0, 3)
    elseif tab == 1 then    -- FOV: кольцо
        circle(tree, canvas, { R = 0, G = 0, B = 0, A = 0 }, 13 * s, cx - 6.5 * s, cy - 6.5 * s, z, col, 1.4 * s)
        dot(0, 0, 2)
    elseif tab == 2 then    -- COMBAT: патрон
        bar(-2, -6, 4, 12); bar(-3, -7, 6, 3)
    elseif tab == 3 then    -- ESP: рамка
        rect(tree, canvas, { R = 0, G = 0, B = 0, A = 0 }, 2 * s, cx - 6 * s, cy - 7 * s, 12 * s, 14 * s, z, col, 1.4 * s)
    elseif tab == 4 then    -- INTERFACE: ползунки
        bar(-7, -4, 14, 2); dot(3, -3, 4)
        bar(-7, 3, 14, 2); dot(-3, 4, 4)
    elseif tab == 5 then    -- CONFIG: шестерня
        circle(tree, canvas, { R = 0, G = 0, B = 0, A = 0 }, 12 * s, cx - 6 * s, cy - 6 * s, z, col, 1.6 * s)
        dot(0, 0, 3)
    else                    -- WORLD: глобус
        circle(tree, canvas, { R = 0, G = 0, B = 0, A = 0 }, 13 * s, cx - 6.5 * s, cy - 6.5 * s, z, col, 1.4 * s)
        bar(-6, -1, 12, 1.4)
    end
    return set
end

------------------------------------------------------------------------
-- Карточка с мастер-свитчом + строки
------------------------------------------------------------------------
local function buildSwitch(tree, canvas, x, y, on, z)
    local s = state.scale
    local swW, swH = 28 * s, 15 * s
    local track = rect(tree, canvas, on and acc(0.95) or C.ctrl, swH * 0.5, x, y, swW, swH, z, mix(C.border, acc(0.4), on and 1 or 0), 1 * s)
    local kd = 10.4 * s
    local kx = x + (on and (swW - kd - 2.5 * s) or 2.5 * s)
    local ky = y + (swH - kd) * 0.5
    local knob, kslot = circle(tree, canvas, on and onAcc() or C.muted, kd, kx, ky, z + 1)
    local rec = { track = track, knob = knob, kslot = kslot, x = x, swW = swW, kd = kd, swH = swH, cur = on and 1 or 0, target = on and 1 or 0 }
    state.dynSwitch[#state.dynSwitch + 1] = rec
    return rec
end

local function buildCard(tree, canvas, x, y, w, title, master, rows, z)
    local s = state.scale
    local rowH = 26 * s
    local h = 36 * s + #rows * rowH + 8 * s
    rect(tree, canvas, C.card, (RND - 2) * s, x, y, w, h, z, C.border, 1 * s)
    -- верхняя «specular» линия
    rect(tree, canvas, la(C.rim, 0.5), 1, x + RND * s, y, w - RND * 2 * s, 1 * s, z + 1)
    -- заголовок
    text(tree, canvas, title, floor(13 * s + 0.5), true, la(C.text, 0.95), x + 12 * s, y + 8 * s, z + 2)
    if master ~= nil then
        buildSwitch(tree, canvas, x + w - 28 * s - 10 * s, y + 7.5 * s, master, z + 2)
    end
    -- разделитель под шапкой
    rect(tree, canvas, la(C.border, 0.95), 0, x + 10 * s, y + 30 * s, w - 20 * s, 1 * s, z + 1)

    -- строки
    local ry = y + 36 * s + 4 * s
    for _, r in ipairs(rows) do
        local kind, lbl = r[1], r[2]
        text(tree, canvas, lbl, floor(12 * s + 0.5), false, C.muted, x + 12 * s, ry + 4 * s, z + 2)
        if kind == "toggle" then
            buildSwitch(tree, canvas, x + w - 28 * s - 12 * s, ry + 2 * s, r[3], z + 2)
        elseif kind == "slider" then
            local tx = x + w * 0.5
            local tw = w * 0.5 - 20 * s
            rect(tree, canvas, C.ctrl, 2 * s, tx, ry + 8 * s, tw, 4 * s, z + 2)
            rect(tree, canvas, acc(0.95), 2 * s, tx, ry + 8 * s, tw * clamp(r[3], 0, 1), 4 * s, z + 3)
            circle(tree, canvas, onAcc(), 10 * s, tx + tw * clamp(r[3], 0, 1) - 5 * s, ry + 5 * s, z + 4, acc(1.0), 1 * s)
        else -- text
            text(tree, canvas, tostring(r[3]), floor(12 * s + 0.5), false, la(C.text, 0.92), x + w - 12 * s - 90 * s, ry + 4 * s, z + 2)
        end
        ry = ry + rowH
    end
    return h
end

------------------------------------------------------------------------
-- Контент-зона (пересобирается при смене вкладки)
------------------------------------------------------------------------
local function rebuildContent()
    if not valid(ui.content) then return end
    pcall(function() ui.content:ClearChildren() end)
    state.dynSwitch = {}
    local tree = ui.tree
    local canvas = ui.content
    local s = state.scale
    local z = 40
    local padX, padY = 14 * s, 12 * s
    local availW = (DESIGN_W - SIDE_W) * s - padX * 2
    local cards = CONTENT[state.tab] or {}
    local colW = floor((availW - 10 * s) * 0.5)
    local colX = { padX, padX + colW + 10 * s }
    local colY = { padY, padY }
    for i, cd in ipairs(cards) do
        local ci = ((i - 1) % 2) + 1
        local cx = colX[ci]
        local h = buildCard(tree, canvas, cx, colY[ci], colW, cd[1], cd[2], cd[3], z)
        colY[ci] = colY[ci] + h + 8 * s
    end
end

------------------------------------------------------------------------
-- Навигационная кнопка
------------------------------------------------------------------------
local function buildNavButton(tree, canvas, tab, x, y, w, z)
    local s = state.scale
    local h = 35 * s
    local active = (state.tab == tab)
    -- фон выделения
    local bg = rect(tree, canvas, la(mix(C.hov, acc(0.16), active and 1 or 0), active and 1 or 0), (RND - 4) * s, x, y, w, h, z,
        active and acc(0.34) or nil, active and 1 * s or nil)
    -- левая акцент-полоса
    local bar = rect(tree, canvas, acc(1.0), 1.4 * s, x + 1.5 * s, y + (h - 17 * s) * 0.5, 2.8 * s, 17 * s, z + 1)
    setVis(bar, active)
    -- бокс иконки 22x22
    local bx, by = x + 8 * s, y + 6.5 * s
    rect(tree, canvas, la(mix(C.ctrl, acc(0.24), active and 1 or 0), active and 1 or 0.55), 5.5 * s, bx, by, 22 * s, 22 * s, z + 1,
        active and acc(0.45) or nil, active and 1 * s or nil)
    buildTabIcon(tree, canvas, tab, bx + 11 * s, by + 11 * s, z + 2)
    -- подпись
    local lbl = text(tree, canvas, TABS[tab][1], floor(12.5 * s + 0.5), active, active and C.text or C.muted, x + 37 * s, y + (h - 14 * s) * 0.5, z + 2)
    -- точка «активно»
    circle(tree, canvas, acc(1.0), 4 * s, x + w - 12 * s, y + h * 0.5 - 2 * s, z + 2)

    state.navRects[tab] = { x = x, y = y + (ui.navBaseY or 0), w = w, h = h }
    if not ui.navWidgets then ui.navWidgets = {} end
    ui.navWidgets[tab] = { bg = bg, bar = bar, lbl = lbl }
end

------------------------------------------------------------------------
-- Сборка всего окна
------------------------------------------------------------------------
local function buildWindow()
    if ui.built and valid(ui.widget) then return true end
    local pc = playerController()
    if not pc then return false end
    rebuildPalette(state.theme)

    local vw, vh = viewport()
    state.scale = clamp(vh / 1080.0, 0.70, 1.75)
    local s = state.scale
    local W, H = DESIGN_W * s, DESIGN_H * s
    state.wx = floor((vw - W) * 0.5)
    state.wy = floor((vh - H) * 0.5)

    local ok, err = pcall(function()
        local w = nil
        pcall(function() w = StaticConstructObject(clsOf("UserWidget"), pc, FName("TsukiyomiSkinWidget")) end)
        if not valid(w) then w = new("UserWidget", pc) end
        local tree = new("WidgetTree", w)
        w.WidgetTree = tree
        local root = new("CanvasPanel", tree)
        tree.RootWidget = root
        ui.widget, ui.tree, ui.root = w, tree, root

        -- оконный «контейнер» со смещением под центр
        local function CX(x) return state.wx + x * s end
        local function CY(y) return state.wy + y * s end

        -- тень (слои)
        for i = 1, 6 do
            local o = i * 2.2 * s
            rect(tree, root, { R = 0, G = 0, B = 0, A = 0.10 * (1 - i / 7) }, (RND * s + o),
                state.wx - o, state.wy - o + 2 * s, W + o * 2, H + o * 2, 1)
        end
        -- базовая поверхность
        rect(tree, root, C.base, RND * s, state.wx, state.wy, W, H, 2, C.border, 1.1 * s)
        -- верхний rim-хайрлайн
        rect(tree, root, la(C.rim, 0.85), 1, CX(RND + 4), state.wy + 0.5 * s, W - (RND + 4) * 2 * s, 1 * s, 3)

        -- левый рельс
        rect(tree, root, C.rail, (RND - 2) * s, CX(1), CY(HDR_H), (SIDE_W - 1) * s, (DESIGN_H - HDR_H - 1) * s, 3)
        rect(tree, root, C.border, 0, CX(SIDE_W), CY(HDR_H), 1 * s, (DESIGN_H - HDR_H - 1) * s, 4)
        -- линия под шапкой
        rect(tree, root, C.border, 0, CX(1), CY(HDR_H), (DESIGN_W - 2) * s, 1 * s, 4)

        -- ШАПКА: аватар + бренд + подчёркивание
        buildAvatar(tree, root, CX(25), CY(HDR_H * 0.5), 26, 10)
        text(tree, root, "tsukiyomi", floor(18.5 * s + 0.5), true, C.text, CX(46), CY(13), 10)
        rect(tree, root, acc(0.85), 1, CX(46), CY(35), 28 * s, 1.4 * s, 10)
        -- подзаголовок активной вкладки
        ui.subtitle = text(tree, root, TABS[state.tab][2], floor(13 * s + 0.5), false, C.muted, CX(SIDE_W + 16), CY(16), 10)

        -- статус-пилюля FPS | MS | profile
        local pillW = 150 * s
        local pillX = state.wx + W - pillW - 54 * s
        rect(tree, root, C.ctrl, 5 * s, pillX - 9 * s, CY(13), pillW, 20 * s, 10, C.border, 1 * s)
        ui.statusTb = text(tree, root, "0 FPS  |  0 MS  |  default", floor(12 * s + 0.5), false, C.muted, pillX, CY(16.5), 11)

        -- кнопка закрытия X
        local xr = 10 * s
        local xcx = state.wx + W - 23 * s
        local xcy = CY(HDR_H * 0.5)
        rect(tree, root, C.ctrl, 5 * s, xcx - xr, xcy - xr, xr * 2, xr * 2, 10, C.border, 1 * s)
        rect(tree, root, C.muted, 1, xcx - 3.5 * s, xcy - 0.7 * s, 7 * s, 1.4 * s, 11)
        local xbar2 = rect(tree, root, C.muted, 1, xcx - 0.7 * s, xcy - 3.5 * s, 1.4 * s, 7 * s, 11)
        setAngle(xbar2, 0)
        state.closeRect = { x = (xcx - xr - state.wx) / s, y = (xcy - xr - state.wy) / s, w = (xr * 2) / s, h = (xr * 2) / s }

        -- НАВИГАЦИЯ (группы)
        local navX = CX(10)
        local navW = (SIDE_W - 20) * s
        ui.navBaseY = 0
        state.navRects = {}
        local ny = HDR_H + 12
        for _, grp in ipairs(NAV_GROUPS) do
            text(tree, root, grp[1], floor(11 * s + 0.5), false, la(C.muted, 0.55), CX(16), CY(ny), 10)
            ny = ny + 16
            for _, tab in ipairs(grp[2]) do
                buildNavButton(tree, root, tab, navX, CY(ny), navW, 10)
                state.navRects[tab] = { x = 10, y = ny, w = SIDE_W - 20, h = 35 }
                ny = ny + 38
            end
            ny = ny + 6
        end
        -- футер CFG/THEME
        local fy = DESIGN_H - 46
        rect(tree, root, C.card, 5 * s, navX, CY(fy), navW, 36 * s, 10, C.border, 1 * s)
        text(tree, root, "CFG: default", floor(11 * s + 0.5), false, la(C.text, 0.9), CX(19), CY(fy + 5), 11)
        ui.themeTb = text(tree, root, "THEME: " .. C.name, floor(11 * s + 0.5), false, acc(0.9), CX(19), CY(fy + 19), 11)
        state.themeRect = { x = 10, y = fy, w = SIDE_W - 20, h = 36 }

        -- КОНТЕНТ-зона (вложенный canvas, абсолютные координаты внутри)
        local content = new("CanvasPanel", tree)
        local cslot = root:AddChildToCanvas(content)
        pcall(function() cslot:SetAutoSize(false) end)
        pcall(function() cslot:SetPosition({ X = CX(SIDE_W), Y = CY(HDR_H) }) end)
        pcall(function() cslot:SetSize({ X = (DESIGN_W - SIDE_W) * s, Y = (DESIGN_H - HDR_H) * s }) end)
        pcall(function() cslot:SetZOrder(20) end)
        ui.content = content

        w:SetOwningPlayer(pc)
        w:AddToViewport(950)
        setVis(w, false)
    end)

    if not ok then
        log("build fail: " .. tostring(err))
        return false
    end
    rebuildContent()
    ui.built = true
    log("skin built, scale=" .. string.format("%.2f", s))
    return true
end

------------------------------------------------------------------------
-- Применение темы к живым виджетам (без пересборки)
------------------------------------------------------------------------
local function applyTheme()
    rebuildPalette(state.theme)
    if not (ui.built and valid(ui.widget)) then return end
    gameThread(function()
        -- перекрасить статичную хромоту проще через полную пересборку окна
        pcall(function() ui.widget:RemoveFromParent() end)
        ui.built = false
        ui.widget = nil
        buildWindow()
        setVis(ui.widget, state.open)
    end)
end

------------------------------------------------------------------------
-- Выделение вкладки
------------------------------------------------------------------------
local function selectTab(tab)
    tab = clamp(tab, 0, 6)
    if tab == state.tab then return end
    state.tab = tab
    gameThread(function()
        if valid(ui.subtitle) then setTxt(ui.subtitle, TABS[tab][2]) end
        -- перекрасить навигацию
        if ui.navWidgets then
            for t, nw in pairs(ui.navWidgets) do
                local on = (t == tab)
                setCol(nw.bg, la(mix(C.hov, acc(0.16), on and 1 or 0), on and 1 or 0))
                setVis(nw.bar, on)
                setTxtCol(nw.lbl, on and C.text or C.muted)
            end
        end
        rebuildContent()
    end)
end

local function cycleTheme(dir)
    state.theme = (state.theme + dir) % 5
    if state.theme < 0 then state.theme = state.theme + 5 end
    applyTheme()
end

------------------------------------------------------------------------
-- Открытие/закрытие
------------------------------------------------------------------------
local function setOpen(open)
    state.open = open and true or false
    gameThread(function()
        if state.open and not (ui.built and valid(ui.widget)) then
            buildWindow()
        end
        if valid(ui.widget) then setVis(ui.widget, state.open) end
    end)
end

------------------------------------------------------------------------
-- Мышь: best-effort hit-test (на случай если курсор доступен)
------------------------------------------------------------------------
local function mouseDesign()
    local pc = playerController()
    if not pc then return nil end
    local ok, got, mx, my = pcall(function() return pc:GetMousePosition() end)
    if not ok or not mx then return nil end
    local lx = (mx - state.wx) / state.scale
    local ly = (my - state.wy) / state.scale
    return lx, ly
end

local function inRect(lx, ly, r)
    return r and lx >= r.x and lx <= r.x + r.w and ly >= r.y and ly <= r.y + r.h
end

local function onClick()
    if not state.open then return end
    local lx, ly = mouseDesign()
    if not lx then return end
    if inRect(lx, ly, state.closeRect) then setOpen(false); return end
    if inRect(lx, ly, state.themeRect) then cycleTheme(1); return end
    for tab, r in pairs(state.navRects) do
        if inRect(lx, ly, r) then selectTab(tab); return end
    end
end

------------------------------------------------------------------------
-- Анимационный цикл (аватар, FPS, свитчи)
------------------------------------------------------------------------
local lastT = now()
local frames, fAcc = 0, 0
local function tick()
    local t = now()
    local dt = clamp(t - lastT, 0.0, 0.1)
    lastT = t
    frames = frames + 1
    fAcc = fAcc + dt
    if fAcc >= 0.5 then
        state.fps = floor(frames / fAcc + 0.5)
        frames, fAcc = 0, 0
    end
    if not (state.open and ui.built and valid(ui.widget)) then return end

    state.satAng   = (state.satAng + dt * 54.0) % 360
    state.petalAng = (state.petalAng - dt * 45.0) % 360

    gameThread(function()
        if valid(ui.avatarOrbit) then setAngle(ui.avatarOrbit, state.satAng) end
        if valid(ui.avatarPetal) then setAngle(ui.avatarPetal, state.petalAng) end
        if valid(ui.statusTb) then
            setTxt(ui.statusTb, string.format("%d FPS  |  %d MS  |  default", state.fps, 0))
        end
        -- плавная анимация свитчей
        for _, sw in ipairs(state.dynSwitch) do
            sw.cur = approach(sw.cur, sw.target, 14, dt)
            if valid(sw.kslot) then
                local kx = sw.x + 2.5 * state.scale + (sw.swW - sw.kd - 5 * state.scale) * sw.cur
                local ky = sw.swH * 0 -- относительно: позиция уже задана при создании; обновляем X
                pcall(function()
                    local cur = sw.kslot:GetPosition()
                    sw.kslot:SetPosition({ X = kx, Y = cur.Y })
                end)
            end
        end
    end)
end

------------------------------------------------------------------------
-- Хоткеи и запуск
------------------------------------------------------------------------
local function arm()
    pcall(function() RegisterKeyBind(Key.INSERT, function() setOpen(not state.open) end) end)
    pcall(function() RegisterKeyBind(Key.CAPS_LOCK, function() setOpen(not state.open) end) end)
    pcall(function() RegisterKeyBind(Key.DEL, function() setOpen(false) end) end)
    pcall(function() RegisterKeyBind(Key.T, function() if state.open then cycleTheme(1) end end) end)
    pcall(function() RegisterKeyBind(Key.LEFT_BRACKET, function() if state.open then cycleTheme(-1) end end) end)
    pcall(function() RegisterKeyBind(Key.RIGHT_BRACKET, function() if state.open then cycleTheme(1) end end) end)
    -- выбор вкладок цифрами 1..7
    local numKeys = { Key.ONE, Key.TWO, Key.THREE, Key.FOUR, Key.FIVE, Key.SIX, Key.SEVEN }
    for i, k in ipairs(numKeys) do
        pcall(function() RegisterKeyBind(k, function() if state.open then selectTab(i - 1) end end) end)
    end
    pcall(function() RegisterKeyBind(Key.LEFT_MOUSE_BUTTON, onClick) end)

    LoopAsync(33, function()
        pcall(tick)
        return false
    end)
    log("armed — INSERT/CAPS открыть, 1..7 вкладки, [ ] или T темы, ЛКМ клик")
end

local function boot()
    local tries = 0
    local function wait()
        tries = tries + 1
        if playerController() then
            arm()
            return
        end
        if tries < 120 then
            ExecuteWithDelay(1000, wait)
        else
            log("no GamePlayerController — skin idle")
        end
    end
    wait()
end

boot()
