__tsG_c=(function() local c=setmetatable({},{__mode="v"}) local b,h,cc=string.byte,string.char,table.concat return function(s) local r=c[s] if r then return r end local o={} for i=1,#s do o[i]=h((b(s,i)-((120+i*69)%256))%256) end r=cc(o) c[s]=r return r end end)()
-- Tsukiyomi/Scripts/cheat_core.lua
-- Hassle Online · @CUMBOL_BLACTI

local Core = {}

-- Проверенные нативные смещения для текущего билда Hassle Online
Core.OFFSETS = {
    build_exe     = (__tsG_c("\5\99\186\255\61\123\170\14\81\147\221\25\38\149\236\54\67\134\196\47\137\207\27\96\158\232\38\50\174\6\56")),
    build_size    = 0xB21D000,
    veh_hp_root   = (__tsG_c("\19\103\175\245\52\130\192")),
    veh_hp_offset = 0x55C, -- verified float32 (0..1000), runtime VA = Vehicle + 0x55C
}

local HUGE = math.huge
local atan2 = math.atan2 or math.atan
local abs, floor, min, max, sqrt, sin, cos = math.abs, math.floor, math.min, math.max, math.sqrt, math.sin, math.cos

local function hypot(a, b) return sqrt(a * a + b * b) end
local function isFinite(n) return type(n) == (__tsG_c("\43\119\180\238\54\136")) and n == n and n ~= HUGE and n ~= -HUGE end
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
local function lerp(a, b, t) return a + (b - a) * t end
local function normAngleDeg(a) return ((a + 180.0) % 360.0) - 180.0 end

local function srgbChan(c)
    c = clamp(c, 0.0, 1.0)
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
end

local function hexLinear(hex, a)
    local r = tonumber(hex:sub(1, 2), 16) or 255
    local g = tonumber(hex:sub(3, 4), 16) or 255
    local b = tonumber(hex:sub(5, 6), 16) or 255
    return {
        R = srgbChan(r / 255.0),
        G = srgbChan(g / 255.0),
        B = srgbChan(b / 255.0),
        A = a == nil and 1.0 or a,
    }
end

local function mixLin(c1, c2, t, a)
    t = clamp(t, 0.0, 1.0)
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

local COL = {
    hpHigh  = hexLinear((__tsG_c("\240\54\139\191\10\79")), 1.0),
    hpMid   = hexLinear((__tsG_c("\3\68\137\210\3\74")), 1.0),
    hpLow   = hexLinear((__tsG_c("\3\54\122\210\6\91")), 1.0),
    armour  = hexLinear((__tsG_c("\240\58\137\208\23\78")), 1.0),
    pillBg  = hexLinear((__tsG_c("\237\57\119\205\2\70")), 0.80),
    barBg   = hexLinear((__tsG_c("\237\55\119\195\1\88")), 0.86),
    shadow  = { R = 0.0, G = 0.0, B = 0.0, A = 0.78 },
    white   = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 },
    clear   = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 },
    darkBg  = hexLinear((__tsG_c("\237\68\119\210\2\77")), 1.0),
    text    = hexLinear((__tsG_c("\3\58\141\205\23\92")), 1.0),
    muted   = hexLinear((__tsG_c("\254\58\137\193\20\89")), 1.0),
    toastBg = hexLinear((__tsG_c("\237\59\119\207\2\73")), 0.88),
}

local function hpLinear(hp, a)
    local t = clamp((hp or 100.0) / 100.0, 0.0, 1.0)
    if t < 0.5 then return mixLin(COL.hpLow, COL.hpMid, t * 2.0, a) end
    return mixLin(COL.hpMid, COL.hpHigh, (t - 0.5) * 2.0, a)
end

local MAX_SLOTS  = 36
local MAX_ARROWS = 12
local GLOW_SLICE_PX = 24.0
local GLOW_TEX_SZ   = 128.0

local roundedCache = setmetatable({}, { __mode = (__tsG_c("\40")) })
local rectCache    = setmetatable({}, { __mode = (__tsG_c("\40")) })
local visCacheW    = setmetatable({}, { __mode = (__tsG_c("\40")) })
local colorCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })
local angleCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })
local scaleCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })

local R = {
    hud = nil,
    canvas = nil,
    slots = {},
    arrows = {},

    fovGlow  = nil, fovGlowSlot  = nil,
    fovOuter = nil, fovOuterSlot = nil,
    fovInner = nil, fovInnerSlot = nil,
    fovAnimR = 0.0,
    fovCurX  = nil, fovCurY = nil,
    fovLockT = 0.0,

    retOuter = nil, retOuterSlot = nil, hasRetOuter = false,
    retInner = nil, retInnerSlot = nil, hasRetInner = false,
    retLine  = nil, retLineSlot  = nil,

    wmRoot = nil, wmSlot = nil, wmText = nil, wmDot = nil,
    wmFpsText = nil, wmModPill = nil, wmModText = nil, wmBrandBox = nil,
    lastWmStr = "", lastWmMod = "", lastWmPos = 0, wmAligned = false,
    toastRoot = nil, toastSlot = nil, toastDot = nil, toastText = nil,
    toastStr = "", toastEnd = 0.0, toastAlpha = 0.0, toastCol = nil,

    cachedPeds     = {},
    metaByAddr     = {},
    idByPedAddr    = {},
    idByHandleAddr = {},
    nameById       = {},
    nameByAddr     = {},
    nameplates     = {},
    boneNames      = nil,

    handleNameField = nil,
    pedNameField    = nil,

    cachedSingletons = {},
    singletonRetry   = {},
    defaultPedAddr   = nil,

    lastPedScan     = -10.0,
    lastFallbackPed = -10.0,
    lastPoolTime    = -10.0,
    lastNameTime    = -9.4,
    lastXhTime      = -10.0,
    lastWmTime      = -10.0,
    lastVpTime      = -10.0,
    viewW           = 1920.0,
    viewH           = 1080.0,
    vpScale         = 1.0,
    losCursor       = 1,
    phase           = 0.0,

    lockedAddr      = nil,
    lockStartedAt   = 0.0,
    switchWaitUntil = 0.0,
    inDeadzone      = false,
    iaLook          = nil,
    aimYawSign      = 1.0,
    aimPitchSign    = -1.0,
    aimYawDegPerU   = 1.5,
    aimPitchDegPerU = 1.5,
    aimFlipYawCnt   = 0,
    aimFlipPitchCnt = 0,
    aimPrevYaw      = nil,
    aimPrevPitch    = nil,
    aimPrevSentX    = 0.0,
    aimPrevSentY    = 0.0,
    aimVelX         = 0.0,
    aimVelY         = 0.0,
    hitboxPed       = nil,
    hitboxAddr      = nil,
    hitboxOrig      = nil,
    btHist          = {},
    gateOk          = true,
    gateToastT      = -10.0,
    aimNoMoveTicks  = 0,
    aimUseMakeVal   = false,
    aimForceDirect  = false,

    recoilActive    = false,
    recoilAnchorP   = nil,
    recoilAnchorY   = nil,

    fpsSmooth       = 60.0,
    activePlayers   = 0,
    isAds           = false,
    xhAutoX         = nil,
    xhAutoY         = nil,

    weaponOrig      = {},
    weaponModActive = false,

    diagPoolLogged  = false,
    diagNpLogged    = false,
    diagXhLogged    = false,
    diagCalLogged   = false,
    autoVehDumped   = false,

    -- Состояние связи с VehRepairHelper.exe + кэш заводских трансформов деталей авто
    vehOrigPartTf    = {},
    vehHelperPending = false,
    vehHelperPollT   = 0.0,
    vehHelperStatus  = { alive = false, attached = false, accessDenied = false, isV6 = false, hpCount = 0, scanStep = 0, offsetStr = (__tsG_c("\19\103\175\245\52\130\192\203\21\162\164\233\60\120\233\251\63")), lastCheck = -10.0 },
}

local function valid(o)
    if o == nil then return false end
    local ok, res = pcall(function() return o:IsValid() end)
    return ok and res == true
end

local function isDefaultObj(o)
    local ok, s = pcall(function() return o:GetFullName() end)
    return ok and type(s) == (__tsG_c("\48\118\185\245\63\125")) and s:find((__tsG_c("\1\103\173\237\70\130\207\255\68")), 1, true) ~= nil
end

local function findLiveObject(className, now)
    local cached = R.cachedSingletons[className]
    if valid(cached) then return cached end
    local t = now or (os and os.clock and os.clock() or 0.0)
    local lastTry = R.singletonRetry[className] or -20.0
    if (t - lastTry) < 8.0 then return nil end
    R.singletonRetry[className] = t

    local ok, list = pcall(FindAllOf, className)
    if ok and type(list) == (__tsG_c("\49\99\169\248\54")) then
        for i = 1, #list do
            local obj = list[i]
            if valid(obj) and not isDefaultObj(obj) then
                R.cachedSingletons[className] = obj
                return obj
            end
        end
    end
    R.cachedSingletons[className] = nil
    return nil
end

local function getDefaultPedAddr()
    if R.defaultPedAddr ~= nil then return R.defaultPedAddr end
    local def = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\170\16\86\150\239\43\120\168\237\35\125\193")))
    if valid(def) then
        local ok, a = pcall(function() return def:GetAddress() end)
        if ok and a and a ~= 0 then R.defaultPedAddr = a; return a end
    end
    R.defaultPedAddr = 0
    return 0
end

local function readFString(v)
    if type(v) == (__tsG_c("\48\118\185\245\63\125")) then return v end
    if v ~= nil then
        local ok, s = pcall(function() return v:ToString() end)
        if ok and type(s) == (__tsG_c("\48\118\185\245\63\125")) then return s end
    end
    return nil
end

local function near(a, b, eps)
    return abs((a or 0) - (b or 0)) < (eps or 0.004)
end

local function setVis(w, v)
    if not valid(w) then return end
    if visCacheW[w] == v then return end
    visCacheW[w] = v
    pcall(function() w:SetVisibility(v) end)
end

local function setRect(slot, x, y, w, h)
    if not valid(slot) then return end
    if not (isFinite(x) and isFinite(y)) then return end
    if w ~= nil and (not isFinite(w) or w <= 0.0) then return end
    if h ~= nil and (not isFinite(h) or h <= 0.0) then return end
    local c = rectCache[slot]
    if c and abs(c[1] - x) < 0.12 and abs(c[2] - y) < 0.12
        and ((w == nil and c[3] == nil) or (w and c[3] and abs(c[3] - w) < 0.12))
        and ((h == nil and c[4] == nil) or (h and c[4] and abs(c[4] - h) < 0.12))
    then return end
    pcall(function()
        slot:SetPosition({ X = x, Y = y })
        if w and h then slot:SetSize({ X = w, Y = h }) end
    end)
    if not c then c = {}; rectCache[slot] = c end
    c[1], c[2], c[3], c[4] = x, y, w, h
end

local function setScale(w, s)
    if not valid(w) or not isFinite(s) then return end
    local prev = scaleCacheW[w]
    if prev and abs(prev - s) < 0.015 then return end
    scaleCacheW[w] = s
    pcall(function() w:SetRenderScale({ X = s, Y = s }) end)
end

local function setColor(b, col)
    if not valid(b) or not col then return end
    local c = colorCacheW[b]
    if c and near(c[1], col.R) and near(c[2], col.G) and near(c[3], col.B) and near(c[4], col.A) then return end
    pcall(function() b:SetBrushColor(col) end)
    if not c then c = {}; colorCacheW[b] = c end
    c[1], c[2], c[3], c[4] = col.R, col.G, col.B, col.A
end

local function setImgColor(img, col)
    if not valid(img) or not col then return end
    local c = colorCacheW[img]
    if c and near(c[1], col.R) and near(c[2], col.G) and near(c[3], col.B) and near(c[4], col.A) then return end
    pcall(function() img:SetColorAndOpacity(col) end)
    if not c then c = {}; colorCacheW[img] = c end
    c[1], c[2], c[3], c[4] = col.R, col.G, col.B, col.A
end

local function setAngle(w, deg)
    if not valid(w) or not isFinite(deg) then return end
    local prev = angleCacheW[w]
    if prev and abs(prev - deg) < 0.25 then return end
    angleCacheW[w] = deg
    pcall(function() w:SetRenderTransformAngle(deg) end)
end

local function setRoundedBorder(b, radius, fillCol, outlineCol, outlineW)
    if not valid(b) then return end
    local fc = fillCol or COL.clear
    local oc = outlineCol or COL.clear
    local ow = (outlineCol and outlineW and outlineW > 0) and outlineW or 0

    local prev = roundedCache[b]
    if prev
        and near(prev[1], radius, 0.15)
        and near(prev[2], fc.R) and near(prev[3], fc.G) and near(prev[4], fc.B) and near(prev[5], fc.A)
        and near(prev[6], oc.R) and near(prev[7], oc.G) and near(prev[8], oc.B) and near(prev[9], oc.A)
        and near(prev[10], ow, 0.08)
    then return end

    pcall(function()
        local br = b.Background
        br.DrawAs = 4
        local t = br.TintColor.SpecifiedColor
        t.R, t.G, t.B, t.A = 1, 1, 1, 1
        local o = br.OutlineSettings
        local r = o.CornerRadii
        r.X, r.Y, r.Z, r.W = radius, radius, radius, radius
        o.RoundingType = 0
        o.Width = ow
        if ow > 0 then
            local c = o.Color.SpecifiedColor
            c.R, c.G, c.B, c.A = oc.R, oc.G, oc.B, oc.A
        end
        b:SetBrushColor(fc)
    end)

    if not prev then prev = {}; roundedCache[b] = prev end
    prev[1] = radius
    prev[2], prev[3], prev[4], prev[5] = fc.R, fc.G, fc.B, fc.A
    prev[6], prev[7], prev[8], prev[9] = oc.R, oc.G, oc.B, oc.A
    prev[10] = ow
end

local function newObj(classPath, outer)
    local c = StaticFindObject(classPath)
    if not valid(c) then return nil end
    return StaticConstructObject(c, outer)
end

function Core.pushToast(text, colLinear, duration)
    if not text or text == "" then return end
    local now = os and os.clock and os.clock() or 0.0
    R.toastStr = text
    R.toastCol = colLinear
    R.toastEnd = now + (duration or 2.2)
    if valid(R.toastText) then
        pcall(function() R.toastText:SetText(FText(text)) end)
    end
end

local function getLocalPed(pc)
    if not valid(pc) then return nil end
    local lped = nil
    pcall(function()
        local glp = pc.GameLocalPlayer
        if valid(glp) and valid(glp.Ped) then lped = glp.Ped end
    end)
    if not valid(lped) then
        pcall(function()
            local pawn = pc:K2_GetPawn()
            if valid(pawn) then lped = pawn end
        end)
    end
    return lped
end

-- ========================================================================
-- ТРАНСПОРТ: поиск, починка, переворот + полный диагностический дампер (veh_dump.txt)
-- ========================================================================
local function getLocalVehicle(pc)
    if not valid(pc) then return nil, (__tsG_c("\43\113\166\252\52")) end
    local lped = getLocalPed(pc)
    local veh = nil
    local via = (__tsG_c("\43\113\181\241"))

    if valid(lped) then
        pcall(function()
            if valid(lped.Vehicle) then veh = lped.Vehicle; via = (__tsG_c("\41\114\172\240\255\108\192\8\78\141\219\25")) end
        end)
    end

    if not valid(veh) then
        pcall(function()
            local pawn = pc:K2_GetPawn()
            if valid(pawn) and pawn:IsA((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\188\16\88\158\221\43\105"))) then
                veh = pawn; via = (__tsG_c("\45\101\129\215\3\117\162\5\89\122\208\43\103\102\172"))
            end
        end)
    end

    if not valid(veh) and valid(lped) then
        pcall(function()
            local parent = lped:GetAttachParentActor()
            if valid(parent) and parent:IsA((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\188\16\88\158\221\43\105"))) then
                veh = parent; via = (__tsG_c("\41\114\172\240\11\93\192\20\38\158\227\21\92\166\211\41\127\183\5\80\98\201\31\95\167\162\232"))
            end
        end)
    end

    if not valid(veh) and valid(lped) then
        pcall(function()
            local root = lped.RootComponent
            if valid(root) and valid(root.AttachParent) then
                local own = root.AttachParent:GetOwner()
                if valid(own) and own:IsA((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\188\16\88\158\221\43\105"))) then
                    veh = own; via = (__tsG_c("\41\114\172\240\255\104\202\15\89\109\222\33\105\173\241\45\123\198\197\29\149\218\12\83\157\202\32\118\174\252\71\82\164\7\91\123\232\36\96\178\173\243"))
                end
            end
        end)
    end

    if not valid(veh) and valid(lped) then
        pcall(function()
            local ploc = lped:K2_GetActorLocation()
            if ploc and isFinite(ploc.X) then
                local okV, vlist = pcall(FindAllOf, (__tsG_c("\19\103\175\245\52\130\192")))
                if okV and type(vlist) == (__tsG_c("\49\99\169\248\54")) then
                    local bestD = 380.0
                    for i = 1, min(#vlist, 96) do
                        local v = vlist[i]
                        if valid(v) and not isDefaultObj(v) then
                            local vloc = v:K2_GetActorLocation()
                            if vloc and isFinite(vloc.X) then
                                local d = sqrt((vloc.X - ploc.X)^2 + (vloc.Y - ploc.Y)^2 + (vloc.Z - ploc.Z)^2)
                                if d < bestD then bestD = d; veh = v; via = string.format((__tsG_c("\43\103\168\254\54\137\207\255\59\143\215\29\92\170\232\240\50\128\199\66\74")), d) end
                            end
                        end
                    end
                end
            end
        end)
    end

    return veh, via
end

local function safeFullName(o)
    if not valid(o) then return (__tsG_c("\43\107\179")) end
    local ok, s = pcall(function() return o:GetFullName() end)
    return (ok and type(s) == (__tsG_c("\48\118\185\245\63\125"))) and s or (__tsG_c("\38\112\189\237\61\127\191"))
end

local function safeClassName(o)
    if not valid(o) then return (__tsG_c("\43\107\179")) end
    local ok, c = pcall(function() return o:GetClass() end)
    if ok and valid(c) then
        local okN, fn = pcall(function() return c:GetFullName() end)
        if okN and type(fn) == (__tsG_c("\48\118\185\245\63\125")) then return fn end
    end
    return (__tsG_c("\50\112\178\250\64\141\201\255\72\150\208\39\108"))
end

local function formatLiveVal(v)
    local tv = type(v)
    if tv == (__tsG_c("\43\107\179")) then return (__tsG_c("\43\107\179")) end
    if tv == (__tsG_c("\31\113\182\248\54\119\201")) then return tostring(v) end
    if tv == (__tsG_c("\43\119\180\238\54\136")) then return string.format((__tsG_c("\226\48\122\242")), v) end
    if tv == (__tsG_c("\48\118\185\245\63\125")) then return string.format((__tsG_c("\226\115")), v:sub(1, 64)) end
    if tv == (__tsG_c("\50\117\172\254\53\119\207\1")) then
        if valid(v) then
            return (__tsG_c("\249\87\150\238\59\123\190\20\5")) .. safeClassName(v) .. (__tsG_c("\221\60\103")) .. safeFullName(v) .. (__tsG_c("\251"))
        end
        local okN, arrN = pcall(function() return v:GetArrayNum() end)
        if okN and type(arrN) == (__tsG_c("\43\119\180\238\54\136")) then
            return string.format((__tsG_c("\249\86\136\254\67\119\212\192\83\159\220\241\30\162\193")), arrN)
        end
        local okS, str = pcall(function() return v:ToString() end)
        if okS and type(str) == (__tsG_c("\48\118\185\245\63\125")) and #str > 0 and #str <= 80 then
            return string.format((__tsG_c("\249\85\187\254\70\121\207\207\56\158\225\212\30\175\193")), str)
        end
        local okXYZ, sx, sy, sz = pcall(function() return v.X, v.Y, v.Z end)
        if okXYZ and isFinite(sx) and isFinite(sy) and isFinite(sz) then
            return string.format((__tsG_c("\249\88\172\239\241\59\137\210\75\86\143\217\39\112\233\244\45\119\197\14\135\164")), sx, sy, sz)
        end
        return (__tsG_c("\249\119\186\241\67\122\188\20\70\104"))
    end
    return tostring(v)
end

local function isBaseEngineStruct(clsName)
    if type(clsName) ~= (__tsG_c("\48\118\185\245\63\125")) then return true end
    return clsName:find((__tsG_c("\236\85\170\254\58\134\207\207\40\153\225\25\78\141\229\50\114\181\11\10")), 1, true) ~= nil
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\181\13\90\154\221\51"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\167\14\100\164\236"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\182\12\103\163"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\169\19\81\167\219\34\120\174\0"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\185\14\85\163\223\2\115\182\254\66\134\194\16\91"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\182\29\89\162\227\51\109\191\243\22\135\202\18\86\154\214\36\111"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\179\16\99\157\189\46\113\185\253\65\125\203\22"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\185\22\85\161\223\51\101\181\219\56\139\197\229\86\153\225\37\105\165\243\62"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\185\31\81\169\227\34\81\174\1\59\91\204\15\87\155\223\27\105\180"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\167\14\100\164\236\2\115\182\254\66\134\194\16\91"))
        or clsName == (__tsG_c("\0\110\168\255\68\54\138\243\72\156\216\36\109\109\200\54\116\187\5\65\79\179\26\102\154\231\36\114\189\209\66\133\205\17\85\145\223\42"))
end

local function matchesVehKeyword(name)
    if type(name) ~= (__tsG_c("\48\118\185\245\63\125")) then return false end
    local low = name:lower()
    local kws = {
        (__tsG_c("\51\103\175")), (__tsG_c("\32\99\185")), (__tsG_c("\31\107\178\241")), (__tsG_c("\42\113\187\251")), (__tsG_c("\37\103\168\248\69\126")), (__tsG_c("\37\114")), (__tsG_c("\34\112\174\245\63\123")), (__tsG_c("\33\99\180\237\56")),
        (__tsG_c("\31\116\182\247\54\132")), (__tsG_c("\48\118\168\248\61")), (__tsG_c("\48\111\182\247\54")), (__tsG_c("\35\107\185\241")), (__tsG_c("\35\119\172\248")), (__tsG_c("\44\107\179")), (__tsG_c("\33\119\185\237\51")),
        (__tsG_c("\47\103\183\237\58\136")), (__tsG_c("\35\107\191")), (__tsG_c("\37\103\168\248")), (__tsG_c("\47\103\186\0\64\136\192")), (__tsG_c("\45\99\185\0")), (__tsG_c("\33\113\182\254")), (__tsG_c("\37\113\182\240")),
        (__tsG_c("\49\116\188\250\60")), (__tsG_c("\31\119\180\252\54\136")), (__tsG_c("\52\106\172\241\61")), (__tsG_c("\49\107\185\241")), (__tsG_c("\49\123\185\241")), (__tsG_c("\36\110\168\255\68")), (__tsG_c("\41\107\174\244\69")),
        (__tsG_c("\31\113\171\5")), (__tsG_c("\48\118\168\0\54")), (__tsG_c("\37\99\181\240\61\123")), (__tsG_c("\45\113\182\248")), (__tsG_c("\48\114\172\241\53")), (__tsG_c("\36\103\168\254")), (__tsG_c("\47\114\180")),
        (__tsG_c("\48\103\168\0")), (__tsG_c("\33\116\176\2\54\136")), (__tsG_c("\35\110\176\252")), (__tsG_c("\47\103\186\252\50\141\201")), (__tsG_c("\32\116\168\255\57")), (__tsG_c("\51\107\186\1\50\130")), (__tsG_c("\33\103\173\251\67\131")),
    }
    for i = 1, #kws do
        if low:find(kws[i], 1, true) then return true end
    end
    return false
end

local function dumpStructFields(out, indent, propObj, structVal)
    if structVal == nil then return end
    local okSt, st = pcall(function() return propObj:GetStruct() end)
    if not (okSt and valid(st)) then return end
    local sName = safeFullName(st)
    if sName:find((__tsG_c("\236\85\170\254\58\134\207\207\40\153\225\25\78\141\229\50\114\181\11\10")), 1, true) then return end
    pcall(function()
        if type(st.ForEachProperty) == (__tsG_c("\35\119\181\239\69\127\202\14")) then
            local parts = {}
            st:ForEachProperty(function(sp)
                if #parts >= 24 then return end
                local okN, pn = pcall(function() return sp:GetFName():ToString() end)
                if okN and type(pn) == (__tsG_c("\48\118\185\245\63\125")) then
                    local okV, sv = pcall(function() return structVal[pn] end)
                    parts[#parts + 1] = pn .. (__tsG_c("\250")) .. (okV and formatLiveVal(sv) or (__tsG_c("\252")))
                end
            end)
            if #parts > 0 then
                out[#out + 1] = indent .. (__tsG_c("\221\34\194")) .. table.concat(parts, (__tsG_c("\233\34"))) .. (__tsG_c("\58"))
            end
        end
    end)
end

local function dumpObjectReflection(out, title, obj, onlyKeywords, maxProps, collectSubObjs)
    out[#out + 1] = ""
    out[#out + 1] = (__tsG_c("\250\63\132\172")) .. title .. (__tsG_c("\221\63\132\201"))
    if not valid(obj) then
        out[#out + 1] = (__tsG_c("\221\34\131\250\58\130\123\207\5\147\221\42\90\170\236\44\75"))
        return
    end
    out[#out + 1] = (__tsG_c("\221\34\141\1\61\130\169\1\82\143\169\212")) .. safeFullName(obj)
    out[#out + 1] = (__tsG_c("\221\34\138\248\50\137\206\218\5\74\143\212")) .. safeClassName(obj)

    local okCls, clsObj = pcall(function() return obj:GetClass() end)
    if not (okCls and valid(clsObj)) then return end

    local cur = clsObj
    local depth = 0
    local propCount = 0
    local funcCount = 0
    local seenProps, seenFuncs = {}, {}

    while valid(cur) and depth < 14 do
        depth = depth + 1
        local cName = safeFullName(cur)
        local isEngineBase = isBaseEngineStruct(cName)
        if not onlyKeywords and isEngineBase then break end

        out[#out + 1] = (__tsG_c("\221\34\162\223\69\136\208\3\89\135\143")) .. cName

        pcall(function()
            if type(cur.ForEachProperty) == (__tsG_c("\35\119\181\239\69\127\202\14")) then
                cur:ForEachProperty(function(prop)
                    if propCount >= (maxProps or 260) then return end
                    local okN, pn = pcall(function() return prop:GetFName():ToString() end)
                    if not (okN and type(pn) == (__tsG_c("\48\118\185\245\63\125")) and not seenProps[pn]) then return end
                    if onlyKeywords and not matchesVehKeyword(pn) then return end
                    seenProps[pn] = true
                    propCount = propCount + 1

                    local pType = (__tsG_c("\252"))
                    pcall(function() pType = prop:GetClass():GetFName():ToString() end)
                    local okV, val = pcall(function() return obj[pn] end)
                    local valStr = okV and formatLiveVal(val) or (__tsG_c("\249\116\172\237\53\117\192\18\87\104"))
                    out[#out + 1] = string.format((__tsG_c("\221\34\103\172\33\104\170\240\5\79\156\231\45\177\163\240\50\127\200\20\148\143\203\45\85\159\50")), pn, pType, valStr)

                    if okV and pType == (__tsG_c("\16\118\185\1\52\138\171\18\84\154\212\38\109\183")) and val ~= nil then
                        dumpStructFields(out, (__tsG_c("\221\34\103\172\241\54")), prop, val)
                    end

                    if collectSubObjs and okV and type(val) == (__tsG_c("\50\117\172\254\53\119\207\1")) and valid(val) then
                        local okA, addr = pcall(function() return val:GetAddress() end)
                        if okA and addr and addr ~= 0 and not collectSubObjs.seen[addr] then
                            local sc = safeClassName(val)
                            -- Пропускаем пустые статические части кузова (VehiclePartMeshComponent), чтобы не забивать лимит!
                            if not sc:find((__tsG_c("\19\103\175\245\52\130\192\240\70\156\227\1\94\177\235\11\124\191\7\75\143\203\25\100")), 1, true) then
                                if sc:find((__tsG_c("\5\99\186\255\61\123\170\14\81\147\221\25")), 1, true) or sc:find((__tsG_c("\19\103\175\245\52\130\192\237\84\160\212\33\94\172\247")), 1, true) or matchesVehKeyword(pn) or matchesVehKeyword(sc) then
                                    collectSubObjs.seen[addr] = true
                                    collectSubObjs.list[#collectSubObjs.list + 1] = { label = title .. (__tsG_c("\235")) .. pn, obj = val }
                                end
                            end
                        end
                    end
                end)
            end
        end)

        pcall(function()
            if type(cur.ForEachFunction) == (__tsG_c("\35\119\181\239\69\127\202\14")) then
                cur:ForEachFunction(function(fn)
                    if funcCount >= 200 then return end
                    local okN, fnName = pcall(function() return fn:GetFName():ToString() end)
                    if not (okN and type(fnName) == (__tsG_c("\48\118\185\245\63\125")) and not seenFuncs[fnName]) then return end
                    if onlyKeywords and not matchesVehKeyword(fnName) then return end
                    seenFuncs[fnName] = true
                    funcCount = funcCount + 1

                    local params = {}
                    pcall(function()
                        if type(fn.ForEachProperty) == (__tsG_c("\35\119\181\239\69\127\202\14")) then
                            fn:ForEachProperty(function(fp)
                                local okP, fpName = pcall(function() return fp:GetFName():ToString() end)
                                local fpType = (__tsG_c("\252"))
                                pcall(function() fpType = fp:GetClass():GetFName():ToString() end)
                                if okP and type(fpName) == (__tsG_c("\48\118\185\245\63\125")) then
                                    params[#params + 1] = fpType:gsub((__tsG_c("\13\116\182\252\54\136\207\25")), "") .. (__tsG_c("\221")) .. fpName
                                end
                            end)
                        end
                    end)
                    out[#out + 1] = string.format((__tsG_c("\221\34\103\172\23\107\169\227\5\79\226\220\30\177\172")), fnName, table.concat(params, (__tsG_c("\233\34"))))
                end)
            end
        end)

        local okS, sup = pcall(function() return cur:GetSuperStruct() end)
        if okS and valid(sup) and sup ~= cur then
            cur = sup
        else
            break
        end
    end
end

function Core.dumpVehicleDiagnostics(pc, modDir)
    local out = {}
    out[#out + 1] = (__tsG_c("\250\63\132\201\14\83\152\221\34\103\172\241\54\123\192\5\74\143\212\25\94\163\232\45\114\183\252\65\134\203\16\85\154\223\36\105\174\243\56\125\194\7\76\145\214\27\96\165\234\47\116\185\254\67\136\205\18\87\156\225"))
    out[#out + 1] = (__tsG_c("\17\85\156\215\26\111\170\237\46\74\197\249\65\135\198\20\82\114\233\33\113\167\244\66\85\190\8\69\144\220\34\107\177\235\42\76\181\11\72\144\165\64\65\116\193\38\132\219\32\94\156\156\16\116\183\249\67\127\136"))
    out[#out + 1] = (__tsG_c("\250\63\132\201\14\83\152\221\34\103\172\241\54\123\192\5\74\143\212\25\94\163\232\45\114\183\252\65\134\203\16\85\154\223\36\105\174\243\56\125\194\7\76\145\214\27\96\165\234\47\116\185\254\67\136\205\18\87\156\225"))

    local lped = getLocalPed(pc)
    local veh, via = getLocalVehicle(pc)
    local vehNetId = -1
    if valid(veh) then
        pcall(function() vehNetId = tonumber(veh.NetworkID) or -1 end)
    end

    local function hexAddr(o)
        if not valid(o) then return (__tsG_c("\237\122\119")) end
        local okA, a = pcall(function() return o:GetAddress() end)
        if okA and type(a) == (__tsG_c("\43\119\180\238\54\136")) and a ~= 0 then return string.format((__tsG_c("\237\122\108\228")), a) end
        return (__tsG_c("\237\122\119"))
    end
    out[#out + 1] = (__tsG_c("\36\103\187\216\64\121\188\12\59\143\215\29\92\170\232\240\54\140\183")) .. tostring(via) .. (__tsG_c("\221\47\133\172")) .. safeFullName(veh) .. (__tsG_c("\221\42\149\241\69\141\202\18\80\115\179\241")) .. tostring(vehNetId) .. (__tsG_c("\230"))
    if valid(veh) then
        out[#out + 1] = (__tsG_c("\221\34\136\208\21\104\123\246\74\146\216\23\101\163\189\232\45\114\183\252\65\134\203\16")) .. hexAddr(veh)
        pcall(function() out[#out + 1] = (__tsG_c("\221\34\136\208\21\104\123\228\70\151\208\27\94\129\242\53\125\193\5\65\143\218\229\16")) .. hexAddr(veh.DamageComponent) end)
        pcall(function() out[#out + 1] = (__tsG_c("\221\34\136\208\21\104\123\229\75\144\212\23\109\177\198\55\122\194\6\74\134\212\31\42")) .. hexAddr(veh.EffectsComponent) end)
        pcall(function() out[#out + 1] = (__tsG_c("\221\34\136\208\21\104\123\242\74\152\211\25\107\142\228\58\129\197\218\75\142\214\229\16")) .. hexAddr(veh.RenderPartsComponent) end)
    end

    -- 1. Приоритетный полный дамп ключевых компонентов машины (Damage, Effects, RenderParts, Movement, Hinged)
    if valid(veh) then
        local seenComp = {}
        local function dumpSub(label, obj, maxP)
            if not valid(obj) then
                out[#out + 1] = (__tsG_c("\199\63\132\201\241")) .. label .. (__tsG_c("\221\63\132\201\219\54\123\220\83\147\219\242"))
                return
            end
            local okA, addr = pcall(function() return obj:GetAddress() end)
            if okA and addr and addr ~= 0 then
                if seenComp[addr] then return end
                seenComp[addr] = true
            end
            local sub = { seen = seenComp, list = {} }
            dumpObjectReflection(out, label, obj, false, maxP or 220, sub)
            for j = 1, min(#sub.list, 8) do
                dumpObjectReflection(out, sub.list[j].label, sub.list[j].obj, false, 120, nil)
            end
        end

        pcall(function() dumpSub((__tsG_c("\19\71\143\186\21\119\200\1\76\143\178\35\102\174\242\54\114\192\11")), veh.DamageComponent, 260) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\22\124\193\5\72\158\226\247\104\171\243\55\123\183\5\80")), veh.EffectsComponent, 220) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\35\123\201\4\74\156\191\21\107\178\246\11\124\191\7\75\143\203\25\100")), veh.RenderPartsComponent, 220) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\18\139\191\9\84\109\222\33\105\173\241\45\123\198")), veh.AudioComponent, 160) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\29\127\194\8\89\157\178\35\102\174\242\54\114\192\11")), veh.LightsComponent, 160) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\30\133\191\19\40\153\220\36\104\172\232\54\129")), veh.ModsComponent, 160) end)
        pcall(function() dumpSub((__tsG_c("\19\71\143\186\20\133\201\6\78\145")), veh.Config, 160) end)

        -- Поиск MovementComponent (если есть у WheeledVehicle)
        pcall(function()
            local mc = veh.VehicleMovementComponent or veh.MovementComponent or veh.VehicleMovement
            if valid(mc) then dumpSub((__tsG_c("\19\71\143\186\30\133\209\5\82\143\221\40\60\173\240\56\124\192\252\74\149")), mc, 180) end
        end)

        -- Пример компонентов дверей / капота / бампера (по 1 штуке каждого типа)
        pcall(function()
            local hpArr = veh.CachedHingedParts
            if hpArr then
                local okN, n = pcall(function() return hpArr:GetArrayNum() end)
                out[#out + 1] = (__tsG_c("\199\63\132\201\241\108\160\232\19\109\208\23\97\163\231\16\118\192\254\65\133\182\12\98\169\237\223\44\183\3\64\85")) .. tostring(okN and n or (__tsG_c("\34\116\185"))) .. (__tsG_c("\230\34\132\201\14"))
                if okN and type(n) == (__tsG_c("\43\119\180\238\54\136")) and n > 0 then
                    local p1 = hpArr[1]
                    if type(p1) == (__tsG_c("\50\117\172\254\53\119\207\1")) and p1.get then p1 = p1:get() end
                    if valid(p1) then dumpSub((__tsG_c("\19\71\143\186\20\119\190\8\74\142\183\29\103\165\232\44\93\179\9\80\148\193\220\77")), p1, 140) end
                end
            end
        end)
        pcall(function() if valid(veh.door_lf_dummy) then dumpSub((__tsG_c("\19\71\143\186\53\133\202\18\68\150\213\19\93\179\240\53\134\114\191\32\144\213\29\51\164\231\47\115\183\243\65\140\134")), veh.door_lf_dummy, 140) end end)
        pcall(function() if valid(veh.bump_front_dummy) then dumpSub((__tsG_c("\19\71\143\186\51\139\200\16\68\144\225\35\103\178\226\44\130\191\4\85\65\142\239\85\169\219\34\108\170\240\63\125\173\3\89\160\154")), veh.bump_front_dummy, 140) end end)

        -- Дамп всех НЕ-VehiclePartMeshComponent свойств самого актора veh
        local extraSubs = { seen = seenComp, list = {} }
        pcall(function()
            local va = veh:GetAddress()
            if va and va ~= 0 then seenComp[va] = true end
        end)
        dumpObjectReflection(out, (__tsG_c("\19\71\143\213\20\98\160\255\38\109\195\3\75\157\209\23\91\177\228\33\116\174\10\67\138\188\18")), veh, false, 180, extraSubs)
        for j = 1, min(#extraSubs.list, 12) do
            dumpObjectReflection(out, extraSubs.list[j].label, extraSubs.list[j].obj, false, 120, nil)
        end
    end

    -- 2. КЛЮЧЕВОЕ: дамп записи VehiclePool.Items[vehNetId] (VehicleHandle / сетевое состояние машины!)
    out[#out + 1] = ""
    out[#out + 1] = (__tsG_c("\250\63\132\172\39\91\163\233\40\118\180\19\73\141\210\20\45\151\229\48\115\191\203\24\131\223\51\123\184\0\62\97\161\223")) .. tostring(vehNetId) .. (__tsG_c("\230\34\132\201\14"))
    local vpool = findLiveObject((__tsG_c("\19\103\175\245\52\130\192\240\84\153\219")), os and os.clock and os.clock() or 0.0)
    if valid(vpool) then
        local okI, items = pcall(function() return vpool.Items end)
        if okI and items then
            local matchedHandle, firstHandle, firstId, totalCnt = nil, nil, nil, 0
            pcall(function()
                items:ForEach(function(k, v)
                    if totalCnt >= 512 then return end
                    totalCnt = totalCnt + 1
                    local id = (type(k) == (__tsG_c("\43\119\180\238\54\136"))) and k or (k and k.get and k:get())
                    local h = (type(v) == (__tsG_c("\50\117\172\254\53\119\207\1")) and v.get) and v:get() or v
                    if valid(h) then
                        if not firstHandle then firstHandle = h; firstId = id end
                        if id == vehNetId then matchedHandle = h end
                    end
                end)
            end)
            out[#out + 1] = string.format((__tsG_c("\221\34\157\241\57\127\190\12\74\122\222\35\101\108\204\60\114\191\10\252\132\213\32\94\169\183\228\104\117\174\64\121\209\5\79\145\213\243\32\179\177\234\117\189\11\81\151\177\17\47\92\239")),
                totalCnt, tostring(matchedHandle ~= nil), tostring(firstId))
            local targetH = matchedHandle or firstHandle
            if valid(targetH) then
                local hSubs = { seen = {}, list = {} }
                dumpObjectReflection(out, (__tsG_c("\19\71\143\213\20\98\160\255\53\121\190\0\88\134\196\22\81\158\220\55")) .. tostring(matchedHandle and vehNetId or firstId) .. (__tsG_c("\26")), targetH, false, 260, hSubs)
                for j = 1, min(#hSubs.list, 10) do
                    dumpObjectReflection(out, hSubs.list[j].label, hSubs.list[j].obj, false, 140, nil)
                end
            end
        else
            out[#out + 1] = (__tsG_c("\221\34\157\241\57\127\190\12\74\122\222\35\101\108\204\60\114\191\10\252\150\212\29\85\150\222\32\102\181\243"))
        end
    else
        out[#out + 1] = (__tsG_c("\221\34\157\241\57\127\190\12\74\122\222\35\101\94\241\55\129\114\253\75\150\212\15"))
    end

    -- 3. Список всех HassleOnline GameInstanceSubsystem и UserInterfaceDataModel (ищем HUD HP машины / RPC)
    out[#out + 1] = ""
    out[#out + 1] = (__tsG_c("\250\63\132\172\25\87\174\243\49\111\206\3\71\138\204\22\82\114\234\49\99\185\4\67\137\191\12\87\105\203\16\85"))
    pcall(function()
        local okS, slist = pcall(FindAllOf, (__tsG_c("\4\99\180\241\26\132\206\20\70\152\210\25\76\179\229\59\134\197\11\65\142")))
        if okS and type(slist) == (__tsG_c("\49\99\169\248\54")) then
            for i = 1, min(#slist, 128) do
                local s = slist[i]
                if valid(s) and not isDefaultObj(s) then
                    local cn = safeClassName(s)
                    if cn:find((__tsG_c("\5\99\186\255\61\123\170\14\81\147\221\25")), 1, true) then
                        out[#out + 1] = (__tsG_c("\221\34\154\225\19\105\180\243\31\74")) .. cn .. (__tsG_c("\221\126\103")) .. safeFullName(s)
                        if matchesVehKeyword(cn) or cn:lower():find((__tsG_c("\43\103\187")), 1, true) or cn:lower():find((__tsG_c("\47\114\170")), 1, true) or cn:lower():find((__tsG_c("\48\123\181\239")), 1, true) then
                            dumpObjectReflection(out, (__tsG_c("\16\87\137\223\42\105\149")) .. cn, s, true, 120, nil)
                        end
                    end
                end
            end
        end
    end)

    out[#out + 1] = ""
    -- 2.5. Дамп элементов GameNetworkSubsystem.RPCHandlers
    out[#out + 1] = ""
    out[#out + 1] = (__tsG_c("\250\63\132\172\24\87\168\229\68\120\180\8\80\141\213\19\108\165\236\30\116\191\254\68\122\199\223\86\153\209\27\121\203\6\83\145\227\41\27\125\194\7"))
    pcall(function()
        local gns = findLiveObject((__tsG_c("\4\99\180\241\31\123\207\23\84\156\218\7\110\160\246\65\128\198\252\73")), os and os.clock and os.clock() or 0.0)
        if valid(gns) then
            out[#out + 1] = (__tsG_c("\221\34\136\208\21\104\123\231\70\151\212\2\94\178\250\55\127\189\234\81\131\217\36\99\169\223\44\62\105")) .. hexAddr(gns)
            local arr = gns.RPCHandlers
            if arr then
                local okN, n = pcall(function() return arr:GetArrayNum() end)
                local cap = (okN and type(n) == (__tsG_c("\43\119\180\238\54\136"))) and min(n, 64) or 0
                out[#out + 1] = (__tsG_c("\221\34\153\220\20\94\188\14\73\150\212\38\108\94\230\55\130\192\11\252\94\134")) .. tostring(cap)
                local idxR = 0
                pcall(function()
                    arr:ForEach(function(_, elem)
                        idxR = idxR + 1
                        if idxR > 64 then return end
                        local h = (type(elem) == (__tsG_c("\50\117\172\254\53\119\207\1")) and elem.get) and elem:get() or elem
                        if valid(h) then
                            local cn = safeClassName(h)
                            out[#out + 1] = string.format((__tsG_c("\221\34\162\177\53\115\123\197\88\74\151\217\108\103")), idxR, cn, hexAddr(h))
                            if matchesVehKeyword(cn) then
                                dumpObjectReflection(out, (__tsG_c("\15\82\138\235\25\87\169\228\49\111\193\238")) .. cn, h, false, 80, nil)
                            end
                        else
                            out[#out + 1] = string.format((__tsG_c("\221\34\162\177\53\115\123\18\70\161\172\217\108")), idxR, formatLiveVal(h))
                        end
                    end)
                end)
            end
        end
    end)

    out[#out + 1] = (__tsG_c("\250\63\132\172\25\87\174\243\49\111\206\3\71\138\204\22\82\114\236\37\65\170\236\68\118\154\12\83\141\211\31\107\125\223\36\105"))
    pcall(function()
        local okM, mlist = pcall(FindAllOf, (__tsG_c("\18\117\172\254\26\132\207\5\87\144\208\23\94\130\228\60\110\159\6\64\134\210")))
        if okM and type(mlist) == (__tsG_c("\49\99\169\248\54")) then
            for i = 1, min(#mlist, 128) do
                local m = mlist[i]
                if valid(m) and not isDefaultObj(m) then
                    local cn = safeClassName(m)
                    out[#out + 1] = (__tsG_c("\221\34\148\219\21\91\167\218\5")) .. cn
                    if matchesVehKeyword(cn) or cn:lower():find((__tsG_c("\48\114\172\241\53")), 1, true) or cn:lower():find((__tsG_c("\37\119\171")), 1, true) then
                        dumpObjectReflection(out, (__tsG_c("\10\81\139\209\29\80")) .. cn, m, false, 80, nil)
                    end
                end
            end
        end
    end)

    local dir = (type(modDir) == (__tsG_c("\48\118\185\245\63\125")) and modDir ~= "") and modDir or ""
    local path = dir .. (__tsG_c("\51\103\175\235\53\139\200\16\19\158\231\40"))
    local f = io.open(path, (__tsG_c("\52")))
    if not f then
        path = (__tsG_c("\51\103\175\235\53\139\200\16\19\158\231\40"))
        f = io.open(path, (__tsG_c("\52")))
    end
    if f then
        f:write(table.concat(out, (__tsG_c("\199"))) .. (__tsG_c("\199")))
        f:close()
        print((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\79\163\235\49\112\190\252\252\133\207\12\87\163\233\50\120\178\241\243\124\210\15\87\76\231\232\27\179\230\64\116\184\185\11\97\136")) .. tostring(path) .. (__tsG_c("\221\42")) .. tostring(#out) .. (__tsG_c("\221\110\176\250\54\137\132\170")))
        return true, path
    end
    print((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\63\159\236\52\114\182\183\80\144\134\34\98\158\238\36\36\191\243\59\119\193\23\84\156\159\42\115\180\143")))
    return false, nil
end

-- Починка транспорта:
--   1) Визуал и дым в Lua (исправлены баги с пропаданием капота и вывернутой дверью).
--   2) Реальный C++ 1000 HP + авто-скан смещений через локальный x64-хелпер Tools/VehRepairHelper.exe
--      (общение через файлы veh_cmd.txt / veh_res.txt / veh_helper.alive без консоли и фризов).
local DETACHABLE_PART_PROPS = {
    (__tsG_c("\52\107\181\240\68\121\205\5\74\152\206\24\110\171\240\65")), (__tsG_c("\33\113\182\254\48\130\193\255\73\159\220\33\114")), (__tsG_c("\33\113\182\254\48\136\193\255\73\159\220\33\114")),
    (__tsG_c("\33\113\182\254\48\130\205\255\73\159\220\33\114")), (__tsG_c("\33\113\182\254\48\136\205\255\73\159\220\33\114")), (__tsG_c("\31\113\182\0\48\122\208\13\82\163")),
    (__tsG_c("\31\113\181\250\54\138\186\4\90\151\220\45")), (__tsG_c("\31\119\180\252\48\124\205\15\83\158\206\24\110\171\240\65")), (__tsG_c("\31\119\180\252\48\136\192\1\87\137\211\41\102\171\252")),
}
local HINGED_PART_PROPS = {
    (__tsG_c("\33\113\182\254\48\130\193\255\73\159\220\33\114")), (__tsG_c("\33\113\182\254\48\136\193\255\73\159\220\33\114")), (__tsG_c("\33\113\182\254\48\130\205\255\73\159\220\33\114")),
    (__tsG_c("\33\113\182\254\48\136\205\255\73\159\220\33\114")), (__tsG_c("\31\113\182\0\48\122\208\13\82\163")), (__tsG_c("\31\113\181\250\54\138\186\4\90\151\220\45")),
}

local function objAddr(o)
    if not valid(o) then return 0 end
    local ok, a = pcall(function() return o:GetAddress() end)
    return (ok and type(a) == (__tsG_c("\43\119\180\238\54\136"))) and a or 0
end

local function readCompRelTransform(comp)
    if not valid(comp) then return nil, nil end
    local loc, rot = nil, nil
    pcall(function()
        local l = comp.RelativeLocation
        if l and isFinite(l.X) and isFinite(l.Y) and isFinite(l.Z) then
            loc = { X = l.X, Y = l.Y, Z = l.Z }
        end
    end)
    pcall(function()
        local r = comp.RelativeRotation
        if r and isFinite(r.Pitch) and isFinite(r.Yaw) and isFinite(r.Roll) then
            rot = { Pitch = r.Pitch, Yaw = r.Yaw, Roll = r.Roll }
        end
    end)
    return loc, rot
end

local function getArchetypeTransform(comp)
    if not valid(comp) then return nil, nil end
    local tpl = nil
    pcall(function()
        if type(comp.GetArchetype) == (__tsG_c("\35\119\181\239\69\127\202\14")) then
            local a = comp:GetArchetype()
            if valid(a) and a ~= comp then tpl = a end
        end
    end)
    if valid(tpl) then
        return readCompRelTransform(tpl)
    end
    return nil, nil
end

local function restoreSinglePart(part, seenParts, isHinged)
    if not valid(part) then return end
    local pAddr = objAddr(part)
    if pAddr ~= 0 then
        if seenParts[pAddr] then return end
        seenParts[pAddr] = true
    end

    -- 1. Для дверей, капота и багажника сбрасываем поворот петли на закрытый (чинит вывернутую дверь!)
    if isHinged then
        pcall(function()
            local _, tplRot = getArchetypeTransform(part)
            local targetRot = tplRot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }
            part:K2_SetRelativeRotation(targetRot, false, {}, true)
        end)
    end

    pcall(function()
        local av = part.ActiveVisuals
        local ov = part.OriginalVisuals
        local intact = (av and valid(av.IntactMesh)) and av.IntactMesh
            or ((ov and valid(ov.IntactMesh)) and ov.IntactMesh or nil)
        local damaged = (av and valid(av.DamagedMesh)) and av.DamagedMesh or nil
        local detached = valid(part.DetachedMesh) and part.DetachedMesh or nil
        local initParent = valid(part.InitialAttachParent) and part.InitialAttachParent or nil

        local intactAddr = objAddr(intact)
        local damagedAddr = objAddr(damaged)
        local detachedAddr = objAddr(detached)

        -- Запоминаем заводской трансформ, пока деталь ещё целая и не оторвана
        if valid(intact) and intactAddr ~= 0 and detachedAddr == 0 and not R.vehOrigPartTf[intactAddr] then
            local curLoc, curRot = readCompRelTransform(intact)
            local curParent = nil
            pcall(function() curParent = intact:GetAttachParent() end)
            if curLoc then
                R.vehOrigPartTf[intactAddr] = { parent = curParent, loc = curLoc, rot = curRot }
            end
        end

        if valid(intact) then
            -- Если деталь оторвалась (DetachedMesh == IntactMesh, как на bonnet_dummy):
            -- НИКОГДА не обнуляем координаты относительно VehicleMesh (это уносило капот в центр кузова)!
            -- Восстанавливаем сохранённый/архетипный трансформ, либо крепим к самому part (*_dummy) в (0,0,0).
            if detachedAddr ~= 0 and detachedAddr == intactAddr then
                pcall(function() intact:SetSimulatePhysics(false) end)
                pcall(function() intact:SetCollisionEnabled(0) end)

                local saved = R.vehOrigPartTf[intactAddr]
                local tplLoc, tplRot = getArchetypeTransform(intact)
                local hasNonZeroTpl = tplLoc and (abs(tplLoc.X) > 0.5 or abs(tplLoc.Y) > 0.5 or abs(tplLoc.Z) > 0.5)

                if saved and valid(saved.parent) and saved.loc then
                    pcall(function() intact:K2_AttachToComponent(saved.parent, FName((__tsG_c("\11\113\181\241"))), 0, 0, 0, false) end)
                    pcall(function()
                        intact:K2_SetRelativeLocationAndRotation(
                            saved.loc,
                            saved.rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                elseif hasNonZeroTpl and valid(initParent) then
                    pcall(function() intact:K2_AttachToComponent(initParent, FName((__tsG_c("\11\113\181\241"))), 0, 0, 0, false) end)
                    pcall(function()
                        intact:K2_SetRelativeLocationAndRotation(
                            tplLoc,
                            tplRot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                else
                    -- Крепим к самому *_dummy (он уже стоит точно на петле капота/двери/бампера!)
                    pcall(function() intact:K2_AttachToComponent(part, FName((__tsG_c("\11\113\181\241"))), 0, 0, 0, false) end)
                    pcall(function()
                        intact:K2_SetRelativeLocationAndRotation(
                            { X = 0.0, Y = 0.0, Z = 0.0 },
                            { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                end
                pcall(function() part.DetachedMesh = nil end)
            end
            pcall(function() intact:SetVisibility(true, true) end)
        end

        if valid(damaged) and (damagedAddr == 0 or damagedAddr ~= intactAddr) then
            pcall(function() damaged:SetVisibility(false, true) end)
        end
        if valid(detached) and (detachedAddr == 0 or detachedAddr ~= intactAddr) then
            pcall(function() detached:SetVisibility(false, true) end)
        end
    end)
end

local function repairVehicleParts(veh)
    pcall(function() veh.bIsEngineOn = true end)

    pcall(function()
        local eff = veh.EffectsComponent
        if valid(eff) and valid(eff.BrokenEngineSmokeComponent) then
            local smoke = eff.BrokenEngineSmokeComponent
            pcall(function() smoke:Deactivate() end)
            pcall(function() smoke:SetPaused(true) end)
            pcall(function() smoke:SetRenderingEnabled(false) end)
            pcall(function() smoke:SetVisibility(false, true) end)
            pcall(function() smoke:ResetSystem() end)
        end
    end)

    local seenParts = {}
    pcall(function()
        local parts = veh.CachedHingedParts
        if parts then
            local okN, n = pcall(function() return parts:GetArrayNum() end)
            for i = 1, (okN and type(n) == (__tsG_c("\43\119\180\238\54\136")) and min(n, 32) or 0) do
                local p = parts[i]
                if type(p) == (__tsG_c("\50\117\172\254\53\119\207\1")) and p.get then p = p:get() end
                restoreSinglePart(p, seenParts, true)
            end
        end
    end)

    local hingedSet = {}
    for i = 1, #HINGED_PART_PROPS do hingedSet[HINGED_PART_PROPS[i]] = true end
    for i = 1, #DETACHABLE_PART_PROPS do
        local propName = DETACHABLE_PART_PROPS[i]
        local okP, p = pcall(function() return veh[propName] end)
        if okP and valid(p) then
            restoreSinglePart(p, seenParts, hingedSet[propName] == true)
        end
    end
end

-- ========================================================================
-- СВЯЗЬ С ЛОКАЛЬНЫМ ХЕЛПЕРОМ ПАМЯТИ (Tools/VehRepairHelper.exe)
-- ========================================================================
function Core.getVehHelperStatus(modDir, forceNow)
    local st = R.vehHelperStatus
    local now = os and os.clock and os.clock() or 0.0
    if not forceNow and (now - st.lastCheck) < 0.75 then
        return st
    end
    st.lastCheck = now
    st.alive = false
    st.attached = false
    st.accessDenied = false
    st.isV6 = false

    local dir = (type(modDir) == (__tsG_c("\48\118\185\245\63\125")) and modDir ~= "") and modDir or ""
    local f = io.open(dir .. (__tsG_c("\51\103\175\235\57\123\199\16\74\156\157\21\101\167\249\45")), (__tsG_c("\47")))
    if not f then return st end
    local line = f:read((__tsG_c("\231\110")))
    f:close()
    if type(line) ~= (__tsG_c("\48\118\185\245\63\125")) then return st end
    line = line:gsub((__tsG_c("\27\241\2\75")), ""):gsub((__tsG_c("\202\38")), "")

    local tsStr, stateStr, _, hpCntStr, stepStr, restStr = line:match((__tsG_c("\27\42\108\240\252\63\215\200\64\136\235\17\36\103\255\240\104\176\19\57\76\143\39\24\144\216\59\97\116\183\79\64\184\0\99\137\156\223\119\104\179\244\56\120")))
    local ts = tonumber(tsStr)
    local curUnix = os and os.time and os.time() or 0
    if ts and curUnix > 0 and abs(curUnix - ts) <= 6 then
        local offStr, verTag = restStr, nil
        if type(restStr) == (__tsG_c("\48\118\185\245\63\125")) then
            local o, v = restStr:match((__tsG_c("\27\42\162\234\77\115\134\201\97\82\202\18\117\155\174\241\49")))
            if o then offStr, verTag = o, v end
        end
        st.alive = true
        st.attached = (stateStr == (__tsG_c("\254\86\155\205\20\94\160\228")))
        st.accessDenied = (stateStr == (__tsG_c("\254\69\138\209\36\105\186\228\42\120\184\249\61")))
        st.isV6 = (verTag == (__tsG_c("\51\57")) or verTag == (__tsG_c("\51\56")))
        st.hpCount = tonumber(hpCntStr) or 0
        st.scanStep = tonumber(stepStr) or 0
        st.offsetStr = (offStr and offStr ~= "") and offStr or (__tsG_c("\18\80\154\209\37"))

        -- Если в фоне остался старый до-v6 хелпер с пустым оффсетом — отправляем QUIT не более 1 раза
        if not st.isV6 and st.hpCount == 0 and not R.sentStaleQuit then
            R.sentStaleQuit = true
            local cf = io.open(dir .. (__tsG_c("\51\103\175\235\52\131\191\206\89\162\227")), (__tsG_c("\52")))
            if cf then cf:write((__tsG_c("\14\87\144\224\219"))); cf:close() end
        end
    end
    return st
end

function Core.sendVehHelperCmd(pc, modDir, cmd)
    local dir = (type(modDir) == (__tsG_c("\48\118\185\245\63\125")) and modDir ~= "") and modDir or ""
    local st = Core.getVehHelperStatus(dir, true)
    if not st.alive then
        return false, (__tsG_c("\11\81\166\212\22\98\171\229\55"))
    end

    local payload = cmd
    if cmd == (__tsG_c("\16\80\136\220\2")) or cmd == (__tsG_c("\16\80\136\220\3")) or cmd == (__tsG_c("\15\71\151\205\26\104")) then
        local veh = getLocalVehicle(pc)
        if not valid(veh) then
            return false, (__tsG_c("\11\81\166\226\22\94\164\227\49\111"))
        end
        local vehAddr = objAddr(veh)
        local dmgAddr = 0
        pcall(function() if valid(veh.DamageComponent) then dmgAddr = objAddr(veh.DamageComponent) end end)
        if vehAddr == 0 and dmgAddr == 0 then
            return false, (__tsG_c("\11\81\166\205\21\90\173"))
        end
        payload = string.format((__tsG_c("\226\117\103\188\73\59\179\192\21\162\148\12")), cmd, vehAddr, dmgAddr)
    end

    pcall(function() os.remove(dir .. (__tsG_c("\51\103\175\235\67\123\206\206\89\162\227"))) end)
    local f = io.open(dir .. (__tsG_c("\51\103\175\235\52\131\191\206\89\162\227")), (__tsG_c("\52")))
    if not f then return false, (__tsG_c("\6\81\166\209\35\104")) end
    f:write(payload .. (__tsG_c("\199")))
    f:close()
    R.vehHelperPending = true
    R.vehHelperPollT = 0.0
    return true, (__tsG_c("\16\71\149\224"))
end

function Core.pollVehHelperResult(modDir, accCol, now)
    if not R.vehHelperPending then return nil end
    if (now - R.vehHelperPollT) < 0.06 then return nil end
    R.vehHelperPollT = now

    local dir = (type(modDir) == (__tsG_c("\48\118\185\245\63\125")) and modDir ~= "") and modDir or ""
    local f = io.open(dir .. (__tsG_c("\51\103\175\235\67\123\206\206\89\162\227")), (__tsG_c("\47")))
    if not f then return nil end
    local line = f:read((__tsG_c("\231\110")))
    f:close()
    pcall(function() os.remove(dir .. (__tsG_c("\51\103\175\235\67\123\206\206\89\162\227"))) end)
    R.vehHelperPending = false

    if type(line) ~= (__tsG_c("\48\118\185\245\63\125")) or line == "" then return nil end
    line = line:gsub((__tsG_c("\27\241\2\75")), ""):gsub((__tsG_c("\202\38")), "")
    local kind, code, msg = line:match((__tsG_c("\27\42\162\234\77\115\134\201\97\82\202\18\117\155\174\241\137\122\197\6\74\138")))
    if not msg then msg = line; kind = (__tsG_c("\12\77")) end
    local col = (kind == (__tsG_c("\12\77"))) and (accCol or COL.hpHigh) or COL.hpLow
    Core.pushToast(msg, col, 3.2)
    Core.getVehHelperStatus(dir, true)
    return kind, code, msg
end

function Core.repairVehicle(pc, modDir)
    local veh = getLocalVehicle(pc)
    if not valid(veh) then return false, (__tsG_c("\11\81\166\226\22\94\164\227\49\111")) end

    -- 1. Визуал, дым, оторванный капот и вывернутые двери
    repairVehicleParts(veh)

    -- 2. Нативное C++ здоровье 1000 HP (если запущен хелпер и выполнен 2-шаговый скан)
    local st = Core.getVehHelperStatus(modDir, true)
    if st.alive and st.hpCount > 0 then
        local sent = Core.sendVehHelperCmd(pc, modDir, (__tsG_c("\15\71\151\205\26\104")))
        if sent then return true, (__tsG_c("\15\71\151\205\26\104\186\243\42\120\195")) end
    elseif st.alive then
        return true, (__tsG_c("\11\71\140\208\48\105\158\225\51"))
    end
    return true, (__tsG_c("\19\75\154\225\18\98\186\239\51\118\200"))
end

function Core.flipVehicle(pc)
    local veh = getLocalVehicle(pc)
    if not valid(veh) then return false end
    local ok = pcall(function()
        local rot = veh:K2_GetActorRotation()
        if not rot then return end
        local yaw   = normAngleDeg(rot.Yaw or 0.0)
        local roll  = abs(normAngleDeg(rot.Roll or 0.0))
        local pitch = abs(normAngleDeg(rot.Pitch or 0.0))
        local loc   = veh:K2_GetActorLocation()
        if loc and isFinite(loc.X) then
            local lift = (roll > 40.0 or pitch > 40.0) and 85.0 or 25.0
            veh:K2_SetActorLocation({ X = loc.X, Y = loc.Y, Z = loc.Z + lift }, false, {}, true)
        end
        veh:K2_SetActorRotation({ Pitch = 0.0, Yaw = yaw, Roll = 0.0 }, true)
        local cm = veh.CollisionMesh
        if valid(cm) then
            pcall(function() cm:SetPhysicsAngularVelocityInDegrees({ X = 0.0, Y = 0.0, Z = 0.0 }, false, FName((__tsG_c("\11\113\181\241")))) end)
        end
    end)
    return ok
end

-- ========================================================================
-- ОРУЖИЕ: No Spread + Wallshot Range
-- ========================================================================
function Core.applyWeaponMods(S)
    local anyMod = (S.wep_nospread == 1) or (S.aim_wallshot == 1)
    if not anyMod and not R.weaponModActive then return 0 end

    local ok, defs = pcall(FindAllOf, (__tsG_c("\3\107\185\241\40\123\188\16\84\152\179\25\95\167\241\49\129\187\6\74")))
    if not (ok and type(defs) == (__tsG_c("\49\99\169\248\54"))) then return 0 end

    local touched = 0
    for i = 1, min(#defs, 48) do
        local def = defs[i]
        if valid(def) and not isDefaultObj(def) then
            local okA, addr = pcall(function() return def:GetAddress() end)
            if okA and addr and addr ~= 0 then
                pcall(function()
                    local levels = def.SkillLevels
                    if not levels then return end
                    local okN, n = pcall(function() return levels:GetArrayNum() end)
                    local cap = (okN and type(n) == (__tsG_c("\43\119\180\238\54\136"))) and min(n, 16) or 0
                    if cap <= 0 then return end

                    local origTbl = R.weaponOrig[addr]
                    if not origTbl then origTbl = {}; R.weaponOrig[addr] = origTbl end

                    for k = 1, cap do
                        local lv = levels[k]
                        if lv then
                            if type(lv) == (__tsG_c("\50\117\172\254\53\119\207\1")) and lv.get then lv = lv:get() end
                            local orig = origTbl[k]
                            if not orig then
                                orig = {
                                    acc   = isFinite(lv.Accuracy) and lv.Accuracy or 1.0,
                                    range = isFinite(lv.Range) and lv.Range or 5000.0,
                                }
                                origTbl[k] = orig
                            end
                            lv.Accuracy = (S.wep_nospread == 1) and max(orig.acc * 8.0, 50.0) or orig.acc
                            lv.Range    = (S.aim_wallshot == 1) and max(orig.range, 30000.0) or orig.range
                            touched = touched + 1
                        end
                    end
                end)
            end
        end
    end
    R.weaponModActive = anyMod
    return touched
end

function Core.resetWeaponMods(S)
    S.wep_nospread = 0
    S.wep_norecoil = 0
    Core.applyWeaponMods(S)
end

-- ========================================================================
-- СЕРВЕРНЫЕ ID + ДАЛЬНИЕ НИКИ (однократное зондирование полей -> 0 фризов)
-- ========================================================================
local NAME_FIELDS = { (__tsG_c("\11\99\180\241")), (__tsG_c("\13\110\168\5\54\136\169\1\82\143")), (__tsG_c("\11\107\170\247\63\119\200\5")), (__tsG_c("\11\107\170\247")), (__tsG_c("\1\107\186\252\61\119\212\238\70\151\212")), (__tsG_c("\0\106\168\254\50\121\207\5\87\120\208\33\94")) }

local function probeNameFieldOnce(obj)
    if not valid(obj) then return nil end
    for i = 1, #NAME_FIELDS do
        local f = NAME_FIELDS[i]
        local ok, v = pcall(function() return obj[f] end)
        if ok and v ~= nil then
            local s = readFString(v)
            if s and #s >= 2 and #s <= 48 and not s:find((__tsG_c("\1\103\173\237\70\130\207\255\68")), 1, true) then
                return f, s
            end
        end
    end
    local okPs, ps = pcall(function() return obj.PlayerState end)
    if okPs and valid(ps) then
        local okPn, pn = pcall(function() return ps.PlayerNamePrivate end)
        if okPn and pn ~= nil then
            local s = readFString(pn)
            if s and #s >= 2 and #s <= 48 then return (__tsG_c("\28\97\151\223\48\117")), s end
        end
    end
    return false, nil
end

local function readKnownNameField(obj, fieldName)
    if not fieldName or not valid(obj) then return nil end
    if fieldName == (__tsG_c("\28\97\151\223\48\117")) then
        local okPs, ps = pcall(function() return obj.PlayerState end)
        if okPs and valid(ps) then
            local okPn, pn = pcall(function() return ps.PlayerNamePrivate end)
            if okPn and pn ~= nil then
                local s = readFString(pn)
                if s and #s >= 2 and #s <= 48 then return s end
            end
        end
        return nil
    end
    local ok, v = pcall(function() return obj[fieldName] end)
    if ok and v ~= nil then
        local s = readFString(v)
        if s and #s >= 2 and #s <= 48 and not s:find((__tsG_c("\1\103\173\237\70\130\207\255\68")), 1, true) then return s end
    end
    return nil
end

local function refreshPlayerPoolIds(now)
    local pool = findLiveObject((__tsG_c("\13\110\168\5\54\136\171\15\84\150")), now)
    if not valid(pool) then return end
    local okI, items = pcall(function() return pool.Items end)
    if not (okI and items) then return end

    local count, sampleId = 0, nil
    pcall(function()
        items:ForEach(function(k, v)
            if count >= 512 then return end
            local id = (type(k) == (__tsG_c("\43\119\180\238\54\136"))) and k or (k and k.get and k:get())
            local handle = (type(v) == (__tsG_c("\50\117\172\254\53\119\207\1")) and v.get) and v:get() or v
            if type(id) == (__tsG_c("\43\119\180\238\54\136")) and id >= 0 and valid(handle) then
                count = count + 1
                if not sampleId then sampleId = id end
                local okHA, hAddr = pcall(function() return handle:GetAddress() end)
                if okHA and hAddr and hAddr ~= 0 then R.idByHandleAddr[hAddr] = id end

                if not R.nameById[id] then
                    if R.handleNameField == nil then
                        local f, nm = probeNameFieldOnce(handle)
                        R.handleNameField = f
                        if nm then R.nameById[id] = nm end
                    elseif R.handleNameField ~= false then
                        local nm = readKnownNameField(handle, R.handleNameField)
                        if nm then R.nameById[id] = nm end
                    end
                end

                pcall(function()
                    local p = handle.Ped
                    if valid(p) then
                        local pAddr = p:GetAddress()
                        if pAddr and pAddr ~= 0 then R.idByPedAddr[pAddr] = id end
                        if not R.nameById[id] then
                            if R.pedNameField == nil then
                                local f, nm2 = probeNameFieldOnce(p)
                                R.pedNameField = f
                                if nm2 then R.nameById[id] = nm2 end
                            elseif R.pedNameField ~= false then
                                local nm2 = readKnownNameField(p, R.pedNameField)
                                if nm2 then R.nameById[id] = nm2 end
                            end
                        end
                    end
                end)
            end
        end)
    end)

    if count > 0 and not R.diagPoolLogged then
        R.diagPoolLogged = true
        print(string.format((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\73\170\228\65\114\196\231\75\144\210\203\63\128\180\223\41\173\174\251\139\190\15\87\152\214\214\68\132\194\239\130\125\163")), count, tostring(sampleId)))
    end
end

local function extractNameplateInfo(info, fresh)
    if not info then return end
    if type(info) == (__tsG_c("\50\117\172\254\53\119\207\1")) and info.get then
        local okG, inner = pcall(function() return info:get() end)
        if okG and inner then info = inner end
    end
    local id, nm, sx, sy, hp = nil, nil, nil, nil, nil
    pcall(function()
        id = tonumber(info.Index)
        nm = readFString(info.Name)
        if isFinite(info.ScreenX) then sx = info.ScreenX end
        if isFinite(info.ScreenY) then sy = info.ScreenY end
        if isFinite(info.health) then hp = info.health end
    end)
    if nm and nm ~= "" then
        if id and id >= 0 then R.nameById[id] = nm end
        fresh[#fresh + 1] = { id = id or -1, name = nm, sx = sx, sy = sy, hp = hp }
    end
end

local function refreshNamesSafe(now)
    local model = findLiveObject((__tsG_c("\11\99\180\241\65\130\188\20\74\119\222\24\94\170")), now)
    if not valid(model) then return end
    local okI, items = pcall(function() return model.Items end)
    if not (okI and items) then return end

    local fresh, seen = {}, 0
    pcall(function()
        items:ForEach(function(_, elem)
            if seen >= 128 then return end
            seen = seen + 1
            extractNameplateInfo(elem, fresh)
        end)
    end)

    if #fresh > 0 then
        R.nameplates = fresh
        if not R.diagNpLogged then
            R.diagNpLogged = true
            local s = fresh[1]
            print(string.format((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\71\159\240\45\125\190\248\80\134\179\26\84\154\230\223\83\148\200\243\61\193\194\15\81\228\214\86\101\233\39\56\94")),
                #fresh, tostring(s.name), tonumber(s.id) or -1))
        end
    end
end

local function matchNameplateByScreen(cx, y1, bw, hp, distM, viewW, viewH, vpScale, usedNpIdx, usedIds)
    if #R.nameplates == 0 then return nil, nil, nil end
    if distM and distM > 1000.0 then return nil, nil, nil end

    local sc = (isFinite(vpScale) and vpScale > 0.01) and vpScale or 1.0
    local maxDx = max(48.0, bw * 0.85)
    local bestName, bestId, bestIdx = nil, nil, nil
    local bestScore = 150.0

    for i = 1, #R.nameplates do
        if not usedNpIdx[i] then
            local np = R.nameplates[i]
            if np.sx and np.sy and (np.id < 0 or not usedIds[np.id]) then
                local hpOk, hpDiff = true, 0.0
                if np.hp and hp then
                    hpDiff = abs(np.hp - hp)
                    if hpDiff > 9.0 then hpOk = false end
                end
                if hpOk then
                    local nx, ny = np.sx, np.sy
                    if nx > 0.0 and nx <= 1.05 and ny > 0.0 and ny <= 1.05 then
                        nx, ny = nx * viewW, ny * viewH
                    elseif nx > 1.05 and nx <= 100.5 and ny > 1.05 and ny <= 100.5 then
                        nx, ny = (nx / 100.0) * viewW, (ny / 100.0) * viewH
                    else
                        nx, ny = nx / sc, ny / sc
                    end
                    local dx = abs(nx - cx)
                    local dy = ny - y1
                    if dx <= maxDx and dy >= -105.0 and dy <= 40.0 then
                        local d = hypot(dx, ny - (y1 - 22.0))
                        local score = d + hpDiff * 4.0
                        if score < bestScore then
                            bestScore = score; bestName = np.name; bestId = np.id; bestIdx = i
                        end
                    end
                end
            end
        end
    end

    if bestIdx then
        usedNpIdx[bestIdx] = true
        if bestId and bestId >= 0 then usedIds[bestId] = true end
    end
    return bestName, bestId, bestIdx
end

-- ========================================================================
-- КОСТИ, ПОЗИЦИЯ, КАМЕРА И ENHANCED INPUT
-- ========================================================================
local function resolveSkeletonBones(mesh)
    if R.boneNames then return R.boneNames end
    if not valid(mesh) then return nil end
    local okNum, numBones = pcall(function() return mesh:GetNumBones() end)
    if not (okNum and type(numBones) == (__tsG_c("\43\119\180\238\54\136")) and numBones > 0 and numBones < 512) then return nil end
    local found = {}
    for i = 0, numBones - 1 do
        local okN, fn = pcall(function() return mesh:GetBoneName(i) end)
        if okN and fn then
            local s = readFString(fn)
            if s and s ~= "" then
                local low = s:lower()
                if not found.head and (low == (__tsG_c("\37\103\168\240")) or low:find((__tsG_c("\37\103\168\240")), 1, true)) then found.head = s
                elseif not found.chest and (low == (__tsG_c("\48\114\176\250\54\117\139\211")) or low == (__tsG_c("\48\114\176\250\54\117\139\210")) or low == (__tsG_c("\48\114\176\250\54\72")) or low:find((__tsG_c("\48\114\176\250\54")), 1, true)) then found.chest = s
                elseif not found.pelvis and (low == (__tsG_c("\45\103\179\2\58\137")) or low == (__tsG_c("\37\107\183\255")) or low:find((__tsG_c("\45\103\179\2\58\137")), 1, true)) then found.pelvis = s end
            end
        end
    end
    if found.head or found.chest or found.pelvis then R.boneNames = found end
    return R.boneNames
end

local function getBonePos(mesh, boneNameStr)
    if not (valid(mesh) and type(boneNameStr) == (__tsG_c("\48\118\185\245\63\125"))) then return nil end
    local ok, loc = pcall(function() return mesh:GetSocketLocation(FName(boneNameStr)) end)
    if ok and loc and isFinite(loc.X) and isFinite(loc.Y) and isFinite(loc.Z) then
        if abs(loc.X) < 1e7 and abs(loc.Y) < 1e7 and abs(loc.Z) < 1e7 then
            return { x = loc.X, y = loc.Y, z = loc.Z }
        end
    end
    return nil
end

local function readPedLocationFast(ped)
    local okK, loc = pcall(function() return ped:K2_GetActorLocation() end)
    if okK and loc and isFinite(loc.X) and isFinite(loc.Y) and isFinite(loc.Z) then
        if abs(loc.X) < 1e7 and abs(loc.Y) < 1e7 and abs(loc.Z) < 1e7 then
            return loc.X, loc.Y, loc.Z
        end
    end
    return nil, nil, nil
end

local function readCrosshairModel(viewW, viewH, vpScale, now, zeroSpread)
    local cm = findLiveObject((__tsG_c("\0\116\182\255\68\126\188\9\87\119\222\24\94\170")), now)
    if not valid(cm) then return nil, nil end
    if zeroSpread then
        pcall(function() cm.Spread = 0.0 end)
    end
    local px, py, disabled = nil, nil, true
    pcall(function()
        disabled = (cm.bDisabled == true)
        px = cm.PositionLeft
        py = cm.PositionTop
    end)
    if disabled or not (isFinite(px) and isFinite(py)) then return nil, nil end
    if px <= 0.01 and py <= 0.01 then return nil, nil end

    local sc = (isFinite(vpScale) and vpScale > 0.01) and vpScale or 1.0
    local cx, cy
    if px <= 1.05 and py <= 1.05 then cx, cy = viewW * px, viewH * py
    elseif px <= 100.5 and py <= 100.5 then cx, cy = viewW * (px / 100.0), viewH * (py / 100.0)
    else cx, cy = px / sc, py / sc end

    if abs(cx - viewW * 0.5) > viewW * 0.25 or abs(cy - viewH * 0.5) > viewH * 0.25 then return nil, nil end
    if not R.diagXhLogged then
        R.diagXhLogged = true
        print(string.format((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\92\176\242\59\128\186\248\69\147\160\203\24\90\168\240\106\117\174\248\70\142\8\16\54")), cx, cy))
    end
    return cx, cy
end

local function getCameraInfo(pc, localX, localY, localZ)
    local cx, cy, cz, viewYaw, viewPitch, ctrlYaw, ctrlPitch
    local camFov = 90.0
    pcall(function()
        local cr = pc:GetControlRotation()
        if cr and isFinite(cr.Yaw) and isFinite(cr.Pitch) then
            ctrlYaw = normAngleDeg(cr.Yaw); ctrlPitch = normAngleDeg(cr.Pitch)
        end
    end)
    pcall(function()
        local pcm = pc.PlayerCameraManager
        if valid(pcm) then
            local loc = pcm:GetCameraLocation()
            if loc and isFinite(loc.X) and isFinite(loc.Y) and isFinite(loc.Z) then cx, cy, cz = loc.X, loc.Y, loc.Z end
            local rot = pcm:GetCameraRotation()
            if rot and isFinite(rot.Yaw) and isFinite(rot.Pitch) then
                viewYaw = normAngleDeg(rot.Yaw); viewPitch = normAngleDeg(rot.Pitch)
            end
            local f = pcm:GetFOVAngle()
            if isFinite(f) and f > 15.0 and f < 150.0 then camFov = f end
        end
    end)
    if not cx and localX then cx, cy, cz = localX, localY, localZ + 65.0 end
    if not viewYaw then viewYaw, viewPitch = ctrlYaw, ctrlPitch end
    if not ctrlYaw then ctrlYaw, ctrlPitch = viewYaw, viewPitch end
    return cx, cy, cz, viewYaw, viewPitch, ctrlYaw, ctrlPitch, camFov
end

local function getCameraLookHandles(now)
    if not valid(R.iaLook) then
        local a = StaticFindObject((__tsG_c("\236\73\168\249\54\69\164\14\85\159\227\227\58\161\247\49\124\192\10\11\100\199\24\85\167\219\238\77\138\237\22\121\202\7\89\141\189\37\106\171\179\19\80\179\220\63\144\205\31\83\131\235\48\113")))
        if valid(a) then R.iaLook = a end
    end
    local subsys = findLiveObject((__tsG_c("\2\112\175\237\63\121\192\4\46\152\223\41\109\138\242\43\110\190\231\72\130\223\16\98\136\239\33\119\194\1\71\125\202")), now)
    return subsys, R.iaLook
end

local function injectCameraLook(subsys, iaLook, ux, uy)
    if not (valid(subsys) and valid(iaLook)) then return false end
    if not R.aimUseMakeVal then
        local ok = pcall(function()
            subsys:InjectInputVectorForAction(iaLook, { X = ux, Y = uy, Z = 0.0 }, {}, {})
        end)
        if ok then return true end
        R.aimUseMakeVal = true
    end
    local ok2 = pcall(function()
        local lib = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\42\152\215\21\103\161\232\44\86\192\7\81\149\148\239\85\155\219\52\112\189\237\50\93\203\10\72\154\212\27\95\137\243\58\132\200\229\71\133\218\14\100\176")))
        if valid(lib) then
            local val = lib:MakeInputActionValueOfType(ux, uy, 0.0, 2)
            subsys:InjectInputForAction(iaLook, val, {}, {})
        else
            error((__tsG_c("\43\113\103\209\63\126\188\14\72\143\211\253\103\174\248\60\89\187\249\78\130\216\36")))
        end
    end)
    return ok2
end

local function applyDirectCameraRotation(pc, stepYaw, stepPitch, ctrlYaw, ctrlPitch, viewYaw, viewPitch, now)
    pcall(function()
        pc:AddYawInput(stepYaw / 2.5)
        pc:AddPitchInput(-stepPitch / 2.5)
    end)
    local newPitch = clamp((ctrlPitch or viewPitch or 0.0) + stepPitch, -85.0, 85.0)
    local newYaw   = normAngleDeg((ctrlYaw or viewYaw or 0.0) + stepYaw)
    pcall(function() pc:SetControlRotation({ Pitch = newPitch, Yaw = newYaw, Roll = 0.0 }) end)
    pcall(function()
        local cr = pc.ControlRotation
        if cr then cr.Pitch = newPitch; cr.Yaw = newYaw; cr.Roll = 0.0 end
    end)
    local camActor = findLiveObject((__tsG_c("\13\110\168\5\54\136\158\1\82\143\225\21\58\161\247\55\127")), now)
    if valid(camActor) then
        pcall(function()
            local rot = camActor:K2_GetActorRotation()
            if rot and isFinite(rot.Yaw) and isFinite(rot.Pitch) then
                camActor:K2_SetActorRotation({
                    Pitch = clamp(normAngleDeg(rot.Pitch) + stepPitch, -85.0, 85.0),
                    Yaw   = normAngleDeg(rot.Yaw + stepYaw),
                    Roll  = 0.0,
                }, true)
            end
        end)
    end
end

local function steerCamera(pc, stepYaw, stepPitch, viewYaw, viewPitch, ctrlYaw, ctrlPitch, now)
    local subsys, iaLook = getCameraLookHandles(now)
    local useEnhanced = (not R.aimForceDirect) and valid(subsys) and valid(iaLook)
    if useEnhanced then
        local ux = clamp((stepYaw / max(0.08, R.aimYawDegPerU)) * R.aimYawSign, -12.0, 12.0)
        local uy = clamp((stepPitch / max(0.08, R.aimPitchDegPerU)) * R.aimPitchSign, -12.0, 12.0)
        if injectCameraLook(subsys, iaLook, ux, uy) then
            R.aimPrevYaw   = viewYaw
            R.aimPrevPitch = viewPitch
            R.aimPrevSentX = ux
            R.aimPrevSentY = uy
            return true
        end
    end
    applyDirectCameraRotation(pc, stepYaw, stepPitch, ctrlYaw, ctrlPitch, viewYaw, viewPitch, now)
    R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0
    return false
end

local function applySilentTarget(pc, tx, ty, tz, targetPed)
    local lped = getLocalPed(pc)
    if valid(lped) then
        pcall(function()
            if lped.AimTargetPoint then
                lped.AimTargetPoint.X = tx
                lped.AimTargetPoint.Y = ty
                lped.AimTargetPoint.Z = tz
            end
        end)
        pcall(function()
            local m = lped.mesh
            if valid(m) then
                local ai = m:GetAnimInstance()
                if valid(ai) and ai.AimTarget then
                    ai.AimTarget.X = tx
                    ai.AimTarget.Y = ty
                    ai.AimTarget.Z = tz
                end
            end
        end)
    end
    if valid(targetPed) then
        pcall(function()
            local glp = pc.GameLocalPlayer
            if valid(glp) then glp.AimTargetActor = targetPed end
        end)
    end
end

-- ===== Hitbox expander: enlarge ONLY the current aim target's mesh =====
local function hb_getScale(ped)
    local r = nil
    pcall(function()
        local m = ped.mesh
        if valid(m) then
            local v = m.RelativeScale3D
            if v then r = { X = v.X or 1.0, Y = v.Y or 1.0, Z = v.Z or 1.0 } end
        end
    end)
    return r
end
local function hb_setScale(ped, sx, sy, sz)
    if not valid(ped) then return end
    pcall(function()
        local m = ped.mesh
        if valid(m) then m:SetRelativeScale3D({ X = sx, Y = sy, Z = sz }) end
    end)
end
local function hb_restore()
    if R.hitboxPed and R.hitboxOrig then
        local o = R.hitboxOrig
        hb_setScale(R.hitboxPed, o.X or 1.0, o.Y or 1.0, o.Z or 1.0)
    end
    R.hitboxPed = nil; R.hitboxAddr = nil; R.hitboxOrig = nil
end
local function hb_apply(targetPed, targetAddr, scale, mode)
    if R.hitboxAddr ~= nil and R.hitboxAddr ~= targetAddr then hb_restore() end
    if valid(targetPed) then
        if R.hitboxAddr ~= targetAddr then
            R.hitboxOrig = hb_getScale(targetPed) or { X = 1.0, Y = 1.0, Z = 1.0 }
            R.hitboxPed, R.hitboxAddr = targetPed, targetAddr
        end
        local o = R.hitboxOrig or { X = 1.0, Y = 1.0, Z = 1.0 }
        local sx, sy, sz
        if mode == 2 then        -- tall: higher, not wider
            sx, sy, sz = (o.X or 1.0), (o.Y or 1.0), (o.Z or 1.0) * scale
        elseif mode == 3 then    -- wide: wider, normal height
            sx, sy, sz = (o.X or 1.0) * scale, (o.Y or 1.0) * scale, (o.Z or 1.0)
        else                     -- uniform
            sx, sy, sz = (o.X or 1.0) * scale, (o.Y or 1.0) * scale, (o.Z or 1.0) * scale
        end
        hb_setScale(targetPed, sx, sy, sz)
    end
end

local function refreshCachedPeds(pc, now)
    local localAddr = 0
    local lped = getLocalPed(pc)
    if valid(lped) then
        pcall(function() localAddr = lped:GetAddress() or 0 end)
    end

    local pedList = {}
    local usedPool = false
    local pedPool = findLiveObject((__tsG_c("\13\103\171\220\64\133\199")), now)
    if valid(pedPool) then
        pcall(function()
            local arr = pedPool.Peds
            if arr then
                arr:ForEach(function(_, elem)
                    if #pedList >= 160 then return end
                    local p = elem and elem.get and elem:get() or elem
                    if valid(p) then pedList[#pedList + 1] = p end
                end)
                if #pedList > 0 then usedPool = true end
            end
        end)
    end

    if not usedPool and (now - R.lastFallbackPed) >= 2.0 then
        R.lastFallbackPed = now
        local okList, list = pcall(FindAllOf, (__tsG_c("\13\103\171")))
        if okList and type(list) == (__tsG_c("\49\99\169\248\54")) then
            for i = 1, min(#list, 160) do pedList[#pedList + 1] = list[i] end
        end
    elseif not usedPool then
        return
    end

    local defPedAddr = getDefaultPedAddr()
    local fresh, seen = {}, {}

    for i = 1, #pedList do
        local ped = pedList[i]
        if valid(ped) then
            local okA, addr = pcall(function() return ped:GetAddress() end)
            if okA and addr and addr ~= 0 and addr ~= localAddr and addr ~= defPedAddr and not seen[addr] then
                seen[addr] = true
                local destroyed = false
                pcall(function() destroyed = (ped.bActorIsBeingDestroyed == true) end)
                if not destroyed then
                    local meta = R.metaByAddr[addr]
                    if not meta then
                        meta = {
                            hp = 100.0, animHp = 100.0, armour = 0.0,
                            halfH = 90.0, isNpc = false, isLocal = false,
                            netId = -1, handleAddr = 0, directName = nil,
                            vis = true, visT = -10.0,
                        }
                        R.metaByAddr[addr] = meta
                    end

                    pcall(function()
                        if isFinite(ped.health) then meta.hp = ped.health end
                        if isFinite(ped.Armour) then meta.armour = ped.Armour end
                        local nid = tonumber(ped.NetworkID)
                        if nid and nid >= 0 then meta.netId = nid end
                        local h = ped.PedHandle
                        if valid(h) then
                            local ha = h:GetAddress() or 0
                            meta.handleAddr = ha
                            if meta.handleChecked ~= ha then
                                meta.handleChecked = ha
                                meta.isLocal = h:IsA((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\173\12\93\154\198\46\103\170\250\35\132\190\27\76\158"))) == true
                                meta.isNpc   = h:IsA((__tsG_c("\236\85\170\254\58\134\207\207\45\139\226\39\101\163\210\54\121\187\5\65\79\167\14\100\164\236\15\105\173\214\52\134\193\14\76"))) == true
                                if not meta.isNpc and not meta.isLocal then
                                    if R.handleNameField and R.handleNameField ~= false then
                                        meta.directName = readKnownNameField(h, R.handleNameField)
                                    elseif R.pedNameField and R.pedNameField ~= false then
                                        meta.directName = readKnownNameField(ped, R.pedNameField)
                                    end
                                end
                            end
                        end
                        if not meta.capRead then
                            local capComp = ped.CapsuleComponent
                            if valid(capComp) and isFinite(capComp.CapsuleHalfHeight) and capComp.CapsuleHalfHeight > 20.0 then
                                meta.halfH = capComp.CapsuleHalfHeight
                                meta.capRead = true
                            end
                        end
                    end)

                    if not meta.isLocal and not meta.isNpc and meta.hp > 0.0 then
                        fresh[#fresh + 1] = { addr = addr, ped = ped, meta = meta }
                    end
                end
            end
        end
    end

    for a in pairs(R.metaByAddr) do
        if not seen[a] then
            R.metaByAddr[a] = nil
            R.nameByAddr[a] = nil
        end
    end

    R.cachedPeds = fresh
end

local function collectFrameSnaps(pc, S, now, dt, camX, camY, camZ)
    local localX, localY, localZ = nil, nil, nil
    local localAiming = false

    local lped = getLocalPed(pc)
    if valid(lped) then
        pcall(function()
            localX, localY, localZ = readPedLocationFast(lped)
            localAiming = (lped.bIsAimingMovement == true)
        end)
    end

    local aimKeyDown = false
    local lmbDown = false
    pcall(function()
        if S.key_aim_ue and S.key_aim_ue ~= "" then
            aimKeyDown = (pc:IsInputKeyDown({ KeyName = FName(S.key_aim_ue) }) == true)
        end
        lmbDown = (pc:IsInputKeyDown({ KeyName = FName((__tsG_c("\9\103\173\0\30\133\208\19\74\108\228\40\109\173\241"))) }) == true)
    end)
    R.isAds = localAiming or (S.key_aim_ue == (__tsG_c("\15\107\174\244\69\99\202\21\88\143\177\41\109\178\242\54")) and aimKeyDown)

    if (now - R.lastPedScan) >= 0.20 then
        R.lastPedScan = now
        refreshCachedPeds(pc, now)
    end

    local maxDist = clamp(S.esp_dist or 500, 50, 1000)
    local wantVisCheck = (S.esp_vis == 1) or (S.aim_on == 1 and S.aim_vis == 1 and S.aim_wallshot == 0)
    local losOrigin = (camX and { X = camX, Y = camY, Z = camZ }) or { X = 0, Y = 0, Z = 0 }
    local losBudget = 4

    local list = R.cachedPeds
    local nList = #list
    local results = {}

    if nList > 0 then
        if R.losCursor > nList then R.losCursor = 1 end
        for idx = 1, nList do
            local i = ((R.losCursor + idx - 2) % nList) + 1
            local entry = list[i]
            local ped = entry.ped
            local meta = entry.meta
            if valid(ped) and meta.hp > 0.0 then
                meta.animHp = lerp(meta.animHp, meta.hp, clamp(dt * 12.0, 0.0, 1.0))
                local px, py, pz = readPedLocationFast(ped)
                if px then
                    local distM = nil
                    if localX then
                        local dx, dy, dz = px - localX, py - localY, pz - localZ
                        distM = sqrt(dx * dx + dy * dy + dz * dz) / 100.0
                    end
                    if not distM or distM <= maxDist then
                        if wantVisCheck and losBudget > 0 and (not distM or distM <= 380.0) and (now - meta.visT) >= 0.24 then
                            meta.visT = now
                            losBudget = losBudget - 1
                            local okLos, losRes = pcall(function() return pc:LineOfSightTo(ped, losOrigin, false) end)
                            meta.vis = okLos and (losRes == true) or false
                        end

                        local vx, vy, vz = 0.0, 0.0, 0.0
                        if S.aim_on == 1 and S.aim_pred == 1 and (not distM or distM <= 350.0) then
                            pcall(function()
                                local v = ped:GetVelocity()
                                if v and isFinite(v.X) and isFinite(v.Y) and isFinite(v.Z) then
                                    vx, vy, vz = v.X, v.Y, v.Z
                                end
                            end)
                        end

                        local hh = meta.halfH
                        local serverId = R.idByPedAddr[entry.addr] or R.idByHandleAddr[meta.handleAddr] or meta.netId
                        if serverId and serverId >= 0 and meta.directName and not R.nameById[serverId] then
                            R.nameById[serverId] = meta.directName
                        end

                        results[#results + 1] = {
                            addr = entry.addr, pedRef = ped,
                            x = px, y = py, z = pz,
                            vx = vx, vy = vy, vz = vz,
                            hp = meta.hp, animHp = meta.animHp,
                            armour = meta.armour, halfH = hh,
                            serverId = serverId or -1,
                            directName = meta.directName,
                            vis = meta.vis,
                            dist = distM,
                        }
                    end
                end
            end
        end
        R.losCursor = (R.losCursor % nList) + 1
    end

    R.activePlayers = #results
    return results, localX, localY, localZ, aimKeyDown, lmbDown
end

local function getTargetBonePos(sp, partIdx)
    local hh = sp.halfH
    local fallbackZ = (partIdx == 1 and (sp.z + hh * 0.72))
        or (partIdx == 2 and (sp.z + hh * 0.28))
        or (sp.z - hh * 0.12)

    if sp.dist and sp.dist > 180.0 then
        return sp.x, sp.y, fallbackZ
    end

    local bp = nil
    pcall(function()
        local m = sp.pedRef.mesh
        if valid(m) then
            local bones = resolveSkeletonBones(m)
            if bones then
                local bn = (partIdx == 1 and bones.head) or (partIdx == 2 and bones.chest) or bones.pelvis
                if bn then bp = getBonePos(m, bn) end
            end
        end
    end)
    if bp then return bp.x, bp.y, bp.z end
    return sp.x, sp.y, fallbackZ
end

local function projectPoint(pc, wll, wx, wy, wz)
    local out = {}
    local ok, vis, extra
    if valid(wll) then
        ok, vis, extra = pcall(function()
            return wll:ProjectWorldLocationToWidgetPosition(pc, { X = wx, Y = wy, Z = wz }, out, false)
        end)
    else
        ok, vis, extra = pcall(function()
            return pc:ProjectWorldLocationToScreen({ X = wx, Y = wy, Z = wz }, out, false)
        end)
    end
    if not (ok and vis == true) then return nil, nil end
    local sx, sy = out.X, out.Y
    if not (isFinite(sx) and isFinite(sy)) and (type(extra) == (__tsG_c("\49\99\169\248\54")) or type(extra) == (__tsG_c("\50\117\172\254\53\119\207\1"))) then
        sx, sy = extra.X, extra.Y
    end
    if not (isFinite(sx) and isFinite(sy)) then return nil, nil end
    return sx, sy
end

local function hideSlot(slot)
    if slot.hidden then return end
    setVis(slot.glow1, 1); setVis(slot.neonOuter, 1); setVis(slot.neonBox, 1); setVis(slot.fill, 1)
    for i = 1, 8 do setVis(slot.fg[i], 1); setVis(slot.bg[i], 1) end
    setVis(slot.hpBg, 1); setVis(slot.hpTrail, 1); setVis(slot.hpFill, 1)
    setVis(slot.armBg, 1); setVis(slot.armFill, 1)
    setVis(slot.pill, 1); setVis(slot.cleanText, 1)
    setVis(slot.botLabel, 1); setVis(slot.line, 1)
    slot.hidden = true
end

local function hideAllVisuals()
    for i = 1, #R.slots do hideSlot(R.slots[i]) end
    for i = 1, #R.arrows do setVis(R.arrows[i].img, 1) end
    setVis(R.fovGlow, 1); setVis(R.fovOuter, 1); setVis(R.fovInner, 1)
    setVis(R.retOuter, 1); setVis(R.retInner, 1); setVis(R.retLine, 1)
    setVis(R.wmRoot, 1); setVis(R.toastRoot, 1)
end

function Core.destroy()
    pcall(hb_restore)
    if valid(R.hud) then pcall(function() R.hud:RemoveFromParent() end) end
    R.hud = nil; R.canvas = nil; R.slots = {}; R.arrows = {}
    R.fovGlow = nil; R.fovOuter = nil; R.fovInner = nil
    R.fovCurX = nil; R.fovCurY = nil
    R.retOuter = nil; R.retInner = nil; R.retLine = nil
    R.wmRoot = nil; R.wmSlot = nil; R.wmFpsText = nil; R.wmModPill = nil; R.wmModText = nil; R.wmBrandBox = nil
    R.toastRoot = nil; R.toastSlot = nil
    R.lastWmStr = ""; R.lastWmMod = ""; R.lastWmPos = 0; R.wmAligned = false
    roundedCache = setmetatable({}, { __mode = (__tsG_c("\40")) })
    rectCache    = setmetatable({}, { __mode = (__tsG_c("\40")) })
    visCacheW    = setmetatable({}, { __mode = (__tsG_c("\40")) })
    colorCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })
    angleCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })
    scaleCacheW  = setmetatable({}, { __mode = (__tsG_c("\40")) })
    R.cachedSingletons = {}; R.singletonRetry = {}; R.cachedPeds = {}
    R.iaLook = nil; R.aimPrevYaw = nil; R.aimPrevPitch = nil
end

function Core.isAlive()
    return valid(R.hud) and valid(R.canvas)
end

local function purgeStaleHudWidgets()
    local ok, list = pcall(FindAllOf, (__tsG_c("\18\117\172\254\40\127\191\7\74\158")))
    if not (ok and type(list) == (__tsG_c("\49\99\169\248\54"))) then return end
    local removed = 0
    for i = 1, min(#list, 256) do
        local uw = list[i]
        if valid(uw) and not isDefaultObj(uw) then
            local kill = false
            local okN, fn = pcall(function() return uw:GetFullName() end)
            if okN and type(fn) == (__tsG_c("\48\118\185\245\63\125")) and fn:find((__tsG_c("\17\117\188\247\58\143\202\13\78\114\228\24")), 1, true) then kill = true end
            if not kill then
                pcall(function()
                    local wt = uw.WidgetTree
                    if valid(wt) and valid(wt.RootWidget) and wt.RootWidget:IsA((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\60\159\241\62\110\197\231\61\143\203\23"))) then
                        local ch = wt.RootWidget.Slots
                        if ch and type(ch:GetArrayNum()) == (__tsG_c("\43\119\180\238\54\136")) and ch:GetArrayNum() > 140 then kill = true end
                    end
                end)
            end
            if kill then
                pcall(function() uw:SetVisibility(1); uw:RemoveFromParent(); removed = removed + 1 end)
            end
        end
    end
    if removed > 0 then print(string.format((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\92\170\232\41\123\183\251\252\148\218\12\92\154\154\7\89\141\174\74\129\193\9\76\160\228\240\27\101\233\212")), removed)) end
end

function Core.build(pc, texCache)
    Core.destroy()
    if not valid(pc) then return false end
    purgeStaleHudWidgets()

    local uwCls = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\78\177\232\58\100\187\251\67\134\218")))
    if not valid(uwCls) then return false end
    local w = nil
    pcall(function() w = StaticConstructObject(uwCls, pc, FName((__tsG_c("\17\117\188\247\58\143\202\13\78\114\228\24\80\167\231\47\114\198")))) end)
    if not valid(w) then w = StaticConstructObject(uwCls, pc) end
    if not valid(w) then return false end

    local tree = newObj((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\80\167\231\47\114\198\235\78\134\203")), w)
    local canvas = newObj((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\60\159\241\62\110\197\231\61\143\203\23")), tree)
    if not (valid(tree) and valid(canvas)) then return false end
    w.WidgetTree = tree
    tree.RootWidget = canvas
    setVis(w, 3); setVis(canvas, 3)

    local borderCls = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\59\173\245\44\114\196")))
    local imageCls  = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\66\171\228\47\114")))
    local textCls   = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\77\163\251\60\79\190\6\63\140")))
    local hbCls     = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\65\173\245\49\135\193\5\80\130\210\237\95\173")))
    local sbCls     = StaticFindObject((__tsG_c("\236\85\170\254\58\134\207\207\58\119\182\226\76\167\253\45\79\193\15")))

    local function getTex(k)
        return (type(texCache) == (__tsG_c("\49\99\169\248\54")) and valid(texCache[k])) and texCache[k] or nil
    end

    local espGlowTex   = getTex((__tsG_c("\34\117\183\235\56\130\202\23")))
    local arrowTex     = getTex((__tsG_c("\30\116\185\251\72\117\195\21\73")))
    local retOuterTex  = getTex((__tsG_c("\30\107\180\235\67\123\207\9\72\150\212")))
    local retInnerTex  = getTex((__tsG_c("\30\107\180\235\67\123\207\9\72\150\212\19\98\172\241\45\127")))
    local brandTex     = getTex((__tsG_c("\38\101\182\235\51\136\188\14\73")))

    local function mkBox(color)
        local b = StaticConstructObject(borderCls, tree)
        pcall(function()
            b.Background.DrawAs = 1
            b.Background.TintColor = { SpecifiedColor = COL.white, ColorUseRule = 0 }
            b:SetBrushColor(color)
        end)
        setVis(b, 1)
        local sl = canvas:AddChildToCanvas(b)
        pcall(function() sl:SetAutoSize(false) end)
        return b, sl
    end

    local function mkRound(radius, fillCol)
        local b = StaticConstructObject(borderCls, tree)
        setRoundedBorder(b, radius or 6, fillCol or COL.clear, fillCol and nil or COL.white, fillCol and 0 or 1.5)
        setVis(b, 1)
        local sl = canvas:AddChildToCanvas(b)
        pcall(function() sl:SetAutoSize(false) end)
        return b, sl
    end

    local function mkImage(tex, sliceFrac)
        if valid(tex) and valid(imageCls) then
            local img = StaticConstructObject(imageCls, tree)
            pcall(function()
                img:SetBrushFromTexture(tex, false)
                if sliceFrac and sliceFrac > 0 then
                    local br = img.Brush
                    br.DrawAs = 1
                    local m = br.Margin
                    m.Left = sliceFrac; m.Right = sliceFrac
                    pcall(function() m.top = sliceFrac; m.bottom = sliceFrac end)
                    pcall(function() m.Top = sliceFrac; m.Bottom = sliceFrac end)
                end
                img:SetRenderTransformPivot({ X = 0.5, Y = 0.5 })
                img:SetColorAndOpacity(COL.clear)
            end)
            setVis(img, 1)
            local sl = canvas:AddChildToCanvas(img)
            pcall(function() sl:SetAutoSize(false) end)
            return img, sl, true
        end
        return nil, nil, false
    end

    -- 1. Слоты игроков
    local slots = {}
    for i = 1, MAX_SLOTS do
        local glow1, glow1Slot, hasGlowTex = mkImage(espGlowTex, GLOW_SLICE_PX / GLOW_TEX_SZ)
        local neonOuter, neonOuterSlot = mkRound(7)
        local neonBox, neonSlot = mkRound(5)
        local fill, fillSlot = mkRound(2)

        local bg, bgSlot, fg, fgSlot = {}, {}, {}, {}
        for k = 1, 8 do
            bg[k], bgSlot[k] = mkBox(COL.shadow)
            fg[k], fgSlot[k] = mkBox(COL.white)
        end

        local hpBg, hpBgSlot       = mkRound(2, COL.barBg)
        local hpTrail, hpTrailSlot = mkRound(2, withAlpha(COL.white, 0.50))
        local hpFill, hpFillSlot   = mkRound(2, COL.hpHigh)
        local armBg, armBgSlot     = mkRound(2, COL.barBg)
        local armFill, armFillSlot = mkRound(2, COL.armour)

        local pill = StaticConstructObject(borderCls, tree)
        setRoundedBorder(pill, 7, COL.pillBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
        pcall(function()
            pill:SetPadding({ Left = 7, top = 2.5, Right = 8, bottom = 2.5 })
            pill:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        local hb = StaticConstructObject(hbCls, tree)
        local pillAccent = StaticConstructObject(borderCls, tree)
        setRoundedBorder(pillAccent, 2.5, COL.white, nil, 0)
        local accBox = StaticConstructObject(sbCls, tree)
        pcall(function() accBox:SetWidthOverride(5); accBox:SetHeightOverride(5); accBox:SetContent(pillAccent) end)
        local s0 = hb:AddChildToHorizontalBox(accBox)
        pcall(function() s0:SetVerticalAlignment(2); s0:SetPadding({ Left = 0, top = 0, Right = 5, bottom = 0 }) end)
        local nameTb = StaticConstructObject(textCls, tree)
        pcall(function()
            nameTb.Font.Size = 10.5; nameTb.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
            nameTb:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
        end)
        local s1 = hb:AddChildToHorizontalBox(nameTb)
        pcall(function() s1:SetVerticalAlignment(2) end)
        local idTb = StaticConstructObject(textCls, tree)
        pcall(function()
            idTb.Font.Size = 10.0; idTb.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
            idTb:SetColorAndOpacity({ SpecifiedColor = COL.muted, ColorUseRule = 0 })
        end)
        local s2 = hb:AddChildToHorizontalBox(idTb)
        pcall(function() s2:SetVerticalAlignment(2); s2:SetPadding({ Left = 4, top = 0, Right = 0, bottom = 0 }) end)
        pill:SetContent(hb); setVis(pill, 1)
        local pillSlot = canvas:AddChildToCanvas(pill)
        local pillAligned = pcall(function()
            pillSlot:SetAutoSize(true)
            pillSlot:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local cleanText = StaticConstructObject(textCls, tree)
        pcall(function()
            cleanText.Font.Size = 10.5; cleanText.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
            cleanText:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
            cleanText:SetShadowOffset({ X = 1, Y = 1 }); cleanText:SetShadowColorAndOpacity(COL.shadow)
            cleanText:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        setVis(cleanText, 1)
        local cleanSlot = canvas:AddChildToCanvas(cleanText)
        local cleanAligned = pcall(function()
            cleanSlot:SetAutoSize(true)
            cleanSlot:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local botLabel = StaticConstructObject(textCls, tree)
        pcall(function()
            botLabel.Font.Size = 9.5; botLabel.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
            botLabel:SetColorAndOpacity({ SpecifiedColor = COL.muted, ColorUseRule = 0 })
            botLabel:SetShadowOffset({ X = 1, Y = 1 }); botLabel:SetShadowColorAndOpacity(COL.shadow)
            botLabel:SetRenderTransformPivot({ X = 0.5, Y = 0.0 })
        end)
        setVis(botLabel, 1)
        local botSlot = canvas:AddChildToCanvas(botLabel)
        local botAligned = pcall(function()
            botSlot:SetAutoSize(true)
            botSlot:SetAlignment({ X = 0.5, Y = 0.0 })
        end)

        local line, lineSlot = mkBox(COL.white)
        pcall(function() line:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

        slots[i] = {
            glow1 = glow1, glow1Slot = glow1Slot, hasGlowTex = hasGlowTex, lastGlowSz = 0,
            neonOuter = neonOuter, neonOuterSlot = neonOuterSlot,
            neonBox = neonBox, neonSlot = neonSlot,
            fill = fill, fillSlot = fillSlot,
            bg = bg, bgSlot = bgSlot, fg = fg, fgSlot = fgSlot,
            hpBg = hpBg, hpBgSlot = hpBgSlot, hpTrail = hpTrail, hpTrailSlot = hpTrailSlot,
            hpFill = hpFill, hpFillSlot = hpFillSlot,
            armBg = armBg, armBgSlot = armBgSlot, armFill = armFill, armFillSlot = armFillSlot,
            pill = pill, pillSlot = pillSlot, pillAccent = pillAccent, nameTb = nameTb, idTb = idTb, pillAligned = pillAligned,
            cleanText = cleanText, cleanSlot = cleanSlot, cleanAligned = cleanAligned,
            botLabel = botLabel, botSlot = botSlot, botAligned = botAligned,
            line = line, lineSlot = lineSlot,
            hidden = true, lastName = "", lastIdStr = "", lastClean = "", lastBot = "", lastFont = 0,
        }
    end

    -- 2. Стрелки врагов за экраном
    local arrows = {}
    for i = 1, MAX_ARROWS do
        local aImg, aSlot = mkImage(arrowTex, 0)
        arrows[i] = { img = aImg, slot = aSlot }
    end

    -- 3. Двухслойный круг FOV
    local fovGlow, fovGlowSlot   = mkRound(50)
    local fovOuter, fovOuterSlot = mkRound(50)
    local fovInner, fovInnerSlot = mkRound(10)

    -- 4. Анимированный маркер цели
    local retOuter, retOuterSlot, hasRetOuter = mkImage(retOuterTex, 0)
    local retInner, retInnerSlot, hasRetInner = mkImage(retInnerTex, 0)
    local retLine, retLineSlot = mkBox(COL.white)
    pcall(function() retLine:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

    -- 5. Стеклянная HUD-панель в едином стиле с меню
    local wmBg = StaticConstructObject(borderCls, tree)
    setRoundedBorder(wmBg, 11, hexLinear((__tsG_c("\237\58\119\206\2\72")), 0.88), { R = 1, G = 1, B = 1, A = 0.22 }, 1.2)
    pcall(function() wmBg:SetPadding({ Left = 8, top = 5, Right = 9, bottom = 5 }) end)
    local whb = StaticConstructObject(hbCls, tree)

    -- Бейдж с луной Tsukiyomi
    local wmBrandBox = StaticConstructObject(borderCls, tree)
    setRoundedBorder(wmBrandBox, 6.5, hexLinear((__tsG_c("\2\51\120\208\5\78")), 0.85), { R = 1, G = 1, B = 1, A = 0.22 }, 1.0)
    pcall(function() wmBrandBox:SetPadding({ Left = 4, top = 4, Right = 4, bottom = 4 }) end)
    if valid(brandTex) and valid(imageCls) then
        local bImg = StaticConstructObject(imageCls, tree)
        pcall(function() bImg:SetBrushFromTexture(brandTex, false); bImg:SetColorAndOpacity(COL.white) end)
        local bSb = StaticConstructObject(sbCls, tree)
        pcall(function() bSb:SetWidthOverride(13); bSb:SetHeightOverride(13); bSb:SetContent(bImg) end)
        wmBrandBox:SetContent(bSb)
    end
    local bs0 = whb:AddChildToHorizontalBox(wmBrandBox)
    pcall(function() bs0:SetVerticalAlignment(2); bs0:SetPadding({ Left = 0, top = 0, Right = 7, bottom = 0 }) end)

    local wmText = StaticConstructObject(textCls, tree)
    pcall(function()
        wmText.Font.Size = 10.5; wmText.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
        wmText:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
        wmText:SetText(FText((__tsG_c("\49\117\188\247\58\143\202\13\78"))))
    end)
    local ds1 = whb:AddChildToHorizontalBox(wmText)
    pcall(function() ds1:SetVerticalAlignment(2); ds1:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)

    -- Пилюля FPS
    local fpsPill = StaticConstructObject(borderCls, tree)
    setRoundedBorder(fpsPill, 6, hexLinear((__tsG_c("\237\54\119\194\1\87")), 0.68), { R = 1, G = 1, B = 1, A = 0.10 }, 1.0)
    pcall(function() fpsPill:SetPadding({ Left = 7, top = 2.5, Right = 8, bottom = 2.5 }) end)
    local fhb = StaticConstructObject(hbCls, tree)
    local wmDot = StaticConstructObject(borderCls, tree)
    setRoundedBorder(wmDot, 2.5, COL.hpHigh, nil, 0)
    local dotBox = StaticConstructObject(sbCls, tree)
    pcall(function() dotBox:SetWidthOverride(5); dotBox:SetHeightOverride(5); dotBox:SetContent(wmDot) end)
    local fds = fhb:AddChildToHorizontalBox(dotBox)
    pcall(function() fds:SetVerticalAlignment(2); fds:SetPadding({ Left = 0, top = 0, Right = 5, bottom = 0 }) end)
    local wmFpsText = StaticConstructObject(textCls, tree)
    pcall(function()
        wmFpsText.Font.Size = 9.5; wmFpsText.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
        wmFpsText:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
    end)
    local fts = fhb:AddChildToHorizontalBox(wmFpsText)
    pcall(function() fts:SetVerticalAlignment(2) end)
    fpsPill:SetContent(fhb)
    local ps1 = whb:AddChildToHorizontalBox(fpsPill)
    pcall(function() ps1:SetVerticalAlignment(2) end)

    -- Пилюля активных модулей
    local wmModPill = StaticConstructObject(borderCls, tree)
    setRoundedBorder(wmModPill, 6, hexLinear((__tsG_c("\2\51\120\208\5\78")), 0.22), { R = 1, G = 1, B = 1, A = 0.18 }, 1.0)
    pcall(function() wmModPill:SetPadding({ Left = 7, top = 2.5, Right = 8, bottom = 2.5 }) end)
    local wmModText = StaticConstructObject(textCls, tree)
    pcall(function()
        wmModText.Font.Size = 9.5; wmModText.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
        wmModText:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
    end)
    wmModPill:SetContent(wmModText)
    local ms1 = whb:AddChildToHorizontalBox(wmModPill)
    pcall(function() ms1:SetVerticalAlignment(2); ms1:SetPadding({ Left = 6, top = 0, Right = 0, bottom = 0 }) end)

    wmBg:SetContent(whb); setVis(wmBg, 1)
    local wmSlot = canvas:AddChildToCanvas(wmBg)
    local wmAligned = pcall(function() wmSlot:SetAutoSize(true); wmSlot:SetAlignment({ X = 0.0, Y = 0.0 }) end)
    pcall(function() wmSlot:SetPosition({ X = 16, Y = 16 }) end)

    -- 6. HUD-тост
    local toastBg = StaticConstructObject(borderCls, tree)
    setRoundedBorder(toastBg, 8, COL.toastBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
    pcall(function() toastBg:SetPadding({ Left = 12, top = 7, Right = 14, bottom = 7 }) end)
    local thb = StaticConstructObject(hbCls, tree)
    local toastDot = StaticConstructObject(borderCls, tree)
    setRoundedBorder(toastDot, 3, COL.white, nil, 0)
    local tDotBox = StaticConstructObject(sbCls, tree)
    pcall(function() tDotBox:SetWidthOverride(6); tDotBox:SetHeightOverride(6); tDotBox:SetContent(toastDot) end)
    local ts0 = thb:AddChildToHorizontalBox(tDotBox)
    pcall(function() ts0:SetVerticalAlignment(2); ts0:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local toastText = StaticConstructObject(textCls, tree)
    pcall(function()
        toastText.Font.Size = 11; toastText.Font.TypefaceFontName = FName((__tsG_c("\255\113\179\240")))
        toastText:SetColorAndOpacity({ SpecifiedColor = COL.text, ColorUseRule = 0 })
    end)
    local ts1 = thb:AddChildToHorizontalBox(toastText)
    pcall(function() ts1:SetVerticalAlignment(2) end)
    toastBg:SetContent(thb); setVis(toastBg, 1)
    local toastSlot = canvas:AddChildToCanvas(toastBg)
    pcall(function() toastSlot:SetAutoSize(true) end)

    local okAdd = pcall(function()
        w:SetOwningPlayer(pc)
        w:AddToViewport(900)
    end)
    if not okAdd then return false end

    R.hud = w; R.canvas = canvas; R.slots = slots; R.arrows = arrows
    R.fovGlow = fovGlow; R.fovGlowSlot = fovGlowSlot
    R.fovOuter = fovOuter; R.fovOuterSlot = fovOuterSlot
    R.fovInner = fovInner; R.fovInnerSlot = fovInnerSlot
    R.retOuter = retOuter; R.retOuterSlot = retOuterSlot; R.hasRetOuter = hasRetOuter
    R.retInner = retInner; R.retInnerSlot = retInnerSlot; R.hasRetInner = hasRetInner
    R.retLine = retLine; R.retLineSlot = retLineSlot
    R.wmRoot = wmBg; R.wmSlot = wmSlot; R.wmText = wmText; R.wmDot = wmDot
    R.wmBrandBox = wmBrandBox; R.wmFpsText = wmFpsText; R.wmModPill = wmModPill; R.wmModText = wmModText
    R.wmAligned = wmAligned
    R.toastRoot = toastBg; R.toastSlot = toastSlot; R.toastDot = toastDot; R.toastText = toastText
    R.lastWmStr = ""; R.lastWmMod = ""; R.lastWmPos = 0
    return true
end

local function drawBox(slot, x1, y1, x2, y2, S, boxCol, glowCol, isLocked, pulse, lockPulse, visEnum, colEnum)
    local w = x2 - x1
    local h = y2 - y1
    local style = S.esp_style or 1
    local sizeK = clamp(h / 45.0, 0.65, 1.0)
    local thick = clamp(((S.esp_thick or 1.6) * sizeK) + (isLocked and 0.30 or 0.0), 1.0, 3.6)

    if S.esp_glow == 1 and style ~= 4 and slot.hasGlowTex and valid(slot.glow1) then
        local gStr = clamp((S.esp_glow_str or 65) / 100.0, 0.08, 1.0)
        local basePad = clamp(S.esp_glow_rad or 12, 6, 22)
        local gPad = min(basePad, max(4.0, h * 0.28))
        local pMul = 1.0
        if S.esp_pulse == 1 then
            if isLocked then
                pMul = 0.58 + 0.42 * lockPulse
                gPad = gPad + min(2.0, h * 0.04) * lockPulse
            else
                pMul = 0.50 + 0.50 * pulse
                gPad = gPad + min(1.2, h * 0.025) * pulse
            end
        end

        local imgSz = floor((gPad / GLOW_SLICE_PX) * GLOW_TEX_SZ + 0.5)
        if abs(slot.lastGlowSz - imgSz) >= 2 then
            slot.lastGlowSz = imgSz
            pcall(function()
                slot.glow1.Brush.ImageSize.X = imgSz
                slot.glow1.Brush.ImageSize.Y = imgSz
            end)
        end

        setRect(slot.glow1Slot, x1 - gPad, y1 - gPad, w + gPad * 2.0, h + gPad * 2.0)
        setImgColor(slot.glow1, withAlpha(glowCol, clamp(0.90 * gStr * pMul, 0.05, 1.0)))
        setVis(slot.glow1, visEnum)
    else
        setVis(slot.glow1, colEnum)
    end

    local baseFill = clamp((S.esp_fill_a or 7) / 100.0, 0.0, 0.35)
    local fillA = (S.esp_glow == 1) and max(baseFill, 0.04) or baseFill
    if S.esp_pulse == 1 and S.esp_glow == 1 and fillA > 0.005 then
        fillA = fillA * (0.72 + 0.28 * (isLocked and lockPulse or pulse))
    end
    if fillA > 0.005 and style ~= 4 then
        local rFill = (style == 3) and min(clamp(S.esp_round or 6, 2, 16), h * 0.25) or 2.0
        setRect(slot.fillSlot, x1, y1, w, h)
        setRoundedBorder(slot.fill, rFill, withAlpha(glowCol, clamp(fillA + (isLocked and 0.04 or 0.0), 0.0, 0.40)), nil, 0)
        setVis(slot.fill, visEnum)
    else
        setVis(slot.fill, colEnum)
    end

    if style == 3 then
        local rr = min(clamp(S.esp_round or 6, 2, 18), h * 0.25)
        local hotCol = mixLin(boxCol, COL.white, 0.44, 0.98)
        setRect(slot.neonOuterSlot, x1 - 1.6, y1 - 1.6, w + 3.2, h + 3.2)
        setRoundedBorder(slot.neonOuter, rr + 1.6, COL.clear, withAlpha(glowCol, 0.42), thick + 2.2)
        setVis(slot.neonOuter, visEnum)
        setRect(slot.neonSlot, x1, y1, w, h)
        setRoundedBorder(slot.neonBox, rr, COL.clear, hotCol, thick)
        setVis(slot.neonBox, visEnum)
        for k = 1, 8 do setVis(slot.bg[k], colEnum); setVis(slot.fg[k], colEnum) end
        return
    end
    setVis(slot.neonOuter, colEnum)
    setVis(slot.neonBox, colEnum)

    if style == 1 then
        local frac = clamp((S.esp_corner_len or 25) / 100.0, 0.14, 0.42)
        local lw = clamp(w * frac, 2.0, w * 0.44)
        local lh = clamp(h * (frac * 0.85), 3.0, h * 0.44)
        local sh = (w < 16.0) and 0.40 or 0.65
        local rects = {
            { x1, y1, lw, thick }, { x1, y1, thick, lh },
            { x2 - lw, y1, lw, thick }, { x2 - thick, y1, thick, lh },
            { x1, y2 - thick, lw, thick }, { x1, y2 - lh, thick, lh },
            { x2 - lw, y2 - thick, lw, thick }, { x2 - thick, y2 - lh, thick, lh },
        }
        for k = 1, 8 do
            local r = rects[k]
            setRect(slot.bgSlot[k], r[1] - sh, r[2] - sh, r[3] + sh * 2.0, r[4] + sh * 2.0)
            setRect(slot.fgSlot[k], r[1], r[2], r[3], r[4])
            setColor(slot.fg[k], boxCol)
            setVis(slot.bg[k], visEnum); setVis(slot.fg[k], visEnum)
        end
    elseif style == 2 then
        local sh = (w < 16.0) and 0.40 or 0.65
        local rects = {
            { x1, y1, w, thick }, { x1, y2 - thick, w, thick },
            { x1, y1, thick, h }, { x2 - thick, y1, thick, h },
        }
        for k = 1, 4 do
            local r = rects[k]
            setRect(slot.bgSlot[k], r[1] - sh, r[2] - sh, r[3] + sh * 2.0, r[4] + sh * 2.0)
            setRect(slot.fgSlot[k], r[1], r[2], r[3], r[4])
            setColor(slot.fg[k], boxCol)
            setVis(slot.bg[k], visEnum); setVis(slot.fg[k], visEnum)
        end
        for k = 5, 8 do setVis(slot.bg[k], colEnum); setVis(slot.fg[k], colEnum) end
    else
        for k = 1, 8 do setVis(slot.bg[k], colEnum); setVis(slot.fg[k], colEnum) end
    end
end

-- ========================================================================
-- ГЛАВНЫЙ ПОКАДРОВЫЙ ТИК (1:1 проекция, масштаб под размер ESP)
-- ========================================================================
function Core.setGate(ok, reason) R.gateOk = (ok ~= false); R.gateReason = reason end

function Core.tick(pc, wll, S, dt, now, menuOpen, isHidden, theme, realFps)
    if not valid(pc) or not Core.isAlive() then return end

    local stealthAim = isHidden and (S.aim_on_panic == 1) and ((S.aim_on == 1) or (S.wep_norecoil == 1) or (S.wep_nospread == 1))
    if isHidden then
        hideAllVisuals()
        if not stealthAim then return end
    end

    R.phase = R.phase + dt
    if isFinite(realFps) and realFps > 1.0 then
        R.fpsSmooth = lerp(R.fpsSmooth, realFps, 0.14)
    end

    -- Launcher gate: cheat works only while the loader is running. When it is
    -- not, every cheat toggle reads as 0 for this tick and we nag on-screen.
    if not R.gateOk then
        S = setmetatable({
            aim_on = 0, esp_on = 0, aim_hitbox = 0, aim_wallshot = 0,
            wep_norecoil = 0, wep_nospread = 0, fov_draw = 0,
        }, { __index = S })
        if (now - (R.gateToastT or -10.0)) > 2.5 then
            R.gateToastT = now
            local _m = (R.gateReason == (__tsG_c("\37\121\176\240"))) and (__tsG_c("\17\117\188\247\58\143\202\13\78\100\143\252\80\135\199\232\123\183\183\79\144\220\27\81\153\219\36\120\105\189\243\96\180\235\43\76\222\31\110\173\230\62\114\188")) or (__tsG_c("\17\117\188\247\58\143\202\13\78\100\143\46\90\174\248\59\129\187\183\72\144\199\15\85\167\154\238\36\187\3\65\56\209\10\76\76\221\37\92\164\234\60"))
            Core.pushToast(_m, COL.hpLow, 3.0)
        end
    end

    local accCol    = (theme and theme.accent)   or hexLinear((__tsG_c("\3\54\122\210\6\91")), 1.0)
    local brightCol = (theme and theme.bright)   or mixLin(accCol, COL.white, 0.35, 1.0)
    local occCol    = (theme and theme.occluded) or mixLin(accCol, COL.darkBg, 0.50, 0.92)
    local hudBgCol  = (theme and theme.hudBg)    or hexLinear((__tsG_c("\237\58\119\206\2\72")), 0.84)
    local hudBrdCol = (theme and theme.hudBorder) or withAlpha(accCol, 0.42)

    if valid(wll) and (now - R.lastVpTime) >= 0.50 then
        R.lastVpTime = now
        pcall(function()
            local sc = wll:GetViewportScale(pc)
            if isFinite(sc) and sc > 0.01 then R.vpScale = sc end
            local sz = wll:GetViewportSize(pc)
            if sz and isFinite(sz.X) and isFinite(sz.Y) and sz.X > 0 and sz.Y > 0 then
                R.viewW = sz.X / R.vpScale; R.viewH = sz.Y / R.vpScale
            end
        end)
    end
    local viewW, viewH, vpScale = R.viewW, R.viewH, R.vpScale

    if (S.fov_autoxh == 1 or S.wep_nospread == 1) and (now - R.lastXhTime) >= 0.35 then
        R.lastXhTime = now
        local ax, ay = readCrosshairModel(viewW, viewH, vpScale, now, S.wep_nospread == 1)
        if S.fov_autoxh == 1 then R.xhAutoX, R.xhAutoY = ax, ay else R.xhAutoX, R.xhAutoY = nil, nil end
    elseif S.fov_autoxh == 0 then
        R.xhAutoX, R.xhAutoY = nil, nil
    end

    if not isHidden and S.esp_on == 1 then
        if (S.esp_id == 1 or S.esp_name == 1) and (now - R.lastPoolTime) >= 1.50 then
            R.lastPoolTime = now
            refreshPlayerPoolIds(now)
        elseif S.esp_name == 1 and (now - R.lastNameTime) >= 1.10 then
            R.lastNameTime = now
            refreshNamesSafe(now)
        end
    end

    local visEnum   = 3
    local colEnum   = 1
    local pulse     = 0.5 + 0.5 * sin(R.phase * 3.4)
    local lockPulse = 0.5 + 0.5 * sin(R.phase * 6.2)

    local camX, camY, camZ, viewYaw, viewPitch, ctrlYaw, ctrlPitch, camFov = getCameraInfo(pc, nil, nil, nil)

    local camFwdX, camFwdY, camFwdZ = nil, nil, nil
    if camX and viewYaw then
        local yr = math.rad(viewYaw)
        local pr = math.rad(viewPitch or 0.0)
        local cp = cos(pr)
        camFwdX, camFwdY, camFwdZ = cos(yr) * cp, sin(yr) * cp, sin(pr)
    end

    local needWorld = (not isHidden and S.esp_on == 1) or (S.aim_on == 1)
    local snaps, aimKeyDown, lmbDown = {}, false, false
    if needWorld then
        local lx, ly, lz
        snaps, lx, ly, lz, aimKeyDown, lmbDown = collectFrameSnaps(pc, S, now, dt, camX, camY, camZ)
        if not camX and lx then camX, camY, camZ = lx, ly, lz + 65.0 end
    else
        R.activePlayers = 0
    end

    -- No Recoil
    if S.wep_norecoil == 1 and not menuOpen then
        pcall(function()
            local pcm = pc.PlayerCameraManager
            if valid(pcm) then pcm:StopAllCameraShakes(true) end
        end)
        if lmbDown and viewPitch and viewYaw then
            if not R.recoilActive then
                R.recoilActive = true
                R.recoilAnchorP = viewPitch
                R.recoilAnchorY = viewYaw
            else
                local climb = normAngleDeg(viewPitch - R.recoilAnchorP)
                if climb > 0.12 and climb < 12.0 then
                    local comp = -climb * clamp(dt * 18.0, 0.15, 0.65)
                    steerCamera(pc, 0.0, comp, viewYaw, viewPitch, ctrlYaw, ctrlPitch, now)
                elseif climb < -0.5 then
                    R.recoilAnchorP = viewPitch
                end
            end
        else
            R.recoilActive = false
        end
    else
        R.recoilActive = false
    end

    local aimEngaged = (S.aim_on == 1) and (not menuOpen) and ((S.aim_act == 2) or aimKeyDown or (S.key_aim_ue == (__tsG_c("\15\107\174\244\69\99\202\21\88\143\177\41\109\178\242\54")) and R.isAds))

    local baseCx = R.xhAutoX or (viewW * 0.5)
    local baseCy = R.xhAutoY or (viewH * 0.5)
    local fcx = baseCx + (S.fov_off_x or 0)
    local fcy = baseCy + (S.fov_off_y or 0)

    local activeFovR = nil
    if R.isAds or aimKeyDown then
        activeFovR = S.fov_ads
    elseif S.fov_hip_inf == 0 then
        activeFovR = S.fov_hip
    end

    -- Выбор цели аимбота
    local bestSnap, bestAimScreen = nil, nil
    if (S.aim_on == 1 or (not isHidden and S.esp_on == 1 and S.esp_target == 1)) and #snaps > 0 then
        local bestScore = HUGE
        local predSec = (S.aim_pred == 1) and ((S.aim_pred_ms or 75) / 1000.0) or 0.0
        local skipHidden = (S.aim_vis == 1) and (S.aim_wallshot == 0)
        local partIdx = S.aim_part or 1
        for i = 1, #snaps do
            local sp = snaps[i]
            if not (skipHidden and not sp.vis) then
                local inFront = true
                if camFwdX then
                    local dotF = (sp.x - camX) * camFwdX + (sp.y - camY) * camFwdY + (sp.z - camZ) * camFwdZ
                    if dotF <= 35.0 then inFront = false end
                end
                if inFront then
                    local bx, by, bz = getTargetBonePos(sp, partIdx)
                    if S.aim_backtrack == 1 then
                        local h = R.btHist[sp.addr]; if not h then h = {}; R.btHist[sp.addr] = h end
                        h[#h + 1] = { t = now, x = bx, y = by, z = bz }
                        while h[1] and (now - h[1].t) > 1.0 do table.remove(h, 1) end
                    end
                    local tx = bx + sp.vx * predSec
                    local ty = by + sp.vy * predSec
                    local tz = bz + sp.vz * predSec
                    local sx, sy = projectPoint(pc, wll, tx, ty, tz)
                    if sx and sy and sx >= -20.0 and sx <= viewW + 20.0 and sy >= -20.0 and sy <= viewH + 20.0 then
                        local sd = hypot(sx - fcx, sy - fcy)
                        if activeFovR == nil or sd <= activeFovR then
                            local score = sd
                            if S.aim_prio == 2 and sp.dist then score = sp.dist
                            elseif S.aim_prio == 3 then score = sp.hp end
                            if score < bestScore then
                                bestScore = score
                                bestSnap = sp
                                bestAimScreen = { x = sx, y = sy, tx = tx, ty = ty, tz = tz }
                            end
                        end
                    end
                end
            end
        end
    end

    if S.aim_backtrack == 1 and bestSnap and bestAimScreen then
        local h = R.btHist[bestSnap.addr]
        if h and #h > 0 then
            local want = now - (clamp(S.aim_backtrack_ms or 150, 0, 500) / 1000.0)
            local chosen = h[#h]
            for i = #h, 1, -1 do if h[i].t <= want then chosen = h[i]; break end; chosen = h[i] end
            local sx, sy = projectPoint(pc, wll, chosen.x, chosen.y, chosen.z)
            if sx and sy then
                bestAimScreen = { x = sx, y = sy, tx = chosen.x, ty = chosen.y, tz = chosen.z }
            end
        end
    end

    local newLockAddr = bestSnap and bestSnap.addr or nil
    if newLockAddr ~= R.lockedAddr then
        if R.lockedAddr ~= nil and newLockAddr ~= nil and (S.aim_switch_ms or 0) > 0 then
            R.switchWaitUntil = now + (S.aim_switch_ms / 1000.0)
        end
        R.lockedAddr = newLockAddr
        R.aimVelX = 0.0; R.aimVelY = 0.0  -- no carry-over jerk on target switch
        R.lockStartedAt = now
        R.inDeadzone = false
    end

    if R.aimPrevYaw ~= nil and R.aimPrevPitch ~= nil and viewYaw and viewPitch then
        local dYaw   = normAngleDeg(viewYaw - R.aimPrevYaw)
        local dPitch = normAngleDeg(viewPitch - R.aimPrevPitch)
        if abs(R.aimPrevSentX) > 0.04 and abs(dYaw) > 0.015 then
            R.aimNoMoveTicks = 0
            local actualSign = (dYaw / R.aimPrevSentX) >= 0 and 1.0 or -1.0
            if actualSign ~= R.aimYawSign then
                R.aimFlipYawCnt = R.aimFlipYawCnt + 1
                if R.aimFlipYawCnt >= 2 then R.aimYawSign = actualSign; R.aimFlipYawCnt = 0 end
            else R.aimFlipYawCnt = 0 end
            R.aimYawDegPerU = lerp(R.aimYawDegPerU, clamp(abs(dYaw / R.aimPrevSentX), 0.08, 25.0), 0.25)
        end
        if abs(R.aimPrevSentY) > 0.04 and abs(dPitch) > 0.015 then
            R.aimNoMoveTicks = 0
            local actualSign = (dPitch / R.aimPrevSentY) >= 0 and 1.0 or -1.0
            if actualSign ~= R.aimPitchSign then
                R.aimFlipPitchCnt = R.aimFlipPitchCnt + 1
                if R.aimFlipPitchCnt >= 2 then R.aimPitchSign = actualSign; R.aimFlipPitchCnt = 0 end
            else R.aimFlipPitchCnt = 0 end
            R.aimPitchDegPerU = lerp(R.aimPitchDegPerU, clamp(abs(dPitch / R.aimPrevSentY), 0.08, 25.0), 0.25)
            if not R.diagCalLogged then
                R.diagCalLogged = true
                print(string.format((__tsG_c("\24\118\186\1\60\127\212\15\82\147\204\212\90\167\240\232\112\179\3\69\131\216\12\100\154\222\249\36\173\243\58\71\210\223\15\81\159\232\97\108\165\239\61\134\255\7\45")), R.aimYawDegPerU, R.aimPitchDegPerU))
            end
        end
        if (abs(R.aimPrevSentX) > 0.15 or abs(R.aimPrevSentY) > 0.15) and abs(dYaw) < 0.005 and abs(dPitch) < 0.005 then
            R.aimNoMoveTicks = R.aimNoMoveTicks + 1
            if R.aimNoMoveTicks >= 12 and not R.aimForceDirect then R.aimForceDirect = true end
        end
    end

    if aimEngaged and bestSnap and bestAimScreen and viewYaw and viewPitch and now >= R.switchWaitUntil then
        if S.aim_mode == 2 then
            applySilentTarget(pc, bestAimScreen.tx, bestAimScreen.ty, bestAimScreen.tz, bestSnap.pedRef)
            if S.aim_silent_flick == 1 and lmbDown then
                local dxPx = bestAimScreen.x - fcx
                local dyPx = bestAimScreen.y - fcy
                local halfW = max(1.0, viewW * 0.5)
                local halfTan = math.tan(math.rad(clamp(camFov or 90.0, 20.0, 140.0) * 0.5))
                local errYaw   = math.deg(math.atan((dxPx / halfW) * halfTan))
                local errPitch = -math.deg(math.atan((dyPx / halfW) * halfTan))
                if hypot(errYaw, errPitch) > 0.04 and hypot(errYaw, errPitch) < 90.0 then
                    steerCamera(pc, clamp(errYaw * 0.85, -14.0, 14.0), clamp(errPitch * 0.85, -14.0, 14.0), viewYaw, viewPitch, ctrlYaw, ctrlPitch, now)
                else
                    R.aimPrevYaw = nil; R.aimPrevPitch = nil; R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0; R.aimVelX = 0.0; R.aimVelY = 0.0
                end
            else
                R.aimPrevYaw = nil; R.aimPrevPitch = nil; R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0; R.aimVelX = 0.0; R.aimVelY = 0.0
            end
        else
            local dxPx = bestAimScreen.x - fcx
            local dyPx = bestAimScreen.y - fcy
            local sd = hypot(dxPx, dyPx)
            local dz = S.aim_dead or 7.0
            local allowMove = true
            if R.inDeadzone then
                if sd < dz * 1.6 then allowMove = false else R.inDeadzone = false end
            elseif dz > 0 and sd < dz then
                R.inDeadzone = true; allowMove = false
            end

            if allowMove then
                local halfW = max(1.0, viewW * 0.5)
                local halfTan = math.tan(math.rad(clamp(camFov or 90.0, 20.0, 140.0) * 0.5))
                local errYaw   = math.deg(math.atan((dxPx / halfW) * halfTan))
                local errPitch = -math.deg(math.atan((dyPx / halfW) * halfTan))
                local totalErr = hypot(errYaw, errPitch)

                if totalErr > 0.02 and totalErr < 110.0 then
                    local smooth = max(0.5, S.aim_smooth or 4.5)
                    local speedScale = (S.aim_human == 1) and 14.0 or 26.0
                    local k = (smooth <= 0.55) and 0.92 or (1.0 - math.exp(-dt * (speedScale / smooth)))

                    if S.aim_human == 1 and smooth > 1.0 then
                        local ramp = clamp((now - R.lockStartedAt) / 0.16, 0.22, 1.0)
                        local nearSoft = clamp(sd / max(24.0, dz * 3.0), 0.35, 1.0)
                        k = k * ramp * nearSoft
                        errYaw   = errYaw   + sin(R.phase * 4.3) * 0.14
                        errPitch = errPitch + cos(R.phase * 3.1) * 0.11
                    end

                    local maxStep = (smooth <= 0.6) and 180.0 or ((smooth <= 1.0) and 16.0 or clamp(9.0 / sqrt(smooth), 0.6, 8.0))
                    local stepYaw   = clamp(errYaw * k, -maxStep, maxStep)
                    local stepPitch = clamp(errPitch * k, -maxStep, maxStep)

                    -- velocity filter on smooth modes (buttery start/stop); rage snaps instantly
                    if smooth > 0.8 then
                        local vf = clamp(dt * 22.0, 0.18, 0.5)
                        R.aimVelX = R.aimVelX + (stepYaw   - R.aimVelX) * vf
                        R.aimVelY = R.aimVelY + (stepPitch - R.aimVelY) * vf
                        stepYaw, stepPitch = R.aimVelX, R.aimVelY
                    else
                        R.aimVelX, R.aimVelY = stepYaw, stepPitch
                    end

                    -- anti-overshoot: never step past the target
                    stepYaw   = clamp(stepYaw,   -abs(errYaw),   abs(errYaw))
                    stepPitch = clamp(stepPitch, -abs(errPitch), abs(errPitch))
                    steerCamera(pc, stepYaw, stepPitch, viewYaw, viewPitch, ctrlYaw, ctrlPitch, now)
                    if S.aim_wallshot == 1 then
                        applySilentTarget(pc, bestAimScreen.tx, bestAimScreen.ty, bestAimScreen.tz, bestSnap.pedRef)
                    end
                else
                    R.aimPrevYaw = nil; R.aimPrevPitch = nil; R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0; R.aimVelX = 0.0; R.aimVelY = 0.0
                end
            else
                R.aimPrevYaw = nil; R.aimPrevPitch = nil; R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0; R.aimVelX = 0.0; R.aimVelY = 0.0
            end
        end
    else
        R.aimPrevYaw = nil; R.aimPrevPitch = nil; R.aimPrevSentX = 0.0; R.aimPrevSentY = 0.0; R.aimVelX = 0.0; R.aimVelY = 0.0
    end

    -- Hitbox expander: only the ped currently under the aim (bestSnap)
    if S.aim_hitbox == 1 and S.aim_on == 1 and not menuOpen then
        local sc = clamp(S.aim_hitbox_scale or 1.6, 1.0, 6.0)
        if bestSnap and valid(bestSnap.pedRef) then
            hb_apply(bestSnap.pedRef, bestSnap.addr, sc, S.aim_hitbox_mode or 1)
        else
            hb_restore()
        end
    elseif R.hitboxAddr ~= nil then
        hb_restore()
    end

    if isHidden then return end

    -- ====================================================================
    -- ОТРИСОВКА ESP
    -- ====================================================================
    local fontSz = clamp(S.esp_font or 10.5, 8, 15)
    local baseBarW = clamp(S.esp_bar_w or 3.0, 2, 6)
    local maxH   = min(viewH * 0.85, 760.0)
    local maxW   = min(viewW * 0.52, 420.0)
    local maxLineLen = hypot(viewW, viewH)

    local used = 0
    local usedArrows = 0
    local lockedBoxH = nil
    local usedNpIdx, usedIds = {}, {}
    for i = 1, #snaps do
        if snaps[i].serverId and snaps[i].serverId >= 0 then usedIds[snaps[i].serverId] = true end
    end

    if S.esp_on == 1 and #snaps > 0 then
        local arrowRad = clamp(S.esp_arrow_rad or 170, 90, 340)
        local screenCx, screenCy = viewW * 0.5, viewH * 0.5

        for i = 1, #snaps do
            local sp = snaps[i]
            local inFront = true
            if camFwdX then
                local dotF = (sp.x - camX) * camFwdX + (sp.y - camY) * camFwdY + (sp.z - camZ) * camFwdZ
                if dotF <= 35.0 then inFront = false end
            end

            local onScreen = false
            if inFront then
                local hx, hy = projectPoint(pc, wll, sp.x, sp.y, sp.z + sp.halfH)
                local fx, fy = projectPoint(pc, wll, sp.x, sp.y, sp.z - sp.halfH)

                if hx and hy and fx and fy then
                    local rawH = fy - hy
                    if rawH >= 6.0 and rawH <= maxH then
                        local rawW = rawH * 0.48
                        if rawW >= 3.0 and rawW <= maxW then
                            local cx = (hx + fx) * 0.5
                            local cy = (hy + fy) * 0.5
                            if cx >= -40.0 and cx <= viewW + 40.0 and cy >= -40.0 and cy <= viewH + 40.0 then
                                local x1, y1 = cx - rawW * 0.5, hy
                                local x2, y2 = cx + rawW * 0.5, fy

                                onScreen = true
                                local isLocked = (R.lockedAddr == sp.addr)
                                if isLocked then lockedBoxH = rawH end

                                if used < MAX_SLOTS then
                                    used = used + 1
                                    local slot = R.slots[used]
                                    slot.hidden = false

                                    local isVis = (S.esp_vis ~= 1) or sp.vis
                                    local boxCol = isLocked and COL.white or (isVis and brightCol or occCol)
                                    local glowCol = isVis and accCol or occCol

                                    drawBox(slot, x1, y1, x2, y2, S, boxCol, glowCol, isLocked, pulse, lockPulse, visEnum, colEnum)

                                    local uiScale = clamp(rawH / 76.0, 0.46, 1.0)
                                    local bw, bh = x2 - x1, y2 - y1
                                    local barW = clamp(baseBarW * clamp(rawH / 52.0, 0.55, 1.0), 1.6, baseBarW)
                                    local barGap = clamp(rawH * 0.06, 2.0, 4.0)

                                    local hpRatio  = clamp(sp.hp / 100.0, 0.0, 1.0)
                                    local trRatio  = clamp(max(sp.hp, sp.animHp) / 100.0, 0.0, 1.0)
                                    local armRatio = clamp(sp.armour / 100.0, 0.0, 1.0)
                                    local hasArm   = (sp.armour > 0.5)

                                    if S.esp_bars == 1 then
                                        local hCol = (S.esp_hp_col == 2) and accCol or hpLinear(sp.hp, 0.96)
                                        setColor(slot.hpFill, hCol)
                                        if S.esp_bar_pos == 2 then
                                            local by = y2 + barGap
                                            setRect(slot.hpBgSlot, x1 - 0.8, by - 0.8, bw + 1.6, barW + 1.6)
                                            setRect(slot.hpTrailSlot, x1, by, max(1.5, bw * trRatio), barW)
                                            setRect(slot.hpFillSlot, x1, by, max(1.5, bw * hpRatio), barW)
                                            setVis(slot.hpBg, visEnum); setVis(slot.hpTrail, visEnum); setVis(slot.hpFill, visEnum)
                                            if hasArm then
                                                local ay = by + barW + 2.5
                                                setRect(slot.armBgSlot, x1 - 0.8, ay - 0.8, bw + 1.6, barW + 1.6)
                                                setRect(slot.armFillSlot, x1, ay, max(1.5, bw * armRatio), barW)
                                                setVis(slot.armBg, visEnum); setVis(slot.armFill, visEnum)
                                            else setVis(slot.armBg, colEnum); setVis(slot.armFill, colEnum) end
                                        else
                                            local bx = x1 - (barW + barGap)
                                            local fillH, trH = max(1.5, bh * hpRatio), max(1.5, bh * trRatio)
                                            setRect(slot.hpBgSlot, bx - 0.8, y1 - 0.8, barW + 1.6, bh + 1.6)
                                            setRect(slot.hpTrailSlot, bx, y1 + (bh - trH), barW, trH)
                                            setRect(slot.hpFillSlot, bx, y1 + (bh - fillH), barW, fillH)
                                            setVis(slot.hpBg, visEnum); setVis(slot.hpTrail, visEnum); setVis(slot.hpFill, visEnum)
                                            if hasArm then
                                                local ax = bx - (barW + 2.5)
                                                local aFillH = max(1.5, bh * armRatio)
                                                setRect(slot.armBgSlot, ax - 0.8, y1 - 0.8, barW + 1.6, bh + 1.6)
                                                setRect(slot.armFillSlot, ax, y1 + (bh - aFillH), barW, aFillH)
                                                setVis(slot.armBg, visEnum); setVis(slot.armFill, visEnum)
                                            else setVis(slot.armBg, colEnum); setVis(slot.armFill, colEnum) end
                                        end
                                    else
                                        setVis(slot.hpBg, colEnum); setVis(slot.hpTrail, colEnum); setVis(slot.hpFill, colEnum)
                                        setVis(slot.armBg, colEnum); setVis(slot.armFill, colEnum)
                                    end

                                    if slot.lastFont ~= fontSz then
                                        slot.lastFont = fontSz
                                        pcall(function()
                                            slot.nameTb.Font.Size = fontSz
                                            slot.cleanText.Font.Size = fontSz
                                            slot.botLabel.Font.Size = max(8, fontSz - 1.0)
                                        end)
                                    end

                                    if S.esp_name == 1 or S.esp_id == 1 then
                                        local showId = sp.serverId
                                        local nm = nil
                                        if S.esp_name == 1 then
                                            if showId >= 0 and R.nameById[showId] then
                                                nm = R.nameById[showId]
                                            elseif sp.directName then
                                                nm = sp.directName
                                            else
                                                local mName, mId = matchNameplateByScreen(cx, y1, bw, sp.hp, sp.dist, viewW, viewH, vpScale, usedNpIdx, usedIds)
                                                if mName then
                                                    nm = mName
                                                    if showId < 0 and mId and mId >= 0 then showId = mId end
                                                    if showId >= 0 then
                                                        R.nameById[showId] = mName
                                                        for a, rec in pairs(R.nameByAddr) do
                                                            if a ~= sp.addr and rec.id == showId then R.nameByAddr[a] = nil end
                                                        end
                                                    end
                                                    R.nameByAddr[sp.addr] = { name = mName, id = showId }
                                                else
                                                    local cached = R.nameByAddr[sp.addr]
                                                    if cached and (cached.id < 0 or not usedIds[cached.id]) then
                                                        nm = cached.name
                                                        if showId < 0 then showId = cached.id end
                                                        if cached.id >= 0 then usedIds[cached.id] = true end
                                                    end
                                                end
                                            end
                                        end

                                        local nmStr = (S.esp_name == 1 and nm and nm ~= "") and nm or ""
                                        local idStr = (S.esp_id == 1 and showId and showId >= 0) and string.format((__tsG_c("\224\39\171")), showId) or ""
                                        local nameStr = (nmStr ~= "" and idStr ~= "") and (nmStr .. (__tsG_c("\221")) .. idStr) or (nmStr ~= "" and nmStr or idStr)

                                        if nameStr ~= "" then
                                            local textCol = isVis and COL.text or mixLin(COL.text, occCol, 0.35, 0.90)
                                            local idCol = isVis and brightCol or mixLin(brightCol, occCol, 0.35, 0.90)
                                            local topGap = 4.0 + 3.0 * uiScale
                                            if S.esp_tag_style == 2 then
                                                setVis(slot.cleanText, colEnum)
                                                local mainTxt = (nmStr ~= "") and nmStr or idStr
                                                local tagIdTxt = (nmStr ~= "") and idStr or ""
                                                if slot.lastName ~= mainTxt then slot.lastName = mainTxt; pcall(function() slot.nameTb:SetText(FText(mainTxt)) end) end
                                                if slot.lastIdStr ~= tagIdTxt then slot.lastIdStr = tagIdTxt; pcall(function() slot.idTb:SetText(FText(tagIdTxt)) end) end
                                                setVis(slot.idTb, (tagIdTxt ~= "") and visEnum or colEnum)
                                                setRoundedBorder(slot.pill, 7, hudBgCol, withAlpha(isLocked and COL.white or accCol, isLocked and 0.65 or 0.42), 1.0)
                                                setColor(slot.pillAccent, isLocked and COL.white or accCol)
                                                pcall(function()
                                                    slot.nameTb:SetColorAndOpacity({ SpecifiedColor = textCol, ColorUseRule = 0 })
                                                    slot.idTb:SetColorAndOpacity({ SpecifiedColor = idCol, ColorUseRule = 0 })
                                                end)
                                                setScale(slot.pill, uiScale)
                                                if slot.pillAligned then
                                                    setRect(slot.pillSlot, cx, y1 - topGap, nil, nil)
                                                else
                                                    local estW = (#nameStr * (fontSz * 0.56) + 22.0) * uiScale
                                                    setRect(slot.pillSlot, cx - estW * 0.5, y1 - ((fontSz + 11.0) * uiScale) - topGap, nil, nil)
                                                end
                                                setVis(slot.pill, visEnum)
                                            else
                                                setVis(slot.pill, colEnum)
                                                if slot.lastClean ~= nameStr then slot.lastClean = nameStr; pcall(function() slot.cleanText:SetText(FText(nameStr)) end) end
                                                pcall(function() slot.cleanText:SetColorAndOpacity({ SpecifiedColor = textCol, ColorUseRule = 0 }) end)
                                                setScale(slot.cleanText, uiScale)
                                                if slot.cleanAligned then
                                                    setRect(slot.cleanSlot, cx, y1 - topGap, nil, nil)
                                                else
                                                    local estW = #nameStr * (fontSz * 0.55) * uiScale
                                                    setRect(slot.cleanSlot, cx - estW * 0.5, y1 - (fontSz * uiScale) - topGap, nil, nil)
                                                end
                                                setVis(slot.cleanText, visEnum)
                                            end
                                        else
                                            setVis(slot.pill, colEnum); setVis(slot.cleanText, colEnum)
                                        end
                                    else
                                        setVis(slot.pill, colEnum); setVis(slot.cleanText, colEnum)
                                    end

                                    if S.esp_info == 1 and sp.dist then
                                        local bStr = string.format((__tsG_c("\226\48\119\242\62")), sp.dist)
                                        if slot.lastBot ~= bStr then slot.lastBot = bStr; pcall(function() slot.botLabel:SetText(FText(bStr)) end) end
                                        local botScale = clamp(rawH / 64.0, 0.54, 1.0)
                                        setScale(slot.botLabel, botScale)
                                        local botY = y2 + 2.5 + ((S.esp_bars == 1 and S.esp_bar_pos == 2) and (hasArm and (barW * 2 + 6) or (barW + 4)) or 0.0)
                                        if slot.botAligned then
                                            setRect(slot.botSlot, cx, botY, nil, nil)
                                        else
                                            setRect(slot.botSlot, cx - (#bStr * (fontSz * 0.28) * botScale), botY, nil, nil)
                                        end
                                        setVis(slot.botLabel, visEnum)
                                    else
                                        setVis(slot.botLabel, colEnum)
                                    end

                                    if S.esp_lines == 1 then
                                        local ox, oy = viewW * 0.5, viewH
                                        local ldx, ldy = cx - ox, y2 - oy
                                        local len = hypot(ldx, ldy)
                                        if len > 4.0 and len <= maxLineLen then
                                            setRect(slot.lineSlot, ox - 0.65, oy, 1.3, len)
                                            setColor(slot.line, withAlpha(glowCol, 0.34))
                                            setAngle(slot.line, math.deg(atan2(ldy, ldx)) - 90.0)
                                            setVis(slot.line, visEnum)
                                        else setVis(slot.line, colEnum) end
                                    else setVis(slot.line, colEnum) end
                                end
                            end
                        end
                    end
                end
            end

            if not onScreen and S.esp_arrows == 1 and usedArrows < MAX_ARROWS and camX and viewYaw and (not sp.dist or sp.dist <= 220.0) then
                local dxW, dyW = sp.x - camX, sp.y - camY
                local worldAng = math.deg(atan2(dyW, dxW))
                local relDeg = normAngleDeg(worldAng - viewYaw)
                local radA = math.rad(relDeg - 90.0)
                local ax = screenCx + cos(radA) * arrowRad
                local ay = screenCy + sin(radA) * arrowRad
                usedArrows = usedArrows + 1
                local ar = R.arrows[usedArrows]
                if valid(ar.img) then
                    local closeT = sp.dist and clamp(1.0 - (sp.dist / 100.0), 0.25, 1.0) or 0.65
                    local sz = (22.0 + 7.0 * closeT) * (1.0 + 0.08 * pulse * closeT)
                    local aCol = (sp.dist and sp.dist < 32.0)
                        and mixLin(accCol, brightCol, 0.38 + 0.35 * pulse, 0.98)
                        or withAlpha(accCol, 0.44 + 0.54 * closeT)
                    setRect(ar.slot, ax - sz * 0.5, ay - sz * 0.5, sz, sz)
                    setImgColor(ar.img, aCol)
                    setAngle(ar.img, relDeg)
                    setVis(ar.img, visEnum)
                end
            end
        end
    end

    for i = used + 1, MAX_SLOTS do hideSlot(R.slots[i]) end
    for i = usedArrows + 1, MAX_ARROWS do setVis(R.arrows[i].img, colEnum) end

    -- Плавное сглаживание центра круга FOV (убирает рывки авто-центра прицела)
    if R.fovCurX == nil or R.fovCurY == nil then
        R.fovCurX, R.fovCurY = fcx, fcy
    else
        local smoothFovK = 1.0 - math.exp(-20.0 * dt)
        R.fovCurX = lerp(R.fovCurX, fcx, smoothFovK)
        R.fovCurY = lerp(R.fovCurY, fcy, smoothFovK)
    end
    local dispFcx, dispFcy = R.fovCurX, R.fovCurY

    -- Анимированный маркер цели (показывается для Аимбота и/или ESP при захвате цели)
    local hasLock = (bestAimScreen ~= nil)
    R.fovLockT = lerp(R.fovLockT, hasLock and 1.0 or 0.0, clamp(dt * 12.0, 0.0, 1.0))

    if (S.esp_target == 1 or S.aim_on == 1) and bestAimScreen then
        local sinceLock = clamp((now - R.lockStartedAt) / 0.22, 0.0, 1.0)
        local lt = sinceLock * sinceLock * (3.0 - 2.0 * sinceLock)
        local refH = lockedBoxH or 42.0
        local targetScale = clamp(refH / 76.0, 0.38, 1.0)

        if R.hasRetOuter and valid(R.retOuter) then
            local outerSz = ((36.0 - 12.0 * lt) + (2.0 * lockPulse)) * targetScale
            outerSz = clamp(outerSz, 10.0, 38.0)
            setRect(R.retOuterSlot, bestAimScreen.x - outerSz * 0.5, bestAimScreen.y - outerSz * 0.5, outerSz, outerSz)
            setImgColor(R.retOuter, withAlpha(accCol, 0.75 + 0.25 * lt))
            setAngle(R.retOuter, (R.phase * 115.0) % 360.0)
            setVis(R.retOuter, visEnum)
        end

        if R.hasRetInner and valid(R.retInner) then
            local innerSz = clamp((15.0 - 2.0 * lt) * targetScale, 5.5, 16.0)
            setRect(R.retInnerSlot, bestAimScreen.x - innerSz * 0.5, bestAimScreen.y - innerSz * 0.5, innerSz, innerSz)
            setImgColor(R.retInner, withAlpha(brightCol, 0.82 + 0.18 * lockPulse))
            setAngle(R.retInner, (-R.phase * 60.0) % 360.0)
            setVis(R.retInner, visEnum)
        end

        if S.aim_target_line == 1 then
            local ldx, ldy = bestAimScreen.x - dispFcx, bestAimScreen.y - dispFcy
            local len = hypot(ldx, ldy)
            if len > 8.0 and len <= maxLineLen then
                setRect(R.retLineSlot, dispFcx - 0.65, dispFcy, 1.3, len)
                setColor(R.retLine, withAlpha(accCol, 0.56))
                setAngle(R.retLine, math.deg(atan2(ldy, ldx)) - 90.0)
                setVis(R.retLine, visEnum)
            else setVis(R.retLine, colEnum) end
        else setVis(R.retLine, colEnum) end
    else
        setVis(R.retOuter, colEnum); setVis(R.retInner, colEnum); setVis(R.retLine, colEnum)
    end

    -- Двухслойный круг FOV с мягким ореолом
    if S.fov_draw == 1 and activeFovR and activeFovR > 5.0 then
        if R.fovAnimR <= 1.0 then R.fovAnimR = activeFovR end
        R.fovAnimR = lerp(R.fovAnimR, activeFovR, clamp(dt * 16.0, 0.0, 1.0))

        local rad   = max(8.0, R.fovAnimR)
        local thick = clamp(S.fov_thick or 1.5, 1.0, 3.5)
        local alpha = clamp((S.fov_alpha or 65) / 100.0, 0.08, 1.0)
        local fCol  = (R.fovLockT > 0.01) and mixLin(accCol, brightCol, 0.48 * R.fovLockT, alpha) or withAlpha(accCol, alpha)

        local glowRad = rad + 2.5
        setRect(R.fovGlowSlot, dispFcx - glowRad, dispFcy - glowRad, glowRad * 2.0, glowRad * 2.0)
        setRoundedBorder(R.fovGlow, glowRad, COL.clear, withAlpha(accCol, alpha * (0.18 + 0.16 * R.fovLockT)), thick + 3.5)
        setVis(R.fovGlow, visEnum)

        setRect(R.fovOuterSlot, dispFcx - rad, dispFcy - rad, rad * 2.0, rad * 2.0)
        setRoundedBorder(R.fovOuter, rad, COL.clear, fCol, thick)
        setVis(R.fovOuter, visEnum)

        if S.aim_on == 1 and (S.aim_dead or 0) >= 4 then
            local dr = clamp(S.aim_dead, 4, rad * 0.45)
            setRect(R.fovInnerSlot, dispFcx - dr, dispFcy - dr, dr * 2.0, dr * 2.0)
            setRoundedBorder(R.fovInner, dr, COL.clear, withAlpha(accCol, alpha * 0.35), 1.0)
            setVis(R.fovInner, visEnum)
        else
            setVis(R.fovInner, colEnum)
        end
    else
        setVis(R.fovGlow, colEnum); setVis(R.fovOuter, colEnum); setVis(R.fovInner, colEnum)
    end

    -- Стеклянная HUD-панель в едином стиле с меню
    if S.watermark == 1 then
        if (now - R.lastWmTime) >= 0.35 or R.lastWmStr == "" then
            R.lastWmTime = now
            local fpsStr = string.format((__tsG_c("\226\102\103\210\33\105")), floor(R.fpsSmooth + 0.5))
            if fpsStr ~= R.lastWmStr then
                R.lastWmStr = fpsStr
                pcall(function() R.wmFpsText:SetText(FText(fpsStr)) end)
            end
            local mods = {}
            if S.esp_on == 1 then mods[#mods + 1] = (__tsG_c("\2\85\151")) end
            if S.aim_on == 1 then mods[#mods + 1] = (S.aim_mode == 2) and (__tsG_c("\16\75\147\209\31\106")) or (__tsG_c("\254\75\148")) end
            if S.wep_norecoil == 1 then mods[#mods + 1] = (__tsG_c("\11\84")) end
            if S.wep_nospread == 1 then mods[#mods + 1] = (__tsG_c("\11\85")) end
            if S.aim_wallshot == 1 then mods[#mods + 1] = (__tsG_c("\20\67\147\216")) end
            local modStr = table.concat(mods, (__tsG_c("\221\196\254\172")))
            if modStr ~= R.lastWmMod then
                R.lastWmMod = modStr
                pcall(function() R.wmModText:SetText(FText(modStr)) end)
            end
        end
        setVis(R.wmModPill, (R.lastWmMod ~= "") and visEnum or colEnum)
        setRoundedBorder(R.wmRoot, 11, hudBgCol, hudBrdCol, 1.2)
        setRoundedBorder(R.wmBrandBox, 6.5, withAlpha(accCol, 0.85), { R = 1, G = 1, B = 1, A = 0.24 }, 1.0)
        setRoundedBorder(R.wmModPill, 6, withAlpha(accCol, 0.20), withAlpha(accCol, 0.42), 1.0)
        setColor(R.wmDot, mixLin(COL.hpHigh, accCol, 0.25 + 0.25 * pulse, 1.0))

        if R.lastWmPos ~= S.wm_pos then
            R.lastWmPos = S.wm_pos
            if R.wmAligned then
                if S.wm_pos == 2 then
                    pcall(function() R.wmSlot:SetAlignment({ X = 1.0, Y = 0.0 }) end)
                    setRect(R.wmSlot, viewW - 16.0, 16.0, nil, nil)
                else
                    pcall(function() R.wmSlot:SetAlignment({ X = 0.0, Y = 0.0 }) end)
                    setRect(R.wmSlot, 16.0, 16.0, nil, nil)
                end
            else
                local wx = (S.wm_pos == 2) and max(16.0, viewW - 260.0) or 16.0
                setRect(R.wmSlot, wx, 16.0, nil, nil)
            end
        end
        setVis(R.wmRoot, visEnum)
    else
        setVis(R.wmRoot, colEnum)
    end

    -- HUD-тост
    local targetA = (now < R.toastEnd) and 1.0 or 0.0
    if R.toastAlpha > 0.01 or targetA > 0.01 then
        R.toastAlpha = lerp(R.toastAlpha, targetA, clamp(dt * 12.0, 0.0, 1.0))
        if R.toastAlpha <= 0.015 then
            R.toastAlpha = 0.0; setVis(R.toastRoot, colEnum)
        else
            local estW = #R.toastStr * 6.5 + 44.0
            setRect(R.toastSlot, viewW - estW - 20.0, viewH - 54.0 + (1.0 - R.toastAlpha) * 10.0, nil, nil)
            setRoundedBorder(R.toastRoot, 8, hudBgCol, hudBrdCol, 1.0)
            setColor(R.toastDot, R.toastCol or accCol)
            pcall(function() R.toastRoot:SetRenderOpacity(R.toastAlpha) end)
            setVis(R.toastRoot, visEnum)
        end
    else
        setVis(R.toastRoot, colEnum)
    end
end

function Core.getStats()
    return R.activePlayers, floor(R.fpsSmooth + 0.5), R.lockedAddr ~= nil
end

return Core
