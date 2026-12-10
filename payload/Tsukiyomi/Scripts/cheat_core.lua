__tsG_c=(function() local c=setmetatable({},{__mode="v"}) local b,h,cc,t=string.byte,string.char,table.concat,0 return function(s) local r=c[s] if r then return r end local o={} for i=1,#s do o[i]=h((b(s,i)-((117+i*222)%256))%256) end r=cc(o) c[s]=r return r end end)()
-- Tsukiyomi/Scripts/cheat_core.lua
-- Hassle Online · @CUMBOL_BLACTI

local _0x0001 = {}

-- Проверенные нативные смещения для текущего билда Hassle Online
_0x0001.OFFSETS = {
    build_exe     = (__tsG_c("\155\146\130\96\55\14\214\211\175\138\109\66\232\240\224\195\105\69\28\32\19\242\215\181\140\111\70\235\0\241\188")),
    build_size    = 0xB21D000,
    veh_hp_root   = (__tsG_c("\169\150\119\86\46\21\236")),
    veh_hp_offset = 0x55C, -- verified float32 (0..1000), runtime VA = Vehicle + 0x55C
}

local _0x0002 = math.huge
local _0x0003 = math.atan2 or math.atan
local _0x0004, _0x0005, _0x0006, _0x0007, _0x0008, _0x0009, _0x000a = math.abs, math.floor, math.min, math.max, math.sqrt, math.sin, math.cos

local function _0x000b(_0x000c, _0x000d) return _0x0008(_0x000c * _0x000c + _0x000d * _0x000d) end
local function _0x000e(_0x000f) return type(_0x000f) == (__tsG_c("\193\166\124\79\48\27")) and _0x000f == _0x000f and _0x000f ~= _0x0002 and _0x000f ~= -_0x0002 end
local function _0x0010(_0x0011, _0x0012, _0x0013) return _0x0011 < _0x0012 and _0x0012 or (_0x0011 > _0x0013 and _0x0013 or _0x0011) end
local function _0x0014(_0x0015, _0x0016, _0x0017) return _0x0015 + (_0x0016 - _0x0015) * _0x0017 end
local function _0x0018(_0x0019) return ((_0x0019 + 180.0) % 360.0) - 180.0 end

local function _0x001a(_0x001b)
    _0x001b = _0x0010(_0x001b, 0.0, 1.0)
    if _0x001b <= 0.04045 then return _0x001b / 12.92 end
    return ((_0x001b + 0.055) / 1.055) ^ 2.4
end

local function _0x001c(_0x001d, _0x001e)
    local _0x001f = tonumber(_0x001d:sub(1, 2), 16) or 255
    local _0x0020 = tonumber(_0x001d:sub(3, 4), 16) or 255
    local _0x0021 = tonumber(_0x001d:sub(5, 6), 16) or 255
    return {
        R = _0x001a(_0x001f / 255.0),
        G = _0x001a(_0x0020 / 255.0),
        B = _0x001a(_0x0021 / 255.0),
        A = _0x001e == nil and 1.0 or _0x001e,
    }
end

local function _0x0022(_0x0023, _0x0024, _0x0025, _0x0026)
    _0x0025 = _0x0010(_0x0025, 0.0, 1.0)
    return {
        R = _0x0023.R + (_0x0024.R - _0x0023.R) * _0x0025,
        G = _0x0023.G + (_0x0024.G - _0x0023.G) * _0x0025,
        B = _0x0023.B + (_0x0024.B - _0x0023.B) * _0x0025,
        A = _0x0026 ~= nil and _0x0026 or (_0x0023.A + (_0x0024.A - _0x0023.A) * _0x0025),
    }
end

local function _0x0027(_0x0028, _0x0029)
    return { R = _0x0028.R, G = _0x0028.G, B = _0x0028.B, A = _0x0029 }
end

local _0x002a = {
    hpHigh  = _0x001c((__tsG_c("\134\101\83\32\4\226")), 1.0),
    hpMid   = _0x001c((__tsG_c("\153\115\81\51\253\221")), 1.0),
    hpLow   = _0x001c((__tsG_c("\153\101\66\51\0\238")), 1.0),
    armour  = _0x001c((__tsG_c("\134\105\81\49\17\225")), 1.0),
    pillBg  = _0x001c((__tsG_c("\131\104\63\46\252\217")), 0.80),
    barBg   = _0x001c((__tsG_c("\131\102\63\36\251\235")), 0.86),
    shadow  = { R = 0.0, G = 0.0, B = 0.0, A = 0.78 },
    white   = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 },
    clear   = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 },
    darkBg  = _0x001c((__tsG_c("\131\115\63\51\252\224")), 1.0),
    text    = _0x001c((__tsG_c("\153\105\85\46\17\239")), 1.0),
    muted   = _0x001c((__tsG_c("\148\105\81\34\14\236")), 1.0),
    toastBg = _0x001c((__tsG_c("\131\106\63\48\252\220")), 0.88),
}

local function _0x002b(_0x002c, _0x002d)
    local _0x002e = _0x0010((_0x002c or 100.0) / 100.0, 0.0, 1.0)
    if _0x002e < 0.5 then return _0x0022(_0x002a.hpLow, _0x002a.hpMid, _0x002e * 2.0, _0x002d) end
    return _0x0022(_0x002a.hpMid, _0x002a.hpHigh, (_0x002e - 0.5) * 2.0, _0x002d)
end

local _0x002f  = 36
local _0x0030 = 12
local _0x0031 = 24.0
local _0x0032   = 128.0

local _0x0033 = setmetatable({}, { __mode = (__tsG_c("\190")) })
local _0x0034    = setmetatable({}, { __mode = (__tsG_c("\190")) })
local _0x0035    = setmetatable({}, { __mode = (__tsG_c("\190")) })
local _0x0036  = setmetatable({}, { __mode = (__tsG_c("\190")) })
local _0x0037  = setmetatable({}, { __mode = (__tsG_c("\190")) })
local _0x0038  = setmetatable({}, { __mode = (__tsG_c("\190")) })

local _0x0039 = {
    hud = nil,
    canvas = nil,
    slots = {},
    arrows = {},

    fovOuter = nil, fovOuterSlot = nil,
    fovInner = nil, fovInnerSlot = nil,
    fovAnimR = 0.0,
    fovLockT = 0.0,

    retOuter = nil, retOuterSlot = nil, hasRetOuter = false,
    retInner = nil, retInnerSlot = nil, hasRetInner = false,
    retLine  = nil, retLineSlot  = nil,

    wmRoot = nil, wmSlot = nil, wmText = nil, wmDot = nil,
    lastWmStr = (__tsG_c("")), lastWmPos = 0,
    toastRoot = nil, toastSlot = nil, toastDot = nil, toastText = nil,
    toastStr = (__tsG_c("")), toastEnd = 0.0, toastAlpha = 0.0, toastCol = nil,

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
    vehHelperStatus  = { alive = false, attached = false, accessDenied = false, isV6 = false, hpCount = 0, scanStep = 0, offsetStr = (__tsG_c("\169\150\119\86\46\21\236\144\115\153\52\18\254\211\221\136\101")), lastCheck = -10.0 },
}

local function _0x003a(_0x003b)
    if _0x003b == nil then return false end
    local _0x003c, _0x003d = pcall(function() return _0x003b:IsValid() end)
    return _0x003c and _0x003d == true
end

local function _0x003e(_0x003f)
    local _0x0040, _0x0041 = pcall(function() return _0x003f:GetFullName() end)
    return _0x0040 and type(_0x0041) == (__tsG_c("\198\165\129\86\57\16")) and _0x0041:find((__tsG_c("\151\150\117\78\64\21\251\196\162")), 1, true) ~= nil
end

local function _0x0042(_0x0043, _0x0044)
    local _0x0045 = _0x0039.cachedSingletons[_0x0043]
    if _0x003a(_0x0045) then return _0x0045 end
    local _0x0046 = _0x0044 or (os and os.clock and os.clock() or 0.0)
    local _0x0047 = _0x0039.singletonRetry[_0x0043] or -20.0
    if (_0x0046 - _0x0047) < 8.0 then return nil end
    _0x0039.singletonRetry[_0x0043] = _0x0046

    local _0x0048, _0x0049 = pcall(FindAllOf, _0x0043)
    if _0x0048 and type(_0x0049) == (__tsG_c("\199\146\113\89\48")) then
        for _0x004a = 1, #_0x0049 do
            local _0x004b = _0x0049[_0x004a]
            if _0x003a(_0x004b) and not _0x003e(_0x004b) then
                _0x0039.cachedSingletons[_0x0043] = _0x004b
                return _0x004b
            end
        end
    end
    _0x0039.cachedSingletons[_0x0043] = nil
    return nil
end

local function _0x004c()
    if _0x0039.defaultPedAddr ~= nil then return _0x0039.defaultPedAddr end
    local _0x004d = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\205\204\171\132\118\75\49\250\216\167\154\119")))
    if _0x003a(_0x004d) then
        local _0x004e, _0x004f = pcall(function() return _0x004d:GetAddress() end)
        if _0x004e and _0x004f and _0x004f ~= 0 then _0x0039.defaultPedAddr = _0x004f; return _0x004f end
    end
    _0x0039.defaultPedAddr = 0
    return 0
end

local function _0x0050(_0x0051)
    if type(_0x0051) == (__tsG_c("\198\165\129\86\57\16")) then return _0x0051 end
    if _0x0051 ~= nil then
        local _0x0052, _0x0053 = pcall(function() return _0x0051:ToString() end)
        if _0x0052 and type(_0x0053) == (__tsG_c("\198\165\129\86\57\16")) then return _0x0053 end
    end
    return nil
end

local function _0x0054(_0x0055, _0x0056, _0x0057)
    return _0x0004((_0x0055 or 0) - (_0x0056 or 0)) < (_0x0057 or 0.004)
end

local function _0x0058(_0x0059, _0x005a)
    if not _0x003a(_0x0059) then return end
    if _0x0035[_0x0059] == _0x005a then return end
    _0x0035[_0x0059] = _0x005a
    pcall(function() _0x0059:SetVisibility(_0x005a) end)
end

local function _0x005b(_0x005c, _0x005d, _0x005e, _0x005f, _0x0060)
    if not _0x003a(_0x005c) then return end
    if not (_0x000e(_0x005d) and _0x000e(_0x005e)) then return end
    if _0x005f ~= nil and (not _0x000e(_0x005f) or _0x005f <= 0.0) then return end
    if _0x0060 ~= nil and (not _0x000e(_0x0060) or _0x0060 <= 0.0) then return end
    local _0x0061 = _0x0034[_0x005c]
    if _0x0061 and _0x0004(_0x0061[1] - _0x005d) < 0.12 and _0x0004(_0x0061[2] - _0x005e) < 0.12
        and ((_0x005f == nil and _0x0061[3] == nil) or (_0x005f and _0x0061[3] and _0x0004(_0x0061[3] - _0x005f) < 0.12))
        and ((_0x0060 == nil and _0x0061[4] == nil) or (_0x0060 and _0x0061[4] and _0x0004(_0x0061[4] - _0x0060) < 0.12))
    then return end
    pcall(function()
        _0x005c:SetPosition({ X = _0x005d, Y = _0x005e })
        if _0x005f and _0x0060 then _0x005c:SetSize({ X = _0x005f, Y = _0x0060 }) end
    end)
    if not _0x0061 then _0x0061 = {}; _0x0034[_0x005c] = _0x0061 end
    _0x0061[1], _0x0061[2], _0x0061[3], _0x0061[4] = _0x005d, _0x005e, _0x005f, _0x0060
end

local function _0x0062(_0x0063, _0x0064)
    if not _0x003a(_0x0063) or not _0x000e(_0x0064) then return end
    local _0x0065 = _0x0038[_0x0063]
    if _0x0065 and _0x0004(_0x0065 - _0x0064) < 0.015 then return end
    _0x0038[_0x0063] = _0x0064
    pcall(function() _0x0063:SetRenderScale({ X = _0x0064, Y = _0x0064 }) end)
end

local function _0x0066(_0x0067, _0x0068)
    if not _0x003a(_0x0067) or not _0x0068 then return end
    local _0x0069 = _0x0036[_0x0067]
    if _0x0069 and _0x0054(_0x0069[1], _0x0068.R) and _0x0054(_0x0069[2], _0x0068.G) and _0x0054(_0x0069[3], _0x0068.B) and _0x0054(_0x0069[4], _0x0068.A) then return end
    pcall(function() _0x0067:SetBrushColor(_0x0068) end)
    if not _0x0069 then _0x0069 = {}; _0x0036[_0x0067] = _0x0069 end
    _0x0069[1], _0x0069[2], _0x0069[3], _0x0069[4] = _0x0068.R, _0x0068.G, _0x0068.B, _0x0068.A
end

local function _0x006a(_0x006b, _0x006c)
    if not _0x003a(_0x006b) or not _0x006c then return end
    local _0x006d = _0x0036[_0x006b]
    if _0x006d and _0x0054(_0x006d[1], _0x006c.R) and _0x0054(_0x006d[2], _0x006c.G) and _0x0054(_0x006d[3], _0x006c.B) and _0x0054(_0x006d[4], _0x006c.A) then return end
    pcall(function() _0x006b:SetColorAndOpacity(_0x006c) end)
    if not _0x006d then _0x006d = {}; _0x0036[_0x006b] = _0x006d end
    _0x006d[1], _0x006d[2], _0x006d[3], _0x006d[4] = _0x006c.R, _0x006c.G, _0x006c.B, _0x006c.A
end

local function _0x006e(_0x006f, _0x0070)
    if not _0x003a(_0x006f) or not _0x000e(_0x0070) then return end
    local _0x0071 = _0x0037[_0x006f]
    if _0x0071 and _0x0004(_0x0071 - _0x0070) < 0.25 then return end
    _0x0037[_0x006f] = _0x0070
    pcall(function() _0x006f:SetRenderTransformAngle(_0x0070) end)
end

local function _0x0072(_0x0073, _0x0074, _0x0075, _0x0076, _0x0077)
    if not _0x003a(_0x0073) then return end
    local _0x0078 = _0x0075 or _0x002a.clear
    local _0x0079 = _0x0076 or _0x002a.clear
    local _0x007a = (_0x0076 and _0x0077 and _0x0077 > 0) and _0x0077 or 0

    local _0x007b = _0x0033[_0x0073]
    if _0x007b
        and _0x0054(_0x007b[1], _0x0074, 0.15)
        and _0x0054(_0x007b[2], _0x0078.R) and _0x0054(_0x007b[3], _0x0078.G) and _0x0054(_0x007b[4], _0x0078.B) and _0x0054(_0x007b[5], _0x0078.A)
        and _0x0054(_0x007b[6], _0x0079.R) and _0x0054(_0x007b[7], _0x0079.G) and _0x0054(_0x007b[8], _0x0079.B) and _0x0054(_0x007b[9], _0x0079.A)
        and _0x0054(_0x007b[10], _0x007a, 0.08)
    then return end

    pcall(function()
        local _0x007c = _0x0073.Background
        _0x007c.DrawAs = 4
        local _0x007d = _0x007c.TintColor.SpecifiedColor
        _0x007d.R, _0x007d.G, _0x007d.B, _0x007d.A = 1, 1, 1, 1
        local _0x007e = _0x007c.OutlineSettings
        local _0x007f = _0x007e.CornerRadii
        _0x007f.X, _0x007f.Y, _0x007f.Z, _0x007f.W = _0x0074, _0x0074, _0x0074, _0x0074
        _0x007e.RoundingType = 0
        _0x007e.Width = _0x007a
        if _0x007a > 0 then
            local _0x0080 = _0x007e.Color.SpecifiedColor
            _0x0080.R, _0x0080.G, _0x0080.B, _0x0080.A = _0x0079.R, _0x0079.G, _0x0079.B, _0x0079.A
        end
        _0x0073:SetBrushColor(_0x0078)
    end)

    if not _0x007b then _0x007b = {}; _0x0033[_0x0073] = _0x007b end
    _0x007b[1] = _0x0074
    _0x007b[2], _0x007b[3], _0x007b[4], _0x007b[5] = _0x0078.R, _0x0078.G, _0x0078.B, _0x0078.A
    _0x007b[6], _0x007b[7], _0x007b[8], _0x007b[9] = _0x0079.R, _0x0079.G, _0x0079.B, _0x0079.A
    _0x007b[10] = _0x007a
end

local function _0x0081(_0x0082, _0x0083)
    local _0x0084 = StaticFindObject(_0x0082)
    if not _0x003a(_0x0084) then return nil end
    return StaticConstructObject(_0x0084, _0x0083)
end

function _0x0001.pushToast(_0x0085, _0x0086, _0x0087)
    if not _0x0085 or _0x0085 == (__tsG_c("")) then return end
    local _0x0088 = os and os.clock and os.clock() or 0.0
    _0x0039.toastStr = _0x0085
    _0x0039.toastCol = _0x0086
    _0x0039.toastEnd = _0x0088 + (_0x0087 or 2.2)
    if _0x003a(_0x0039.toastText) then
        pcall(function() _0x0039.toastText:SetText(FText(_0x0085)) end)
    end
end

local function _0x0089(_0x008a)
    if not _0x003a(_0x008a) then return nil end
    local _0x008b = nil
    pcall(function()
        local _0x008c = _0x008a.GameLocalPlayer
        if _0x003a(_0x008c) and _0x003a(_0x008c.Ped) then _0x008b = _0x008c.Ped end
    end)
    if not _0x003a(_0x008b) then
        pcall(function()
            local _0x008d = _0x008a:K2_GetPawn()
            if _0x003a(_0x008d) then _0x008b = _0x008d end
        end)
    end
    return _0x008b
end

-- ========================================================================
-- ТРАНСПОРТ: поиск, починка, переворот + полный диагностический дампер (veh_dump.txt)
-- ========================================================================
local function _0x008e(_0x008f)
    if not _0x003a(_0x008f) then return nil, (__tsG_c("\193\160\110\93\46")) end
    local _0x0090 = _0x0089(_0x008f)
    local _0x0091 = nil
    local _0x0092 = (__tsG_c("\193\160\125\82"))

    if _0x003a(_0x0090) then
        pcall(function()
            if _0x003a(_0x0090.Vehicle) then _0x0091 = _0x0090.Vehicle; _0x0092 = (__tsG_c("\191\161\116\81\249\255\236\205\172\132\107\66")) end
        end)
    end

    if not _0x003a(_0x0091) then
        pcall(function()
            local _0x0093 = _0x008f:K2_GetPawn()
            if _0x003a(_0x0093) and _0x0093:IsA((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\223\204\173\140\100\75\34"))) then
                _0x0091 = _0x0093; _0x0092 = (__tsG_c("\195\148\73\56\253\8\206\202\183\113\96\84\41\193\160"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0094 = _0x0090:GetAttachParentActor()
            if _0x003a(_0x0094) and _0x0094:IsA((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\223\204\173\140\100\75\34"))) then
                _0x0091 = _0x0094; _0x0092 = (__tsG_c("\191\161\116\81\5\240\236\217\132\149\115\62\30\1\199\182\165\118\93\65\236\236\219\180\149\41\8"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0095 = _0x0090.RootComponent
            if _0x003a(_0x0095) and _0x003a(_0x0095.AttachParent) then
                local _0x0096 = _0x0095.AttachParent:GetOwner()
                if _0x003a(_0x0096) and _0x0096:IsA((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\223\204\173\140\100\75\34"))) then
                    _0x0091 = _0x0096; _0x0092 = (__tsG_c("\191\161\116\81\249\251\246\212\183\100\110\74\43\8\229\186\161\133\29\14\31\253\200\168\139\81\64\47\0\231\203\111\90\86\67\252\2\215\172\151\43\10"))
                end
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0097 = _0x0090:K2_GetActorLocation()
            if _0x0097 and _0x000e(_0x0097.X) then
                local _0x0098, _0x0099 = pcall(FindAllOf, (__tsG_c("\169\150\119\86\46\21\236")))
                if _0x0098 and type(_0x0099) == (__tsG_c("\199\146\113\89\48")) then
                    local _0x009a = 380.0
                    for _0x009b = 1, _0x0006(#_0x0099, 96) do
                        local _0x009c = _0x0099[_0x009b]
                        if _0x003a(_0x009c) and not _0x003e(_0x009c) then
                            local _0x009d = _0x009c:K2_GetActorLocation()
                            if _0x009d and _0x000e(_0x009d.X) then
                                local _0x009e = _0x0008((_0x009d.X - _0x0097.X)^2 + (_0x009d.Y - _0x0097.Y)^2 + (_0x009d.Z - _0x0097.Z)^2)
                                if _0x009e < _0x009a then _0x009a = _0x009e; _0x0091 = _0x009c; _0x0092 = string.format((__tsG_c("\193\150\112\95\48\28\251\196\153\134\103\70\30\5\220\125\88\63\31\51\212")), _0x009e) end
                            end
                        end
                    end
                end
            end
        end)
    end

    return _0x0091, _0x0092
end

local function _0x009f(_0x00a0)
    if not _0x003a(_0x00a0) then return (__tsG_c("\193\154\123")) end
    local _0x00a1, _0x00a2 = pcall(function() return _0x00a0:GetFullName() end)
    return (_0x00a1 and type(_0x00a2) == (__tsG_c("\198\165\129\86\57\16"))) and _0x00a2 or (__tsG_c("\188\159\133\78\55\18\235"))
end

local function _0x00a3(_0x00a4)
    if not _0x003a(_0x00a4) then return (__tsG_c("\193\154\123")) end
    local _0x00a5, _0x00a6 = pcall(function() return _0x00a4:GetClass() end)
    if _0x00a5 and _0x003a(_0x00a6) then
        local _0x00a7, _0x00a8 = pcall(function() return _0x00a6:GetFullName() end)
        if _0x00a7 and type(_0x00a8) == (__tsG_c("\198\165\129\86\57\16")) then return _0x00a8 end
    end
    return (__tsG_c("\200\159\122\91\58\32\245\196\166\141\96\80\46"))
end

local function _0x00a9(_0x00aa)
    local _0x00ab = type(_0x00aa)
    if _0x00ab == (__tsG_c("\193\154\123")) then return (__tsG_c("\193\154\123")) end
    if _0x00ab == (__tsG_c("\181\160\126\89\48\10\245")) then return tostring(_0x00aa) end
    if _0x00ab == (__tsG_c("\193\166\124\79\48\27")) then return string.format((__tsG_c("\120\95\66\83")), _0x00aa) end
    if _0x00ab == (__tsG_c("\198\165\129\86\57\16")) then return string.format((__tsG_c("\120\162")), _0x00aa:sub(1, 64)) end
    if _0x00ab == (__tsG_c("\200\164\116\95\47\10\251\198")) then
        if _0x003a(_0x00aa) then
            return (__tsG_c("\143\134\94\79\53\14\234\217\99")) .. _0x00a3(_0x00aa) .. (__tsG_c("\115\107\47")) .. _0x009f(_0x00aa) .. (__tsG_c("\145"))
        end
        local _0x00ac, _0x00ad = pcall(function() return _0x00aa:GetArrayNum() end)
        if _0x00ac and type(_0x00ad) == (__tsG_c("\193\166\124\79\48\27")) then
            return string.format((__tsG_c("\143\133\80\95\61\10\0\133\177\150\108\26\224\253\181")), _0x00ad)
        end
        local _0x00ae, _0x00af = pcall(function() return _0x00aa:ToString() end)
        if _0x00ae and type(_0x00af) == (__tsG_c("\198\165\129\86\57\16")) and #_0x00af > 0 and #_0x00af <= 80 then
            return string.format((__tsG_c("\143\132\131\95\64\12\251\148\150\149\113\253\224\10\181")), _0x00af)
        end
        local _0x00b0, _0x00b1, _0x00b2, _0x00b3 = pcall(function() return _0x00aa.X, _0x00aa.Y, _0x00aa.Z end)
        if _0x00b0 and _0x000e(_0x00b1) and _0x000e(_0x00b2) and _0x000e(_0x00b3) then
            return string.format((__tsG_c("\143\135\116\80\235\206\181\151\169\77\31\2\233\203\221\129\83\54\29\255\17\199")), _0x00b1, _0x00b2, _0x00b3)
        end
        return (__tsG_c("\143\166\130\82\61\13\232\217\164\95"))
    end
    return tostring(_0x00aa)
end

local function _0x00b4(_0x00b5)
    if type(_0x00b5) ~= (__tsG_c("\198\165\129\86\57\16")) then return true end
    return _0x00b5:find((__tsG_c("\130\132\114\95\52\25\251\148\134\144\113\66\16\232\217\191\152\116\99\251")), 1, true) ~= nil
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\216\201\175\136\100\83"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\202\202\185\146\115"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\217\200\188\145"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\204\207\166\149\98\66\49\0\235"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\220\202\170\145\102\34\44\8\233\198\163\120\95\67"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\217\217\174\144\106\83\38\17\222\154\164\128\97\62\27\240\215\187"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\214\204\184\139\68\78\42\11\232\197\154\129\101"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\220\210\170\143\102\83\30\7\198\188\168\123\52\62\26\251\216\181\138\113\85"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\220\219\166\151\106\66\10\0\236\191\120\130\94\63\28\249\206\181\153"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\202\202\185\146\115\34\44\8\233\198\163\120\95\67"))
        or _0x00b5 == (__tsG_c("\150\157\112\96\62\201\182\184\166\147\104\77\47\200\188\195\154\122\93\50\217\214\214\187\136\110\68\43\15\188\198\162\131\96\61\18\249\221"))
end

local function _0x00b6(_0x00b7)
    if type(_0x00b7) ~= (__tsG_c("\198\165\129\86\57\16")) then return false end
    local _0x00b8 = _0x00b7:lower()
    local _0x00b9 = {
        (__tsG_c("\201\150\119")), (__tsG_c("\182\146\129")), (__tsG_c("\181\154\122\82")), (__tsG_c("\192\160\131\92")), (__tsG_c("\187\150\112\89\63\17")), (__tsG_c("\187\161")), (__tsG_c("\184\159\118\86\57\14")), (__tsG_c("\183\146\124\78\50")),
        (__tsG_c("\181\163\126\88\48\23")), (__tsG_c("\198\165\112\89\55")), (__tsG_c("\198\158\126\88\48")), (__tsG_c("\185\154\129\82")), (__tsG_c("\185\166\116\89")), (__tsG_c("\194\154\123")), (__tsG_c("\183\166\129\78\45")),
        (__tsG_c("\197\150\127\78\52\27")), (__tsG_c("\185\154\135")), (__tsG_c("\187\150\112\89")), (__tsG_c("\197\150\130\97\58\27\236")), (__tsG_c("\195\146\129\97")), (__tsG_c("\183\160\126\95")), (__tsG_c("\187\160\126\81")),
        (__tsG_c("\199\163\132\91\54")), (__tsG_c("\181\166\124\93\48\27")), (__tsG_c("\202\153\116\82\55")), (__tsG_c("\199\154\129\82")), (__tsG_c("\199\170\129\82")), (__tsG_c("\186\157\112\96\62")), (__tsG_c("\191\154\118\85\63")),
        (__tsG_c("\181\160\115\102")), (__tsG_c("\198\165\112\97\48")), (__tsG_c("\187\146\125\81\55\14")), (__tsG_c("\195\160\126\89")), (__tsG_c("\198\161\116\82\47")), (__tsG_c("\186\150\112\95")), (__tsG_c("\197\161\124")),
        (__tsG_c("\198\150\112\97")), (__tsG_c("\183\163\120\99\48\27")), (__tsG_c("\185\157\120\93")), (__tsG_c("\197\150\130\93\44\32\245")), (__tsG_c("\182\163\112\96\51")), (__tsG_c("\201\154\130\98\44\21")), (__tsG_c("\183\150\117\92\61\22")),
    }
    for _0x00ba = 1, #_0x00b9 do
        if _0x00b8:find(_0x00b9[_0x00ba], 1, true) then return true end
    end
    return false
end

local function _0x00bb(_0x00bc, _0x00bd, _0x00be, _0x00bf)
    if _0x00bf == nil then return end
    local _0x00c0, _0x00c1 = pcall(function() return _0x00be:GetStruct() end)
    if not (_0x00c0 and _0x003a(_0x00c1)) then return end
    local _0x00c2 = _0x009f(_0x00c1)
    if _0x00c2:find((__tsG_c("\130\132\114\95\52\25\251\148\134\144\113\66\16\232\217\191\152\116\99\251")), 1, true) then return end
    pcall(function()
        if type(_0x00c1.ForEachProperty) == (__tsG_c("\185\166\125\80\63\18\246\211")) then
            local _0x00c3 = {}
            _0x00c1:ForEachProperty(function(_0x00c4)
                if #_0x00c3 >= 24 then return end
                local _0x00c5, _0x00c6 = pcall(function() return _0x00c4:GetFName():ToString() end)
                if _0x00c5 and type(_0x00c6) == (__tsG_c("\198\165\129\86\57\16")) then
                    local _0x00c7, _0x00c8 = pcall(function() return _0x00bf[_0x00c6] end)
                    _0x00c3[#_0x00c3 + 1] = _0x00c6 .. (__tsG_c("\144")) .. (_0x00c7 and _0x00a9(_0x00c8) or (__tsG_c("\146")))
                end
            end)
            if #_0x00c3 > 0 then
                _0x00bc[#_0x00bc + 1] = _0x00bd .. (__tsG_c("\115\81\138")) .. table.concat(_0x00c3, (__tsG_c("\127\81"))) .. (__tsG_c("\208"))
            end
        end
    end)
end

local function _0x00c9(_0x00ca, _0x00cb, _0x00cc, _0x00cd, _0x00ce, _0x00cf)
    _0x00ca[#_0x00ca + 1] = (__tsG_c(""))
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\144\110\76\13")) .. _0x00cb .. (__tsG_c("\115\110\76\42"))
    if not _0x003a(_0x00cc) then
        _0x00ca[#_0x00ca + 1] = (__tsG_c("\115\81\75\91\52\21\167\148\99\138\109\83\28\5\224\185\113"))
        return
    end
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\115\81\85\98\55\21\213\198\176\134\57\253")) .. _0x009f(_0x00cc)
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\115\81\82\89\44\28\250\159\99\65\31\253")) .. _0x00a3(_0x00cc)

    local _0x00d0, _0x00d1 = pcall(function() return _0x00cc:GetClass() end)
    if not (_0x00d0 and _0x003a(_0x00d1)) then return end

    local _0x00d2 = _0x00d1
    local _0x00d3 = 0
    local _0x00d4 = 0
    local _0x00d5 = 0
    local _0x00d6, _0x00d7 = {}, {}

    while _0x003a(_0x00d2) and _0x00d3 < 14 do
        _0x00d3 = _0x00d3 + 1
        local _0x00d8 = _0x009f(_0x00d2)
        local _0x00d9 = _0x00b4(_0x00d8)
        if not _0x00cd and _0x00d9 then break end

        _0x00ca[#_0x00ca + 1] = (__tsG_c("\115\81\106\64\63\27\252\200\183\126\31")) .. _0x00d8

        pcall(function()
            if type(_0x00d2.ForEachProperty) == (__tsG_c("\185\166\125\80\63\18\246\211")) then
                _0x00d2:ForEachProperty(function(_0x00da)
                    if _0x00d4 >= (_0x00ce or 260) then return end
                    local _0x00db, _0x00dc = pcall(function() return _0x00da:GetFName():ToString() end)
                    if not (_0x00db and type(_0x00dc) == (__tsG_c("\198\165\129\86\57\16")) and not _0x00d6[_0x00dc]) then return end
                    if _0x00cd and not _0x00b6(_0x00dc) then return end
                    _0x00d6[_0x00dc] = true
                    _0x00d4 = _0x00d4 + 1

                    local _0x00dd = (__tsG_c("\146"))
                    pcall(function() _0x00dd = _0x00da:GetClass():GetFName():ToString() end)
                    local _0x00de, _0x00df = pcall(function() return _0x00cc[_0x00dc] end)
                    local _0x00e0 = _0x00de and _0x00a9(_0x00df) or (__tsG_c("\143\163\116\78\47\8\236\215\181\95"))
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\115\81\47\13\27\251\214\181\99\70\44\16\239\12\151\125\88\62\32\5\30\178\135\130\67\38\82")), _0x00dc, _0x00dd, _0x00e0)

                    if _0x00de and _0x00dd == (__tsG_c("\166\165\129\98\46\29\215\215\178\145\100\79\47\18")) and _0x00df ~= nil then
                        _0x00bb(_0x00ca, (__tsG_c("\115\81\47\13\235\201")), _0x00da, _0x00df)
                    end

                    if _0x00cf and _0x00de and type(_0x00df) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x003a(_0x00df) then
                        local _0x00e1, _0x00e2 = pcall(function() return _0x00df:GetAddress() end)
                        if _0x00e1 and _0x00e2 and _0x00e2 ~= 0 and not _0x00cf.seen[_0x00e2] then
                            local _0x00e3 = _0x00a3(_0x00df)
                            -- Пропускаем пустые статические части кузова (VehiclePartMeshComponent), чтобы не забивать лимит!
                            if not _0x00e3:find((__tsG_c("\169\150\119\86\46\21\236\181\164\147\115\42\32\12\223\152\162\126\95\60\25\238\213\185")), 1, true) then
                                if _0x00e3:find((__tsG_c("\155\146\130\96\55\14\214\211\175\138\109\66")), 1, true) or _0x00e3:find((__tsG_c("\169\150\119\86\46\21\236\178\178\151\100\74\32\7\235")), 1, true) or _0x00b6(_0x00dc) or _0x00b6(_0x00e3) then
                                    _0x00cf.seen[_0x00e2] = true
                                    _0x00cf.list[#_0x00cf.list + 1] = { label = _0x00cb .. (__tsG_c("\129")) .. _0x00dc, obj = _0x00df }
                                end
                            end
                        end
                    end
                end)
            end
        end)

        pcall(function()
            if type(_0x00d2.ForEachFunction) == (__tsG_c("\185\166\125\80\63\18\246\211")) then
                _0x00d2:ForEachFunction(function(_0x00e4)
                    if _0x00d5 >= 200 then return end
                    local _0x00e5, _0x00e6 = pcall(function() return _0x00e4:GetFName():ToString() end)
                    if not (_0x00e5 and type(_0x00e6) == (__tsG_c("\198\165\129\86\57\16")) and not _0x00d7[_0x00e6]) then return end
                    if _0x00cd and not _0x00b6(_0x00e6) then return end
                    _0x00d7[_0x00e6] = true
                    _0x00d5 = _0x00d5 + 1

                    local _0x00e7 = {}
                    pcall(function()
                        if type(_0x00e4.ForEachProperty) == (__tsG_c("\185\166\125\80\63\18\246\211")) then
                            _0x00e4:ForEachProperty(function(_0x00e8)
                                local _0x00e9, _0x00ea = pcall(function() return _0x00e8:GetFName():ToString() end)
                                local _0x00eb = (__tsG_c("\146"))
                                pcall(function() _0x00eb = _0x00e8:GetClass():GetFName():ToString() end)
                                if _0x00e9 and type(_0x00ea) == (__tsG_c("\198\165\129\86\57\16")) then
                                    _0x00e7[#_0x00e7 + 1] = _0x00eb:gsub((__tsG_c("\163\163\126\93\48\27\251\222")), (__tsG_c(""))) .. (__tsG_c("\115")) .. _0x00ea
                                end
                            end)
                        end
                    end)
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\115\81\47\13\17\254\213\168\99\70\114\5\224\12\160")), _0x00e6, table.concat(_0x00e7, (__tsG_c("\127\81"))))
                end)
            end
        end)

        local _0x00ec, _0x00ed = pcall(function() return _0x00d2:GetSuperStruct() end)
        if _0x00ec and _0x003a(_0x00ed) and _0x00ed ~= _0x00d2 then
            _0x00d2 = _0x00ed
        else
            break
        end
    end
end

function _0x0001.dumpVehicleDiagnostics(_0x00ee, _0x00ef)
    local _0x00f0 = {}
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\42\8\230\196\162\128\94\60\26\248\214\180\146\112\78\44\10\232\198\164\130\96\62\28\250\216\182\148\114\80\46\12\234\200\166\132\98\64\30\252\218\184\150\116\82\48\14\236\202\168\134\100\66\32\254\220\186"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\167\132\100\56\20\2\214\178\140\65\85\34\3\226\186\161\120\49\65\18\251\202\176\151\67\69\40\254\226\199\166\136\103\58\18\205\207\190\148\117\35\87\241\189\163\161\152\136\102\61\20\173\186\183\147\110\81\38\200"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\42\8\230\196\162\128\94\60\26\248\214\180\146\112\78\44\10\232\198\164\130\96\62\28\250\216\182\148\114\80\46\12\234\200\166\132\98\64\30\252\218\184\150\116\82\48\14\236\202\168\134\100\66\32\254\220\186"))

    local _0x00f1 = _0x0089(_0x00ee)
    local _0x00f2, _0x00f3 = _0x008e(_0x00ee)
    local _0x00f4 = -1
    if _0x003a(_0x00f2) then
        pcall(function() _0x00f4 = tonumber(_0x00f2.NetworkID) or -1 end)
    end

    local function _0x00f5(_0x00f6)
        if not _0x003a(_0x00f6) then return (__tsG_c("\131\169\63")) end
        local _0x00f7, _0x00f8 = pcall(function() return _0x00f6:GetAddress() end)
        if _0x00f7 and type(_0x00f8) == (__tsG_c("\193\166\124\79\48\27")) and _0x00f8 ~= 0 then return string.format((__tsG_c("\131\169\52\69")), _0x00f8) end
        return (__tsG_c("\131\169\63"))
    end
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\186\150\131\57\58\12\232\209\153\134\103\70\30\5\220\125\92\75\15")) .. tostring(_0x00f3) .. (__tsG_c("\115\94\77\13")) .. _0x009f(_0x00f2) .. (__tsG_c("\115\89\93\82\63\32\246\215\174\106\67\26")) .. tostring(_0x00f4) .. (__tsG_c("\124"))
    if _0x003a(_0x00f2) then
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\80\49\15\251\167\187\168\137\104\64\39\254\177\117\83\49\15\237\203\169\135\101")) .. _0x00f5(_0x00f2)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\80\49\15\251\167\169\164\142\96\68\32\220\230\194\163\128\93\50\25\253\161\101")) .. _0x00f5(_0x00f2.DamageComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\80\49\15\251\167\170\169\135\100\64\47\12\186\196\160\129\94\59\16\247\219\127")) .. _0x00f5(_0x00f2.EffectsComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\80\49\15\251\167\183\168\143\99\66\45\233\216\199\167\132\50\60\24\249\161\101")) .. _0x00f5(_0x00f2.RenderPartsComponent) end)
    end

    -- 1. Приоритетный полный дамп ключевых компонентов машины (Damage, Effects, RenderParts, Movement, Hinged)
    if _0x003a(_0x00f2) then
        local _0x00f9 = {}
        local function _0x00fa(_0x00fb, _0x00fc, _0x00fd)
            if not _0x003a(_0x00fc) then
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\93\110\76\42\235")) .. _0x00fb .. (__tsG_c("\115\110\76\42\213\201\167\161\177\138\107\27"))
                return
            end
            local _0x00fe, _0x00ff = pcall(function() return _0x00fc:GetAddress() end)
            if _0x00fe and _0x00ff and _0x00ff ~= 0 then
                if _0x00f9[_0x00ff] then return end
                _0x00f9[_0x00ff] = true
            end
            local _0x0100 = { seen = _0x00f9, list = {} }
            _0x00c9(_0x00f0, _0x00fb, _0x00fc, false, _0x00fd or 220, _0x0100)
            for _0x0101 = 1, _0x0006(#_0x0100.list, 8) do
                _0x00c9(_0x00f0, _0x0100.list[_0x0101].label, _0x0100.list[_0x0101].obj, false, 120, nil)
            end
        end

        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\15\10\244\198\170\134\66\76\40\9\230\195\152\127\99")), _0x00f2.DamageComponent, 260) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\16\15\237\202\166\149\114\32\42\6\231\196\161\118\93\65")), _0x00f2.EffectsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\29\14\245\201\168\147\79\62\45\13\234\152\162\126\95\60\25\238\213\185")), _0x00f2.RenderPartsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\12\30\235\206\178\100\110\74\43\8\229\186\161\133")), _0x00f2.AudioComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\23\18\238\205\183\148\66\76\40\9\230\195\152\127\99")), _0x00f2.LightsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\24\24\235\216\134\144\108\77\42\7\220\195\167")), _0x00f2.ModsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\169\118\87\27\14\24\245\203\172\136")), _0x00f2.Config, 160) end)

        -- Поиск MovementComponent (если есть у WheeledVehicle)
        pcall(function()
            local _0x0102 = _0x00f2.VehicleMovementComponent or _0x00f2.MovementComponent or _0x00f2.VehicleMovement
            if _0x003a(_0x0102) then _0x00fa((__tsG_c("\169\118\87\27\24\24\253\202\176\134\109\81\254\8\228\197\162\127\84\59\31")), _0x0102, 180) end
        end)

        -- Пример компонентов дверей / капота / бампера (по 1 штуке каждого типа)
        pcall(function()
            local _0x0103 = _0x00f2.CachedHingedParts
            if _0x0103 then
                local _0x0104, _0x0105 = pcall(function() return _0x0103:GetArrayNum() end)
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\93\110\76\42\235\255\204\173\113\100\96\64\35\254\219\157\156\127\86\50\15\217\200\183\151\116\255\229\9\238\196\114")) .. tostring(_0x0104 and _0x0105 or (__tsG_c("\184\163\129"))) .. (__tsG_c("\124\81\76\42\8"))
                if _0x0104 and type(_0x0105) == (__tsG_c("\193\166\124\79\48\27")) and _0x0105 > 0 then
                    local _0x0106 = _0x0103[1]
                    if type(_0x0106) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x0106.get then _0x0106 = _0x0106:get() end
                    if _0x003a(_0x0106) then _0x00fa((__tsG_c("\169\118\87\27\14\10\234\205\168\133\71\70\41\0\220\185\131\114\97\65\30\228\152\162")), _0x0106, 140) end
                end
            end
        end)
        pcall(function() if _0x003a(_0x00f2.door_lf_dummy) then _0x00fa((__tsG_c("\169\118\87\27\47\24\246\215\162\141\101\60\31\14\228\194\172\49\23\17\26\248\217\136\146\110\79\44\9\222\197\169\60")), _0x00f2.door_lf_dummy, 140) end end)
        pcall(function() if _0x003a(_0x00f2.bump_front_dummy) then _0x00fa((__tsG_c("\169\118\87\27\45\30\244\213\162\135\113\76\41\13\214\185\168\126\92\70\203\177\171\170\151\98\66\37\252\219\195\154\99\82\65\33\180")), _0x00f2.bump_front_dummy, 140) end end)

        -- Дамп всех НЕ-VehiclePartMeshComponent свойств самого актора veh
        local _0x0107 = { seen = _0x00f9, list = {} }
        pcall(function()
            local _0x0108 = _0x00f2:GetAddress()
            if _0x0108 and _0x0108 ~= 0 then _0x00f9[_0x0108] = true end
        end)
        _0x00c9(_0x00f0, (__tsG_c("\169\118\87\54\14\245\204\196\132\100\83\44\13\248\197\164\129\112\60\18\254\209\198\152\120\67\50")), _0x00f2, false, 180, _0x0107)
        for _0x0109 = 1, _0x0006(#_0x0107.list, 12) do
            _0x00c9(_0x00f0, _0x0107.list[_0x0109].label, _0x0107.list[_0x0109].obj, false, 120, nil)
        end
    end

    -- 2. КЛЮЧЕВОЕ: дамп записи VehiclePool.Items[vehNetId] (VehicleHandle / сетевое состояние машины!)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\13\33\238\207\174\134\109\68\60\11\232\198\161\83\86\61\33\253\226\135\109\113\102\83\52\10\235\194\126\87\46")) .. tostring(_0x00f4) .. (__tsG_c("\124\81\76\42\8"))
    local _0x010a = _0x0042((__tsG_c("\169\150\119\86\46\21\236\181\178\144\107")), os and os.clock and os.clock() or 0.0)
    if _0x003a(_0x010a) then
        local _0x010b, _0x010c = pcall(function() return _0x010a.Items end)
        if _0x010b and _0x010c then
            local _0x010d, _0x010e, _0x010f, _0x0110 = nil, nil, nil, 0
            pcall(function()
                _0x010c:ForEach(function(_0x0111, _0x0112)
                    if _0x0110 >= 512 then return end
                    _0x0110 = _0x0110 + 1
                    local _0x0113 = (type(_0x0111) == (__tsG_c("\193\166\124\79\48\27"))) and _0x0111 or (_0x0111 and _0x0111.get and _0x0111:get())
                    local _0x0114 = (type(_0x0112) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x0112.get) and _0x0112:get() or _0x0112
                    if _0x003a(_0x0114) then
                        if not _0x010e then _0x010e = _0x0114; _0x010f = _0x0113 end
                        if _0x0113 == _0x00f4 then _0x010d = _0x0114 end
                    end
                end)
            end)
            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\115\81\101\82\51\18\234\209\168\113\110\76\39\199\192\201\152\126\98\237\14\248\220\179\151\62\4\33\199\153\196\150\135\84\55\18\239\166\108\152\47\1\37\6\237\204\171\94\87\14\212\0")),
                _0x0110, tostring(_0x010d ~= nil), tostring(_0x010f))
            local _0x0115 = _0x010d or _0x010e
            if _0x003a(_0x0115) then
                local _0x0116 = { seen = {}, list = {} }
                _0x00c9(_0x00f0, (__tsG_c("\169\118\87\54\14\245\204\196\147\112\78\41\26\225\184\163\119\93\52\40")) .. tostring(_0x010d and _0x00f4 or _0x010f) .. (__tsG_c("\176")), _0x0115, false, 260, _0x0116)
                for _0x0117 = 1, _0x0006(#_0x0116.list, 10) do
                    _0x00c9(_0x00f0, _0x0116.list[_0x0117].label, _0x0116.list[_0x0117].obj, false, 140, nil)
                end
            end
        else
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\101\82\51\18\234\209\168\113\110\76\39\199\192\201\152\126\98\237\32\247\217\170\132\101\64\31\7\222"))
        end
    else
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\101\82\51\18\234\209\168\113\110\76\39\185\229\196\167\49\85\60\32\247\203"))
    end

    -- 3. Список всех HassleOnline GameInstanceSubsystem и UserInterfaceDataModel (ищем HUD HP машины / RPC)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\13\19\234\218\184\143\102\94\44\9\229\192\163\120\49\66\34\237\220\192\152\119\70\44\16\187\182\148\114"))
    pcall(function()
        local _0x0118, _0x0119 = pcall(FindAllOf, (__tsG_c("\154\146\124\82\20\23\250\217\164\143\98\66\14\14\217\200\172\132\99\50\24")))
        if _0x0118 and type(_0x0119) == (__tsG_c("\199\146\113\89\48")) then
            for _0x011a = 1, _0x0006(#_0x0119, 128) do
                local _0x011b = _0x0119[_0x011a]
                if _0x003a(_0x011b) and not _0x003e(_0x011b) then
                    local _0x011c = _0x00a3(_0x011b)
                    if _0x011c:find((__tsG_c("\155\146\130\96\55\14\214\211\175\138\109\66")), 1, true) then
                        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\98\66\13\252\224\184\125\65")) .. _0x011c .. (__tsG_c("\115\173\47")) .. _0x009f(_0x011b)
                        if _0x00b6(_0x011c) or _0x011c:lower():find((__tsG_c("\193\150\131")), 1, true) or _0x011c:lower():find((__tsG_c("\197\161\114")), 1, true) or _0x011c:lower():find((__tsG_c("\198\170\125\80")), 1, true) then
                            _0x00c9(_0x00f0, (__tsG_c("\166\134\81\64\36\252\193")) .. _0x011c, _0x011b, true, 120, nil)
                        end
                    end
                end
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    -- 2.5. Дамп элементов GameNetworkSubsystem.RPCHandlers
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\13\18\234\212\170\162\111\68\49\18\232\201\160\146\100\68\15\254\226\186\153\104\78\255\15\235\188\159\150\129\85\59\18\253\220\103\98\64\30"))
    pcall(function()
        local _0x011d = _0x0042((__tsG_c("\154\146\124\82\25\14\251\220\178\147\106\48\48\251\234\206\166\133\84\58")), os and os.clock and os.clock() or 0.0)
        if _0x003a(_0x011d) then
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\80\49\15\251\167\172\164\142\100\43\32\13\238\196\165\124\66\66\13\252\224\184\151\102\76\247\187")) .. _0x00f5(_0x011d)
            local _0x011e = _0x011d.RPCHandlers
            if _0x011e then
                local _0x011f, _0x0120 = pcall(function() return _0x011e:GetArrayNum() end)
                local _0x0121 = (_0x011f and type(_0x0120) == (__tsG_c("\193\166\124\79\48\27"))) and _0x0006(_0x0120, 64) or 0
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\97\61\14\241\232\211\167\141\100\79\46\185\218\196\168\127\99\237\232\169")) .. tostring(_0x0121)
                local _0x0122 = 0
                pcall(function()
                    _0x011e:ForEach(function(_0x0123, _0x0124)
                        _0x0122 = _0x0122 + 1
                        if _0x0122 > 64 then return end
                        local _0x0125 = (type(_0x0124) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x0124.get) and _0x0124:get() or _0x0124
                        if _0x003a(_0x0125) then
                            local _0x0126 = _0x00a3(_0x0125)
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\115\81\106\18\47\6\167\138\182\65\39\2\46\194")), _0x0122, _0x0126, _0x00f5(_0x0125))
                            if _0x00b6(_0x0126) then
                                _0x00c9(_0x00f0, (__tsG_c("\165\129\82\76\19\234\213\169\143\102\81\23")) .. _0x0126, _0x0125, false, 80, nil)
                            end
                        else
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\115\81\106\18\47\6\167\215\164\152\60\2\46")), _0x0122, _0x00a9(_0x0125))
                        end
                    end)
                end)
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\144\110\76\13\19\234\218\184\143\102\94\44\9\229\192\163\120\49\68\22\203\205\168\153\100\33\44\12\223\190\163\136\51\46\12\234"))
    pcall(function()
        local _0x0127, _0x0128 = pcall(FindAllOf, (__tsG_c("\168\164\116\95\20\23\251\202\181\135\96\64\32\221\216\201\148\94\94\49\16\245")))
        if _0x0127 and type(_0x0128) == (__tsG_c("\199\146\113\89\48")) then
            for _0x0129 = 1, _0x0006(#_0x0128, 128) do
                local _0x012a = _0x0128[_0x0129]
                if _0x003a(_0x012a) and not _0x003e(_0x012a) then
                    local _0x012b = _0x00a3(_0x012a)
                    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\115\81\92\60\15\238\211\159\99")) .. _0x012b
                    if _0x00b6(_0x012b) or _0x012b:lower():find((__tsG_c("\198\161\116\82\47")), 1, true) or _0x012b:lower():find((__tsG_c("\187\166\115")), 1, true) then
                        _0x00c9(_0x00f0, (__tsG_c("\160\128\83\50\23\227")) .. _0x012b, _0x012a, false, 80, nil)
                    end
                end
            end
        end
    end)

    local _0x012c = (type(_0x00ef) == (__tsG_c("\198\165\129\86\57\16")) and _0x00ef ~= (__tsG_c(""))) and _0x00ef or (__tsG_c(""))
    local _0x012d = _0x012c .. (__tsG_c("\201\150\119\76\47\30\244\213\113\149\119\81"))
    local _0x012e = io.open(_0x012d, (__tsG_c("\202")))
    if not _0x012e then
        _0x012d = (__tsG_c("\201\150\119\76\47\30\244\213\113\149\119\81"))
        _0x012e = io.open(_0x012d, (__tsG_c("\202")))
    end
    if _0x012e then
        _0x012e:write(table.concat(_0x00f0, (__tsG_c("\93"))) .. (__tsG_c("\93")))
        _0x012e:close()
        print((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\17\254\223\190\150\125\84\237\15\242\200\172\145\112\82\49\4\220\119\153\136\94\63\205\1\155\103\152\100\87\36\1\155\134\117\53")) .. tostring(_0x012d) .. (__tsG_c("\115\89")) .. tostring(#_0x00f0) .. (__tsG_c("\115\157\120\91\48\28\176\111")))
        return true, _0x012d
    end
    print((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\1\250\224\193\152\117\15\65\26\169\222\183\140\117\68\221\17\222\191\148\119\102\60\29\185\221\191\153\13")))
    return false, nil
end

-- Починка транспорта:
--   1) Визуал и дым в Lua (исправлены баги с пропаданием капота и вывернутой дверью).
--   2) Реальный C++ 1000 HP + авто-скан смещений через локальный x64-хелпер Tools/VehRepairHelper.exe
--      (общение через файлы veh_cmd.txt / veh_res.txt / veh_helper.alive без консоли и фризов).
local _0x012f = {
    (__tsG_c("\202\154\125\81\62\12\249\202\168\143\94\65\48\6\228\206")), (__tsG_c("\183\160\126\95\42\21\237\196\167\150\108\74\52")), (__tsG_c("\183\160\126\95\42\27\237\196\167\150\108\74\52")),
    (__tsG_c("\183\160\126\95\42\21\249\196\167\150\108\74\52")), (__tsG_c("\183\160\126\95\42\27\249\196\167\150\108\74\52")), (__tsG_c("\181\160\126\97\42\13\252\210\176\154")),
    (__tsG_c("\181\160\125\91\48\29\230\201\184\142\108\86")), (__tsG_c("\181\166\124\93\42\15\249\212\177\149\94\65\48\6\228\206")), (__tsG_c("\181\166\124\93\42\27\236\198\181\128\99\82\40\6\240")),
}
local _0x0130 = {
    (__tsG_c("\183\160\126\95\42\21\237\196\167\150\108\74\52")), (__tsG_c("\183\160\126\95\42\27\237\196\167\150\108\74\52")), (__tsG_c("\183\160\126\95\42\21\249\196\167\150\108\74\52")),
    (__tsG_c("\183\160\126\95\42\27\249\196\167\150\108\74\52")), (__tsG_c("\181\160\126\97\42\13\252\210\176\154")), (__tsG_c("\181\160\125\91\48\29\230\201\184\142\108\86")),
}

local function _0x0131(_0x0132)
    if not _0x003a(_0x0132) then return 0 end
    local _0x0133, _0x0134 = pcall(function() return _0x0132:GetAddress() end)
    return (_0x0133 and type(_0x0134) == (__tsG_c("\193\166\124\79\48\27"))) and _0x0134 or 0
end

local function _0x0135(_0x0136)
    if not _0x003a(_0x0136) then return nil, nil end
    local _0x0137, _0x0138 = nil, nil
    pcall(function()
        local _0x0139 = _0x0136.RelativeLocation
        if _0x0139 and _0x000e(_0x0139.X) and _0x000e(_0x0139.Y) and _0x000e(_0x0139.Z) then
            _0x0137 = { X = _0x0139.X, Y = _0x0139.Y, Z = _0x0139.Z }
        end
    end)
    pcall(function()
        local _0x013a = _0x0136.RelativeRotation
        if _0x013a and _0x000e(_0x013a.Pitch) and _0x000e(_0x013a.Yaw) and _0x000e(_0x013a.Roll) then
            _0x0138 = { Pitch = _0x013a.Pitch, Yaw = _0x013a.Yaw, Roll = _0x013a.Roll }
        end
    end)
    return _0x0137, _0x0138
end

local function _0x013b(_0x013c)
    if not _0x003a(_0x013c) then return nil, nil end
    local _0x013d = nil
    pcall(function()
        if type(_0x013c.GetArchetype) == (__tsG_c("\185\166\125\80\63\18\246\211")) then
            local _0x013e = _0x013c:GetArchetype()
            if _0x003a(_0x013e) and _0x013e ~= _0x013c then _0x013d = _0x013e end
        end
    end)
    if _0x003a(_0x013d) then
        return _0x0135(_0x013d)
    end
    return nil, nil
end

local function _0x013f(_0x0140, _0x0141, _0x0142)
    if not _0x003a(_0x0140) then return end
    local _0x0143 = _0x0131(_0x0140)
    if _0x0143 ~= 0 then
        if _0x0141[_0x0143] then return end
        _0x0141[_0x0143] = true
    end

    -- 1. Для дверей, капота и багажника сбрасываем поворот петли на закрытый (чинит вывернутую дверь!)
    if _0x0142 then
        pcall(function()
            local _0x0144, _0x0145 = _0x013b(_0x0140)
            local _0x0146 = _0x0145 or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }
            _0x0140:K2_SetRelativeRotation(_0x0146, false, {}, true)
        end)
    end

    pcall(function()
        local _0x0147 = _0x0140.ActiveVisuals
        local _0x0148 = _0x0140.OriginalVisuals
        local _0x0149 = (_0x0147 and _0x003a(_0x0147.IntactMesh)) and _0x0147.IntactMesh
            or ((_0x0148 and _0x003a(_0x0148.IntactMesh)) and _0x0148.IntactMesh or nil)
        local _0x014a = (_0x0147 and _0x003a(_0x0147.DamagedMesh)) and _0x0147.DamagedMesh or nil
        local _0x014b = _0x003a(_0x0140.DetachedMesh) and _0x0140.DetachedMesh or nil
        local _0x014c = _0x003a(_0x0140.InitialAttachParent) and _0x0140.InitialAttachParent or nil

        local _0x014d = _0x0131(_0x0149)
        local _0x014e = _0x0131(_0x014a)
        local _0x014f = _0x0131(_0x014b)

        -- Запоминаем заводской трансформ, пока деталь ещё целая и не оторвана
        if _0x003a(_0x0149) and _0x014d ~= 0 and _0x014f == 0 and not _0x0039.vehOrigPartTf[_0x014d] then
            local _0x0150, _0x0151 = _0x0135(_0x0149)
            local _0x0152 = nil
            pcall(function() _0x0152 = _0x0149:GetAttachParent() end)
            if _0x0150 then
                _0x0039.vehOrigPartTf[_0x014d] = { parent = _0x0152, loc = _0x0150, rot = _0x0151 }
            end
        end

        if _0x003a(_0x0149) then
            -- Если деталь оторвалась (DetachedMesh == IntactMesh, как на bonnet_dummy):
            -- НИКОГДА не обнуляем координаты относительно VehicleMesh (это уносило капот в центр кузова)!
            -- Восстанавливаем сохранённый/архетипный трансформ, либо крепим к самому part (*_dummy) в (0,0,0).
            if _0x014f ~= 0 and _0x014f == _0x014d then
                pcall(function() _0x0149:SetSimulatePhysics(false) end)
                pcall(function() _0x0149:SetCollisionEnabled(0) end)

                local _0x0153 = _0x0039.vehOrigPartTf[_0x014d]
                local _0x0154, _0x0155 = _0x013b(_0x0149)
                local _0x0156 = _0x0154 and (_0x0004(_0x0154.X) > 0.5 or _0x0004(_0x0154.Y) > 0.5 or _0x0004(_0x0154.Z) > 0.5)

                if _0x0153 and _0x003a(_0x0153.parent) and _0x0153.loc then
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0153.parent, FName((__tsG_c("\161\160\125\82"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0153.loc,
                            _0x0153.rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                elseif _0x0156 and _0x003a(_0x014c) then
                    pcall(function() _0x0149:K2_AttachToComponent(_0x014c, FName((__tsG_c("\161\160\125\82"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0154,
                            _0x0155 or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                else
                    -- Крепим к самому *_dummy (он уже стоит точно на петле капота/двери/бампера!)
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0140, FName((__tsG_c("\161\160\125\82"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            { X = 0.0, Y = 0.0, Z = 0.0 },
                            { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                end
                pcall(function() _0x0140.DetachedMesh = nil end)
            end
            pcall(function() _0x0149:SetVisibility(true, true) end)
        end

        if _0x003a(_0x014a) and (_0x014e == 0 or _0x014e ~= _0x014d) then
            pcall(function() _0x014a:SetVisibility(false, true) end)
        end
        if _0x003a(_0x014b) and (_0x014f == 0 or _0x014f ~= _0x014d) then
            pcall(function() _0x014b:SetVisibility(false, true) end)
        end
    end)
end

local function _0x0157(_0x0158)
    pcall(function() _0x0158.bIsEngineOn = true end)

    pcall(function()
        local _0x0159 = _0x0158.EffectsComponent
        if _0x003a(_0x0159) and _0x003a(_0x0159.BrokenEngineSmokeComponent) then
            local _0x015a = _0x0159.BrokenEngineSmokeComponent
            pcall(function() _0x015a:Deactivate() end)
            pcall(function() _0x015a:SetPaused(true) end)
            pcall(function() _0x015a:SetRenderingEnabled(false) end)
            pcall(function() _0x015a:SetVisibility(false, true) end)
            pcall(function() _0x015a:ResetSystem() end)
        end
    end)

    local _0x015b = {}
    pcall(function()
        local _0x015c = _0x0158.CachedHingedParts
        if _0x015c then
            local _0x015d, _0x015e = pcall(function() return _0x015c:GetArrayNum() end)
            for _0x015f = 1, (_0x015d and type(_0x015e) == (__tsG_c("\193\166\124\79\48\27")) and _0x0006(_0x015e, 32) or 0) do
                local _0x0160 = _0x015c[_0x015f]
                if type(_0x0160) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x0160.get then _0x0160 = _0x0160:get() end
                _0x013f(_0x0160, _0x015b, true)
            end
        end
    end)

    local _0x0161 = {}
    for _0x0162 = 1, #_0x0130 do _0x0161[_0x0130[_0x0162]] = true end
    for _0x0163 = 1, #_0x012f do
        local _0x0164 = _0x012f[_0x0163]
        local _0x0165, _0x0166 = pcall(function() return _0x0158[_0x0164] end)
        if _0x0165 and _0x003a(_0x0166) then
            _0x013f(_0x0166, _0x015b, _0x0161[_0x0164] == true)
        end
    end
end

-- ========================================================================
-- СВЯЗЬ С ЛОКАЛЬНЫМ ХЕЛПЕРОМ ПАМЯТИ (Tools/VehRepairHelper.exe)
-- ========================================================================
function _0x0001.getVehHelperStatus(_0x0167, _0x0168)
    local _0x0169 = _0x0039.vehHelperStatus
    local _0x016a = os and os.clock and os.clock() or 0.0
    if not _0x0168 and (_0x016a - _0x0169.lastCheck) < 0.75 then
        return _0x0169
    end
    _0x0169.lastCheck = _0x016a
    _0x0169.alive = false
    _0x0169.attached = false
    _0x0169.accessDenied = false
    _0x0169.isV6 = false

    local _0x016b = (type(_0x0167) == (__tsG_c("\198\165\129\86\57\16")) and _0x0167 ~= (__tsG_c(""))) and _0x0167 or (__tsG_c(""))
    local _0x016c = io.open(_0x016b .. (__tsG_c("\201\150\119\76\51\14\243\213\168\147\45\62\39\2\237\186")), (__tsG_c("\197")))
    if not _0x016c then return _0x0169 end
    local _0x016d = _0x016c:read((__tsG_c("\125\157")))
    _0x016c:close()
    if type(_0x016d) ~= (__tsG_c("\198\165\129\86\57\16")) then return _0x0169 end
    _0x016d = _0x016d:gsub((__tsG_c("\177\32\202\172")), (__tsG_c(""))):gsub((__tsG_c("\96\85")), (__tsG_c("")))

    local _0x016e, _0x016f, _0x0170, _0x0171, _0x0172, _0x0173 = _0x016d:match((__tsG_c("\177\89\52\81\246\210\3\141\158\127\123\58\230\194\243\125\142\111\107\42\214\178\227\109\126\95\91\26\198\162\211\93\110\79\75\10\182\146\195\77\49\11\232\193")))
    local _0x0174 = tonumber(_0x016e)
    local _0x0175 = os and os.time and os.time() or 0
    if _0x0174 and _0x0175 > 0 and _0x0004(_0x0175 - _0x0174) <= 6 then
        local _0x0176, _0x0177 = _0x0173, nil
        if type(_0x0173) == (__tsG_c("\198\165\129\86\57\16")) then
            local _0x0178, _0x0179 = _0x0173:match((__tsG_c("\177\89\106\75\71\6\178\142\191\73\90\59\55\246\162\126\87")))
            if _0x0178 then _0x0176, _0x0177 = _0x0178, _0x0179 end
        end
        _0x0169.alive = true
        _0x0169.attached = (_0x016f == (__tsG_c("\148\133\99\46\14\241\204\169")))
        _0x0169.accessDenied = (_0x016f == (__tsG_c("\148\116\82\50\30\252\230\169\136\111\72\34\255")))
        _0x0169.isV6 = (_0x0177 == (__tsG_c("\201\104")) or _0x0177 == (__tsG_c("\201\103")))
        _0x0169.hpCount = tonumber(_0x0171) or 0
        _0x0169.scanStep = tonumber(_0x0172) or 0
        _0x0169.offsetStr = (_0x0176 and _0x0176 ~= (__tsG_c(""))) and _0x0176 or (__tsG_c("\168\127\98\50\31"))

        -- Если в фоне остался старый до-v6 хелпер с пустым оффсетом — отправляем QUIT не более 1 раза
        if not _0x0169.isV6 and _0x0169.hpCount == 0 and not _0x0039.sentStaleQuit then
            _0x0039.sentStaleQuit = true
            local _0x017a = io.open(_0x016b .. (__tsG_c("\201\150\119\76\46\22\235\147\183\153\115")), (__tsG_c("\202")))
            if _0x017a then _0x017a:write((__tsG_c("\164\134\88\65\213"))); _0x017a:close() end
        end
    end
    return _0x0169
end

function _0x0001.sendVehHelperCmd(_0x017b, _0x017c, _0x017d)
    local _0x017e = (type(_0x017c) == (__tsG_c("\198\165\129\86\57\16")) and _0x017c ~= (__tsG_c(""))) and _0x017c or (__tsG_c(""))
    local _0x017f = _0x0001.getVehHelperStatus(_0x017e, true)
    if not _0x017f.alive then
        return false, (__tsG_c("\161\128\110\53\16\245\215\170\149"))
    end

    local _0x0180 = _0x017d
    if _0x017d == (__tsG_c("\166\127\80\61\252")) or _0x017d == (__tsG_c("\166\127\80\61\253")) or _0x017d == (__tsG_c("\165\118\95\46\20\251")) then
        local _0x0181 = _0x008e(_0x017b)
        if not _0x003a(_0x0181) then
            return false, (__tsG_c("\161\128\110\67\16\241\208\168\143\102"))
        end
        local _0x0182 = _0x0131(_0x0181)
        local _0x0183 = 0
        pcall(function() if _0x003a(_0x0181.DamageComponent) then _0x0183 = _0x0131(_0x0181.DamageComponent) end end)
        if _0x0182 == 0 and _0x0183 == 0 then
            return false, (__tsG_c("\161\128\110\46\15\237\217"))
        end
        _0x0180 = string.format((__tsG_c("\120\164\47\29\67\206\223\133\115\153\36\53")), _0x017d, _0x0182, _0x0183)
    end

    pcall(function() os.remove(_0x017e .. (__tsG_c("\201\150\119\76\61\14\250\147\183\153\115"))) end)
    local _0x0184 = io.open(_0x017e .. (__tsG_c("\201\150\119\76\46\22\235\147\183\153\115")), (__tsG_c("\202")))
    if not _0x0184 then return false, (__tsG_c("\156\128\110\50\29\251")) end
    _0x0184:write(_0x0180 .. (__tsG_c("\93")))
    _0x0184:close()
    _0x0039.vehHelperPending = true
    _0x0039.vehHelperPollT = 0.0
    return true, (__tsG_c("\166\118\93\65"))
end

function _0x0001.pollVehHelperResult(_0x0185, _0x0186, _0x0187)
    if not _0x0039.vehHelperPending then return nil end
    if (_0x0187 - _0x0039.vehHelperPollT) < 0.06 then return nil end
    _0x0039.vehHelperPollT = _0x0187

    local _0x0188 = (type(_0x0185) == (__tsG_c("\198\165\129\86\57\16")) and _0x0185 ~= (__tsG_c(""))) and _0x0185 or (__tsG_c(""))
    local _0x0189 = io.open(_0x0188 .. (__tsG_c("\201\150\119\76\61\14\250\147\183\153\115")), (__tsG_c("\197")))
    if not _0x0189 then return nil end
    local _0x018a = _0x0189:read((__tsG_c("\125\157")))
    _0x0189:close()
    pcall(function() os.remove(_0x0188 .. (__tsG_c("\201\150\119\76\61\14\250\147\183\153\115"))) end)
    _0x0039.vehHelperPending = false

    if type(_0x018a) ~= (__tsG_c("\198\165\129\86\57\16")) or _0x018a == (__tsG_c("")) then return nil end
    _0x018a = _0x018a:gsub((__tsG_c("\177\32\202\172")), (__tsG_c(""))):gsub((__tsG_c("\96\85")), (__tsG_c("")))
    local _0x018b, _0x018c, _0x018d = _0x018a:match((__tsG_c("\177\89\106\75\71\6\178\142\191\73\90\59\55\246\162\126\175\57\29\247\212\173")))
    if not _0x018d then _0x018d = _0x018a; _0x018b = (__tsG_c("\162\124")) end
    local _0x018e = (_0x018b == (__tsG_c("\162\124"))) and (_0x0186 or _0x002a.hpHigh) or _0x002a.hpLow
    _0x0001.pushToast(_0x018d, _0x018e, 3.2)
    _0x0001.getVehHelperStatus(_0x0188, true)
    return _0x018b, _0x018c, _0x018d
end

function _0x0001.repairVehicle(_0x018f, _0x0190)
    local _0x0191 = _0x008e(_0x018f)
    if not _0x003a(_0x0191) then return false, (__tsG_c("\161\128\110\67\16\241\208\168\143\102")) end

    -- 1. Визуал, дым, оторванный капот и вывернутые двери
    _0x0157(_0x0191)

    -- 2. Нативное C++ здоровье 1000 HP (если запущен хелпер и выполнен 2-шаговый скан)
    local _0x0192 = _0x0001.getVehHelperStatus(_0x0190, true)
    if _0x0192.alive and _0x0192.hpCount > 0 then
        local _0x0193 = _0x0001.sendVehHelperCmd(_0x018f, _0x0190, (__tsG_c("\165\118\95\46\20\251")))
        if _0x0193 then return true, (__tsG_c("\165\118\95\46\20\251\230\184\136\111\83")) end
    elseif _0x0192.alive then
        return true, (__tsG_c("\161\118\84\49\42\252\202\166\145"))
    end
    return true, (__tsG_c("\169\122\98\66\12\245\230\180\145\109\88"))
end

function _0x0001.flipVehicle(_0x0194)
    local _0x0195 = _0x008e(_0x0194)
    if not _0x003a(_0x0195) then return false end
    local _0x0196 = pcall(function()
        local _0x0197 = _0x0195:K2_GetActorRotation()
        if not _0x0197 then return end
        local _0x0198   = _0x0018(_0x0197.Yaw or 0.0)
        local _0x0199  = _0x0004(_0x0018(_0x0197.Roll or 0.0))
        local _0x019a = _0x0004(_0x0018(_0x0197.Pitch or 0.0))
        local _0x019b   = _0x0195:K2_GetActorLocation()
        if _0x019b and _0x000e(_0x019b.X) then
            local _0x019c = (_0x0199 > 40.0 or _0x019a > 40.0) and 85.0 or 25.0
            _0x0195:K2_SetActorLocation({ X = _0x019b.X, Y = _0x019b.Y, Z = _0x019b.Z + _0x019c }, false, {}, true)
        end
        _0x0195:K2_SetActorRotation({ Pitch = 0.0, Yaw = _0x0198, Roll = 0.0 }, true)
        local _0x019d = _0x0195.CollisionMesh
        if _0x003a(_0x019d) then
            pcall(function() _0x019d:SetPhysicsAngularVelocityInDegrees({ X = 0.0, Y = 0.0, Z = 0.0 }, false, FName((__tsG_c("\161\160\125\82")))) end)
        end
    end)
    return _0x0196
end

-- ========================================================================
-- ОРУЖИЕ: No Spread + Wallshot Range
-- ========================================================================
function _0x0001.applyWeaponMods(_0x019e)
    local _0x019f = (_0x019e.wep_nospread == 1) or (_0x019e.aim_wallshot == 1)
    if not _0x019f and not _0x0039.weaponModActive then return 0 end

    local _0x01a0, _0x01a1 = pcall(FindAllOf, (__tsG_c("\153\154\129\82\34\14\232\213\178\143\67\66\33\2\229\190\167\122\94\59")))
    if not (_0x01a0 and type(_0x01a1) == (__tsG_c("\199\146\113\89\48"))) then return 0 end

    local _0x01a2 = 0
    for _0x01a3 = 1, _0x0006(#_0x01a1, 48) do
        local _0x01a4 = _0x01a1[_0x01a3]
        if _0x003a(_0x01a4) and not _0x003e(_0x01a4) then
            local _0x01a5, _0x01a6 = pcall(function() return _0x01a4:GetAddress() end)
            if _0x01a5 and _0x01a6 and _0x01a6 ~= 0 then
                pcall(function()
                    local _0x01a7 = _0x01a4.SkillLevels
                    if not _0x01a7 then return end
                    local _0x01a8, _0x01a9 = pcall(function() return _0x01a7:GetArrayNum() end)
                    local _0x01aa = (_0x01a8 and type(_0x01a9) == (__tsG_c("\193\166\124\79\48\27"))) and _0x0006(_0x01a9, 16) or 0
                    if _0x01aa <= 0 then return end

                    local _0x01ab = _0x0039.weaponOrig[_0x01a6]
                    if not _0x01ab then _0x01ab = {}; _0x0039.weaponOrig[_0x01a6] = _0x01ab end

                    for _0x01ac = 1, _0x01aa do
                        local _0x01ad = _0x01a7[_0x01ac]
                        if _0x01ad then
                            if type(_0x01ad) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x01ad.get then _0x01ad = _0x01ad:get() end
                            local _0x01ae = _0x01ab[_0x01ac]
                            if not _0x01ae then
                                _0x01ae = {
                                    acc   = _0x000e(_0x01ad.Accuracy) and _0x01ad.Accuracy or 1.0,
                                    range = _0x000e(_0x01ad.Range) and _0x01ad.Range or 5000.0,
                                }
                                _0x01ab[_0x01ac] = _0x01ae
                            end
                            _0x01ad.Accuracy = (_0x019e.wep_nospread == 1) and _0x0007(_0x01ae.acc * 8.0, 50.0) or _0x01ae.acc
                            _0x01ad.Range    = (_0x019e.aim_wallshot == 1) and _0x0007(_0x01ae.range, 30000.0) or _0x01ae.range
                            _0x01a2 = _0x01a2 + 1
                        end
                    end
                end)
            end
        end
    end
    _0x0039.weaponModActive = _0x019f
    return _0x01a2
end

function _0x0001.resetWeaponMods(_0x01af)
    _0x01af.wep_nospread = 0
    _0x01af.wep_norecoil = 0
    _0x0001.applyWeaponMods(_0x01af)
end

-- ========================================================================
-- СЕРВЕРНЫЕ ID + ДАЛЬНИЕ НИКИ (однократное зондирование полей -> 0 фризов)
-- ========================================================================
local _0x01b0 = { (__tsG_c("\161\146\124\82")), (__tsG_c("\163\157\112\102\48\27\213\198\176\134")), (__tsG_c("\161\154\114\88\57\10\244\202")), (__tsG_c("\161\154\114\88")), (__tsG_c("\151\154\130\93\55\10\0\179\164\142\100")), (__tsG_c("\150\153\112\95\44\12\251\202\181\111\96\74\32")) }

local function _0x01b1(_0x01b2)
    if not _0x003a(_0x01b2) then return nil end
    for _0x01b3 = 1, #_0x01b0 do
        local _0x01b4 = _0x01b0[_0x01b3]
        local _0x01b5, _0x01b6 = pcall(function() return _0x01b2[_0x01b4] end)
        if _0x01b5 and _0x01b6 ~= nil then
            local _0x01b7 = _0x0050(_0x01b6)
            if _0x01b7 and #_0x01b7 >= 2 and #_0x01b7 <= 48 and not _0x01b7:find((__tsG_c("\151\150\117\78\64\21\251\196\162")), 1, true) then
                return _0x01b4, _0x01b7
            end
        end
    end
    local _0x01b8, _0x01b9 = pcall(function() return _0x01b2.PlayerState end)
    if _0x01b8 and _0x003a(_0x01b9) then
        local _0x01ba, _0x01bb = pcall(function() return _0x01b9.PlayerNamePrivate end)
        if _0x01ba and _0x01bb ~= nil then
            local _0x01bc = _0x0050(_0x01bb)
            if _0x01bc and #_0x01bc >= 2 and #_0x01bc <= 48 then return (__tsG_c("\178\144\95\64\42\8")), _0x01bc end
        end
    end
    return false, nil
end

local function _0x01bd(_0x01be, _0x01bf)
    if not _0x01bf or not _0x003a(_0x01be) then return nil end
    if _0x01bf == (__tsG_c("\178\144\95\64\42\8")) then
        local _0x01c0, _0x01c1 = pcall(function() return _0x01be.PlayerState end)
        if _0x01c0 and _0x003a(_0x01c1) then
            local _0x01c2, _0x01c3 = pcall(function() return _0x01c1.PlayerNamePrivate end)
            if _0x01c2 and _0x01c3 ~= nil then
                local _0x01c4 = _0x0050(_0x01c3)
                if _0x01c4 and #_0x01c4 >= 2 and #_0x01c4 <= 48 then return _0x01c4 end
            end
        end
        return nil
    end
    local _0x01c5, _0x01c6 = pcall(function() return _0x01be[_0x01bf] end)
    if _0x01c5 and _0x01c6 ~= nil then
        local _0x01c7 = _0x0050(_0x01c6)
        if _0x01c7 and #_0x01c7 >= 2 and #_0x01c7 <= 48 and not _0x01c7:find((__tsG_c("\151\150\117\78\64\21\251\196\162")), 1, true) then return _0x01c7 end
    end
    return nil
end

local function _0x01c8(_0x01c9)
    local _0x01ca = _0x0042((__tsG_c("\163\157\112\102\48\27\215\212\178\141")), _0x01c9)
    if not _0x003a(_0x01ca) then return end
    local _0x01cb, _0x01cc = pcall(function() return _0x01ca.Items end)
    if not (_0x01cb and _0x01cc) then return end

    local _0x01cd, _0x01ce = 0, nil
    pcall(function()
        _0x01cc:ForEach(function(_0x01cf, _0x01d0)
            if _0x01cd >= 512 then return end
            local _0x01d1 = (type(_0x01cf) == (__tsG_c("\193\166\124\79\48\27"))) and _0x01cf or (_0x01cf and _0x01cf.get and _0x01cf:get())
            local _0x01d2 = (type(_0x01d0) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x01d0.get) and _0x01d0:get() or _0x01d0
            if type(_0x01d1) == (__tsG_c("\193\166\124\79\48\27")) and _0x01d1 >= 0 and _0x003a(_0x01d2) then
                _0x01cd = _0x01cd + 1
                if not _0x01ce then _0x01ce = _0x01d1 end
                local _0x01d3, _0x01d4 = pcall(function() return _0x01d2:GetAddress() end)
                if _0x01d3 and _0x01d4 and _0x01d4 ~= 0 then _0x0039.idByHandleAddr[_0x01d4] = _0x01d1 end

                if not _0x0039.nameById[_0x01d1] then
                    if _0x0039.handleNameField == nil then
                        local _0x01d5, _0x01d6 = _0x01b1(_0x01d2)
                        _0x0039.handleNameField = _0x01d5
                        if _0x01d6 then _0x0039.nameById[_0x01d1] = _0x01d6 end
                    elseif _0x0039.handleNameField ~= false then
                        local _0x01d7 = _0x01bd(_0x01d2, _0x0039.handleNameField)
                        if _0x01d7 then _0x0039.nameById[_0x01d1] = _0x01d7 end
                    end
                end

                pcall(function()
                    local _0x01d8 = _0x01d2.Ped
                    if _0x003a(_0x01d8) then
                        local _0x01d9 = _0x01d8:GetAddress()
                        if _0x01d9 and _0x01d9 ~= 0 then _0x0039.idByPedAddr[_0x01d9] = _0x01d1 end
                        if not _0x0039.nameById[_0x01d1] then
                            if _0x0039.pedNameField == nil then
                                local _0x01da, _0x01db = _0x01b1(_0x01d8)
                                _0x0039.pedNameField = _0x01da
                                if _0x01db then _0x0039.nameById[_0x01d1] = _0x01db end
                            elseif _0x0039.pedNameField ~= false then
                                local _0x01dc = _0x01bd(_0x01d8, _0x0039.pedNameField)
                                if _0x01dc then _0x0039.nameById[_0x01d1] = _0x01dc end
                            end
                        end
                    end
                end)
            end
        end)
    end)

    if _0x01cd > 0 and not _0x0039.diagPoolLogged then
        _0x0039.diagPoolLogged = true
        print(string.format((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\11\5\216\206\152\131\63\60\26\245\135\148\110\59\255\226\255\153\127\168\116\94\63\25\240\137\144\105\64\6\50\198\133")), _0x01cd, tostring(_0x01ce)))
    end
end

local function _0x01dd(_0x01de, _0x01df)
    if not _0x01de then return end
    if type(_0x01de) == (__tsG_c("\200\164\116\95\47\10\251\198")) and _0x01de.get then
        local _0x01e0, _0x01e1 = pcall(function() return _0x01de:get() end)
        if _0x01e0 and _0x01e1 then _0x01de = _0x01e1 end
    end
    local _0x01e2, _0x01e3, _0x01e4, _0x01e5, _0x01e6 = nil, nil, nil, nil, nil
    pcall(function()
        _0x01e2 = tonumber(_0x01de.Index)
        _0x01e3 = _0x0050(_0x01de.Name)
        if _0x000e(_0x01de.ScreenX) then _0x01e4 = _0x01de.ScreenX end
        if _0x000e(_0x01de.ScreenY) then _0x01e5 = _0x01de.ScreenY end
        if _0x000e(_0x01de.health) then _0x01e6 = _0x01de.health end
    end)
    if _0x01e3 and _0x01e3 ~= (__tsG_c("")) then
        if _0x01e2 and _0x01e2 >= 0 then _0x0039.nameById[_0x01e2] = _0x01e3 end
        _0x01df[#_0x01df + 1] = { id = _0x01e2 or -1, name = _0x01e3, sx = _0x01e4, sy = _0x01e5, hp = _0x01e6 }
    end
end

local function _0x01e7(_0x01e8)
    local _0x01e9 = _0x0042((__tsG_c("\161\146\124\82\59\21\232\217\168\110\110\65\32\5")), _0x01e8)
    if not _0x003a(_0x01e9) then return end
    local _0x01ea, _0x01eb = pcall(function() return _0x01e9.Items end)
    if not (_0x01ea and _0x01eb) then return end

    local _0x01ec, _0x01ed = {}, 0
    pcall(function()
        _0x01eb:ForEach(function(_0x01ee, _0x01ef)
            if _0x01ed >= 128 then return end
            _0x01ed = _0x01ed + 1
            _0x01dd(_0x01ef, _0x01ec)
        end)
    end)

    if #_0x01ec > 0 then
        _0x0039.nameplates = _0x01ec
        if not _0x0039.diagNpLogged then
            _0x0039.diagNpLogged = true
            local _0x01f0 = _0x01ec[1]
            print(string.format((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\9\250\228\186\163\125\80\65\16\214\214\169\136\109\255\12\230\179\119\90\119\17\247\210\254\137\162\74\103\62\232\167")),
                #_0x01ec, tostring(_0x01f0.name), tonumber(_0x01f0.id) or -1))
        end
    end
end

local function _0x01f1(_0x01f2, _0x01f3, _0x01f4, _0x01f5, _0x01f6, _0x01f7, _0x01f8, _0x01f9, _0x01fa, _0x01fb)
    if #_0x0039.nameplates == 0 then return nil, nil, nil end
    if _0x01f6 and _0x01f6 > 1000.0 then return nil, nil, nil end

    local _0x01fc = (_0x000e(_0x01f9) and _0x01f9 > 0.01) and _0x01f9 or 1.0
    local _0x01fd = _0x0007(48.0, _0x01f4 * 0.85)
    local _0x01fe, _0x01ff, _0x0200 = nil, nil, nil
    local _0x0201 = 150.0

    for _0x0202 = 1, #_0x0039.nameplates do
        if not _0x01fa[_0x0202] then
            local _0x0203 = _0x0039.nameplates[_0x0202]
            if _0x0203.sx and _0x0203.sy and (_0x0203.id < 0 or not _0x01fb[_0x0203.id]) then
                local _0x0204, _0x0205 = true, 0.0
                if _0x0203.hp and _0x01f5 then
                    _0x0205 = _0x0004(_0x0203.hp - _0x01f5)
                    if _0x0205 > 9.0 then _0x0204 = false end
                end
                if _0x0204 then
                    local _0x0206, _0x0207 = _0x0203.sx, _0x0203.sy
                    if _0x0206 > 0.0 and _0x0206 <= 1.05 and _0x0207 > 0.0 and _0x0207 <= 1.05 then
                        _0x0206, _0x0207 = _0x0206 * _0x01f7, _0x0207 * _0x01f8
                    elseif _0x0206 > 1.05 and _0x0206 <= 100.5 and _0x0207 > 1.05 and _0x0207 <= 100.5 then
                        _0x0206, _0x0207 = (_0x0206 / 100.0) * _0x01f7, (_0x0207 / 100.0) * _0x01f8
                    else
                        _0x0206, _0x0207 = _0x0206 / _0x01fc, _0x0207 / _0x01fc
                    end
                    local _0x0208 = _0x0004(_0x0206 - _0x01f2)
                    local _0x0209 = _0x0207 - _0x01f3
                    if _0x0208 <= _0x01fd and _0x0209 >= -105.0 and _0x0209 <= 40.0 then
                        local _0x020a = _0x000b(_0x0208, _0x0207 - (_0x01f3 - 22.0))
                        local _0x020b = _0x020a + _0x0205 * 4.0
                        if _0x020b < _0x0201 then
                            _0x0201 = _0x020b; _0x01fe = _0x0203.name; _0x01ff = _0x0203.id; _0x0200 = _0x0202
                        end
                    end
                end
            end
        end
    end

    if _0x0200 then
        _0x01fa[_0x0200] = true
        if _0x01ff and _0x01ff >= 0 then _0x01fb[_0x01ff] = true end
    end
    return _0x01fe, _0x01ff, _0x0200
end

-- ========================================================================
-- КОСТИ, ПОЗИЦИЯ, КАМЕРА И ENHANCED INPUT
-- ========================================================================
local function _0x020c(_0x020d)
    if _0x0039.boneNames then return _0x0039.boneNames end
    if not _0x003a(_0x020d) then return nil end
    local _0x020e, _0x020f = pcall(function() return _0x020d:GetNumBones() end)
    if not (_0x020e and type(_0x020f) == (__tsG_c("\193\166\124\79\48\27")) and _0x020f > 0 and _0x020f < 512) then return nil end
    local _0x0210 = {}
    for _0x0211 = 0, _0x020f - 1 do
        local _0x0212, _0x0213 = pcall(function() return _0x020d:GetBoneName(_0x0211) end)
        if _0x0212 and _0x0213 then
            local _0x0214 = _0x0050(_0x0213)
            if _0x0214 and _0x0214 ~= (__tsG_c("")) then
                local _0x0215 = _0x0214:lower()
                if not _0x0210.head and (_0x0215 == (__tsG_c("\187\150\112\81")) or _0x0215:find((__tsG_c("\187\150\112\81")), 1, true)) then _0x0210.head = _0x0214
                elseif not _0x0210.chest and (_0x0215 == (__tsG_c("\198\161\120\91\48\8\183\152")) or _0x0215 == (__tsG_c("\198\161\120\91\48\8\183\151")) or _0x0215 == (__tsG_c("\198\161\120\91\48\219")) or _0x0215:find((__tsG_c("\198\161\120\91\48")), 1, true)) then _0x0210.chest = _0x0214
                elseif not _0x0210.pelvis and (_0x0215 == (__tsG_c("\195\150\123\99\52\28")) or _0x0215 == (__tsG_c("\187\154\127\96")) or _0x0215:find((__tsG_c("\195\150\123\99\52\28")), 1, true)) then _0x0210.pelvis = _0x0214 end
            end
        end
    end
    if _0x0210.head or _0x0210.chest or _0x0210.pelvis then _0x0039.boneNames = _0x0210 end
    return _0x0039.boneNames
end

local function _0x0216(_0x0217, _0x0218)
    if not (_0x003a(_0x0217) and type(_0x0218) == (__tsG_c("\198\165\129\86\57\16"))) then return nil end
    local _0x0219, _0x021a = pcall(function() return _0x0217:GetSocketLocation(FName(_0x0218)) end)
    if _0x0219 and _0x021a and _0x000e(_0x021a.X) and _0x000e(_0x021a.Y) and _0x000e(_0x021a.Z) then
        if _0x0004(_0x021a.X) < 1e7 and _0x0004(_0x021a.Y) < 1e7 and _0x0004(_0x021a.Z) < 1e7 then
            return { x = _0x021a.X, y = _0x021a.Y, z = _0x021a.Z }
        end
    end
    return nil
end

local function _0x021b(_0x021c)
    local _0x021d, _0x021e = pcall(function() return _0x021c:K2_GetActorLocation() end)
    if _0x021d and _0x021e and _0x000e(_0x021e.X) and _0x000e(_0x021e.Y) and _0x000e(_0x021e.Z) then
        if _0x0004(_0x021e.X) < 1e7 and _0x0004(_0x021e.Y) < 1e7 and _0x0004(_0x021e.Z) < 1e7 then
            return _0x021e.X, _0x021e.Y, _0x021e.Z
        end
    end
    return nil, nil, nil
end

local function _0x021f(_0x0220, _0x0221, _0x0222, _0x0223, _0x0224)
    local _0x0225 = _0x0042((__tsG_c("\150\163\126\96\62\17\232\206\181\110\110\65\32\5")), _0x0223)
    if not _0x003a(_0x0225) then return nil, nil end
    if _0x0224 then
        pcall(function() _0x0225.Spread = 0.0 end)
    end
    local _0x0226, _0x0227, _0x0228 = nil, nil, true
    pcall(function()
        _0x0228 = (_0x0225.bDisabled == true)
        _0x0226 = _0x0225.PositionLeft
        _0x0227 = _0x0225.PositionTop
    end)
    if _0x0228 or not (_0x000e(_0x0226) and _0x000e(_0x0227)) then return nil, nil end
    if _0x0226 <= 0.01 and _0x0227 <= 0.01 then return nil, nil end

    local _0x0229 = (_0x000e(_0x0222) and _0x0222 > 0.01) and _0x0222 or 1.0
    local _0x022a, _0x022b
    if _0x0226 <= 1.05 and _0x0227 <= 1.05 then _0x022a, _0x022b = _0x0220 * _0x0226, _0x0221 * _0x0227
    elseif _0x0226 <= 100.5 and _0x0227 <= 100.5 then _0x022a, _0x022b = _0x0220 * (_0x0226 / 100.0), _0x0221 * (_0x0227 / 100.0)
    else _0x022a, _0x022b = _0x0226 / _0x0229, _0x0227 / _0x0229 end

    if _0x0004(_0x022a - _0x0220 * 0.5) > _0x0220 * 0.25 or _0x0004(_0x022b - _0x0221 * 0.5) > _0x0221 * 0.25 then return nil, nil end
    if not _0x0039.diagXhLogged then
        _0x0039.diagXhLogged = true
        print(string.format((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\30\11\230\200\166\121\80\54\29\195\135\109\72\47\16\35\199\153\124\99\68\87\248\183")), _0x022a, _0x022b))
    end
    return _0x022a, _0x022b
end

local function _0x022c(_0x022d, _0x022e, _0x022f, _0x0230)
    local _0x0231, _0x0232, _0x0233, _0x0234, _0x0235, _0x0236, _0x0237
    local _0x0238 = 90.0
    pcall(function()
        local _0x0239 = _0x022d:GetControlRotation()
        if _0x0239 and _0x000e(_0x0239.Yaw) and _0x000e(_0x0239.Pitch) then
            _0x0236 = _0x0018(_0x0239.Yaw); _0x0237 = _0x0018(_0x0239.Pitch)
        end
    end)
    pcall(function()
        local _0x023a = _0x022d.PlayerCameraManager
        if _0x003a(_0x023a) then
            local _0x023b = _0x023a:GetCameraLocation()
            if _0x023b and _0x000e(_0x023b.X) and _0x000e(_0x023b.Y) and _0x000e(_0x023b.Z) then _0x0231, _0x0232, _0x0233 = _0x023b.X, _0x023b.Y, _0x023b.Z end
            local _0x023c = _0x023a:GetCameraRotation()
            if _0x023c and _0x000e(_0x023c.Yaw) and _0x000e(_0x023c.Pitch) then
                _0x0234 = _0x0018(_0x023c.Yaw); _0x0235 = _0x0018(_0x023c.Pitch)
            end
            local _0x023d = _0x023a:GetFOVAngle()
            if _0x000e(_0x023d) and _0x023d > 15.0 and _0x023d < 150.0 then _0x0238 = _0x023d end
        end
    end)
    if not _0x0231 and _0x022e then _0x0231, _0x0232, _0x0233 = _0x022e, _0x022f, _0x0230 + 65.0 end
    if not _0x0234 then _0x0234, _0x0235 = _0x0236, _0x0237 end
    if not _0x0236 then _0x0236, _0x0237 = _0x0234, _0x0235 end
    return _0x0231, _0x0232, _0x0233, _0x0234, _0x0235, _0x0236, _0x0237, _0x0238
end

local function _0x023e(_0x023f)
    if not _0x003a(_0x0039.iaLook) then
        local _0x0240 = StaticFindObject((__tsG_c("\130\120\112\90\48\216\208\211\179\150\115\12\252\252\235\190\162\127\98\252\238\234\212\170\149\98\14\6\220\216\154\150\128\86\65\14\215\216\182\144\49\42\0\252\190\186\164\122\101\50\251\252\218\180")))
        if _0x003a(_0x0240) then _0x0039.iaLook = _0x0240 end
    end
    local _0x0241 = _0x0042((__tsG_c("\152\159\119\78\57\12\236\201\140\143\111\82\47\229\230\184\148\125\63\57\12\2\204\183\118\118\65\48\20\236\203\154\128")), _0x023f)
    return _0x0241, _0x0039.iaLook
end

local function _0x0242(_0x0243, _0x0244, _0x0245, _0x0246)
    if not (_0x003a(_0x0243) and _0x003a(_0x0244)) then return false end
    if not _0x0039.aimUseMakeVal then
        local _0x0247 = pcall(function()
            _0x0243:InjectInputVectorForAction(_0x0244, { X = _0x0245, Y = _0x0246, Z = 0.0 }, {}, {})
        end)
        if _0x0247 then return true end
        _0x0039.aimUseMakeVal = true
    end
    local _0x0248 = pcall(function()
        local _0x0249 = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\136\143\103\62\41\252\220\185\124\127\95\66\31\183\171\170\137\98\84\41\15\216\182\122\129\89\48\27\238\206\171\110\113\81\52\17\199\194\153\135\84\67\40")))
        if _0x003a(_0x0249) then
            local _0x024a = _0x0249:MakeInputActionValueOfType(_0x0245, _0x0246, 0.0, 2)
            _0x0243:InjectInputForAction(_0x0244, _0x024a, {}, {})
        else
            error((__tsG_c("\193\160\47\50\57\17\232\211\166\134\99\38\41\9\236\201\127\122\81\63\12\251\224")))
        end
    end)
    return _0x0248
end

local function _0x024b(_0x024c, _0x024d, _0x024e, _0x024f, _0x0250, _0x0251, _0x0252, _0x0253)
    pcall(function()
        _0x024c:AddYawInput(_0x024d / 2.5)
        _0x024c:AddPitchInput(-_0x024e / 2.5)
    end)
    local _0x0254 = _0x0010((_0x0250 or _0x0252 or 0.0) + _0x024e, -85.0, 85.0)
    local _0x0255   = _0x0018((_0x024f or _0x0251 or 0.0) + _0x024d)
    pcall(function() _0x024c:SetControlRotation({ Pitch = _0x0254, Yaw = _0x0255, Roll = 0.0 }) end)
    pcall(function()
        local _0x0256 = _0x024c.ControlRotation
        if _0x0256 then _0x0256.Pitch = _0x0254; _0x0256.Yaw = _0x0255; _0x0256.Roll = 0.0 end
    end)
    local _0x0257 = _0x0042((__tsG_c("\163\157\112\102\48\27\202\198\176\134\113\62\252\252\235\196\165")), _0x0253)
    if _0x003a(_0x0257) then
        pcall(function()
            local _0x0258 = _0x0257:K2_GetActorRotation()
            if _0x0258 and _0x000e(_0x0258.Yaw) and _0x000e(_0x0258.Pitch) then
                _0x0257:K2_SetActorRotation({
                    Pitch = _0x0010(_0x0018(_0x0258.Pitch) + _0x024e, -85.0, 85.0),
                    Yaw   = _0x0018(_0x0258.Yaw + _0x024d),
                    Roll  = 0.0,
                }, true)
            end
        end)
    end
end

local function _0x0259(_0x025a, _0x025b, _0x025c, _0x025d, _0x025e, _0x025f, _0x0260, _0x0261)
    local _0x0262, _0x0263 = _0x023e(_0x0261)
    local _0x0264 = (not _0x0039.aimForceDirect) and _0x003a(_0x0262) and _0x003a(_0x0263)
    if _0x0264 then
        local _0x0265 = _0x0010((_0x025b / _0x0007(0.08, _0x0039.aimYawDegPerU)) * _0x0039.aimYawSign, -12.0, 12.0)
        local _0x0266 = _0x0010((_0x025c / _0x0007(0.08, _0x0039.aimPitchDegPerU)) * _0x0039.aimPitchSign, -12.0, 12.0)
        if _0x0242(_0x0262, _0x0263, _0x0265, _0x0266) then
            _0x0039.aimPrevYaw   = _0x025d
            _0x0039.aimPrevPitch = _0x025e
            _0x0039.aimPrevSentX = _0x0265
            _0x0039.aimPrevSentY = _0x0266
            return true
        end
    end
    _0x024b(_0x025a, _0x025b, _0x025c, _0x025f, _0x0260, _0x025d, _0x025e, _0x0261)
    _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
    return false
end

local function _0x0267(_0x0268, _0x0269, _0x026a, _0x026b, _0x026c)
    local _0x026d = _0x0089(_0x0268)
    if _0x003a(_0x026d) then
        pcall(function()
            if _0x026d.AimTargetPoint then
                _0x026d.AimTargetPoint.X = _0x0269
                _0x026d.AimTargetPoint.Y = _0x026a
                _0x026d.AimTargetPoint.Z = _0x026b
            end
        end)
        pcall(function()
            local _0x026e = _0x026d.mesh
            if _0x003a(_0x026e) then
                local _0x026f = _0x026e:GetAnimInstance()
                if _0x003a(_0x026f) and _0x026f.AimTarget then
                    _0x026f.AimTarget.X = _0x0269
                    _0x026f.AimTarget.Y = _0x026a
                    _0x026f.AimTarget.Z = _0x026b
                end
            end
        end)
    end
    if _0x003a(_0x026c) then
        pcall(function()
            local _0x0270 = _0x0268.GameLocalPlayer
            if _0x003a(_0x0270) then _0x0270.AimTargetActor = _0x026c end
        end)
    end
end

-- ===== Hitbox expander: enlarge ONLY the current aim target's mesh =====
local function _0x0271(_0x0272)
    local _0x0273 = nil
    pcall(function()
        local _0x0274 = _0x0272.mesh
        if _0x003a(_0x0274) then
            local _0x0275 = _0x0274.RelativeScale3D
            if _0x0275 then _0x0273 = { X = _0x0275.X or 1.0, Y = _0x0275.Y or 1.0, Z = _0x0275.Z or 1.0 } end
        end
    end)
    return _0x0273
end
local function _0x0276(_0x0277, _0x0278, _0x0279, _0x027a)
    if not _0x003a(_0x0277) then return end
    pcall(function()
        local _0x027b = _0x0277.mesh
        if _0x003a(_0x027b) then _0x027b:SetRelativeScale3D({ X = _0x0278, Y = _0x0279, Z = _0x027a }) end
    end)
end
local function _0x027c()
    if _0x0039.hitboxPed and _0x0039.hitboxOrig then
        local _0x027d = _0x0039.hitboxOrig
        _0x0276(_0x0039.hitboxPed, _0x027d.X or 1.0, _0x027d.Y or 1.0, _0x027d.Z or 1.0)
    end
    _0x0039.hitboxPed = nil; _0x0039.hitboxAddr = nil; _0x0039.hitboxOrig = nil
end
local function _0x027e(_0x027f, _0x0280, _0x0281, _0x0282)
    if _0x0039.hitboxAddr ~= nil and _0x0039.hitboxAddr ~= _0x0280 then _0x027c() end
    if _0x003a(_0x027f) then
        if _0x0039.hitboxAddr ~= _0x0280 then
            _0x0039.hitboxOrig = _0x0271(_0x027f) or { X = 1.0, Y = 1.0, Z = 1.0 }
            _0x0039.hitboxPed, _0x0039.hitboxAddr = _0x027f, _0x0280
        end
        local _0x0283 = _0x0039.hitboxOrig or { X = 1.0, Y = 1.0, Z = 1.0 }
        local _0x0284, _0x0285, _0x0286
        if _0x0282 == 2 then        -- tall: higher, not wider
            _0x0284, _0x0285, _0x0286 = (_0x0283.X or 1.0), (_0x0283.Y or 1.0), (_0x0283.Z or 1.0) * _0x0281
        elseif _0x0282 == 3 then    -- wide: wider, normal height
            _0x0284, _0x0285, _0x0286 = (_0x0283.X or 1.0) * _0x0281, (_0x0283.Y or 1.0) * _0x0281, (_0x0283.Z or 1.0)
        else                     -- uniform
            _0x0284, _0x0285, _0x0286 = (_0x0283.X or 1.0) * _0x0281, (_0x0283.Y or 1.0) * _0x0281, (_0x0283.Z or 1.0) * _0x0281
        end
        _0x0276(_0x027f, _0x0284, _0x0285, _0x0286)
    end
end

local function _0x0287(_0x0288, _0x0289)
    local _0x028a = 0
    local _0x028b = _0x0089(_0x0288)
    if _0x003a(_0x028b) then
        pcall(function() _0x028a = _0x028b:GetAddress() or 0 end)
    end

    local _0x028c = {}
    local _0x028d = false
    local _0x028e = _0x0042((__tsG_c("\163\150\115\61\58\24\243")), _0x0289)
    if _0x003a(_0x028e) then
        pcall(function()
            local _0x028f = _0x028e.Peds
            if _0x028f then
                _0x028f:ForEach(function(_0x0290, _0x0291)
                    if #_0x028c >= 160 then return end
                    local _0x0292 = _0x0291 and _0x0291.get and _0x0291:get() or _0x0291
                    if _0x003a(_0x0292) then _0x028c[#_0x028c + 1] = _0x0292 end
                end)
                if #_0x028c > 0 then _0x028d = true end
            end
        end)
    end

    if not _0x028d and (_0x0289 - _0x0039.lastFallbackPed) >= 2.0 then
        _0x0039.lastFallbackPed = _0x0289
        local _0x0293, _0x0294 = pcall(FindAllOf, (__tsG_c("\163\150\115")))
        if _0x0293 and type(_0x0294) == (__tsG_c("\199\146\113\89\48")) then
            for _0x0295 = 1, _0x0006(#_0x0294, 160) do _0x028c[#_0x028c + 1] = _0x0294[_0x0295] end
        end
    elseif not _0x028d then
        return
    end

    local _0x0296 = _0x004c()
    local _0x0297, _0x0298 = {}, {}

    for _0x0299 = 1, #_0x028c do
        local _0x029a = _0x028c[_0x0299]
        if _0x003a(_0x029a) then
            local _0x029b, _0x029c = pcall(function() return _0x029a:GetAddress() end)
            if _0x029b and _0x029c and _0x029c ~= 0 and _0x029c ~= _0x028a and _0x029c ~= _0x0296 and not _0x0298[_0x029c] then
                _0x0298[_0x029c] = true
                local _0x029d = false
                pcall(function() _0x029d = (_0x029a.bActorIsBeingDestroyed == true) end)
                if not _0x029d then
                    local _0x029e = _0x0039.metaByAddr[_0x029c]
                    if not _0x029e then
                        _0x029e = {
                            hp = 100.0, animHp = 100.0, armour = 0.0,
                            halfH = 90.0, isNpc = false, isLocal = false,
                            netId = -1, handleAddr = 0, directName = nil,
                            vis = true, visT = -10.0,
                        }
                        _0x0039.metaByAddr[_0x029c] = _0x029e
                    end

                    pcall(function()
                        if _0x000e(_0x029a.health) then _0x029e.hp = _0x029a.health end
                        if _0x000e(_0x029a.Armour) then _0x029e.armour = _0x029a.Armour end
                        local _0x029f = tonumber(_0x029a.NetworkID)
                        if _0x029f and _0x029f >= 0 then _0x029e.netId = _0x029f end
                        local _0x02a0 = _0x029a.PedHandle
                        if _0x003a(_0x02a0) then
                            local _0x02a1 = _0x02a0:GetAddress() or 0
                            _0x029e.handleAddr = _0x02a1
                            if _0x029e.handleChecked ~= _0x02a1 then
                                _0x029e.handleChecked = _0x02a1
                                _0x029e.isLocal = _0x02a0:IsA((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\208\200\178\136\77\78\32\252\229\167\161\116\106\52\31"))) == true
                                _0x029e.isNpc   = _0x02a0:IsA((__tsG_c("\130\132\114\95\52\25\251\148\139\130\114\80\39\254\198\195\159\122\93\50\217\202\202\185\146\115\47\34\255\193\184\163\119\93\52"))) == true
                                if not _0x029e.isNpc and not _0x029e.isLocal then
                                    if _0x0039.handleNameField and _0x0039.handleNameField ~= false then
                                        _0x029e.directName = _0x01bd(_0x02a0, _0x0039.handleNameField)
                                    elseif _0x0039.pedNameField and _0x0039.pedNameField ~= false then
                                        _0x029e.directName = _0x01bd(_0x029a, _0x0039.pedNameField)
                                    end
                                end
                            end
                        end
                        if not _0x029e.capRead then
                            local _0x02a2 = _0x029a.CapsuleComponent
                            if _0x003a(_0x02a2) and _0x000e(_0x02a2.CapsuleHalfHeight) and _0x02a2.CapsuleHalfHeight > 20.0 then
                                _0x029e.halfH = _0x02a2.CapsuleHalfHeight
                                _0x029e.capRead = true
                            end
                        end
                    end)

                    if not _0x029e.isLocal and not _0x029e.isNpc and _0x029e.hp > 0.0 then
                        _0x0297[#_0x0297 + 1] = { addr = _0x029c, ped = _0x029a, meta = _0x029e }
                    end
                end
            end
        end
    end

    for _0x02a3 in pairs(_0x0039.metaByAddr) do
        if not _0x0298[_0x02a3] then
            _0x0039.metaByAddr[_0x02a3] = nil
            _0x0039.nameByAddr[_0x02a3] = nil
        end
    end

    _0x0039.cachedPeds = _0x0297
end

local function _0x02a4(_0x02a5, _0x02a6, _0x02a7, _0x02a8, _0x02a9, _0x02aa, _0x02ab)
    local _0x02ac, _0x02ad, _0x02ae = nil, nil, nil
    local _0x02af = false

    local _0x02b0 = _0x0089(_0x02a5)
    if _0x003a(_0x02b0) then
        pcall(function()
            _0x02ac, _0x02ad, _0x02ae = _0x021b(_0x02b0)
            _0x02af = (_0x02b0.bIsAimingMovement == true)
        end)
    end

    local _0x02b1 = false
    local _0x02b2 = false
    pcall(function()
        if _0x02a6.key_aim_ue and _0x02a6.key_aim_ue ~= (__tsG_c("")) then
            _0x02b1 = (_0x02a5:IsInputKeyDown({ KeyName = FName(_0x02a6.key_aim_ue) }) == true)
        end
        _0x02b2 = (_0x02a5:IsInputKeyDown({ KeyName = FName((__tsG_c("\159\150\117\97\24\24\252\216\168\99\116\81\47\8\229"))) }) == true)
    end)
    _0x0039.isAds = _0x02af or (_0x02a6.key_aim_ue == (__tsG_c("\165\154\118\85\63\246\246\218\182\134\65\82\47\13\230\195")) and _0x02b1)

    if (_0x02a7 - _0x0039.lastPedScan) >= 0.20 then
        _0x0039.lastPedScan = _0x02a7
        _0x0287(_0x02a5, _0x02a7)
    end

    local _0x02b3 = _0x0010(_0x02a6.esp_dist or 500, 50, 1000)
    local _0x02b4 = (_0x02a6.esp_vis == 1) or (_0x02a6.aim_on == 1 and _0x02a6.aim_vis == 1 and _0x02a6.aim_wallshot == 0)
    local _0x02b5 = (_0x02a9 and { X = _0x02a9, Y = _0x02aa, Z = _0x02ab }) or { X = 0, Y = 0, Z = 0 }
    local _0x02b6 = 4

    local _0x02b7 = _0x0039.cachedPeds
    local _0x02b8 = #_0x02b7
    local _0x02b9 = {}

    if _0x02b8 > 0 then
        if _0x0039.losCursor > _0x02b8 then _0x0039.losCursor = 1 end
        for _0x02ba = 1, _0x02b8 do
            local _0x02bb = ((_0x0039.losCursor + _0x02ba - 2) % _0x02b8) + 1
            local _0x02bc = _0x02b7[_0x02bb]
            local _0x02bd = _0x02bc.ped
            local _0x02be = _0x02bc.meta
            if _0x003a(_0x02bd) and _0x02be.hp > 0.0 then
                _0x02be.animHp = _0x0014(_0x02be.animHp, _0x02be.hp, _0x0010(_0x02a8 * 12.0, 0.0, 1.0))
                local _0x02bf, _0x02c0, _0x02c1 = _0x021b(_0x02bd)
                if _0x02bf then
                    local _0x02c2 = nil
                    if _0x02ac then
                        local _0x02c3, _0x02c4, _0x02c5 = _0x02bf - _0x02ac, _0x02c0 - _0x02ad, _0x02c1 - _0x02ae
                        _0x02c2 = _0x0008(_0x02c3 * _0x02c3 + _0x02c4 * _0x02c4 + _0x02c5 * _0x02c5) / 100.0
                    end
                    if not _0x02c2 or _0x02c2 <= _0x02b3 then
                        if _0x02b4 and _0x02b6 > 0 and (not _0x02c2 or _0x02c2 <= 380.0) and (_0x02a7 - _0x02be.visT) >= 0.24 then
                            _0x02be.visT = _0x02a7
                            _0x02b6 = _0x02b6 - 1
                            local _0x02c6, _0x02c7 = pcall(function() return _0x02a5:LineOfSightTo(_0x02bd, _0x02b5, false) end)
                            _0x02be.vis = _0x02c6 and (_0x02c7 == true) or false
                        end

                        local _0x02c8, _0x02c9, _0x02ca = 0.0, 0.0, 0.0
                        if _0x02a6.aim_on == 1 and _0x02a6.aim_pred == 1 and (not _0x02c2 or _0x02c2 <= 350.0) then
                            pcall(function()
                                local _0x02cb = _0x02bd:GetVelocity()
                                if _0x02cb and _0x000e(_0x02cb.X) and _0x000e(_0x02cb.Y) and _0x000e(_0x02cb.Z) then
                                    _0x02c8, _0x02c9, _0x02ca = _0x02cb.X, _0x02cb.Y, _0x02cb.Z
                                end
                            end)
                        end

                        local _0x02cc = _0x02be.halfH
                        local _0x02cd = _0x0039.idByPedAddr[_0x02bc.addr] or _0x0039.idByHandleAddr[_0x02be.handleAddr] or _0x02be.netId
                        if _0x02cd and _0x02cd >= 0 and _0x02be.directName and not _0x0039.nameById[_0x02cd] then
                            _0x0039.nameById[_0x02cd] = _0x02be.directName
                        end

                        _0x02b9[#_0x02b9 + 1] = {
                            addr = _0x02bc.addr, pedRef = _0x02bd,
                            x = _0x02bf, y = _0x02c0, z = _0x02c1,
                            vx = _0x02c8, vy = _0x02c9, vz = _0x02ca,
                            hp = _0x02be.hp, animHp = _0x02be.animHp,
                            armour = _0x02be.armour, halfH = _0x02cc,
                            serverId = _0x02cd or -1,
                            directName = _0x02be.directName,
                            vis = _0x02be.vis,
                            dist = _0x02c2,
                        }
                    end
                end
            end
        end
        _0x0039.losCursor = (_0x0039.losCursor % _0x02b8) + 1
    end

    _0x0039.activePlayers = #_0x02b9
    return _0x02b9, _0x02ac, _0x02ad, _0x02ae, _0x02b1, _0x02b2
end

local function _0x02ce(_0x02cf, _0x02d0)
    local _0x02d1 = _0x02cf.halfH
    local _0x02d2 = (_0x02d0 == 1 and (_0x02cf.z + _0x02d1 * 0.72))
        or (_0x02d0 == 2 and (_0x02cf.z + _0x02d1 * 0.28))
        or (_0x02cf.z - _0x02d1 * 0.12)

    if _0x02cf.dist and _0x02cf.dist > 180.0 then
        return _0x02cf.x, _0x02cf.y, _0x02d2
    end

    local _0x02d3 = nil
    pcall(function()
        local _0x02d4 = _0x02cf.pedRef.mesh
        if _0x003a(_0x02d4) then
            local _0x02d5 = _0x020c(_0x02d4)
            if _0x02d5 then
                local _0x02d6 = (_0x02d0 == 1 and _0x02d5.head) or (_0x02d0 == 2 and _0x02d5.chest) or _0x02d5.pelvis
                if _0x02d6 then _0x02d3 = _0x0216(_0x02d4, _0x02d6) end
            end
        end
    end)
    if _0x02d3 then return _0x02d3.x, _0x02d3.y, _0x02d3.z end
    return _0x02cf.x, _0x02cf.y, _0x02d2
end

local function _0x02d7(_0x02d8, _0x02d9, _0x02da, _0x02db, _0x02dc)
    local _0x02dd = {}
    local _0x02de, _0x02df, _0x02e0
    if _0x003a(_0x02d9) then
        _0x02de, _0x02df, _0x02e0 = pcall(function()
            return _0x02d9:ProjectWorldLocationToWidgetPosition(_0x02d8, { X = _0x02da, Y = _0x02db, Z = _0x02dc }, _0x02dd, false)
        end)
    else
        _0x02de, _0x02df, _0x02e0 = pcall(function()
            return _0x02d8:ProjectWorldLocationToScreen({ X = _0x02da, Y = _0x02db, Z = _0x02dc }, _0x02dd, false)
        end)
    end
    if not (_0x02de and _0x02df == true) then return nil, nil end
    local _0x02e1, _0x02e2 = _0x02dd.X, _0x02dd.Y
    if not (_0x000e(_0x02e1) and _0x000e(_0x02e2)) and (type(_0x02e0) == (__tsG_c("\199\146\113\89\48")) or type(_0x02e0) == (__tsG_c("\200\164\116\95\47\10\251\198"))) then
        _0x02e1, _0x02e2 = _0x02e0.X, _0x02e0.Y
    end
    if not (_0x000e(_0x02e1) and _0x000e(_0x02e2)) then return nil, nil end
    return _0x02e1, _0x02e2
end

local function _0x02e3(_0x02e4)
    if _0x02e4.hidden then return end
    _0x0058(_0x02e4.glow1, 1); _0x0058(_0x02e4.neonBox, 1); _0x0058(_0x02e4.fill, 1)
    for _0x02e5 = 1, 8 do _0x0058(_0x02e4.fg[_0x02e5], 1); _0x0058(_0x02e4.bg[_0x02e5], 1) end
    _0x0058(_0x02e4.hpBg, 1); _0x0058(_0x02e4.hpTrail, 1); _0x0058(_0x02e4.hpFill, 1)
    _0x0058(_0x02e4.armBg, 1); _0x0058(_0x02e4.armFill, 1)
    _0x0058(_0x02e4.pill, 1); _0x0058(_0x02e4.cleanText, 1)
    _0x0058(_0x02e4.botLabel, 1); _0x0058(_0x02e4.line, 1)
    _0x02e4.hidden = true
end

local function _0x02e6()
    for _0x02e7 = 1, #_0x0039.slots do _0x02e3(_0x0039.slots[_0x02e7]) end
    for _0x02e8 = 1, #_0x0039.arrows do _0x0058(_0x0039.arrows[_0x02e8].img, 1) end
    _0x0058(_0x0039.fovOuter, 1); _0x0058(_0x0039.fovInner, 1)
    _0x0058(_0x0039.retOuter, 1); _0x0058(_0x0039.retInner, 1); _0x0058(_0x0039.retLine, 1)
    _0x0058(_0x0039.wmRoot, 1); _0x0058(_0x0039.toastRoot, 1)
end

function _0x0001.destroy()
    pcall(_0x027c)
    if _0x003a(_0x0039.hud) then pcall(function() _0x0039.hud:RemoveFromParent() end) end
    _0x0039.hud = nil; _0x0039.canvas = nil; _0x0039.slots = {}; _0x0039.arrows = {}
    _0x0039.fovOuter = nil; _0x0039.fovInner = nil
    _0x0039.retOuter = nil; _0x0039.retInner = nil; _0x0039.retLine = nil
    _0x0039.wmRoot = nil; _0x0039.wmSlot = nil; _0x0039.toastRoot = nil; _0x0039.toastSlot = nil
    _0x0039.lastWmStr = (__tsG_c("")); _0x0039.lastWmPos = 0
    _0x0033 = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0034    = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0035    = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0036  = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0037  = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0038  = setmetatable({}, { __mode = (__tsG_c("\190")) })
    _0x0039.cachedSingletons = {}; _0x0039.singletonRetry = {}; _0x0039.cachedPeds = {}
    _0x0039.iaLook = nil; _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil
end

function _0x0001.isAlive()
    return _0x003a(_0x0039.hud) and _0x003a(_0x0039.canvas)
end

local function _0x02e9()
    local _0x02ea, _0x02eb = pcall(FindAllOf, (__tsG_c("\168\164\116\95\34\18\235\204\168\149")))
    if not (_0x02ea and type(_0x02eb) == (__tsG_c("\199\146\113\89\48"))) then return end
    local _0x02ec = 0
    for _0x02ed = 1, _0x0006(#_0x02eb, 256) do
        local _0x02ee = _0x02eb[_0x02ed]
        if _0x003a(_0x02ee) and not _0x003e(_0x02ee) then
            local _0x02ef = false
            local _0x02f0, _0x02f1 = pcall(function() return _0x02ee:GetFullName() end)
            if _0x02f0 and type(_0x02f1) == (__tsG_c("\198\165\129\86\57\16")) and _0x02f1:find((__tsG_c("\167\164\132\88\52\34\246\210\172\105\116\65")), 1, true) then _0x02ef = true end
            if not _0x02ef then
                pcall(function()
                    local _0x02f2 = _0x02ee.WidgetTree
                    if _0x003a(_0x02f2) and _0x003a(_0x02f2.RootWidget) and _0x02f2.RootWidget:IsA((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\254\250\229\203\148\132\63\46\25\238\211"))) then
                        local _0x02f3 = _0x02f2.RootWidget.Slots
                        if _0x02f3 and type(_0x02f3:GetArrayNum()) == (__tsG_c("\193\166\124\79\48\27")) and _0x02f3:GetArrayNum() > 140 then _0x02ef = true end
                    end
                end)
            end
            if _0x02ef then
                pcall(function() _0x02ee:SetVisibility(1); _0x02ee:RemoveFromParent(); _0x02ec = _0x02ec + 1 end)
            end
        end
    end
    if _0x02ec > 0 then print(string.format((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\30\5\220\182\161\118\83\237\30\253\200\177\136\33\39\18\223\153\206\158\119\88\52\33\254\163\103\74\103\235")), _0x02ec)) end
end

function _0x0001.build(_0x02f4, _0x02f5)
    _0x0001.destroy()
    if not _0x003a(_0x02f4) then return false end
    _0x02e9()

    local _0x02f6 = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\16\12\220\199\138\122\83\52\16\253")))
    if not _0x003a(_0x02f6) then return false end
    local _0x02f7 = nil
    pcall(function() _0x02f7 = StaticConstructObject(_0x02f6, _0x02f4, FName((__tsG_c("\167\164\132\88\52\34\246\210\172\105\116\65\18\2\219\188\152\133")))) end)
    if not _0x003a(_0x02f7) then _0x02f7 = StaticConstructObject(_0x02f6, _0x02f4) end
    if not _0x003a(_0x02f7) then return false end

    local _0x02f8 = _0x0081((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\18\2\219\188\152\133\67\63\16\238")), _0x02f7)
    local _0x02f9 = _0x0081((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\254\250\229\203\148\132\63\46\25\238\211")), _0x02f8)
    if not (_0x003a(_0x02f8) and _0x003a(_0x02f9)) then return false end
    _0x02f7.WidgetTree = _0x02f8
    _0x02f8.RootWidget = _0x02f9
    _0x0058(_0x02f7, 3); _0x0058(_0x02f9, 3)

    local _0x02fa = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\253\8\233\185\152\131")))
    local _0x02fb  = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\4\6\216\188\152")))
    local _0x02fc   = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\15\254\239\201\117\125\94\48\22")))
    local _0x02fd     = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\3\8\233\190\173\128\93\65\12\245\169\180\155")))
    local _0x02fe     = StaticFindObject((__tsG_c("\130\132\114\95\52\25\251\148\152\110\70\11\14\2\241\186\117\128\103")))

    local function _0x02ff(_0x0300)
        return (type(_0x02f5) == (__tsG_c("\199\146\113\89\48")) and _0x003a(_0x02f5[_0x0300])) and _0x02f5[_0x0300] or nil
    end

    local _0x0301   = _0x02ff((__tsG_c("\184\164\127\76\50\21\246\220")))
    local _0x0302     = _0x02ff((__tsG_c("\180\163\129\92\66\8\239\218\167")))
    local _0x0303  = _0x02ff((__tsG_c("\180\154\124\76\61\14\251\206\166\141\100")))
    local _0x0304  = _0x02ff((__tsG_c("\180\154\124\76\61\14\251\206\166\141\100\60\36\7\229\186\165")))

    local function _0x0305(_0x0306)
        local _0x0307 = StaticConstructObject(_0x02fa, _0x02f8)
        pcall(function()
            _0x0307.Background.DrawAs = 1
            _0x0307.Background.TintColor = { SpecifiedColor = _0x002a.white, ColorUseRule = 0 }
            _0x0307:SetBrushColor(_0x0306)
        end)
        _0x0058(_0x0307, 1)
        local _0x0308 = _0x02f9:AddChildToCanvas(_0x0307)
        pcall(function() _0x0308:SetAutoSize(false) end)
        return _0x0307, _0x0308
    end

    local function _0x0309(_0x030a)
        local _0x030b = StaticConstructObject(_0x02fa, _0x02f8)
        _0x0072(_0x030b, _0x030a or 6, _0x002a.clear, _0x002a.white, 1.5)
        _0x0058(_0x030b, 1)
        local _0x030c = _0x02f9:AddChildToCanvas(_0x030b)
        pcall(function() _0x030c:SetAutoSize(false) end)
        return _0x030b, _0x030c
    end

    local function _0x030d(_0x030e, _0x030f)
        if _0x003a(_0x030e) and _0x003a(_0x02fb) then
            local _0x0310 = StaticConstructObject(_0x02fb, _0x02f8)
            pcall(function()
                _0x0310:SetBrushFromTexture(_0x030e, false)
                if _0x030f and _0x030f > 0 then
                    local _0x0311 = _0x0310.Brush
                    _0x0311.DrawAs = 1
                    local _0x0312 = _0x0311.Margin
                    _0x0312.Left = _0x030f; _0x0312.Right = _0x030f
                    pcall(function() _0x0312.top = _0x030f; _0x0312.bottom = _0x030f end)
                    pcall(function() _0x0312.Top = _0x030f; _0x0312.Bottom = _0x030f end)
                end
                _0x0310:SetRenderTransformPivot({ X = 0.5, Y = 0.5 })
                _0x0310:SetColorAndOpacity(_0x002a.clear)
            end)
            _0x0058(_0x0310, 1)
            local _0x0313 = _0x02f9:AddChildToCanvas(_0x0310)
            pcall(function() _0x0313:SetAutoSize(false) end)
            return _0x0310, _0x0313, true
        end
        return nil, nil, false
    end

    -- 1. Слоты игроков
    local _0x0314 = {}
    for _0x0315 = 1, _0x002f do
        local _0x0316, _0x0317, _0x0318 = _0x030d(_0x0301, _0x0031 / _0x0032)
        local _0x0319, _0x031a = _0x0309(5)
        local _0x031b, _0x031c = _0x0309(2)

        local _0x031d, _0x031e, _0x031f, _0x0320 = {}, {}, {}, {}
        for _0x0321 = 1, 8 do
            _0x031d[_0x0321], _0x031e[_0x0321] = _0x0305(_0x002a.shadow)
            _0x031f[_0x0321], _0x0320[_0x0321] = _0x0305(_0x002a.white)
        end

        local _0x0322, _0x0323       = _0x0305(_0x002a.barBg)
        local _0x0324, _0x0325 = _0x0305(_0x0027(_0x002a.white, 0.50))
        local _0x0326, _0x0327   = _0x0305(_0x002a.hpHigh)
        local _0x0328, _0x0329     = _0x0305(_0x002a.barBg)
        local _0x032a, _0x032b = _0x0305(_0x002a.armour)

        local _0x032c = StaticConstructObject(_0x02fa, _0x02f8)
        _0x0072(_0x032c, 5, _0x002a.pillBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
        pcall(function()
            _0x032c:SetPadding({ Left = 5, top = 2, Right = 6, bottom = 2 })
            _0x032c:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        local _0x032d = StaticConstructObject(_0x02fd, _0x02f8)
        local _0x032e = StaticConstructObject(_0x02fa, _0x02f8)
        _0x0072(_0x032e, 1.5, _0x002a.white, nil, 0)
        local _0x032f = StaticConstructObject(_0x02fe, _0x02f8)
        pcall(function() _0x032f:SetWidthOverride(2.2); _0x032f:SetHeightOverride(10); _0x032f:SetContent(_0x032e) end)
        local _0x0330 = _0x032d:AddChildToHorizontalBox(_0x032f)
        pcall(function() _0x0330:SetVerticalAlignment(2); _0x0330:SetPadding({ Left = 0, top = 0, Right = 4, bottom = 0 }) end)
        local _0x0331 = StaticConstructObject(_0x02fc, _0x02f8)
        pcall(function()
            _0x0331.Font.Size = 10.5; _0x0331.Font.TypefaceFontName = FName((__tsG_c("\149\160\123\81")))
            _0x0331:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
        end)
        local _0x0332 = _0x032d:AddChildToHorizontalBox(_0x0331)
        pcall(function() _0x0332:SetVerticalAlignment(2) end)
        _0x032c:SetContent(_0x032d); _0x0058(_0x032c, 1)
        local _0x0333 = _0x02f9:AddChildToCanvas(_0x032c)
        local _0x0334 = pcall(function()
            _0x0333:SetAutoSize(true)
            _0x0333:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x0335 = StaticConstructObject(_0x02fc, _0x02f8)
        pcall(function()
            _0x0335.Font.Size = 10.5; _0x0335.Font.TypefaceFontName = FName((__tsG_c("\149\160\123\81")))
            _0x0335:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
            _0x0335:SetShadowOffset({ X = 1, Y = 1 }); _0x0335:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x0335:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        _0x0058(_0x0335, 1)
        local _0x0336 = _0x02f9:AddChildToCanvas(_0x0335)
        local _0x0337 = pcall(function()
            _0x0336:SetAutoSize(true)
            _0x0336:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x0338 = StaticConstructObject(_0x02fc, _0x02f8)
        pcall(function()
            _0x0338.Font.Size = 9.5; _0x0338.Font.TypefaceFontName = FName((__tsG_c("\149\160\123\81")))
            _0x0338:SetColorAndOpacity({ SpecifiedColor = _0x002a.muted, ColorUseRule = 0 })
            _0x0338:SetShadowOffset({ X = 1, Y = 1 }); _0x0338:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x0338:SetRenderTransformPivot({ X = 0.5, Y = 0.0 })
        end)
        _0x0058(_0x0338, 1)
        local _0x0339 = _0x02f9:AddChildToCanvas(_0x0338)
        local _0x033a = pcall(function()
            _0x0339:SetAutoSize(true)
            _0x0339:SetAlignment({ X = 0.5, Y = 0.0 })
        end)

        local _0x033b, _0x033c = _0x0305(_0x002a.white)
        pcall(function() _0x033b:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

        _0x0314[_0x0315] = {
            glow1 = _0x0316, glow1Slot = _0x0317, hasGlowTex = _0x0318, lastGlowSz = 0,
            neonBox = _0x0319, neonSlot = _0x031a,
            fill = _0x031b, fillSlot = _0x031c,
            bg = _0x031d, bgSlot = _0x031e, fg = _0x031f, fgSlot = _0x0320,
            hpBg = _0x0322, hpBgSlot = _0x0323, hpTrail = _0x0324, hpTrailSlot = _0x0325,
            hpFill = _0x0326, hpFillSlot = _0x0327,
            armBg = _0x0328, armBgSlot = _0x0329, armFill = _0x032a, armFillSlot = _0x032b,
            pill = _0x032c, pillSlot = _0x0333, pillAccent = _0x032e, nameTb = _0x0331, pillAligned = _0x0334,
            cleanText = _0x0335, cleanSlot = _0x0336, cleanAligned = _0x0337,
            botLabel = _0x0338, botSlot = _0x0339, botAligned = _0x033a,
            line = _0x033b, lineSlot = _0x033c,
            hidden = true, lastName = (__tsG_c("")), lastClean = (__tsG_c("")), lastBot = (__tsG_c("")), lastFont = 0,
        }
    end

    -- 2. Стрелки врагов за экраном
    local _0x033d = {}
    for _0x033e = 1, _0x0030 do
        local _0x033f, _0x0340 = _0x030d(_0x0302, 0)
        _0x033d[_0x033e] = { img = _0x033f, slot = _0x0340 }
    end

    -- 3. Чистый круг FOV
    local _0x0341, _0x0342 = _0x0309(50)
    local _0x0343, _0x0344 = _0x0309(10)

    -- 4. Анимированный маркер цели
    local _0x0345, _0x0346, _0x0347 = _0x030d(_0x0303, 0)
    local _0x0348, _0x0349, _0x034a = _0x030d(_0x0304, 0)
    local _0x034b, _0x034c = _0x0305(_0x002a.white)
    pcall(function() _0x034b:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

    -- 5. Тематическая HUD-панель
    local _0x034d = StaticConstructObject(_0x02fa, _0x02f8)
    _0x0072(_0x034d, 8, _0x001c((__tsG_c("\131\105\63\47\252\218")), 0.84), { R = 1, G = 1, B = 1, A = 0.20 }, 1.1)
    pcall(function() _0x034d:SetPadding({ Left = 10, top = 5, Right = 12, bottom = 5 }) end)
    local _0x034e = StaticConstructObject(_0x02fd, _0x02f8)
    local _0x034f = StaticConstructObject(_0x02fa, _0x02f8)
    _0x0072(_0x034f, 1.5, _0x002a.white, nil, 0)
    local _0x0350 = StaticConstructObject(_0x02fe, _0x02f8)
    pcall(function() _0x0350:SetWidthOverride(3); _0x0350:SetHeightOverride(13); _0x0350:SetContent(_0x034f) end)
    local _0x0351 = _0x034e:AddChildToHorizontalBox(_0x0350)
    pcall(function() _0x0351:SetVerticalAlignment(2); _0x0351:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x0352 = StaticConstructObject(_0x02fc, _0x02f8)
    pcall(function()
        _0x0352.Font.Size = 10.5; _0x0352.Font.TypefaceFontName = FName((__tsG_c("\149\160\123\81")))
        _0x0352:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x0353 = _0x034e:AddChildToHorizontalBox(_0x0352)
    pcall(function() _0x0353:SetVerticalAlignment(2) end)
    _0x034d:SetContent(_0x034e); _0x0058(_0x034d, 1)
    local _0x0354 = _0x02f9:AddChildToCanvas(_0x034d)
    pcall(function() _0x0354:SetAutoSize(true); _0x0354:SetPosition({ X = 14, Y = 14 }) end)

    -- 6. HUD-тост
    local _0x0355 = StaticConstructObject(_0x02fa, _0x02f8)
    _0x0072(_0x0355, 8, _0x002a.toastBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
    pcall(function() _0x0355:SetPadding({ Left = 12, top = 7, Right = 14, bottom = 7 }) end)
    local _0x0356 = StaticConstructObject(_0x02fd, _0x02f8)
    local _0x0357 = StaticConstructObject(_0x02fa, _0x02f8)
    _0x0072(_0x0357, 3, _0x002a.white, nil, 0)
    local _0x0358 = StaticConstructObject(_0x02fe, _0x02f8)
    pcall(function() _0x0358:SetWidthOverride(6); _0x0358:SetHeightOverride(6); _0x0358:SetContent(_0x0357) end)
    local _0x0359 = _0x0356:AddChildToHorizontalBox(_0x0358)
    pcall(function() _0x0359:SetVerticalAlignment(2); _0x0359:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x035a = StaticConstructObject(_0x02fc, _0x02f8)
    pcall(function()
        _0x035a.Font.Size = 11; _0x035a.Font.TypefaceFontName = FName((__tsG_c("\149\160\123\81")))
        _0x035a:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x035b = _0x0356:AddChildToHorizontalBox(_0x035a)
    pcall(function() _0x035b:SetVerticalAlignment(2) end)
    _0x0355:SetContent(_0x0356); _0x0058(_0x0355, 1)
    local _0x035c = _0x02f9:AddChildToCanvas(_0x0355)
    pcall(function() _0x035c:SetAutoSize(true) end)

    local _0x035d = pcall(function()
        _0x02f7:SetOwningPlayer(_0x02f4)
        _0x02f7:AddToViewport(900)
    end)
    if not _0x035d then return false end

    _0x0039.hud = _0x02f7; _0x0039.canvas = _0x02f9; _0x0039.slots = _0x0314; _0x0039.arrows = _0x033d
    _0x0039.fovOuter = _0x0341; _0x0039.fovOuterSlot = _0x0342
    _0x0039.fovInner = _0x0343; _0x0039.fovInnerSlot = _0x0344
    _0x0039.retOuter = _0x0345; _0x0039.retOuterSlot = _0x0346; _0x0039.hasRetOuter = _0x0347
    _0x0039.retInner = _0x0348; _0x0039.retInnerSlot = _0x0349; _0x0039.hasRetInner = _0x034a
    _0x0039.retLine = _0x034b; _0x0039.retLineSlot = _0x034c
    _0x0039.wmRoot = _0x034d; _0x0039.wmSlot = _0x0354; _0x0039.wmText = _0x0352; _0x0039.wmDot = _0x034f
    _0x0039.toastRoot = _0x0355; _0x0039.toastSlot = _0x035c; _0x0039.toastDot = _0x0357; _0x0039.toastText = _0x035a
    _0x0039.lastWmStr = (__tsG_c("")); _0x0039.lastWmPos = 0
    return true
end

local function _0x035e(_0x035f, _0x0360, _0x0361, _0x0362, _0x0363, _0x0364, _0x0365, _0x0366, _0x0367, _0x0368, _0x0369, _0x036a, _0x036b)
    local _0x036c = _0x0362 - _0x0360
    local _0x036d = _0x0363 - _0x0361
    local _0x036e = _0x0364.esp_style or 1
    local _0x036f = _0x0010(_0x036d / 45.0, 0.65, 1.0)
    local _0x0370 = _0x0010(((_0x0364.esp_thick or 1.6) * _0x036f) + (_0x0367 and 0.30 or 0.0), 1.0, 3.6)

    if _0x0364.esp_glow == 1 and _0x036e ~= 4 and _0x035f.hasGlowTex and _0x003a(_0x035f.glow1) then
        local _0x0371 = _0x0010((_0x0364.esp_glow_str or 65) / 100.0, 0.08, 1.0)
        local _0x0372 = _0x0010(_0x0364.esp_glow_rad or 12, 6, 22)
        local _0x0373 = _0x0006(_0x0372, _0x0007(4.0, _0x036d * 0.28))
        local _0x0374 = 1.0
        if _0x0364.esp_pulse == 1 then
            if _0x0367 then
                _0x0374 = 0.58 + 0.42 * _0x0369
                _0x0373 = _0x0373 + _0x0006(2.0, _0x036d * 0.04) * _0x0369
            else
                _0x0374 = 0.50 + 0.50 * _0x0368
                _0x0373 = _0x0373 + _0x0006(1.2, _0x036d * 0.025) * _0x0368
            end
        end

        local _0x0375 = _0x0005((_0x0373 / _0x0031) * _0x0032 + 0.5)
        if _0x0004(_0x035f.lastGlowSz - _0x0375) >= 2 then
            _0x035f.lastGlowSz = _0x0375
            pcall(function()
                _0x035f.glow1.Brush.ImageSize.X = _0x0375
                _0x035f.glow1.Brush.ImageSize.Y = _0x0375
            end)
        end

        _0x005b(_0x035f.glow1Slot, _0x0360 - _0x0373, _0x0361 - _0x0373, _0x036c + _0x0373 * 2.0, _0x036d + _0x0373 * 2.0)
        _0x006a(_0x035f.glow1, _0x0027(_0x0366, _0x0010(0.90 * _0x0371 * _0x0374, 0.05, 1.0)))
        _0x0058(_0x035f.glow1, _0x036a)
    else
        _0x0058(_0x035f.glow1, _0x036b)
    end

    local _0x0376 = _0x0010((_0x0364.esp_fill_a or 7) / 100.0, 0.0, 0.35)
    local _0x0377 = (_0x0364.esp_glow == 1) and _0x0007(_0x0376, 0.04) or _0x0376
    if _0x0364.esp_pulse == 1 and _0x0364.esp_glow == 1 and _0x0377 > 0.005 then
        _0x0377 = _0x0377 * (0.72 + 0.28 * (_0x0367 and _0x0369 or _0x0368))
    end
    if _0x0377 > 0.005 and _0x036e ~= 4 then
        local _0x0378 = (_0x036e == 3) and _0x0006(_0x0010(_0x0364.esp_round or 6, 2, 16), _0x036d * 0.25) or 2.0
        _0x005b(_0x035f.fillSlot, _0x0360, _0x0361, _0x036c, _0x036d)
        _0x0072(_0x035f.fill, _0x0378, _0x0027(_0x0366, _0x0010(_0x0377 + (_0x0367 and 0.04 or 0.0), 0.0, 0.40)), nil, 0)
        _0x0058(_0x035f.fill, _0x036a)
    else
        _0x0058(_0x035f.fill, _0x036b)
    end

    if _0x036e == 3 then
        local _0x0379 = _0x0006(_0x0010(_0x0364.esp_round or 6, 2, 18), _0x036d * 0.25)
        _0x005b(_0x035f.neonSlot, _0x0360, _0x0361, _0x036c, _0x036d)
        _0x0072(_0x035f.neonBox, _0x0379, _0x002a.clear, _0x0365, _0x0370)
        _0x0058(_0x035f.neonBox, _0x036a)
        for _0x037a = 1, 8 do _0x0058(_0x035f.bg[_0x037a], _0x036b); _0x0058(_0x035f.fg[_0x037a], _0x036b) end
        return
    end
    _0x0058(_0x035f.neonBox, _0x036b)

    if _0x036e == 1 then
        local _0x037b = _0x0010((_0x0364.esp_corner_len or 25) / 100.0, 0.14, 0.42)
        local _0x037c = _0x0010(_0x036c * _0x037b, 2.0, _0x036c * 0.44)
        local _0x037d = _0x0010(_0x036d * (_0x037b * 0.85), 3.0, _0x036d * 0.44)
        local _0x037e = (_0x036c < 16.0) and 0.40 or 0.65
        local _0x037f = {
            { _0x0360, _0x0361, _0x037c, _0x0370 }, { _0x0360, _0x0361, _0x0370, _0x037d },
            { _0x0362 - _0x037c, _0x0361, _0x037c, _0x0370 }, { _0x0362 - _0x0370, _0x0361, _0x0370, _0x037d },
            { _0x0360, _0x0363 - _0x0370, _0x037c, _0x0370 }, { _0x0360, _0x0363 - _0x037d, _0x0370, _0x037d },
            { _0x0362 - _0x037c, _0x0363 - _0x0370, _0x037c, _0x0370 }, { _0x0362 - _0x0370, _0x0363 - _0x037d, _0x0370, _0x037d },
        }
        for _0x0380 = 1, 8 do
            local _0x0381 = _0x037f[_0x0380]
            _0x005b(_0x035f.bgSlot[_0x0380], _0x0381[1] - _0x037e, _0x0381[2] - _0x037e, _0x0381[3] + _0x037e * 2.0, _0x0381[4] + _0x037e * 2.0)
            _0x005b(_0x035f.fgSlot[_0x0380], _0x0381[1], _0x0381[2], _0x0381[3], _0x0381[4])
            _0x0066(_0x035f.fg[_0x0380], _0x0365)
            _0x0058(_0x035f.bg[_0x0380], _0x036a); _0x0058(_0x035f.fg[_0x0380], _0x036a)
        end
    elseif _0x036e == 2 then
        local _0x0382 = (_0x036c < 16.0) and 0.40 or 0.65
        local _0x0383 = {
            { _0x0360, _0x0361, _0x036c, _0x0370 }, { _0x0360, _0x0363 - _0x0370, _0x036c, _0x0370 },
            { _0x0360, _0x0361, _0x0370, _0x036d }, { _0x0362 - _0x0370, _0x0361, _0x0370, _0x036d },
        }
        for _0x0384 = 1, 4 do
            local _0x0385 = _0x0383[_0x0384]
            _0x005b(_0x035f.bgSlot[_0x0384], _0x0385[1] - _0x0382, _0x0385[2] - _0x0382, _0x0385[3] + _0x0382 * 2.0, _0x0385[4] + _0x0382 * 2.0)
            _0x005b(_0x035f.fgSlot[_0x0384], _0x0385[1], _0x0385[2], _0x0385[3], _0x0385[4])
            _0x0066(_0x035f.fg[_0x0384], _0x0365)
            _0x0058(_0x035f.bg[_0x0384], _0x036a); _0x0058(_0x035f.fg[_0x0384], _0x036a)
        end
        for _0x0386 = 5, 8 do _0x0058(_0x035f.bg[_0x0386], _0x036b); _0x0058(_0x035f.fg[_0x0386], _0x036b) end
    else
        for _0x0387 = 1, 8 do _0x0058(_0x035f.bg[_0x0387], _0x036b); _0x0058(_0x035f.fg[_0x0387], _0x036b) end
    end
end

-- ========================================================================
-- ГЛАВНЫЙ ПОКАДРОВЫЙ ТИК (1:1 проекция, масштаб под размер ESP)
-- ========================================================================
function _0x0001.setGate(_0x0388, _0x0389) _0x0039.gateOk = (_0x0388 ~= false); _0x0039.gateReason = _0x0389 end

function _0x0001.tick(_0x038a, _0x038b, _0x038c, _0x038d, _0x038e, _0x038f, _0x0390, _0x0391, _0x0392)
    if not _0x003a(_0x038a) or not _0x0001.isAlive() then return end

    local _0x0393 = _0x0390 and (_0x038c.aim_on_panic == 1) and ((_0x038c.aim_on == 1) or (_0x038c.wep_norecoil == 1) or (_0x038c.wep_nospread == 1))
    if _0x0390 then
        _0x02e6()
        if not _0x0393 then return end
    end

    _0x0039.phase = _0x0039.phase + _0x038d
    if _0x000e(_0x0392) and _0x0392 > 1.0 then
        _0x0039.fpsSmooth = _0x0014(_0x0039.fpsSmooth, _0x0392, 0.14)
    end

    -- Launcher gate: cheat works only while the loader is running. When it is
    -- not, every cheat toggle reads as 0 for this tick and we nag on-screen.
    if not _0x0039.gateOk then
        _0x038c = setmetatable({
            aim_on = 0, esp_on = 0, aim_hitbox = 0, aim_wallshot = 0,
            wep_norecoil = 0, wep_nospread = 0, fov_draw = 0,
        }, { __index = _0x038c })
        if (_0x038e - (_0x0039.gateToastT or -10.0)) > 2.5 then
            _0x0039.gateToastT = _0x038e
            local _0x0394 = (_0x0039.gateReason == (__tsG_c("\187\168\120\81"))) and (__tsG_c("\167\164\132\88\52\34\246\210\172\91\31\37\18\226\187\117\161\118\15\64\26\255\215\166\135\98\68\49\187\168\119\125\106\58\19\205\248\210\186\146\100\85\34\5")) or (__tsG_c("\167\164\132\88\52\34\246\210\172\91\31\87\28\9\236\200\167\122\15\57\26\234\203\170\149\33\14\221\13\238\197\85\135\89\52\205\247\216\168\137\104\83"))
            _0x0001.pushToast(_0x0394, _0x002a.hpLow, 3.0)
        end
    end

    local _0x0395    = (_0x0391 and _0x0391.accent)   or _0x001c((__tsG_c("\153\101\66\51\0\238")), 1.0)
    local _0x0396 = (_0x0391 and _0x0391.bright)   or _0x0022(_0x0395, _0x002a.white, 0.35, 1.0)
    local _0x0397    = (_0x0391 and _0x0391.occluded) or _0x0022(_0x0395, _0x002a.darkBg, 0.50, 0.92)
    local _0x0398  = (_0x0391 and _0x0391.hudBg)    or _0x001c((__tsG_c("\131\105\63\47\252\219")), 0.84)
    local _0x0399 = (_0x0391 and _0x0391.hudBorder) or _0x0027(_0x0395, 0.42)

    if _0x003a(_0x038b) and (_0x038e - _0x0039.lastVpTime) >= 0.50 then
        _0x0039.lastVpTime = _0x038e
        pcall(function()
            local _0x039a = _0x038b:GetViewportScale(_0x038a)
            if _0x000e(_0x039a) and _0x039a > 0.01 then _0x0039.vpScale = _0x039a end
            local _0x039b = _0x038b:GetViewportSize(_0x038a)
            if _0x039b and _0x000e(_0x039b.X) and _0x000e(_0x039b.Y) and _0x039b.X > 0 and _0x039b.Y > 0 then
                _0x0039.viewW = _0x039b.X / _0x0039.vpScale; _0x0039.viewH = _0x039b.Y / _0x0039.vpScale
            end
        end)
    end
    local _0x039c, _0x039d, _0x039e = _0x0039.viewW, _0x0039.viewH, _0x0039.vpScale

    if (_0x038c.fov_autoxh == 1 or _0x038c.wep_nospread == 1) and (_0x038e - _0x0039.lastXhTime) >= 0.35 then
        _0x0039.lastXhTime = _0x038e
        local _0x039f, _0x03a0 = _0x021f(_0x039c, _0x039d, _0x039e, _0x038e, _0x038c.wep_nospread == 1)
        if _0x038c.fov_autoxh == 1 then _0x0039.xhAutoX, _0x0039.xhAutoY = _0x039f, _0x03a0 else _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil end
    elseif _0x038c.fov_autoxh == 0 then
        _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil
    end

    if not _0x0390 and _0x038c.esp_on == 1 then
        if (_0x038c.esp_id == 1 or _0x038c.esp_name == 1) and (_0x038e - _0x0039.lastPoolTime) >= 1.50 then
            _0x0039.lastPoolTime = _0x038e
            _0x01c8(_0x038e)
        elseif _0x038c.esp_name == 1 and (_0x038e - _0x0039.lastNameTime) >= 1.10 then
            _0x0039.lastNameTime = _0x038e
            _0x01e7(_0x038e)
        end
    end

    local _0x03a1   = 3
    local _0x03a2   = 1
    local _0x03a3     = 0.5 + 0.5 * _0x0009(_0x0039.phase * 3.4)
    local _0x03a4 = 0.5 + 0.5 * _0x0009(_0x0039.phase * 6.2)

    local _0x03a5, _0x03a6, _0x03a7, _0x03a8, _0x03a9, _0x03aa, _0x03ab, _0x03ac = _0x022c(_0x038a, nil, nil, nil)

    local _0x03ad, _0x03ae, _0x03af = nil, nil, nil
    if _0x03a5 and _0x03a8 then
        local _0x03b0 = math.rad(_0x03a8)
        local _0x03b1 = math.rad(_0x03a9 or 0.0)
        local _0x03b2 = _0x000a(_0x03b1)
        _0x03ad, _0x03ae, _0x03af = _0x000a(_0x03b0) * _0x03b2, _0x0009(_0x03b0) * _0x03b2, _0x0009(_0x03b1)
    end

    local _0x03b3 = (not _0x0390 and _0x038c.esp_on == 1) or (_0x038c.aim_on == 1)
    local _0x03b4, _0x03b5, _0x03b6 = {}, false, false
    if _0x03b3 then
        local _0x03b7, _0x03b8, _0x03b9
        _0x03b4, _0x03b7, _0x03b8, _0x03b9, _0x03b5, _0x03b6 = _0x02a4(_0x038a, _0x038c, _0x038e, _0x038d, _0x03a5, _0x03a6, _0x03a7)
        if not _0x03a5 and _0x03b7 then _0x03a5, _0x03a6, _0x03a7 = _0x03b7, _0x03b8, _0x03b9 + 65.0 end
    else
        _0x0039.activePlayers = 0
    end

    -- No Recoil
    if _0x038c.wep_norecoil == 1 and not _0x038f then
        pcall(function()
            local _0x03ba = _0x038a.PlayerCameraManager
            if _0x003a(_0x03ba) then _0x03ba:StopAllCameraShakes(true) end
        end)
        if _0x03b6 and _0x03a9 and _0x03a8 then
            if not _0x0039.recoilActive then
                _0x0039.recoilActive = true
                _0x0039.recoilAnchorP = _0x03a9
                _0x0039.recoilAnchorY = _0x03a8
            else
                local _0x03bb = _0x0018(_0x03a9 - _0x0039.recoilAnchorP)
                if _0x03bb > 0.12 and _0x03bb < 12.0 then
                    local _0x03bc = -_0x03bb * _0x0010(_0x038d * 18.0, 0.15, 0.65)
                    _0x0259(_0x038a, 0.0, _0x03bc, _0x03a8, _0x03a9, _0x03aa, _0x03ab, _0x038e)
                elseif _0x03bb < -0.5 then
                    _0x0039.recoilAnchorP = _0x03a9
                end
            end
        else
            _0x0039.recoilActive = false
        end
    else
        _0x0039.recoilActive = false
    end

    local _0x03bd = (_0x038c.aim_on == 1) and (not _0x038f) and ((_0x038c.aim_act == 2) or _0x03b5 or (_0x038c.key_aim_ue == (__tsG_c("\165\154\118\85\63\246\246\218\182\134\65\82\47\13\230\195")) and _0x0039.isAds))

    local _0x03be = _0x0039.xhAutoX or (_0x039c * 0.5)
    local _0x03bf = _0x0039.xhAutoY or (_0x039d * 0.5)
    local _0x03c0 = _0x03be + (_0x038c.fov_off_x or 0)
    local _0x03c1 = _0x03bf + (_0x038c.fov_off_y or 0)

    local _0x03c2 = nil
    if _0x0039.isAds or _0x03b5 then
        _0x03c2 = _0x038c.fov_ads
    elseif _0x038c.fov_hip_inf == 0 then
        _0x03c2 = _0x038c.fov_hip
    end

    -- Выбор цели аимбота
    local _0x03c3, _0x03c4 = nil, nil
    if (_0x038c.aim_on == 1 or (not _0x0390 and _0x038c.esp_on == 1 and _0x038c.esp_target == 1)) and #_0x03b4 > 0 then
        local _0x03c5 = _0x0002
        local _0x03c6 = (_0x038c.aim_pred == 1) and ((_0x038c.aim_pred_ms or 75) / 1000.0) or 0.0
        local _0x03c7 = (_0x038c.aim_vis == 1) and (_0x038c.aim_wallshot == 0)
        local _0x03c8 = _0x038c.aim_part or 1
        for _0x03c9 = 1, #_0x03b4 do
            local _0x03ca = _0x03b4[_0x03c9]
            if not (_0x03c7 and not _0x03ca.vis) then
                local _0x03cb = true
                if _0x03ad then
                    local _0x03cc = (_0x03ca.x - _0x03a5) * _0x03ad + (_0x03ca.y - _0x03a6) * _0x03ae + (_0x03ca.z - _0x03a7) * _0x03af
                    if _0x03cc <= 35.0 then _0x03cb = false end
                end
                if _0x03cb then
                    local _0x03cd, _0x03ce, _0x03cf = _0x02ce(_0x03ca, _0x03c8)
                    if _0x038c.aim_backtrack == 1 then
                        local _0x03d0 = _0x0039.btHist[_0x03ca.addr]; if not _0x03d0 then _0x03d0 = {}; _0x0039.btHist[_0x03ca.addr] = _0x03d0 end
                        _0x03d0[#_0x03d0 + 1] = { t = _0x038e, x = _0x03cd, y = _0x03ce, z = _0x03cf }
                        while _0x03d0[1] and (_0x038e - _0x03d0[1].t) > 1.0 do table.remove(_0x03d0, 1) end
                    end
                    local _0x03d1 = _0x03cd + _0x03ca.vx * _0x03c6
                    local _0x03d2 = _0x03ce + _0x03ca.vy * _0x03c6
                    local _0x03d3 = _0x03cf + _0x03ca.vz * _0x03c6
                    local _0x03d4, _0x03d5 = _0x02d7(_0x038a, _0x038b, _0x03d1, _0x03d2, _0x03d3)
                    if _0x03d4 and _0x03d5 and _0x03d4 >= -20.0 and _0x03d4 <= _0x039c + 20.0 and _0x03d5 >= -20.0 and _0x03d5 <= _0x039d + 20.0 then
                        local _0x03d6 = _0x000b(_0x03d4 - _0x03c0, _0x03d5 - _0x03c1)
                        if _0x03c2 == nil or _0x03d6 <= _0x03c2 then
                            local _0x03d7 = _0x03d6
                            if _0x038c.aim_prio == 2 and _0x03ca.dist then _0x03d7 = _0x03ca.dist
                            elseif _0x038c.aim_prio == 3 then _0x03d7 = _0x03ca.hp end
                            if _0x03d7 < _0x03c5 then
                                _0x03c5 = _0x03d7
                                _0x03c3 = _0x03ca
                                _0x03c4 = { x = _0x03d4, y = _0x03d5, tx = _0x03d1, ty = _0x03d2, tz = _0x03d3 }
                            end
                        end
                    end
                end
            end
        end
    end

    if _0x038c.aim_backtrack == 1 and _0x03c3 and _0x03c4 then
        local _0x03d8 = _0x0039.btHist[_0x03c3.addr]
        if _0x03d8 and #_0x03d8 > 0 then
            local _0x03d9 = _0x038e - (_0x0010(_0x038c.aim_backtrack_ms or 150, 0, 500) / 1000.0)
            local _0x03da = _0x03d8[#_0x03d8]
            for _0x03db = #_0x03d8, 1, -1 do if _0x03d8[_0x03db].t <= _0x03d9 then _0x03da = _0x03d8[_0x03db]; break end; _0x03da = _0x03d8[_0x03db] end
            local _0x03dc, _0x03dd = _0x02d7(_0x038a, _0x038b, _0x03da.x, _0x03da.y, _0x03da.z)
            if _0x03dc and _0x03dd then
                _0x03c4 = { x = _0x03dc, y = _0x03dd, tx = _0x03da.x, ty = _0x03da.y, tz = _0x03da.z }
            end
        end
    end

    local _0x03de = _0x03c3 and _0x03c3.addr or nil
    if _0x03de ~= _0x0039.lockedAddr then
        if _0x0039.lockedAddr ~= nil and _0x03de ~= nil and (_0x038c.aim_switch_ms or 0) > 0 then
            _0x0039.switchWaitUntil = _0x038e + (_0x038c.aim_switch_ms / 1000.0)
        end
        _0x0039.lockedAddr = _0x03de
        _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0  -- no carry-over jerk on target switch
        _0x0039.lockStartedAt = _0x038e
        _0x0039.inDeadzone = false
    end

    if _0x0039.aimPrevYaw ~= nil and _0x0039.aimPrevPitch ~= nil and _0x03a8 and _0x03a9 then
        local _0x03df   = _0x0018(_0x03a8 - _0x0039.aimPrevYaw)
        local _0x03e0 = _0x0018(_0x03a9 - _0x0039.aimPrevPitch)
        if _0x0004(_0x0039.aimPrevSentX) > 0.04 and _0x0004(_0x03df) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03e1 = (_0x03df / _0x0039.aimPrevSentX) >= 0 and 1.0 or -1.0
            if _0x03e1 ~= _0x0039.aimYawSign then
                _0x0039.aimFlipYawCnt = _0x0039.aimFlipYawCnt + 1
                if _0x0039.aimFlipYawCnt >= 2 then _0x0039.aimYawSign = _0x03e1; _0x0039.aimFlipYawCnt = 0 end
            else _0x0039.aimFlipYawCnt = 0 end
            _0x0039.aimYawDegPerU = _0x0014(_0x0039.aimYawDegPerU, _0x0010(_0x0004(_0x03df / _0x0039.aimPrevSentX), 0.08, 25.0), 0.25)
        end
        if _0x0004(_0x0039.aimPrevSentY) > 0.04 and _0x0004(_0x03e0) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03e2 = (_0x03e0 / _0x0039.aimPrevSentY) >= 0 and 1.0 or -1.0
            if _0x03e2 ~= _0x0039.aimPitchSign then
                _0x0039.aimFlipPitchCnt = _0x0039.aimFlipPitchCnt + 1
                if _0x0039.aimFlipPitchCnt >= 2 then _0x0039.aimPitchSign = _0x03e2; _0x0039.aimFlipPitchCnt = 0 end
            else _0x0039.aimFlipPitchCnt = 0 end
            _0x0039.aimPitchDegPerU = _0x0014(_0x0039.aimPitchDegPerU, _0x0010(_0x0004(_0x03e0 / _0x0039.aimPrevSentY), 0.08, 25.0), 0.25)
            if not _0x0039.diagCalLogged then
                _0x0039.diagCalLogged = true
                print(string.format((__tsG_c("\174\165\130\98\54\18\0\212\176\138\92\253\28\2\228\117\150\114\91\54\13\251\200\185\136\101\25\221\255\222\190\100\136\46\247\210\185\155\173\81\35\6\237\207\225\130\65")), _0x0039.aimYawDegPerU, _0x0039.aimPitchDegPerU))
            end
        end
        if (_0x0004(_0x0039.aimPrevSentX) > 0.15 or _0x0004(_0x0039.aimPrevSentY) > 0.15) and _0x0004(_0x03df) < 0.005 and _0x0004(_0x03e0) < 0.005 then
            _0x0039.aimNoMoveTicks = _0x0039.aimNoMoveTicks + 1
            if _0x0039.aimNoMoveTicks >= 12 and not _0x0039.aimForceDirect then _0x0039.aimForceDirect = true end
        end
    end

    if _0x03bd and _0x03c3 and _0x03c4 and _0x03a8 and _0x03a9 and _0x038e >= _0x0039.switchWaitUntil then
        if _0x038c.aim_mode == 2 then
            _0x0267(_0x038a, _0x03c4.tx, _0x03c4.ty, _0x03c4.tz, _0x03c3.pedRef)
            if _0x038c.aim_silent_flick == 1 and _0x03b6 then
                local _0x03e3 = _0x03c4.x - _0x03c0
                local _0x03e4 = _0x03c4.y - _0x03c1
                local _0x03e5 = _0x0007(1.0, _0x039c * 0.5)
                local _0x03e6 = math.tan(math.rad(_0x0010(_0x03ac or 90.0, 20.0, 140.0) * 0.5))
                local _0x03e7   = math.deg(math.atan((_0x03e3 / _0x03e5) * _0x03e6))
                local _0x03e8 = -math.deg(math.atan((_0x03e4 / _0x03e5) * _0x03e6))
                if _0x000b(_0x03e7, _0x03e8) > 0.04 and _0x000b(_0x03e7, _0x03e8) < 90.0 then
                    _0x0259(_0x038a, _0x0010(_0x03e7 * 0.85, -14.0, 14.0), _0x0010(_0x03e8 * 0.85, -14.0, 14.0), _0x03a8, _0x03a9, _0x03aa, _0x03ab, _0x038e)
                else
                    _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
                end
            else
                _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
            end
        else
            local _0x03e9 = _0x03c4.x - _0x03c0
            local _0x03ea = _0x03c4.y - _0x03c1
            local _0x03eb = _0x000b(_0x03e9, _0x03ea)
            local _0x03ec = _0x038c.aim_dead or 7.0
            local _0x03ed = true
            if _0x0039.inDeadzone then
                if _0x03eb < _0x03ec * 1.6 then _0x03ed = false else _0x0039.inDeadzone = false end
            elseif _0x03ec > 0 and _0x03eb < _0x03ec then
                _0x0039.inDeadzone = true; _0x03ed = false
            end

            if _0x03ed then
                local _0x03ee = _0x0007(1.0, _0x039c * 0.5)
                local _0x03ef = math.tan(math.rad(_0x0010(_0x03ac or 90.0, 20.0, 140.0) * 0.5))
                local _0x03f0   = math.deg(math.atan((_0x03e9 / _0x03ee) * _0x03ef))
                local _0x03f1 = -math.deg(math.atan((_0x03ea / _0x03ee) * _0x03ef))
                local _0x03f2 = _0x000b(_0x03f0, _0x03f1)

                if _0x03f2 > 0.02 and _0x03f2 < 110.0 then
                    local _0x03f3 = _0x0007(0.5, _0x038c.aim_smooth or 4.5)
                    local _0x03f4 = (_0x038c.aim_human == 1) and 14.0 or 26.0
                    local _0x03f5 = (_0x03f3 <= 0.55) and 0.92 or (1.0 - math.exp(-_0x038d * (_0x03f4 / _0x03f3)))

                    if _0x038c.aim_human == 1 and _0x03f3 > 1.0 then
                        local _0x03f6 = _0x0010((_0x038e - _0x0039.lockStartedAt) / 0.16, 0.22, 1.0)
                        local _0x03f7 = _0x0010(_0x03eb / _0x0007(24.0, _0x03ec * 3.0), 0.35, 1.0)
                        _0x03f5 = _0x03f5 * _0x03f6 * _0x03f7
                        _0x03f0   = _0x03f0   + _0x0009(_0x0039.phase * 4.3) * 0.14
                        _0x03f1 = _0x03f1 + _0x000a(_0x0039.phase * 3.1) * 0.11
                    end

                    local _0x03f8 = (_0x03f3 <= 0.6) and 180.0 or ((_0x03f3 <= 1.0) and 16.0 or _0x0010(9.0 / _0x0008(_0x03f3), 0.6, 8.0))
                    local _0x03f9   = _0x0010(_0x03f0 * _0x03f5, -_0x03f8, _0x03f8)
                    local _0x03fa = _0x0010(_0x03f1 * _0x03f5, -_0x03f8, _0x03f8)

                    -- velocity filter on smooth modes (buttery start/stop); rage snaps instantly
                    if _0x03f3 > 0.8 then
                        local _0x03fb = _0x0010(_0x038d * 22.0, 0.18, 0.5)
                        _0x0039.aimVelX = _0x0039.aimVelX + (_0x03f9   - _0x0039.aimVelX) * _0x03fb
                        _0x0039.aimVelY = _0x0039.aimVelY + (_0x03fa - _0x0039.aimVelY) * _0x03fb
                        _0x03f9, _0x03fa = _0x0039.aimVelX, _0x0039.aimVelY
                    else
                        _0x0039.aimVelX, _0x0039.aimVelY = _0x03f9, _0x03fa
                    end

                    -- anti-overshoot: never step past the target
                    _0x03f9   = _0x0010(_0x03f9,   -_0x0004(_0x03f0),   _0x0004(_0x03f0))
                    _0x03fa = _0x0010(_0x03fa, -_0x0004(_0x03f1), _0x0004(_0x03f1))
                    _0x0259(_0x038a, _0x03f9, _0x03fa, _0x03a8, _0x03a9, _0x03aa, _0x03ab, _0x038e)
                    if _0x038c.aim_wallshot == 1 then
                        _0x0267(_0x038a, _0x03c4.tx, _0x03c4.ty, _0x03c4.tz, _0x03c3.pedRef)
                    end
                else
                    _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
                end
            else
                _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
            end
        end
    else
        _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
    end

    -- Hitbox expander: only the ped currently under the aim (bestSnap)
    if _0x038c.aim_hitbox == 1 and _0x038c.aim_on == 1 and not _0x038f then
        local _0x03fc = _0x0010(_0x038c.aim_hitbox_scale or 1.6, 1.0, 6.0)
        if _0x03c3 and _0x003a(_0x03c3.pedRef) then
            _0x027e(_0x03c3.pedRef, _0x03c3.addr, _0x03fc, _0x038c.aim_hitbox_mode or 1)
        else
            _0x027c()
        end
    elseif _0x0039.hitboxAddr ~= nil then
        _0x027c()
    end

    if _0x0390 then return end

    -- ====================================================================
    -- ОТРИСОВКА ESP
    -- ====================================================================
    local _0x03fd = _0x0010(_0x038c.esp_font or 10.5, 8, 15)
    local _0x03fe = _0x0010(_0x038c.esp_bar_w or 3.0, 2, 6)
    local _0x03ff   = _0x0006(_0x039d * 0.85, 760.0)
    local _0x0400   = _0x0006(_0x039c * 0.52, 420.0)
    local _0x0401 = _0x000b(_0x039c, _0x039d)

    local _0x0402 = 0
    local _0x0403 = 0
    local _0x0404 = nil
    local _0x0405, _0x0406 = {}, {}
    for _0x0407 = 1, #_0x03b4 do
        if _0x03b4[_0x0407].serverId and _0x03b4[_0x0407].serverId >= 0 then _0x0406[_0x03b4[_0x0407].serverId] = true end
    end

    if _0x038c.esp_on == 1 and #_0x03b4 > 0 then
        local _0x0408 = _0x0010(_0x038c.esp_arrow_rad or 170, 90, 340)
        local _0x0409, _0x040a = _0x039c * 0.5, _0x039d * 0.5

        for _0x040b = 1, #_0x03b4 do
            local _0x040c = _0x03b4[_0x040b]
            local _0x040d = true
            if _0x03ad then
                local _0x040e = (_0x040c.x - _0x03a5) * _0x03ad + (_0x040c.y - _0x03a6) * _0x03ae + (_0x040c.z - _0x03a7) * _0x03af
                if _0x040e <= 35.0 then _0x040d = false end
            end

            local _0x040f = false
            if _0x040d then
                local _0x0410, _0x0411 = _0x02d7(_0x038a, _0x038b, _0x040c.x, _0x040c.y, _0x040c.z + _0x040c.halfH)
                local _0x0412, _0x0413 = _0x02d7(_0x038a, _0x038b, _0x040c.x, _0x040c.y, _0x040c.z - _0x040c.halfH)

                if _0x0410 and _0x0411 and _0x0412 and _0x0413 then
                    local _0x0414 = _0x0413 - _0x0411
                    if _0x0414 >= 6.0 and _0x0414 <= _0x03ff then
                        local _0x0415 = _0x0414 * 0.48
                        if _0x0415 >= 3.0 and _0x0415 <= _0x0400 then
                            local _0x0416 = (_0x0410 + _0x0412) * 0.5
                            local _0x0417 = (_0x0411 + _0x0413) * 0.5
                            if _0x0416 >= -40.0 and _0x0416 <= _0x039c + 40.0 and _0x0417 >= -40.0 and _0x0417 <= _0x039d + 40.0 then
                                local _0x0418, _0x0419 = _0x0416 - _0x0415 * 0.5, _0x0411
                                local _0x041a, _0x041b = _0x0416 + _0x0415 * 0.5, _0x0413

                                _0x040f = true
                                local _0x041c = (_0x0039.lockedAddr == _0x040c.addr)
                                if _0x041c then _0x0404 = _0x0414 end

                                if _0x0402 < _0x002f then
                                    _0x0402 = _0x0402 + 1
                                    local _0x041d = _0x0039.slots[_0x0402]
                                    _0x041d.hidden = false

                                    local _0x041e = (_0x038c.esp_vis ~= 1) or _0x040c.vis
                                    local _0x041f = _0x041c and _0x002a.white or (_0x041e and _0x0396 or _0x0397)
                                    local _0x0420 = _0x041e and _0x0395 or _0x0397

                                    _0x035e(_0x041d, _0x0418, _0x0419, _0x041a, _0x041b, _0x038c, _0x041f, _0x0420, _0x041c, _0x03a3, _0x03a4, _0x03a1, _0x03a2)

                                    local _0x0421 = _0x0010(_0x0414 / 76.0, 0.46, 1.0)
                                    local _0x0422, _0x0423 = _0x041a - _0x0418, _0x041b - _0x0419
                                    local _0x0424 = _0x0010(_0x03fe * _0x0010(_0x0414 / 52.0, 0.55, 1.0), 1.6, _0x03fe)
                                    local _0x0425 = _0x0010(_0x0414 * 0.06, 2.0, 4.0)

                                    local _0x0426  = _0x0010(_0x040c.hp / 100.0, 0.0, 1.0)
                                    local _0x0427  = _0x0010(_0x0007(_0x040c.hp, _0x040c.animHp) / 100.0, 0.0, 1.0)
                                    local _0x0428 = _0x0010(_0x040c.armour / 100.0, 0.0, 1.0)
                                    local _0x0429   = (_0x040c.armour > 0.5)

                                    if _0x038c.esp_bars == 1 then
                                        local _0x042a = (_0x038c.esp_hp_col == 2) and _0x0395 or _0x002b(_0x040c.hp, 0.96)
                                        _0x0066(_0x041d.hpFill, _0x042a)
                                        if _0x038c.esp_bar_pos == 2 then
                                            local _0x042b = _0x041b + _0x0425
                                            _0x005b(_0x041d.hpBgSlot, _0x0418 - 0.8, _0x042b - 0.8, _0x0422 + 1.6, _0x0424 + 1.6)
                                            _0x005b(_0x041d.hpTrailSlot, _0x0418, _0x042b, _0x0007(1.5, _0x0422 * _0x0427), _0x0424)
                                            _0x005b(_0x041d.hpFillSlot, _0x0418, _0x042b, _0x0007(1.5, _0x0422 * _0x0426), _0x0424)
                                            _0x0058(_0x041d.hpBg, _0x03a1); _0x0058(_0x041d.hpTrail, _0x03a1); _0x0058(_0x041d.hpFill, _0x03a1)
                                            if _0x0429 then
                                                local _0x042c = _0x042b + _0x0424 + 2.5
                                                _0x005b(_0x041d.armBgSlot, _0x0418 - 0.8, _0x042c - 0.8, _0x0422 + 1.6, _0x0424 + 1.6)
                                                _0x005b(_0x041d.armFillSlot, _0x0418, _0x042c, _0x0007(1.5, _0x0422 * _0x0428), _0x0424)
                                                _0x0058(_0x041d.armBg, _0x03a1); _0x0058(_0x041d.armFill, _0x03a1)
                                            else _0x0058(_0x041d.armBg, _0x03a2); _0x0058(_0x041d.armFill, _0x03a2) end
                                        else
                                            local _0x042d = _0x0418 - (_0x0424 + _0x0425)
                                            local _0x042e, _0x042f = _0x0007(1.5, _0x0423 * _0x0426), _0x0007(1.5, _0x0423 * _0x0427)
                                            _0x005b(_0x041d.hpBgSlot, _0x042d - 0.8, _0x0419 - 0.8, _0x0424 + 1.6, _0x0423 + 1.6)
                                            _0x005b(_0x041d.hpTrailSlot, _0x042d, _0x0419 + (_0x0423 - _0x042f), _0x0424, _0x042f)
                                            _0x005b(_0x041d.hpFillSlot, _0x042d, _0x0419 + (_0x0423 - _0x042e), _0x0424, _0x042e)
                                            _0x0058(_0x041d.hpBg, _0x03a1); _0x0058(_0x041d.hpTrail, _0x03a1); _0x0058(_0x041d.hpFill, _0x03a1)
                                            if _0x0429 then
                                                local _0x0430 = _0x042d - (_0x0424 + 2.5)
                                                local _0x0431 = _0x0007(1.5, _0x0423 * _0x0428)
                                                _0x005b(_0x041d.armBgSlot, _0x0430 - 0.8, _0x0419 - 0.8, _0x0424 + 1.6, _0x0423 + 1.6)
                                                _0x005b(_0x041d.armFillSlot, _0x0430, _0x0419 + (_0x0423 - _0x0431), _0x0424, _0x0431)
                                                _0x0058(_0x041d.armBg, _0x03a1); _0x0058(_0x041d.armFill, _0x03a1)
                                            else _0x0058(_0x041d.armBg, _0x03a2); _0x0058(_0x041d.armFill, _0x03a2) end
                                        end
                                    else
                                        _0x0058(_0x041d.hpBg, _0x03a2); _0x0058(_0x041d.hpTrail, _0x03a2); _0x0058(_0x041d.hpFill, _0x03a2)
                                        _0x0058(_0x041d.armBg, _0x03a2); _0x0058(_0x041d.armFill, _0x03a2)
                                    end

                                    if _0x041d.lastFont ~= _0x03fd then
                                        _0x041d.lastFont = _0x03fd
                                        pcall(function()
                                            _0x041d.nameTb.Font.Size = _0x03fd
                                            _0x041d.cleanText.Font.Size = _0x03fd
                                            _0x041d.botLabel.Font.Size = _0x0007(8, _0x03fd - 1.0)
                                        end)
                                    end

                                    if _0x038c.esp_name == 1 or _0x038c.esp_id == 1 then
                                        local _0x0432 = _0x040c.serverId
                                        local _0x0433 = nil
                                        if _0x038c.esp_name == 1 then
                                            if _0x0432 >= 0 and _0x0039.nameById[_0x0432] then
                                                _0x0433 = _0x0039.nameById[_0x0432]
                                            elseif _0x040c.directName then
                                                _0x0433 = _0x040c.directName
                                            else
                                                local _0x0434, _0x0435 = _0x01f1(_0x0416, _0x0419, _0x0422, _0x040c.hp, _0x040c.dist, _0x039c, _0x039d, _0x039e, _0x0405, _0x0406)
                                                if _0x0434 then
                                                    _0x0433 = _0x0434
                                                    if _0x0432 < 0 and _0x0435 and _0x0435 >= 0 then _0x0432 = _0x0435 end
                                                    if _0x0432 >= 0 then
                                                        _0x0039.nameById[_0x0432] = _0x0434
                                                        for _0x0436, _0x0437 in pairs(_0x0039.nameByAddr) do
                                                            if _0x0436 ~= _0x040c.addr and _0x0437.id == _0x0432 then _0x0039.nameByAddr[_0x0436] = nil end
                                                        end
                                                    end
                                                    _0x0039.nameByAddr[_0x040c.addr] = { name = _0x0434, id = _0x0432 }
                                                else
                                                    local _0x0438 = _0x0039.nameByAddr[_0x040c.addr]
                                                    if _0x0438 and (_0x0438.id < 0 or not _0x0406[_0x0438.id]) then
                                                        _0x0433 = _0x0438.name
                                                        if _0x0432 < 0 then _0x0432 = _0x0438.id end
                                                        if _0x0438.id >= 0 then _0x0406[_0x0438.id] = true end
                                                    end
                                                end
                                            end
                                        end

                                        local _0x0439 = {}
                                        if _0x038c.esp_name == 1 and _0x0433 and _0x0433 ~= (__tsG_c("")) then _0x0439[#_0x0439 + 1] = _0x0433 end
                                        if _0x038c.esp_id == 1 and _0x0432 and _0x0432 >= 0 then _0x0439[#_0x0439 + 1] = string.format((__tsG_c("\174\86\115\74")), _0x0432) end
                                        local _0x043a = (#_0x0439 > 0) and table.concat(_0x0439, (__tsG_c("\115"))) or (__tsG_c(""))

                                        if _0x043a ~= (__tsG_c("")) then
                                            local _0x043b = _0x041e and _0x002a.text or _0x0022(_0x002a.text, _0x0397, 0.35, 0.90)
                                            local _0x043c = 3.0 + 3.0 * _0x0421
                                            if _0x038c.esp_tag_style == 2 then
                                                _0x0058(_0x041d.cleanText, _0x03a2)
                                                if _0x041d.lastName ~= _0x043a then _0x041d.lastName = _0x043a; pcall(function() _0x041d.nameTb:SetText(FText(_0x043a)) end) end
                                                _0x0072(_0x041d.pill, 5, _0x0398, _0x0027(_0x0395, 0.35), 1.0)
                                                _0x0066(_0x041d.pillAccent, _0x0395)
                                                pcall(function()
                                                    _0x041d.nameTb:SetColorAndOpacity({ SpecifiedColor = _0x043b, ColorUseRule = 0 })
                                                end)
                                                _0x0062(_0x041d.pill, _0x0421)
                                                if _0x041d.pillAligned then
                                                    _0x005b(_0x041d.pillSlot, _0x0416, _0x0419 - _0x043c, nil, nil)
                                                else
                                                    local _0x043d = (#_0x043a * (_0x03fd * 0.56) + 18.0) * _0x0421
                                                    _0x005b(_0x041d.pillSlot, _0x0416 - _0x043d * 0.5, _0x0419 - ((_0x03fd + 10.0) * _0x0421) - _0x043c, nil, nil)
                                                end
                                                _0x0058(_0x041d.pill, _0x03a1)
                                            else
                                                _0x0058(_0x041d.pill, _0x03a2)
                                                if _0x041d.lastClean ~= _0x043a then _0x041d.lastClean = _0x043a; pcall(function() _0x041d.cleanText:SetText(FText(_0x043a)) end) end
                                                pcall(function() _0x041d.cleanText:SetColorAndOpacity({ SpecifiedColor = _0x043b, ColorUseRule = 0 }) end)
                                                _0x0062(_0x041d.cleanText, _0x0421)
                                                if _0x041d.cleanAligned then
                                                    _0x005b(_0x041d.cleanSlot, _0x0416, _0x0419 - _0x043c, nil, nil)
                                                else
                                                    local _0x043e = #_0x043a * (_0x03fd * 0.55) * _0x0421
                                                    _0x005b(_0x041d.cleanSlot, _0x0416 - _0x043e * 0.5, _0x0419 - (_0x03fd * _0x0421) - _0x043c, nil, nil)
                                                end
                                                _0x0058(_0x041d.cleanText, _0x03a1)
                                            end
                                        else
                                            _0x0058(_0x041d.pill, _0x03a2); _0x0058(_0x041d.cleanText, _0x03a2)
                                        end
                                    else
                                        _0x0058(_0x041d.pill, _0x03a2); _0x0058(_0x041d.cleanText, _0x03a2)
                                    end

                                    if _0x038c.esp_info == 1 and _0x040c.dist then
                                        local _0x043f = string.format((__tsG_c("\120\95\63\83\56")), _0x040c.dist)
                                        if _0x041d.lastBot ~= _0x043f then _0x041d.lastBot = _0x043f; pcall(function() _0x041d.botLabel:SetText(FText(_0x043f)) end) end
                                        local _0x0440 = _0x0010(_0x0414 / 64.0, 0.54, 1.0)
                                        _0x0062(_0x041d.botLabel, _0x0440)
                                        local _0x0441 = _0x041b + 2.5 + ((_0x038c.esp_bars == 1 and _0x038c.esp_bar_pos == 2) and (_0x0429 and (_0x0424 * 2 + 6) or (_0x0424 + 4)) or 0.0)
                                        if _0x041d.botAligned then
                                            _0x005b(_0x041d.botSlot, _0x0416, _0x0441, nil, nil)
                                        else
                                            _0x005b(_0x041d.botSlot, _0x0416 - (#_0x043f * (_0x03fd * 0.28) * _0x0440), _0x0441, nil, nil)
                                        end
                                        _0x0058(_0x041d.botLabel, _0x03a1)
                                    else
                                        _0x0058(_0x041d.botLabel, _0x03a2)
                                    end

                                    if _0x038c.esp_lines == 1 then
                                        local _0x0442, _0x0443 = _0x039c * 0.5, _0x039d
                                        local _0x0444, _0x0445 = _0x0416 - _0x0442, _0x041b - _0x0443
                                        local _0x0446 = _0x000b(_0x0444, _0x0445)
                                        if _0x0446 > 4.0 and _0x0446 <= _0x0401 then
                                            _0x005b(_0x041d.lineSlot, _0x0442 - 0.65, _0x0443, 1.3, _0x0446)
                                            _0x0066(_0x041d.line, _0x0027(_0x0420, 0.34))
                                            _0x006e(_0x041d.line, math.deg(_0x0003(_0x0445, _0x0444)) - 90.0)
                                            _0x0058(_0x041d.line, _0x03a1)
                                        else _0x0058(_0x041d.line, _0x03a2) end
                                    else _0x0058(_0x041d.line, _0x03a2) end
                                end
                            end
                        end
                    end
                end
            end

            if not _0x040f and _0x038c.esp_arrows == 1 and _0x0403 < _0x0030 and _0x03a5 and _0x03a8 and (not _0x040c.dist or _0x040c.dist <= 220.0) then
                local _0x0447, _0x0448 = _0x040c.x - _0x03a5, _0x040c.y - _0x03a6
                local _0x0449 = math.deg(_0x0003(_0x0448, _0x0447))
                local _0x044a = _0x0018(_0x0449 - _0x03a8)
                local _0x044b = math.rad(_0x044a - 90.0)
                local _0x044c = _0x0409 + _0x000a(_0x044b) * _0x0408
                local _0x044d = _0x040a + _0x0009(_0x044b) * _0x0408
                _0x0403 = _0x0403 + 1
                local _0x044e = _0x0039.arrows[_0x0403]
                if _0x003a(_0x044e.img) then
                    local _0x044f = _0x040c.dist and _0x0010(1.0 - (_0x040c.dist / 100.0), 0.25, 1.0) or 0.65
                    local _0x0450 = 18.0 + 6.0 * _0x044f
                    local _0x0451 = (_0x040c.dist and _0x040c.dist < 32.0)
                        and _0x0022(_0x0395, _0x0396, 0.35 + 0.35 * _0x03a3, 0.96)
                        or _0x0027(_0x0395, 0.38 + 0.56 * _0x044f)
                    _0x005b(_0x044e.slot, _0x044c - _0x0450 * 0.5, _0x044d - _0x0450 * 0.5, _0x0450, _0x0450)
                    _0x006a(_0x044e.img, _0x0451)
                    _0x006e(_0x044e.img, _0x044a)
                    _0x0058(_0x044e.img, _0x03a1)
                end
            end
        end
    end

    for _0x0452 = _0x0402 + 1, _0x002f do _0x02e3(_0x0039.slots[_0x0452]) end
    for _0x0453 = _0x0403 + 1, _0x0030 do _0x0058(_0x0039.arrows[_0x0453].img, _0x03a2) end

    -- Анимированный маркер цели (размер строго под размер ESP-бокса цели)
    local _0x0454 = (_0x03c4 ~= nil)
    _0x0039.fovLockT = _0x0014(_0x0039.fovLockT, _0x0454 and 1.0 or 0.0, _0x0010(_0x038d * 12.0, 0.0, 1.0))

    if _0x038c.esp_on == 1 and _0x038c.esp_target == 1 and _0x03c4 then
        local _0x0455 = _0x0010((_0x038e - _0x0039.lockStartedAt) / 0.22, 0.0, 1.0)
        local _0x0456 = _0x0455 * _0x0455 * (3.0 - 2.0 * _0x0455)
        local _0x0457 = _0x0404 or 42.0
        local _0x0458 = _0x0010(_0x0457 / 76.0, 0.38, 1.0)

        if _0x0039.hasRetOuter and _0x003a(_0x0039.retOuter) then
            local _0x0459 = ((36.0 - 12.0 * _0x0456) + (2.0 * _0x03a4)) * _0x0458
            _0x0459 = _0x0010(_0x0459, 10.0, 38.0)
            _0x005b(_0x0039.retOuterSlot, _0x03c4.x - _0x0459 * 0.5, _0x03c4.y - _0x0459 * 0.5, _0x0459, _0x0459)
            _0x006a(_0x0039.retOuter, _0x0027(_0x0395, 0.72 + 0.26 * _0x0456))
            _0x006e(_0x0039.retOuter, (_0x0039.phase * 115.0) % 360.0)
            _0x0058(_0x0039.retOuter, _0x03a1)
        end

        if _0x0039.hasRetInner and _0x003a(_0x0039.retInner) then
            local _0x045a = _0x0010((15.0 - 2.0 * _0x0456) * _0x0458, 5.5, 16.0)
            _0x005b(_0x0039.retInnerSlot, _0x03c4.x - _0x045a * 0.5, _0x03c4.y - _0x045a * 0.5, _0x045a, _0x045a)
            _0x006a(_0x0039.retInner, _0x0027(_0x0396, 0.80 + 0.20 * _0x03a4))
            _0x006e(_0x0039.retInner, (-_0x0039.phase * 60.0) % 360.0)
            _0x0058(_0x0039.retInner, _0x03a1)
        end

        if _0x038c.aim_target_line == 1 then
            local _0x045b, _0x045c = _0x03c4.x - _0x03c0, _0x03c4.y - _0x03c1
            local _0x045d = _0x000b(_0x045b, _0x045c)
            if _0x045d > 8.0 and _0x045d <= _0x0401 then
                _0x005b(_0x0039.retLineSlot, _0x03c0 - 0.65, _0x03c1, 1.3, _0x045d)
                _0x0066(_0x0039.retLine, _0x0027(_0x0395, 0.52))
                _0x006e(_0x0039.retLine, math.deg(_0x0003(_0x045c, _0x045b)) - 90.0)
                _0x0058(_0x0039.retLine, _0x03a1)
            else _0x0058(_0x0039.retLine, _0x03a2) end
        else _0x0058(_0x0039.retLine, _0x03a2) end
    else
        _0x0058(_0x0039.retOuter, _0x03a2); _0x0058(_0x0039.retInner, _0x03a2); _0x0058(_0x0039.retLine, _0x03a2)
    end

    -- Чистый круг FOV
    if _0x038c.fov_draw == 1 and _0x03c2 and _0x03c2 > 5.0 then
        if _0x0039.fovAnimR <= 1.0 then _0x0039.fovAnimR = _0x03c2 end
        _0x0039.fovAnimR = _0x0014(_0x0039.fovAnimR, _0x03c2, _0x0010(_0x038d * 16.0, 0.0, 1.0))

        local _0x045e   = _0x0007(8.0, _0x0039.fovAnimR)
        local _0x045f = _0x0010(_0x038c.fov_thick or 1.5, 1.0, 3.5)
        local _0x0460 = _0x0010((_0x038c.fov_alpha or 65) / 100.0, 0.08, 1.0)
        local _0x0461  = (_0x0039.fovLockT > 0.01) and _0x0022(_0x0395, _0x0396, 0.45 * _0x0039.fovLockT, _0x0460) or _0x0027(_0x0395, _0x0460)

        _0x005b(_0x0039.fovOuterSlot, _0x03c0 - _0x045e, _0x03c1 - _0x045e, _0x045e * 2.0, _0x045e * 2.0)
        _0x0072(_0x0039.fovOuter, _0x045e, _0x002a.clear, _0x0461, _0x045f)
        _0x0058(_0x0039.fovOuter, _0x03a1)

        if _0x038c.aim_on == 1 and (_0x038c.aim_dead or 0) >= 4 then
            local _0x0462 = _0x0010(_0x038c.aim_dead, 4, _0x045e * 0.45)
            _0x005b(_0x0039.fovInnerSlot, _0x03c0 - _0x0462, _0x03c1 - _0x0462, _0x0462 * 2.0, _0x0462 * 2.0)
            _0x0072(_0x0039.fovInner, _0x0462, _0x002a.clear, _0x0027(_0x0395, _0x0460 * 0.35), 1.0)
            _0x0058(_0x0039.fovInner, _0x03a1)
        else
            _0x0058(_0x0039.fovInner, _0x03a2)
        end
    else
        _0x0058(_0x0039.fovOuter, _0x03a2); _0x0058(_0x0039.fovInner, _0x03a2)
    end

    -- Тематическая HUD-панель
    if _0x038c.watermark == 1 then
        if (_0x038e - _0x0039.lastWmTime) >= 0.35 or _0x0039.lastWmStr == (__tsG_c("")) then
            _0x0039.lastWmTime = _0x038e
            local _0x0463 = {
                (__tsG_c("\199\164\132\88\52\34\246\210\172")),
                string.format((__tsG_c("\120\149\47\83\59\28")), _0x0005(_0x0039.fpsSmooth + 0.5)),
            }
            if _0x038c.esp_on == 1 then _0x0463[#_0x0463 + 1] = (__tsG_c("\184\164\127")) end
            if _0x038c.aim_on == 1 then _0x0463[#_0x0463 + 1] = (_0x038c.aim_mode == 2) and (__tsG_c("\198\154\123\82\57\29")) or (__tsG_c("\180\154\124")) end
            if _0x038c.wep_norecoil == 1 then _0x0463[#_0x0463 + 1] = (__tsG_c("\193\163")) end
            if _0x038c.wep_nospread == 1 then _0x0463[#_0x0463 + 1] = (__tsG_c("\193\164")) end
            if _0x038c.aim_wallshot == 1 then _0x0463[#_0x0463 + 1] = (__tsG_c("\202\146\123\89")) end
            local _0x0464 = table.concat(_0x0463, (__tsG_c("\115\81\209\164\235\201")))
            if _0x0464 ~= _0x0039.lastWmStr then
                _0x0039.lastWmStr = _0x0464
                pcall(function() _0x0039.wmText:SetText(FText(_0x0464)) end)
            end
        end
        _0x0072(_0x0039.wmRoot, 8, _0x0398, _0x0399, 1.1)
        _0x0066(_0x0039.wmDot, _0x0395)
        if _0x0039.lastWmPos ~= _0x038c.wm_pos then
            _0x0039.lastWmPos = _0x038c.wm_pos
            local _0x0465 = _0x0007(210, #_0x0039.lastWmStr * 6.8 + 36)
            local _0x0466 = (_0x038c.wm_pos == 2) and _0x0007(16, _0x039c - _0x0465 - 14) or 14
            _0x005b(_0x0039.wmSlot, _0x0466, 14, nil, nil)
        end
        _0x0058(_0x0039.wmRoot, _0x03a1)
    else
        _0x0058(_0x0039.wmRoot, _0x03a2)
    end

    -- HUD-тост
    local _0x0467 = (_0x038e < _0x0039.toastEnd) and 1.0 or 0.0
    if _0x0039.toastAlpha > 0.01 or _0x0467 > 0.01 then
        _0x0039.toastAlpha = _0x0014(_0x0039.toastAlpha, _0x0467, _0x0010(_0x038d * 12.0, 0.0, 1.0))
        if _0x0039.toastAlpha <= 0.015 then
            _0x0039.toastAlpha = 0.0; _0x0058(_0x0039.toastRoot, _0x03a2)
        else
            local _0x0468 = #_0x0039.toastStr * 6.5 + 44.0
            _0x005b(_0x0039.toastSlot, _0x039c - _0x0468 - 20.0, _0x039d - 54.0 + (1.0 - _0x0039.toastAlpha) * 10.0, nil, nil)
            _0x0072(_0x0039.toastRoot, 8, _0x0398, _0x0399, 1.0)
            _0x0066(_0x0039.toastDot, _0x0039.toastCol or _0x0395)
            pcall(function() _0x0039.toastRoot:SetRenderOpacity(_0x0039.toastAlpha) end)
            _0x0058(_0x0039.toastRoot, _0x03a1)
        end
    else
        _0x0058(_0x0039.toastRoot, _0x03a2)
    end
end

function _0x0001.getStats()
    return _0x0039.activePlayers, _0x0005(_0x0039.fpsSmooth + 0.5), _0x0039.lockedAddr ~= nil
end

return _0x0001
