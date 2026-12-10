__tsG_c=(function() local c=setmetatable({},{__mode="v"}) local b,h,cc,t=string.byte,string.char,table.concat,0 return function(s) local r=c[s] if r then return r end local o={} for i=1,#s do o[i]=h((b(s,i)-((201+i*21)%256))%256) end r=cc(o) c[s]=r return r end end)()
-- Tsukiyomi/Scripts/cheat_core.lua
-- Hassle Online · @CUMBOL_BLACTI

local _0x0001 = {}

-- Проверенные нативные смещения для текущего билда Hassle Online
_0x0001.OFFSETS = {
    build_exe     = (__tsG_c("\38\84\123\144\158\172\171\223\242\4\30\42\7\70\109\135\100\119\133\192\234\0\28\49\63\89\103\67\143\183\185")),
    build_size    = 0xB21D000,
    veh_hp_root   = (__tsG_c("\52\88\112\134\149\179\193")),
    veh_hp_offset = 0x55C, -- verified float32 (0..1000), runtime VA = Vehicle + 0x55C
}

local _0x0002 = math.huge
local _0x0003 = math.atan2 or math.atan
local _0x0004, _0x0005, _0x0006, _0x0007, _0x0008, _0x0009, _0x000a = math.abs, math.floor, math.min, math.max, math.sqrt, math.sin, math.cos

local function _0x000b(_0x000c, _0x000d) return _0x0008(_0x000c * _0x000c + _0x000d * _0x000d) end
local function _0x000e(_0x000f) return type(_0x000f) == (__tsG_c("\76\104\117\127\151\185")) and _0x000f == _0x000f and _0x000f ~= _0x0002 and _0x000f ~= -_0x0002 end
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
    hpHigh  = _0x001c((__tsG_c("\17\39\76\80\107\128")), 1.0),
    hpMid   = _0x001c((__tsG_c("\36\53\74\99\100\123")), 1.0),
    hpLow   = _0x001c((__tsG_c("\36\39\59\99\103\140")), 1.0),
    armour  = _0x001c((__tsG_c("\17\43\74\97\120\127")), 1.0),
    pillBg  = _0x001c((__tsG_c("\14\42\56\94\99\119")), 0.80),
    barBg   = _0x001c((__tsG_c("\14\40\56\84\98\137")), 0.86),
    shadow  = { R = 0.0, G = 0.0, B = 0.0, A = 0.78 },
    white   = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 },
    clear   = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 },
    darkBg  = _0x001c((__tsG_c("\14\53\56\99\99\126")), 1.0),
    text    = _0x001c((__tsG_c("\36\43\78\94\120\141")), 1.0),
    muted   = _0x001c((__tsG_c("\31\43\74\82\117\138")), 1.0),
    toastBg = _0x001c((__tsG_c("\14\44\56\96\99\122")), 0.88),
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

local _0x0033 = setmetatable({}, { __mode = (__tsG_c("\73")) })
local _0x0034    = setmetatable({}, { __mode = (__tsG_c("\73")) })
local _0x0035    = setmetatable({}, { __mode = (__tsG_c("\73")) })
local _0x0036  = setmetatable({}, { __mode = (__tsG_c("\73")) })
local _0x0037  = setmetatable({}, { __mode = (__tsG_c("\73")) })
local _0x0038  = setmetatable({}, { __mode = (__tsG_c("\73")) })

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
    vehHelperStatus  = { alive = false, attached = false, accessDenied = false, isV6 = false, hpCount = 0, scanStep = 0, offsetStr = (__tsG_c("\52\88\112\134\149\179\193\156\182\19\229\250\29\41\106\76\96")), lastCheck = -10.0 },
}

local function _0x003a(_0x003b)
    if _0x003b == nil then return false end
    local _0x003c, _0x003d = pcall(function() return _0x003b:IsValid() end)
    return _0x003c and _0x003d == true
end

local function _0x003e(_0x003f)
    local _0x0040, _0x0041 = pcall(function() return _0x003f:GetFullName() end)
    return _0x0040 and type(_0x0041) == (__tsG_c("\81\103\122\134\160\174")) and _0x0041:find((__tsG_c("\34\88\110\126\167\179\208\208\229")), 1, true) ~= nil
end

local function _0x0042(_0x0043, _0x0044)
    local _0x0045 = _0x0039.cachedSingletons[_0x0043]
    if _0x003a(_0x0045) then return _0x0045 end
    local _0x0046 = _0x0044 or (os and os.clock and os.clock() or 0.0)
    local _0x0047 = _0x0039.singletonRetry[_0x0043] or -20.0
    if (_0x0046 - _0x0047) < 8.0 then return nil end
    _0x0039.singletonRetry[_0x0043] = _0x0046

    local _0x0048, _0x0049 = pcall(FindAllOf, _0x0043)
    if _0x0048 and type(_0x0049) == (__tsG_c("\82\84\106\137\151")) then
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
    local _0x004d = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\219\17\39\55\96\108\137\137\158\164\206\226")))
    if _0x003a(_0x004d) then
        local _0x004e, _0x004f = pcall(function() return _0x004d:GetAddress() end)
        if _0x004e and _0x004f and _0x004f ~= 0 then _0x0039.defaultPedAddr = _0x004f; return _0x004f end
    end
    _0x0039.defaultPedAddr = 0
    return 0
end

local function _0x0050(_0x0051)
    if type(_0x0051) == (__tsG_c("\81\103\122\134\160\174")) then return _0x0051 end
    if _0x0051 ~= nil then
        local _0x0052, _0x0053 = pcall(function() return _0x0051:ToString() end)
        if _0x0052 and type(_0x0053) == (__tsG_c("\81\103\122\134\160\174")) then return _0x0053 end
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
    if not _0x003a(_0x008f) then return nil, (__tsG_c("\76\98\103\141\149")) end
    local _0x0090 = _0x0089(_0x008f)
    local _0x0091 = nil
    local _0x0092 = (__tsG_c("\76\98\118\130"))

    if _0x003a(_0x0090) then
        pcall(function()
            if _0x003a(_0x0090.Vehicle) then _0x0091 = _0x0090.Vehicle; _0x0092 = (__tsG_c("\74\99\109\129\96\157\193\217\239\254\28\42")) end
        end)
    end

    if not _0x003a(_0x0091) then
        pcall(function()
            local _0x0093 = _0x008f:K2_GetPawn()
            if _0x003a(_0x0093) and _0x0093:IsA((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\237\17\41\63\78\108\122"))) then
                _0x0091 = _0x0093; _0x0092 = (__tsG_c("\78\86\66\104\100\166\163\214\250\235\17\60\72\23\45"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0094 = _0x0090:GetAttachParentActor()
            if _0x003a(_0x0094) and _0x0094:IsA((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\237\17\41\63\78\108\122"))) then
                _0x0091 = _0x0094; _0x0092 = (__tsG_c("\74\99\109\129\108\142\193\229\199\15\36\38\61\87\84\122\160\168\198\225\195\250\32\48\72\19\41"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0095 = _0x0090.RootComponent
            if _0x003a(_0x0095) and _0x003a(_0x0095.AttachParent) then
                local _0x0096 = _0x0095.AttachParent:GetOwner()
                if _0x003a(_0x0096) and _0x0096:IsA((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\237\17\41\63\78\108\122"))) then
                    _0x0091 = _0x0096; _0x0092 = (__tsG_c("\74\99\109\129\96\153\203\224\250\222\31\50\74\94\114\126\156\183\134\174\246\11\13\36\62\59\97\135\143\173\200\163\197\248\28\12\73\85\97\131\78\100"))
                end
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0097 = _0x0090:K2_GetActorLocation()
            if _0x0097 and _0x000e(_0x0097.X) then
                local _0x0098, _0x0099 = pcall(FindAllOf, (__tsG_c("\52\88\112\134\149\179\193")))
                if _0x0098 and type(_0x0099) == (__tsG_c("\82\84\106\137\151")) then
                    local _0x009a = 380.0
                    for _0x009b = 1, _0x0006(#_0x0099, 96) do
                        local _0x009c = _0x0099[_0x009b]
                        if _0x003a(_0x009c) and not _0x003e(_0x009c) then
                            local _0x009d = _0x009c:K2_GetActorLocation()
                            if _0x009d and _0x000e(_0x009d.X) then
                                local _0x009e = _0x0008((_0x009d.X - _0x0097.X)^2 + (_0x009d.Y - _0x0097.Y)^2 + (_0x009d.Z - _0x0097.Z)^2)
                                if _0x009e < _0x009a then _0x009a = _0x009e; _0x0091 = _0x009c; _0x0092 = string.format((__tsG_c("\76\88\105\143\151\186\208\208\220\0\24\46\61\91\105\65\83\113\136\211\171")), _0x009e) end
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
    if not _0x003a(_0x00a0) then return (__tsG_c("\76\92\116")) end
    local _0x00a1, _0x00a2 = pcall(function() return _0x00a0:GetFullName() end)
    return (_0x00a1 and type(_0x00a2) == (__tsG_c("\81\103\122\134\160\174"))) and _0x00a2 or (__tsG_c("\71\97\126\126\158\176\192"))
end

local function _0x00a3(_0x00a4)
    if not _0x003a(_0x00a4) then return (__tsG_c("\76\92\116")) end
    local _0x00a5, _0x00a6 = pcall(function() return _0x00a4:GetClass() end)
    if _0x00a5 and _0x003a(_0x00a6) then
        local _0x00a7, _0x00a8 = pcall(function() return _0x00a6:GetFullName() end)
        if _0x00a7 and type(_0x00a8) == (__tsG_c("\81\103\122\134\160\174")) then return _0x00a8 end
    end
    return (__tsG_c("\83\97\115\139\161\190\202\208\233\7\17\56\77"))
end

local function _0x00a9(_0x00aa)
    local _0x00ab = type(_0x00aa)
    if _0x00ab == (__tsG_c("\76\92\116")) then return (__tsG_c("\76\92\116")) end
    if _0x00ab == (__tsG_c("\64\98\119\137\151\168\202")) then return tostring(_0x00aa) end
    if _0x00ab == (__tsG_c("\76\104\117\127\151\185")) then return string.format((__tsG_c("\3\33\59\131")), _0x00aa) end
    if _0x00ab == (__tsG_c("\81\103\122\134\160\174")) then return string.format((__tsG_c("\3\100")), _0x00aa:sub(1, 64)) end
    if _0x00ab == (__tsG_c("\83\102\109\143\150\168\208\210")) then
        if _0x003a(_0x00aa) then
            return (__tsG_c("\26\72\87\127\156\172\191\229\166")) .. _0x00a3(_0x00aa) .. (__tsG_c("\254\45\40")) .. _0x009f(_0x00aa) .. (__tsG_c("\28"))
        end
        local _0x00ac, _0x00ad = pcall(function() return _0x00aa:GetArrayNum() end)
        if _0x00ac and type(_0x00ad) == (__tsG_c("\76\104\117\127\151\185")) then
            return string.format((__tsG_c("\26\71\73\143\164\168\213\145\244\16\29\2\255\83\66")), _0x00ad)
        end
        local _0x00ae, _0x00af = pcall(function() return _0x00aa:ToString() end)
        if _0x00ae and type(_0x00af) == (__tsG_c("\81\103\122\134\160\174")) and #_0x00af > 0 and #_0x00af <= 80 then
            return string.format((__tsG_c("\26\70\124\143\167\170\208\160\217\15\34\229\255\96\66")), _0x00af)
        end
        local _0x00b0, _0x00b1, _0x00b2, _0x00b3 = pcall(function() return _0x00aa.X, _0x00aa.Y, _0x00aa.Z end)
        if _0x00b0 and _0x000e(_0x00b1) and _0x000e(_0x00b2) and _0x000e(_0x00b3) then
            return string.format((__tsG_c("\26\73\109\128\82\108\138\163\236\199\208\234\8\33\106\69\78\104\134\159\232\213")), _0x00b1, _0x00b2, _0x00b3)
        end
        return (__tsG_c("\26\104\123\130\164\171\189\229\231\217"))
    end
    return tostring(_0x00aa)
end

local function _0x00b4(_0x00b5)
    if type(_0x00b5) ~= (__tsG_c("\81\103\122\134\160\174")) then return true end
    return _0x00b5:find((__tsG_c("\13\70\107\143\155\183\208\160\201\10\34\42\47\62\102\131\147\166\204\155")), 1, true) ~= nil
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\230\14\43\59\78\116"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\216\15\53\69\93"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\231\13\56\68"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\218\20\34\72\76\99\137\143\177"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\234\15\38\68\80\67\132\151\175\195\215\227\1\28"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\231\30\42\67\84\116\126\160\164\151\216\235\3\23\43\55\85\112"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\228\17\52\62\46\111\130\154\174\194\206\236\7"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\234\23\38\66\80\116\118\150\140\185\220\230\214\23\42\66\86\106\118\148\175"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\234\32\34\74\84\99\98\143\178\188\172\237\0\24\44\64\76\106\133"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\216\15\53\69\93\67\132\151\175\195\215\227\1\28"))
        or _0x00b5 == (__tsG_c("\33\95\105\144\165\103\139\196\233\13\25\53\78\30\73\135\149\172\198\210\176\228\27\55\59\88\101\131\158\130\195\214\238\2\22\34\64\91"))
end

local function _0x00b6(_0x00b7)
    if type(_0x00b7) ~= (__tsG_c("\81\103\122\134\160\174")) then return false end
    local _0x00b8 = _0x00b7:lower()
    local _0x00b9 = {
        (__tsG_c("\84\88\112")), (__tsG_c("\65\84\122")), (__tsG_c("\64\92\115\130")), (__tsG_c("\75\98\124\140")), (__tsG_c("\70\88\105\137\166\175")), (__tsG_c("\70\99")), (__tsG_c("\67\97\111\134\160\172")), (__tsG_c("\66\84\117\126\153")),
        (__tsG_c("\64\101\119\136\151\181")), (__tsG_c("\81\103\105\137\158")), (__tsG_c("\81\96\119\136\151")), (__tsG_c("\68\92\122\130")), (__tsG_c("\68\104\109\137")), (__tsG_c("\77\92\116")), (__tsG_c("\66\104\122\126\148")),
        (__tsG_c("\80\88\120\126\155\185")), (__tsG_c("\68\92\128")), (__tsG_c("\70\88\105\137")), (__tsG_c("\80\88\123\145\161\185\193")), (__tsG_c("\78\84\122\145")), (__tsG_c("\66\98\119\143")), (__tsG_c("\70\98\119\129")),
        (__tsG_c("\82\101\125\139\157")), (__tsG_c("\64\104\117\141\151\185")), (__tsG_c("\85\91\109\130\158")), (__tsG_c("\82\92\122\130")), (__tsG_c("\82\108\122\130")), (__tsG_c("\69\95\105\144\165")), (__tsG_c("\74\92\111\133\166")),
        (__tsG_c("\64\98\108\150")), (__tsG_c("\81\103\105\145\151")), (__tsG_c("\70\84\118\129\158\172")), (__tsG_c("\78\98\119\137")), (__tsG_c("\81\99\109\130\150")), (__tsG_c("\69\88\105\143")), (__tsG_c("\80\99\117")),
        (__tsG_c("\81\88\105\145")), (__tsG_c("\66\101\113\147\151\185")), (__tsG_c("\68\95\113\141")), (__tsG_c("\80\88\123\141\147\190\202")), (__tsG_c("\65\101\105\144\154")), (__tsG_c("\84\92\123\146\147\179")), (__tsG_c("\66\88\110\140\164\180")),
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
    if _0x00c2:find((__tsG_c("\13\70\107\143\155\183\208\160\201\10\34\42\47\62\102\131\147\166\204\155")), 1, true) then return end
    pcall(function()
        if type(_0x00c1.ForEachProperty) == (__tsG_c("\68\104\118\128\166\176\203\223")) then
            local _0x00c3 = {}
            _0x00c1:ForEachProperty(function(_0x00c4)
                if #_0x00c3 >= 24 then return end
                local _0x00c5, _0x00c6 = pcall(function() return _0x00c4:GetFName():ToString() end)
                if _0x00c5 and type(_0x00c6) == (__tsG_c("\81\103\122\134\160\174")) then
                    local _0x00c7, _0x00c8 = pcall(function() return _0x00bf[_0x00c6] end)
                    _0x00c3[#_0x00c3 + 1] = _0x00c6 .. (__tsG_c("\27")) .. (_0x00c7 and _0x00a9(_0x00c8) or (__tsG_c("\29")))
                end
            end)
            if #_0x00c3 > 0 then
                _0x00bc[#_0x00bc + 1] = _0x00bd .. (__tsG_c("\254\19\131")) .. table.concat(_0x00c3, (__tsG_c("\10\19"))) .. (__tsG_c("\91"))
            end
        end
    end)
end

local function _0x00c9(_0x00ca, _0x00cb, _0x00cc, _0x00cd, _0x00ce, _0x00cf)
    _0x00ca[#_0x00ca + 1] = (__tsG_c(""))
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\27\48\69\61")) .. _0x00cb .. (__tsG_c("\254\48\69\90"))
    if not _0x003a(_0x00cc) then
        _0x00ca[#_0x00ca + 1] = (__tsG_c("\254\19\68\139\155\179\124\160\166\4\30\59\59\91\109\125\108"))
        return
    end
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\254\19\78\146\158\179\170\210\243\0\234\229")) .. _0x009f(_0x00cc)
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\254\19\75\137\147\186\207\171\166\187\208\229")) .. _0x00a3(_0x00cc)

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

        _0x00ca[#_0x00ca + 1] = (__tsG_c("\254\19\99\112\166\185\209\212\250\248\208")) .. _0x00d8

        pcall(function()
            if type(_0x00d2.ForEachProperty) == (__tsG_c("\68\104\118\128\166\176\203\223")) then
                _0x00d2:ForEachProperty(function(_0x00da)
                    if _0x00d4 >= (_0x00ce or 260) then return end
                    local _0x00db, _0x00dc = pcall(function() return _0x00da:GetFName():ToString() end)
                    if not (_0x00db and type(_0x00dc) == (__tsG_c("\81\103\122\134\160\174")) and not _0x00d6[_0x00dc]) then return end
                    if _0x00cd and not _0x00b6(_0x00dc) then return end
                    _0x00d6[_0x00dc] = true
                    _0x00d4 = _0x00d4 + 1

                    local _0x00dd = (__tsG_c("\29"))
                    pcall(function() _0x00dd = _0x00da:GetClass():GetFName():ToString() end)
                    local _0x00de, _0x00df = pcall(function() return _0x00cc[_0x00dc] end)
                    local _0x00e0 = _0x00de and _0x00a9(_0x00df) or (__tsG_c("\26\101\109\126\150\166\193\227\248\217"))
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\254\19\40\61\130\153\171\193\166\192\221\248\14\98\36\65\83\112\137\165\245\192\204\254\246\16\115")), _0x00dc, _0x00dd, _0x00e0)

                    if _0x00de and _0x00dd == (__tsG_c("\49\103\122\146\149\187\172\227\245\11\21\55\78\104")) and _0x00df ~= nil then
                        _0x00bb(_0x00ca, (__tsG_c("\254\19\40\61\82\103")), _0x00da, _0x00df)
                    end

                    if _0x00cf and _0x00de and type(_0x00df) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x003a(_0x00df) then
                        local _0x00e1, _0x00e2 = pcall(function() return _0x00df:GetAddress() end)
                        if _0x00e1 and _0x00e2 and _0x00e2 ~= 0 and not _0x00cf.seen[_0x00e2] then
                            local _0x00e3 = _0x00a3(_0x00df)
                            -- Пропускаем пустые статические части кузова (VehiclePartMeshComponent), чтобы не забивать лимит!
                            if not _0x00e3:find((__tsG_c("\52\88\112\134\149\179\193\193\231\13\36\18\63\98\108\92\157\176\200\220\240\252\26\53")), 1, true) then
                                if _0x00e3:find((__tsG_c("\38\84\123\144\158\172\171\223\242\4\30\42")), 1, true) or _0x00e3:find((__tsG_c("\52\88\112\134\149\179\193\190\245\17\21\50\63\93\120")), 1, true) or _0x00b6(_0x00dc) or _0x00b6(_0x00e3) then
                                    _0x00cf.seen[_0x00e2] = true
                                    _0x00cf.list[#_0x00cf.list + 1] = { label = _0x00cb .. (__tsG_c("\12")) .. _0x00dc, obj = _0x00df }
                                end
                            end
                        end
                    end
                end)
            end
        end)

        pcall(function()
            if type(_0x00d2.ForEachFunction) == (__tsG_c("\68\104\118\128\166\176\203\223")) then
                _0x00d2:ForEachFunction(function(_0x00e4)
                    if _0x00d5 >= 200 then return end
                    local _0x00e5, _0x00e6 = pcall(function() return _0x00e4:GetFName():ToString() end)
                    if not (_0x00e5 and type(_0x00e6) == (__tsG_c("\81\103\122\134\160\174")) and not _0x00d7[_0x00e6]) then return end
                    if _0x00cd and not _0x00b6(_0x00e6) then return end
                    _0x00d7[_0x00e6] = true
                    _0x00d5 = _0x00d5 + 1

                    local _0x00e7 = {}
                    pcall(function()
                        if type(_0x00e4.ForEachProperty) == (__tsG_c("\68\104\118\128\166\176\203\223")) then
                            _0x00e4:ForEachProperty(function(_0x00e8)
                                local _0x00e9, _0x00ea = pcall(function() return _0x00e8:GetFName():ToString() end)
                                local _0x00eb = (__tsG_c("\29"))
                                pcall(function() _0x00eb = _0x00e8:GetClass():GetFName():ToString() end)
                                if _0x00e9 and type(_0x00ea) == (__tsG_c("\81\103\122\134\160\174")) then
                                    _0x00e7[#_0x00e7 + 1] = _0x00eb:gsub((__tsG_c("\46\101\119\141\151\185\208\234")), (__tsG_c(""))) .. (__tsG_c("\254")) .. _0x00ea
                                end
                            end)
                        end
                    end)
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\254\19\40\61\120\156\170\180\166\192\35\237\255\98\45")), _0x00e6, table.concat(_0x00e7, (__tsG_c("\10\19"))))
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
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\90\111\132\153\174\195\216\237\2\23\44\65\86\107\128\149\170\191\212\233\254\19\40\61\82\103\124\145\166\187\208\229\250\15\36\57\78\99\120\141\162\183\204\225\246\11\32\53\74\95\116\137\158\179\200\221\242"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\50\70\93\104\123\160\171\190\207\187\6\10\34\56\71\101\115\99\170\178\210\216\245\19\246\47\73\86\113\141\163\188\210\220\235\221\22\60\73\97\70\177\130\133\162\215\5\44\65\79\93\45\113\165\184\202\228\240\201"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\90\111\132\153\174\195\216\237\2\23\44\65\86\107\128\149\170\191\212\233\254\19\40\61\82\103\124\145\166\187\208\229\250\15\36\57\78\99\120\141\162\183\204\225\246\11\32\53\74\95\116\137\158\179\200\221\242"))

    local _0x00f1 = _0x0089(_0x00ee)
    local _0x00f2, _0x00f3 = _0x008e(_0x00ee)
    local _0x00f4 = -1
    if _0x003a(_0x00f2) then
        pcall(function() _0x00f4 = tonumber(_0x00f2.NetworkID) or -1 end)
    end

    local function _0x00f5(_0x00f6)
        if not _0x003a(_0x00f6) then return (__tsG_c("\14\107\56")) end
        local _0x00f7, _0x00f8 = pcall(function() return _0x00f6:GetAddress() end)
        if _0x00f7 and type(_0x00f8) == (__tsG_c("\76\104\117\127\151\185")) and _0x00f8 ~= 0 then return string.format((__tsG_c("\14\107\45\117")), _0x00f8) end
        return (__tsG_c("\14\107\56"))
    end
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\69\88\124\105\161\170\189\221\220\0\24\46\61\91\105\65\87\125\120")) .. tostring(_0x00f3) .. (__tsG_c("\254\32\70\61")) .. _0x009f(_0x00f2) .. (__tsG_c("\254\27\86\130\166\190\203\227\241\228\244\2")) .. tostring(_0x00f4) .. (__tsG_c("\7"))
    if _0x003a(_0x00f2) then
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\73\97\118\153\124\199\235\3\25\40\70\84\62\57\78\99\120\141\162\183\204\225")) .. _0x00f5(_0x00f2)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\73\97\118\153\124\181\231\8\17\44\63\50\115\134\158\178\198\210\240\11\230\225")) .. _0x00f5(_0x00f2.DamageComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\73\97\118\153\124\182\236\1\21\40\78\98\71\136\155\179\199\219\231\5\32\251")) .. _0x00f5(_0x00f2.EffectsComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\73\97\118\153\124\195\235\9\20\42\76\63\101\139\162\182\155\220\239\7\230\225")) .. _0x00f5(_0x00f2.RenderPartsComponent) end)
    end

    -- 1. Приоритетный полный дамп ключевых компонентов машины (Damage, Effects, RenderParts, Movement, Hinged)
    if _0x003a(_0x00f2) then
        local _0x00f9 = {}
        local function _0x00fa(_0x00fb, _0x00fc, _0x00fd)
            if not _0x003a(_0x00fc) then
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\232\48\69\90\82")) .. _0x00fb .. (__tsG_c("\254\48\69\90\60\103\124\173\244\4\28\3"))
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

        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\118\168\201\210\237\0\243\52\71\95\115\135\147\177\204")), _0x00f2.DamageComponent, 260) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\119\173\194\214\233\15\35\8\73\92\116\136\156\168\198\225")), _0x00f2.EffectsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\132\172\202\213\235\13\0\38\76\99\119\92\157\176\200\220\240\252\26\53")), _0x00f2.RenderPartsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\115\188\192\218\245\222\31\50\74\94\114\126\156\183")), _0x00f2.AudioComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\126\176\195\217\250\14\243\52\71\95\115\135\147\177\204")), _0x00f2.LightsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\127\182\192\228\201\10\29\53\73\93\105\135\162")), _0x00f2.ModsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\52\56\80\75\117\182\202\215\239\2")), _0x00f2.Config, 160) end)

        -- Поиск MovementComponent (если есть у WheeledVehicle)
        pcall(function()
            local _0x0102 = _0x00f2.VehicleMovementComponent or _0x00f2.MovementComponent or _0x00f2.VehicleMovement
            if _0x003a(_0x0102) then _0x00fa((__tsG_c("\52\56\80\75\127\182\210\214\243\0\30\57\29\94\113\137\157\177\189\219\246")), _0x0102, 180) end
        end)

        -- Пример компонентов дверей / капота / бампера (по 1 штуке каждого типа)
        pcall(function()
            local _0x0103 = _0x00f2.CachedHingedParts
            if _0x0103 then
                local _0x0104, _0x0105 = pcall(function() return _0x0103:GetArrayNum() end)
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\232\48\69\90\82\157\161\185\180\222\17\40\66\84\104\97\151\177\191\210\230\231\13\51\74\94\32\61\152\180\193\166")) .. tostring(_0x0104 and _0x0105 or (__tsG_c("\67\101\122"))) .. (__tsG_c("\7\19\69\90\111"))
                if _0x0104 and type(_0x0105) == (__tsG_c("\76\104\117\127\151\185")) and _0x0105 > 0 then
                    local _0x0106 = _0x0103[1]
                    if type(_0x0106) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x0106.get then _0x0106 = _0x0106:get() end
                    if _0x003a(_0x0106) then _0x00fa((__tsG_c("\52\56\80\75\117\168\191\217\235\255\248\46\72\86\105\125\126\164\202\225\245\242\221\30")), _0x0106, 140) end
                end
            end
        end)
        pcall(function() if _0x003a(_0x00f2.door_lf_dummy) then _0x00fa((__tsG_c("\52\56\80\75\150\182\203\227\229\7\22\36\62\100\113\134\167\99\128\177\241\6\30\4\69\88\112\132\152\164\194\221\167")), _0x00f2.door_lf_dummy, 140) end end)
        pcall(function() if _0x003a(_0x00f2.bump_front_dummy) then _0x00fa((__tsG_c("\52\56\80\75\148\188\201\225\229\1\34\52\72\99\99\125\163\176\197\230\162\191\240\38\74\76\99\125\139\161\192\206\206\244\26\49\251")), _0x00f2.bump_front_dummy, 140) end end)

        -- Дамп всех НЕ-VehiclePartMeshComponent свойств самого актора veh
        local _0x0107 = { seen = _0x00f9, list = {} }
        pcall(function()
            local _0x0108 = _0x00f2:GetAddress()
            if _0x0108 and _0x0108 ~= 0 then _0x00f9[_0x0108] = true end
        end)
        _0x00c9(_0x00f0, (__tsG_c("\52\56\80\102\117\147\161\208\199\222\4\20\44\78\82\104\124\162\165\178\213\223\11\20\43\45\83")), _0x00f2, false, 180, _0x0107)
        for _0x0109 = 1, _0x0006(#_0x0107.list, 12) do
            _0x00c9(_0x00f0, _0x0107.list[_0x0109].label, _0x0107.list[_0x0109].obj, false, 120, nil)
        end
    end

    -- 2. КЛЮЧЕВОЕ: дамп записи VehiclePool.Items[vehNetId] (VehicleHandle / сетевое состояние машины!)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\61\136\140\164\186\201\231\245\36\42\62\83\101\78\136\166\193\212\240\204\233\36\80\116\140\153\177\191\178\194\208")) .. tostring(_0x00f4) .. (__tsG_c("\7\19\69\90\111"))
    local _0x010a = _0x0042((__tsG_c("\52\88\112\134\149\179\193\193\245\10\28")), os and os.clock and os.clock() or 0.0)
    if _0x003a(_0x010a) then
        local _0x010b, _0x010c = pcall(function() return _0x010a.Items end)
        if _0x010b and _0x010c then
            local _0x010d, _0x010e, _0x010f, _0x0110 = nil, nil, nil, 0
            pcall(function()
                _0x010c:ForEach(function(_0x0111, _0x0112)
                    if _0x0110 >= 512 then return end
                    _0x0110 = _0x0110 + 1
                    local _0x0113 = (type(_0x0111) == (__tsG_c("\76\104\117\127\151\185"))) and _0x0111 or (_0x0111 and _0x0111.get and _0x0111:get())
                    local _0x0114 = (type(_0x0112) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x0112.get) and _0x0112:get() or _0x0112
                    if _0x003a(_0x0114) then
                        if not _0x010e then _0x010e = _0x0114; _0x010f = _0x0113 end
                        if _0x0113 == _0x00f4 then _0x010d = _0x0114 end
                    end
                end)
            end)
            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\254\19\94\130\154\176\191\221\235\235\31\52\70\29\77\141\147\176\203\141\229\6\33\47\74\40\37\121\86\95\193\202\242\246\16\34\54\36\33\132\82\91\182\206\236\2\24\2\50\32\29\128")),
                _0x0110, tostring(_0x010d ~= nil), tostring(_0x010f))
            local _0x0115 = _0x010d or _0x010e
            if _0x003a(_0x0115) then
                local _0x0116 = { seen = {}, list = {} }
                _0x00c9(_0x00f0, (__tsG_c("\52\56\80\102\117\147\161\208\214\234\255\17\57\55\69\103\114\143\157\200")) .. tostring(_0x010d and _0x00f4 or _0x010f) .. (__tsG_c("\59")), _0x0115, false, 260, _0x0116)
                for _0x0117 = 1, _0x0006(#_0x0116.list, 10) do
                    _0x00c9(_0x00f0, _0x0116.list[_0x0117].label, _0x0116.list[_0x0117].obj, false, 140, nil)
                end
            end
        else
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\94\130\154\176\191\221\235\235\31\52\70\29\77\141\147\176\203\141\247\5\30\38\55\79\97\119\150\164"))
        end
    else
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\94\130\154\176\191\221\235\235\31\52\70\15\114\136\162\99\190\220\247\5\16"))
    end

    -- 3. Список всех HassleOnline GameInstanceSubsystem и UserInterfaceDataModel (ищем HUD HP машины / RPC)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\61\122\136\175\196\210\224\15\20\40\59\77\103\115\99\171\194\196\234\5\20\42\48\77\104\74\124\145\166"))
    pcall(function()
        local _0x0118, _0x0119 = pcall(FindAllOf, (__tsG_c("\37\84\117\130\123\181\207\229\231\9\19\42\45\100\102\140\167\182\204\210\239")))
        if _0x0118 and type(_0x0119) == (__tsG_c("\82\84\106\137\151")) then
            for _0x011a = 1, _0x0006(#_0x0119, 128) do
                local _0x011b = _0x0119[_0x011a]
                if _0x003a(_0x011b) and not _0x003e(_0x011b) then
                    local _0x011c = _0x00a3(_0x011b)
                    if _0x011c:find((__tsG_c("\38\84\123\144\158\172\171\223\242\4\30\42")), 1, true) then
                        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\91\114\116\154\181\196\192\187")) .. _0x011c .. (__tsG_c("\254\111\40")) .. _0x009f(_0x011b)
                        if _0x00b6(_0x011c) or _0x011c:lower():find((__tsG_c("\76\88\124")), 1, true) or _0x011c:lower():find((__tsG_c("\80\99\107")), 1, true) or _0x011c:lower():find((__tsG_c("\81\108\118\128")), 1, true) then
                            _0x00c9(_0x00f0, (__tsG_c("\49\72\74\112\139\154\150")) .. _0x011c, _0x011b, true, 120, nil)
                        end
                    end
                end
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    -- 2.5. Дамп элементов GameNetworkSubsystem.RPCHandlers
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\61\121\136\169\182\229\233\245\25\49\62\86\100\141\150\173\175\213\240\255\21\27\56\32\103\122\130\156\202\236\247\20\34\68\90\28\78\99\120"))
    pcall(function()
        local _0x011d = _0x0042((__tsG_c("\37\84\117\130\128\172\208\232\245\13\27\24\79\81\119\146\161\183\189\218")), os and os.clock and os.clock() or 0.0)
        if _0x003a(_0x011d) then
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\73\97\118\153\124\184\231\8\21\19\63\99\123\136\160\174\171\226\228\10\37\52\74\80\109\79\74")) .. _0x00f5(_0x011d)
            local _0x011e = _0x011d.RPCHandlers
            if _0x011e then
                local _0x011f, _0x0120 = pcall(function() return _0x011e:GetArrayNum() end)
                local _0x0121 = (_0x011f and type(_0x0120) == (__tsG_c("\76\104\117\127\151\185"))) and _0x0006(_0x0120, 64) or 0
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\90\109\117\143\189\223\234\7\21\55\77\15\103\136\163\177\204\141\191\183")) .. tostring(_0x0121)
                local _0x0122 = 0
                pcall(function()
                    _0x011e:ForEach(function(_0x0123, _0x0124)
                        _0x0122 = _0x0122 + 1
                        if _0x0122 > 64 then return end
                        local _0x0125 = (type(_0x0124) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x0124.get) and _0x0124:get() or _0x0124
                        if _0x003a(_0x0125) then
                            local _0x0126 = _0x00a3(_0x0125)
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\254\19\99\66\150\164\124\150\249\187\216\234\77\24")), _0x0122, _0x0126, _0x00f5(_0x0125))
                            if _0x00b6(_0x0126) then
                                _0x00c9(_0x00f0, (__tsG_c("\48\67\75\124\122\136\170\181\210\224\2\255")) .. _0x0126, _0x0125, false, 80, nil)
                            end
                        else
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\254\19\99\66\150\164\124\227\231\18\237\234\77")), _0x0122, _0x00a9(_0x0125))
                        end
                    end)
                end)
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\27\48\69\61\122\136\175\196\210\224\15\20\40\59\77\103\115\99\173\182\162\219\237\21\23\11\77\100\110\132\160\188\158\208\229\250"))
    pcall(function()
        local _0x0127, _0x0128 = pcall(FindAllOf, (__tsG_c("\51\102\109\143\123\181\208\214\248\1\17\40\63\51\101\141\143\144\199\209\231\3")))
        if _0x0127 and type(_0x0128) == (__tsG_c("\82\84\106\137\151")) then
            for _0x0129 = 1, _0x0006(#_0x0128, 128) do
                local _0x012a = _0x0128[_0x0129]
                if _0x003a(_0x012a) and not _0x003e(_0x012a) then
                    local _0x012b = _0x00a3(_0x012a)
                    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\254\19\85\108\118\140\168\171\166")) .. _0x012b
                    if _0x00b6(_0x012b) or _0x012b:lower():find((__tsG_c("\81\99\109\130\150")), 1, true) or _0x012b:lower():find((__tsG_c("\70\104\108")), 1, true) then
                        _0x00c9(_0x00f0, (__tsG_c("\43\66\76\98\126\129")) .. _0x012b, _0x012a, false, 80, nil)
                    end
                end
            end
        end
    end)

    local _0x012c = (type(_0x00ef) == (__tsG_c("\81\103\122\134\160\174")) and _0x00ef ~= (__tsG_c(""))) and _0x00ef or (__tsG_c(""))
    local _0x012d = _0x012c .. (__tsG_c("\84\88\112\124\150\188\201\225\180\15\40\57"))
    local _0x012e = io.open(_0x012d, (__tsG_c("\85")))
    if not _0x012e then
        _0x012d = (__tsG_c("\84\88\112\124\150\188\201\225\180\15\40\57"))
        _0x012e = io.open(_0x012d, (__tsG_c("\85")))
    end
    if _0x012e then
        _0x012e:write(table.concat(_0x00f0, (__tsG_c("\232"))) .. (__tsG_c("\232")))
        _0x012e:close()
        print((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\48\84\108\130\145\175\189\141\230\0\13\40\68\90\115\137\147\162\116\205\243\0\24\221\72\25\28\132\135\177\181\201\154\188\226\217")) .. tostring(_0x012d) .. (__tsG_c("\254\27")) .. tostring(#_0x00f0) .. (__tsG_c("\254\95\113\139\151\186\133\123")))
        return true, _0x012d
    end
    print((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\32\80\109\133\147\167\120\225\241\183\35\51\63\95\101\53\160\164\188\200\226\8\21\45\0\91\116\133\48")))
    return false, nil
end

-- Починка транспорта:
--   1) Визуал и дым в Lua (исправлены баги с пропаданием капота и вывернутой дверью).
--   2) Реальный C++ 1000 HP + авто-скан смещений через локальный x64-хелпер Tools/VehRepairHelper.exe
--      (общение через файлы veh_cmd.txt / veh_res.txt / veh_helper.alive без консоли и фризов).
local _0x012f = {
    (__tsG_c("\85\92\118\129\165\170\206\214\235\9\15\41\79\92\113\146")), (__tsG_c("\66\98\119\143\145\179\194\208\234\16\29\50\83")), (__tsG_c("\66\98\119\143\145\185\194\208\234\16\29\50\83")),
    (__tsG_c("\66\98\119\143\145\179\206\208\234\16\29\50\83")), (__tsG_c("\66\98\119\143\145\185\206\208\234\16\29\50\83")), (__tsG_c("\64\98\119\145\145\171\209\222\243\20")),
    (__tsG_c("\64\98\118\139\151\187\187\213\251\8\29\62")), (__tsG_c("\64\104\117\141\145\173\206\224\244\15\15\41\79\92\113\146")), (__tsG_c("\64\104\117\141\145\185\193\210\248\250\20\58\71\92\125")),
}
local _0x0130 = {
    (__tsG_c("\66\98\119\143\145\179\194\208\234\16\29\50\83")), (__tsG_c("\66\98\119\143\145\185\194\208\234\16\29\50\83")), (__tsG_c("\66\98\119\143\145\179\206\208\234\16\29\50\83")),
    (__tsG_c("\66\98\119\143\145\185\206\208\234\16\29\50\83")), (__tsG_c("\64\98\119\145\145\171\209\222\243\20")), (__tsG_c("\64\98\118\139\151\187\187\213\251\8\29\62")),
}

local function _0x0131(_0x0132)
    if not _0x003a(_0x0132) then return 0 end
    local _0x0133, _0x0134 = pcall(function() return _0x0132:GetAddress() end)
    return (_0x0133 and type(_0x0134) == (__tsG_c("\76\104\117\127\151\185"))) and _0x0134 or 0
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
        if type(_0x013c.GetArchetype) == (__tsG_c("\68\104\118\128\166\176\203\223")) then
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
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0153.parent, FName((__tsG_c("\44\98\118\130"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0153.loc,
                            _0x0153.rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                elseif _0x0156 and _0x003a(_0x014c) then
                    pcall(function() _0x0149:K2_AttachToComponent(_0x014c, FName((__tsG_c("\44\98\118\130"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0154,
                            _0x0155 or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                else
                    -- Крепим к самому *_dummy (он уже стоит точно на петле капота/двери/бампера!)
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0140, FName((__tsG_c("\44\98\118\130"))), 0, 0, 0, false) end)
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
            for _0x015f = 1, (_0x015d and type(_0x015e) == (__tsG_c("\76\104\117\127\151\185")) and _0x0006(_0x015e, 32) or 0) do
                local _0x0160 = _0x015c[_0x015f]
                if type(_0x0160) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x0160.get then _0x0160 = _0x0160:get() end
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

    local _0x016b = (type(_0x0167) == (__tsG_c("\81\103\122\134\160\174")) and _0x0167 ~= (__tsG_c(""))) and _0x0167 or (__tsG_c(""))
    local _0x016c = io.open(_0x016b .. (__tsG_c("\84\88\112\124\154\172\200\225\235\13\222\38\70\88\122\126")), (__tsG_c("\80")))
    if not _0x016c then return _0x0169 end
    local _0x016d = _0x016c:read((__tsG_c("\8\95")))
    _0x016c:close()
    if type(_0x016d) ~= (__tsG_c("\81\103\122\134\160\174")) then return _0x0169 end
    _0x016d = _0x016d:gsub((__tsG_c("\60\226\195\220")), (__tsG_c(""))):gsub((__tsG_c("\235\23")), (__tsG_c("")))

    local _0x016e, _0x016f, _0x0170, _0x0171, _0x0172, _0x0173 = _0x016d:match((__tsG_c("\60\27\45\129\93\112\216\153\225\249\44\34\5\24\128\65\137\161\212\202\173\192\40\233\49\73\124\114\85\104\208\145\217\241\36\26\253\16\120\57\84\101\121\137")))
    local _0x0174 = tonumber(_0x016e)
    local _0x0175 = os and os.time and os.time() or 0
    if _0x0174 and _0x0175 > 0 and _0x0004(_0x0175 - _0x0174) <= 6 then
        local _0x0176, _0x0177 = _0x0173, nil
        if type(_0x0173) == (__tsG_c("\81\103\122\134\160\174")) then
            local _0x0178, _0x0179 = _0x0173:match((__tsG_c("\60\27\99\123\174\164\135\154\2\195\11\35\86\76\47\66\82")))
            if _0x0178 then _0x0176, _0x0177 = _0x0178, _0x0179 end
        end
        _0x0169.alive = true
        _0x0169.attached = (_0x016f == (__tsG_c("\31\71\92\94\117\143\161\181")))
        _0x0169.accessDenied = (_0x016f == (__tsG_c("\31\54\75\98\133\154\187\181\203\233\249\10\30")))
        _0x0169.isV6 = (_0x0177 == (__tsG_c("\84\42")) or _0x0177 == (__tsG_c("\84\41")))
        _0x0169.hpCount = tonumber(_0x0171) or 0
        _0x0169.scanStep = tonumber(_0x0172) or 0
        _0x0169.offsetStr = (_0x0176 and _0x0176 ~= (__tsG_c(""))) and _0x0176 or (__tsG_c("\51\65\91\98\134"))

        -- Если в фоне остался старый до-v6 хелпер с пустым оффсетом — отправляем QUIT не более 1 раза
        if not _0x0169.isV6 and _0x0169.hpCount == 0 and not _0x0039.sentStaleQuit then
            _0x0039.sentStaleQuit = true
            local _0x017a = io.open(_0x016b .. (__tsG_c("\84\88\112\124\149\180\192\159\250\19\36")), (__tsG_c("\85")))
            if _0x017a then _0x017a:write((__tsG_c("\47\72\81\113\60"))); _0x017a:close() end
        end
    end
    return _0x0169
end

function _0x0001.sendVehHelperCmd(_0x017b, _0x017c, _0x017d)
    local _0x017e = (type(_0x017c) == (__tsG_c("\81\103\122\134\160\174")) and _0x017c ~= (__tsG_c(""))) and _0x017c or (__tsG_c(""))
    local _0x017f = _0x0001.getVehHelperStatus(_0x017e, true)
    if not _0x017f.alive then
        return false, (__tsG_c("\44\66\103\101\119\147\172\182\216"))
    end

    local _0x0180 = _0x017d
    if _0x017d == (__tsG_c("\49\65\73\109\99")) or _0x017d == (__tsG_c("\49\65\73\109\100")) or _0x017d == (__tsG_c("\48\56\88\94\123\153")) then
        local _0x0181 = _0x008e(_0x017b)
        if not _0x003a(_0x0181) then
            return false, (__tsG_c("\44\66\103\115\119\143\165\180\210\224"))
        end
        local _0x0182 = _0x0131(_0x0181)
        local _0x0183 = 0
        pcall(function() if _0x003a(_0x0181.DamageComponent) then _0x0183 = _0x0131(_0x0181.DamageComponent) end end)
        if _0x0182 == 0 and _0x0183 == 0 then
            return false, (__tsG_c("\44\66\103\94\118\139\174"))
        end
        _0x0180 = string.format((__tsG_c("\3\102\40\77\170\108\180\145\182\19\213\29")), _0x017d, _0x0182, _0x0183)
    end

    pcall(function() os.remove(_0x017e .. (__tsG_c("\84\88\112\124\164\172\207\159\250\19\36"))) end)
    local _0x0184 = io.open(_0x017e .. (__tsG_c("\84\88\112\124\149\180\192\159\250\19\36")), (__tsG_c("\85")))
    if not _0x0184 then return false, (__tsG_c("\39\66\103\98\132\153")) end
    _0x0184:write(_0x0180 .. (__tsG_c("\232")))
    _0x0184:close()
    _0x0039.vehHelperPending = true
    _0x0039.vehHelperPollT = 0.0
    return true, (__tsG_c("\49\56\86\113"))
end

function _0x0001.pollVehHelperResult(_0x0185, _0x0186, _0x0187)
    if not _0x0039.vehHelperPending then return nil end
    if (_0x0187 - _0x0039.vehHelperPollT) < 0.06 then return nil end
    _0x0039.vehHelperPollT = _0x0187

    local _0x0188 = (type(_0x0185) == (__tsG_c("\81\103\122\134\160\174")) and _0x0185 ~= (__tsG_c(""))) and _0x0185 or (__tsG_c(""))
    local _0x0189 = io.open(_0x0188 .. (__tsG_c("\84\88\112\124\164\172\207\159\250\19\36")), (__tsG_c("\80")))
    if not _0x0189 then return nil end
    local _0x018a = _0x0189:read((__tsG_c("\8\95")))
    _0x0189:close()
    pcall(function() os.remove(_0x0188 .. (__tsG_c("\84\88\112\124\164\172\207\159\250\19\36"))) end)
    _0x0039.vehHelperPending = false

    if type(_0x018a) ~= (__tsG_c("\81\103\122\134\160\174")) or _0x018a == (__tsG_c("")) then return nil end
    _0x018a = _0x018a:gsub((__tsG_c("\60\226\195\220")), (__tsG_c(""))):gsub((__tsG_c("\235\23")), (__tsG_c("")))
    local _0x018b, _0x018c, _0x018d = _0x018a:match((__tsG_c("\60\27\99\123\174\164\135\154\2\195\11\35\86\76\47\66\170\107\134\151\171\187")))
    if not _0x018d then _0x018d = _0x018a; _0x018b = (__tsG_c("\45\62")) end
    local _0x018e = (_0x018b == (__tsG_c("\45\62"))) and (_0x0186 or _0x002a.hpHigh) or _0x002a.hpLow
    _0x0001.pushToast(_0x018d, _0x018e, 3.2)
    _0x0001.getVehHelperStatus(_0x0188, true)
    return _0x018b, _0x018c, _0x018d
end

function _0x0001.repairVehicle(_0x018f, _0x0190)
    local _0x0191 = _0x008e(_0x018f)
    if not _0x003a(_0x0191) then return false, (__tsG_c("\44\66\103\115\119\143\165\180\210\224")) end

    -- 1. Визуал, дым, оторванный капот и вывернутые двери
    _0x0157(_0x0191)

    -- 2. Нативное C++ здоровье 1000 HP (если запущен хелпер и выполнен 2-шаговый скан)
    local _0x0192 = _0x0001.getVehHelperStatus(_0x0190, true)
    if _0x0192.alive and _0x0192.hpCount > 0 then
        local _0x0193 = _0x0001.sendVehHelperCmd(_0x018f, _0x0190, (__tsG_c("\48\56\88\94\123\153")))
        if _0x0193 then return true, (__tsG_c("\48\56\88\94\123\153\187\196\203\233\4")) end
    elseif _0x0192.alive then
        return true, (__tsG_c("\44\56\77\97\145\154\159\178\212"))
    end
    return true, (__tsG_c("\52\60\91\114\115\147\187\192\212\231\9"))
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
            pcall(function() _0x019d:SetPhysicsAngularVelocityInDegrees({ X = 0.0, Y = 0.0, Z = 0.0 }, false, FName((__tsG_c("\44\98\118\130")))) end)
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

    local _0x01a0, _0x01a1 = pcall(FindAllOf, (__tsG_c("\36\92\122\130\137\172\189\225\245\9\244\42\64\88\114\130\162\172\199\219")))
    if not (_0x01a0 and type(_0x01a1) == (__tsG_c("\82\84\106\137\151"))) then return 0 end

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
                    local _0x01aa = (_0x01a8 and type(_0x01a9) == (__tsG_c("\76\104\117\127\151\185"))) and _0x0006(_0x01a9, 16) or 0
                    if _0x01aa <= 0 then return end

                    local _0x01ab = _0x0039.weaponOrig[_0x01a6]
                    if not _0x01ab then _0x01ab = {}; _0x0039.weaponOrig[_0x01a6] = _0x01ab end

                    for _0x01ac = 1, _0x01aa do
                        local _0x01ad = _0x01a7[_0x01ac]
                        if _0x01ad then
                            if type(_0x01ad) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x01ad.get then _0x01ad = _0x01ad:get() end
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
local _0x01b0 = { (__tsG_c("\44\84\117\130")), (__tsG_c("\46\95\105\150\151\185\170\210\243\0")), (__tsG_c("\44\92\107\136\160\168\201\214")), (__tsG_c("\44\92\107\136")), (__tsG_c("\34\92\123\141\158\168\213\191\231\8\21")), (__tsG_c("\33\91\105\143\147\170\208\214\248\233\17\50\63")) }

local function _0x01b1(_0x01b2)
    if not _0x003a(_0x01b2) then return nil end
    for _0x01b3 = 1, #_0x01b0 do
        local _0x01b4 = _0x01b0[_0x01b3]
        local _0x01b5, _0x01b6 = pcall(function() return _0x01b2[_0x01b4] end)
        if _0x01b5 and _0x01b6 ~= nil then
            local _0x01b7 = _0x0050(_0x01b6)
            if _0x01b7 and #_0x01b7 >= 2 and #_0x01b7 <= 48 and not _0x01b7:find((__tsG_c("\34\88\110\126\167\179\208\208\229")), 1, true) then
                return _0x01b4, _0x01b7
            end
        end
    end
    local _0x01b8, _0x01b9 = pcall(function() return _0x01b2.PlayerState end)
    if _0x01b8 and _0x003a(_0x01b9) then
        local _0x01ba, _0x01bb = pcall(function() return _0x01b9.PlayerNamePrivate end)
        if _0x01ba and _0x01bb ~= nil then
            local _0x01bc = _0x0050(_0x01bb)
            if _0x01bc and #_0x01bc >= 2 and #_0x01bc <= 48 then return (__tsG_c("\61\82\88\112\145\166")), _0x01bc end
        end
    end
    return false, nil
end

local function _0x01bd(_0x01be, _0x01bf)
    if not _0x01bf or not _0x003a(_0x01be) then return nil end
    if _0x01bf == (__tsG_c("\61\82\88\112\145\166")) then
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
        if _0x01c7 and #_0x01c7 >= 2 and #_0x01c7 <= 48 and not _0x01c7:find((__tsG_c("\34\88\110\126\167\179\208\208\229")), 1, true) then return _0x01c7 end
    end
    return nil
end

local function _0x01c8(_0x01c9)
    local _0x01ca = _0x0042((__tsG_c("\46\95\105\150\151\185\172\224\245\7")), _0x01c9)
    if not _0x003a(_0x01ca) then return end
    local _0x01cb, _0x01cc = pcall(function() return _0x01ca.Items end)
    if not (_0x01cb and _0x01cc) then return end

    local _0x01cd, _0x01ce = 0, nil
    pcall(function()
        _0x01cc:ForEach(function(_0x01cf, _0x01d0)
            if _0x01cd >= 512 then return end
            local _0x01d1 = (type(_0x01cf) == (__tsG_c("\76\104\117\127\151\185"))) and _0x01cf or (_0x01cf and _0x01cf.get and _0x01cf:get())
            local _0x01d2 = (type(_0x01d0) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x01d0.get) and _0x01d0:get() or _0x01d0
            if type(_0x01d1) == (__tsG_c("\76\104\117\127\151\185")) and _0x01d1 >= 0 and _0x003a(_0x01d2) then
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
        print(string.format((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\42\91\101\146\147\181\168\220\241\3\204\16\33\37\32\58\142\95\124\220\223\0\24\41\55\7\69\85\99\96\195\142\132")), _0x01cd, tostring(_0x01ce)))
    end
end

local function _0x01dd(_0x01de, _0x01df)
    if not _0x01de then return end
    if type(_0x01de) == (__tsG_c("\83\102\109\143\150\168\208\210")) and _0x01de.get then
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
    local _0x01e9 = _0x0042((__tsG_c("\44\84\117\130\162\179\189\229\235\232\31\41\63\91")), _0x01e8)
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
            print(string.format((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\40\80\113\126\158\175\185\225\231\228\27\37\59\87\32\100\117\121\116\142\226\179\208\226\69\7\87\54\138\152\121\111")),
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
    if not (_0x020e and type(_0x020f) == (__tsG_c("\76\104\117\127\151\185")) and _0x020f > 0 and _0x020f < 512) then return nil end
    local _0x0210 = {}
    for _0x0211 = 0, _0x020f - 1 do
        local _0x0212, _0x0213 = pcall(function() return _0x020d:GetBoneName(_0x0211) end)
        if _0x0212 and _0x0213 then
            local _0x0214 = _0x0050(_0x0213)
            if _0x0214 and _0x0214 ~= (__tsG_c("")) then
                local _0x0215 = _0x0214:lower()
                if not _0x0210.head and (_0x0215 == (__tsG_c("\70\88\105\129")) or _0x0215:find((__tsG_c("\70\88\105\129")), 1, true)) then _0x0210.head = _0x0214
                elseif not _0x0210.chest and (_0x0215 == (__tsG_c("\81\99\113\139\151\166\140\164")) or _0x0215 == (__tsG_c("\81\99\113\139\151\166\140\163")) or _0x0215 == (__tsG_c("\81\99\113\139\151\121")) or _0x0215:find((__tsG_c("\81\99\113\139\151")), 1, true)) then _0x0210.chest = _0x0214
                elseif not _0x0210.pelvis and (_0x0215 == (__tsG_c("\78\88\116\147\155\186")) or _0x0215 == (__tsG_c("\70\92\120\144")) or _0x0215:find((__tsG_c("\78\88\116\147\155\186")), 1, true)) then _0x0210.pelvis = _0x0214 end
            end
        end
    end
    if _0x0210.head or _0x0210.chest or _0x0210.pelvis then _0x0039.boneNames = _0x0210 end
    return _0x0039.boneNames
end

local function _0x0216(_0x0217, _0x0218)
    if not (_0x003a(_0x0217) and type(_0x0218) == (__tsG_c("\81\103\122\134\160\174"))) then return nil end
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
    local _0x0225 = _0x0042((__tsG_c("\33\101\119\144\165\175\189\218\248\232\31\41\63\91")), _0x0223)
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
        print(string.format((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\61\97\115\140\161\171\185\214\244\209\204\233\251\25\49\123\86\95\121\151\175\249\209\199")), _0x022a, _0x022b))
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
        local _0x0240 = StaticFindObject((__tsG_c("\13\58\105\138\151\118\165\223\246\16\36\244\27\82\120\130\157\177\203\156\197\248\25\38\72\76\47\94\107\158\151\202\235\248\26\30\30\86\107\124\84\132\145\196\189\240\17\30\64\68\68\124\145\162")))
        if _0x003a(_0x0240) then _0x0039.iaLook = _0x0240 end
    end
    local _0x0241 = _0x0042((__tsG_c("\35\97\112\126\160\170\193\213\207\9\32\58\78\59\115\124\143\175\168\217\227\16\17\51\41\96\98\136\163\178\200\206\235")), _0x023f)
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
        local _0x0249 = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\203\9\24\38\72\82\105\125\119\177\200\226\246\197\240\38\60\76\117\129\158\158\179\174\236\251\9\43\53\76\96\90\148\171\197\217\198\248\6\43\47\85\113")))
        if _0x003a(_0x0249) then
            local _0x024a = _0x0249:MakeInputActionValueOfType(_0x0245, _0x0246, 0.0, 2)
            _0x0243:InjectInputForAction(_0x0244, _0x024a, {}, {})
        else
            error((__tsG_c("\76\98\40\98\160\175\189\223\233\0\20\14\72\95\121\141\122\172\186\223\227\9\37")))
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
    local _0x0257 = _0x0042((__tsG_c("\46\95\105\150\151\185\159\210\243\0\34\38\27\82\120\136\160")), _0x0253)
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
    local _0x028e = _0x0042((__tsG_c("\46\88\108\109\161\182\200")), _0x0289)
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
        local _0x0293, _0x0294 = pcall(FindAllOf, (__tsG_c("\46\88\108")))
        if _0x0293 and type(_0x0294) == (__tsG_c("\82\84\106\137\151")) then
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
                                _0x029e.isLocal = _0x02a0:IsA((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\222\13\46\59\55\111\120\139\171\164\213\223\12\13\47"))) == true
                                _0x029e.isNpc   = _0x02a0:IsA((__tsG_c("\13\70\107\143\155\183\208\160\206\252\35\56\70\84\83\135\154\172\198\210\176\216\15\53\69\93\80\122\142\135\181\215\226\255\13"))) == true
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
        _0x02b2 = (_0x02a5:IsInputKeyDown({ KeyName = FName((__tsG_c("\42\88\110\145\127\182\209\228\235\221\37\57\78\94\114"))) }) == true)
    end)
    _0x0039.isAds = _0x02af or (_0x02a6.key_aim_ue == (__tsG_c("\48\92\111\133\166\148\203\230\249\0\242\58\78\99\115\135")) and _0x02b1)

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

local function _0x02ce(_0x02cf, _0x02d0, _0x02d1)
    _0x02d1 = _0x02d1 or 0.0
    local _0x02d2 = _0x02cf.halfH
    -- head slightly lower than before (skull top was too high), plus user voff
    local _0x02d3 = (_0x02d0 == 1 and (_0x02cf.z + _0x02d2 * 0.60))
        or (_0x02d0 == 2 and (_0x02cf.z + _0x02d2 * 0.24))
        or (_0x02cf.z - _0x02d2 * 0.12)

    if _0x02cf.dist and _0x02cf.dist > 180.0 then
        return _0x02cf.x, _0x02cf.y, _0x02d3 + _0x02d1
    end

    local _0x02d4 = nil
    pcall(function()
        local _0x02d5 = _0x02cf.pedRef.mesh
        if _0x003a(_0x02d5) then
            local _0x02d6 = _0x020c(_0x02d5)
            if _0x02d6 then
                local _0x02d7 = (_0x02d0 == 1 and _0x02d6.head) or (_0x02d0 == 2 and _0x02d6.chest) or _0x02d6.pelvis
                if _0x02d7 then _0x02d4 = _0x0216(_0x02d5, _0x02d7) end
            end
        end
    end)
    -- head bone pivot sits at the skull base/top; drop a touch toward the face so
    -- shots land ON the head, not above it
    if _0x02d4 then
        local _0x02d8 = _0x02d4.z + _0x02d1
        if _0x02d0 == 1 then _0x02d8 = _0x02d8 - _0x02d2 * 0.06 end
        return _0x02d4.x, _0x02d4.y, _0x02d8
    end
    return _0x02cf.x, _0x02cf.y, _0x02d3 + _0x02d1
end

local function _0x02d9(_0x02da, _0x02db, _0x02dc, _0x02dd, _0x02de)
    local _0x02df = {}
    local _0x02e0, _0x02e1, _0x02e2
    if _0x003a(_0x02db) then
        _0x02e0, _0x02e1, _0x02e2 = pcall(function()
            return _0x02db:ProjectWorldLocationToWidgetPosition(_0x02da, { X = _0x02dc, Y = _0x02dd, Z = _0x02de }, _0x02df, false)
        end)
    else
        _0x02e0, _0x02e1, _0x02e2 = pcall(function()
            return _0x02da:ProjectWorldLocationToScreen({ X = _0x02dc, Y = _0x02dd, Z = _0x02de }, _0x02df, false)
        end)
    end
    if not (_0x02e0 and _0x02e1 == true) then return nil, nil end
    local _0x02e3, _0x02e4 = _0x02df.X, _0x02df.Y
    if not (_0x000e(_0x02e3) and _0x000e(_0x02e4)) and (type(_0x02e2) == (__tsG_c("\82\84\106\137\151")) or type(_0x02e2) == (__tsG_c("\83\102\109\143\150\168\208\210"))) then
        _0x02e3, _0x02e4 = _0x02e2.X, _0x02e2.Y
    end
    if not (_0x000e(_0x02e3) and _0x000e(_0x02e4)) then return nil, nil end
    return _0x02e3, _0x02e4
end

local function _0x02e5(_0x02e6)
    if _0x02e6.hidden then return end
    _0x0058(_0x02e6.glow1, 1); _0x0058(_0x02e6.neonBox, 1); _0x0058(_0x02e6.fill, 1)
    for _0x02e7 = 1, 8 do _0x0058(_0x02e6.fg[_0x02e7], 1); _0x0058(_0x02e6.bg[_0x02e7], 1) end
    _0x0058(_0x02e6.hpBg, 1); _0x0058(_0x02e6.hpTrail, 1); _0x0058(_0x02e6.hpFill, 1)
    _0x0058(_0x02e6.armBg, 1); _0x0058(_0x02e6.armFill, 1)
    _0x0058(_0x02e6.pill, 1); _0x0058(_0x02e6.cleanText, 1)
    _0x0058(_0x02e6.botLabel, 1); _0x0058(_0x02e6.line, 1)
    _0x02e6.hidden = true
end

local function _0x02e8()
    for _0x02e9 = 1, #_0x0039.slots do _0x02e5(_0x0039.slots[_0x02e9]) end
    for _0x02ea = 1, #_0x0039.arrows do _0x0058(_0x0039.arrows[_0x02ea].img, 1) end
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
    _0x0033 = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0034    = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0035    = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0036  = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0037  = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0038  = setmetatable({}, { __mode = (__tsG_c("\73")) })
    _0x0039.cachedSingletons = {}; _0x0039.singletonRetry = {}; _0x0039.cachedPeds = {}
    _0x0039.iaLook = nil; _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil
end

function _0x0001.isAlive()
    return _0x003a(_0x0039.hud) and _0x003a(_0x0039.canvas)
end

local function _0x02eb()
    local _0x02ec, _0x02ed = pcall(FindAllOf, (__tsG_c("\51\102\109\143\137\176\192\216\235\15")))
    if not (_0x02ec and type(_0x02ed) == (__tsG_c("\82\84\106\137\151"))) then return end
    local _0x02ee = 0
    for _0x02ef = 1, _0x0006(#_0x02ed, 256) do
        local _0x02f0 = _0x02ed[_0x02ef]
        if _0x003a(_0x02f0) and not _0x003e(_0x02f0) then
            local _0x02f1 = false
            local _0x02f2, _0x02f3 = pcall(function() return _0x02f0:GetFullName() end)
            if _0x02f2 and type(_0x02f3) == (__tsG_c("\81\103\122\134\160\174")) and _0x02f3:find((__tsG_c("\50\102\125\136\155\192\203\222\239\227\37\41")), 1, true) then _0x02f1 = true end
            if not _0x02f1 then
                pcall(function()
                    local _0x02f4 = _0x02f0.WidgetTree
                    if _0x003a(_0x02f4) and _0x003a(_0x02f4.RootWidget) and _0x02f4.RootWidget:IsA((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\29\80\114\143\143\182\168\206\240\252\24"))) then
                        local _0x02f5 = _0x02f4.RootWidget.Slots
                        if _0x02f5 and type(_0x02f5:GetArrayNum()) == (__tsG_c("\76\104\117\127\151\185")) and _0x02f5:GetArrayNum() > 140 then _0x02f1 = true end
                    end
                end)
            end
            if _0x02f1 then
                pcall(function() _0x02f0:SetVisibility(1); _0x02f0:RemoveFromParent(); _0x02ee = _0x02ee + 1 end)
            end
        end
    end
    if _0x02ee > 0 then print(string.format((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\61\91\105\122\156\168\188\141\245\11\13\45\59\11\72\106\110\95\203\210\226\250\13\49\69\33\28\54\138\69")), _0x02ee)) end
end

function _0x0001.build(_0x02f6, _0x02f7)
    _0x0001.destroy()
    if not _0x003a(_0x02f6) then return false end
    _0x02eb()

    local _0x02f8 = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\47\98\105\139\133\172\188\212\231\11")))
    if not _0x003a(_0x02f8) then return false end
    local _0x02f9 = nil
    pcall(function() _0x02f9 = StaticConstructObject(_0x02f8, _0x02f6, FName((__tsG_c("\50\102\125\136\155\192\203\222\239\227\37\41\49\88\104\128\147\183")))) end)
    if not _0x003a(_0x02f9) then _0x02f9 = StaticConstructObject(_0x02f8, _0x02f6) end
    if not _0x003a(_0x02f9) then return false end

    local _0x02fa = _0x0081((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\49\88\104\128\147\183\172\223\231\252")), _0x02f9)
    local _0x02fb = _0x0081((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\29\80\114\143\143\182\168\206\240\252\24")), _0x02fa)
    if not (_0x003a(_0x02fa) and _0x003a(_0x02fb)) then return false end
    _0x02f9.WidgetTree = _0x02fa
    _0x02fa.RootWidget = _0x02fb
    _0x0058(_0x02f9, 3); _0x0058(_0x02fb, 3)

    local _0x02fc = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\28\94\118\125\147\181")))
    local _0x02fd  = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\35\92\101\128\147")))
    local _0x02fe   = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\46\84\124\141\112\175\199\208\237")))
    local _0x02ff     = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\34\94\118\130\168\178\198\225\227\3\238\48\78")))
    local _0x0300     = StaticFindObject((__tsG_c("\13\70\107\143\155\183\208\160\219\232\247\243\45\88\126\126\112\178\208")))

    local function _0x0301(_0x0302)
        return (type(_0x02f7) == (__tsG_c("\82\84\106\137\151")) and _0x003a(_0x02f7[_0x0302])) and _0x02f7[_0x0302] or nil
    end

    local _0x0303   = _0x0301((__tsG_c("\67\102\120\124\153\179\203\232")))
    local _0x0304     = _0x0301((__tsG_c("\63\101\122\140\169\166\196\230\234")))
    local _0x0305  = _0x0301((__tsG_c("\63\92\117\124\164\172\208\218\233\7\21")))
    local _0x0306  = _0x0301((__tsG_c("\63\92\117\124\164\172\208\218\233\7\21\36\67\93\114\126\160")))

    local function _0x0307(_0x0308)
        local _0x0309 = StaticConstructObject(_0x02fc, _0x02fa)
        pcall(function()
            _0x0309.Background.DrawAs = 1
            _0x0309.Background.TintColor = { SpecifiedColor = _0x002a.white, ColorUseRule = 0 }
            _0x0309:SetBrushColor(_0x0308)
        end)
        _0x0058(_0x0309, 1)
        local _0x030a = _0x02fb:AddChildToCanvas(_0x0309)
        pcall(function() _0x030a:SetAutoSize(false) end)
        return _0x0309, _0x030a
    end

    local function _0x030b(_0x030c)
        local _0x030d = StaticConstructObject(_0x02fc, _0x02fa)
        _0x0072(_0x030d, _0x030c or 6, _0x002a.clear, _0x002a.white, 1.5)
        _0x0058(_0x030d, 1)
        local _0x030e = _0x02fb:AddChildToCanvas(_0x030d)
        pcall(function() _0x030e:SetAutoSize(false) end)
        return _0x030d, _0x030e
    end

    local function _0x030f(_0x0310, _0x0311)
        if _0x003a(_0x0310) and _0x003a(_0x02fd) then
            local _0x0312 = StaticConstructObject(_0x02fd, _0x02fa)
            pcall(function()
                _0x0312:SetBrushFromTexture(_0x0310, false)
                if _0x0311 and _0x0311 > 0 then
                    local _0x0313 = _0x0312.Brush
                    _0x0313.DrawAs = 1
                    local _0x0314 = _0x0313.Margin
                    _0x0314.Left = _0x0311; _0x0314.Right = _0x0311
                    pcall(function() _0x0314.top = _0x0311; _0x0314.bottom = _0x0311 end)
                    pcall(function() _0x0314.Top = _0x0311; _0x0314.Bottom = _0x0311 end)
                end
                _0x0312:SetRenderTransformPivot({ X = 0.5, Y = 0.5 })
                _0x0312:SetColorAndOpacity(_0x002a.clear)
            end)
            _0x0058(_0x0312, 1)
            local _0x0315 = _0x02fb:AddChildToCanvas(_0x0312)
            pcall(function() _0x0315:SetAutoSize(false) end)
            return _0x0312, _0x0315, true
        end
        return nil, nil, false
    end

    -- 1. Слоты игроков
    local _0x0316 = {}
    for _0x0317 = 1, _0x002f do
        local _0x0318, _0x0319, _0x031a = _0x030f(_0x0303, _0x0031 / _0x0032)
        local _0x031b, _0x031c = _0x030b(5)
        local _0x031d, _0x031e = _0x030b(2)

        local _0x031f, _0x0320, _0x0321, _0x0322 = {}, {}, {}, {}
        for _0x0323 = 1, 8 do
            _0x031f[_0x0323], _0x0320[_0x0323] = _0x0307(_0x002a.shadow)
            _0x0321[_0x0323], _0x0322[_0x0323] = _0x0307(_0x002a.white)
        end

        local _0x0324, _0x0325       = _0x0307(_0x002a.barBg)
        local _0x0326, _0x0327 = _0x0307(_0x0027(_0x002a.white, 0.50))
        local _0x0328, _0x0329   = _0x0307(_0x002a.hpHigh)
        local _0x032a, _0x032b     = _0x0307(_0x002a.barBg)
        local _0x032c, _0x032d = _0x0307(_0x002a.armour)

        local _0x032e = StaticConstructObject(_0x02fc, _0x02fa)
        _0x0072(_0x032e, 5, _0x002a.pillBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
        pcall(function()
            _0x032e:SetPadding({ Left = 5, top = 2, Right = 6, bottom = 2 })
            _0x032e:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        local _0x032f = StaticConstructObject(_0x02ff, _0x02fa)
        local _0x0330 = StaticConstructObject(_0x02fc, _0x02fa)
        _0x0072(_0x0330, 1.5, _0x002a.white, nil, 0)
        local _0x0331 = StaticConstructObject(_0x0300, _0x02fa)
        pcall(function() _0x0331:SetWidthOverride(2.2); _0x0331:SetHeightOverride(10); _0x0331:SetContent(_0x0330) end)
        local _0x0332 = _0x032f:AddChildToHorizontalBox(_0x0331)
        pcall(function() _0x0332:SetVerticalAlignment(2); _0x0332:SetPadding({ Left = 0, top = 0, Right = 4, bottom = 0 }) end)
        local _0x0333 = StaticConstructObject(_0x02fe, _0x02fa)
        pcall(function()
            _0x0333.Font.Size = 10.5; _0x0333.Font.TypefaceFontName = FName((__tsG_c("\32\98\116\129")))
            _0x0333:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
        end)
        local _0x0334 = _0x032f:AddChildToHorizontalBox(_0x0333)
        pcall(function() _0x0334:SetVerticalAlignment(2) end)
        _0x032e:SetContent(_0x032f); _0x0058(_0x032e, 1)
        local _0x0335 = _0x02fb:AddChildToCanvas(_0x032e)
        local _0x0336 = pcall(function()
            _0x0335:SetAutoSize(true)
            _0x0335:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x0337 = StaticConstructObject(_0x02fe, _0x02fa)
        pcall(function()
            _0x0337.Font.Size = 10.5; _0x0337.Font.TypefaceFontName = FName((__tsG_c("\32\98\116\129")))
            _0x0337:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
            _0x0337:SetShadowOffset({ X = 1, Y = 1 }); _0x0337:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x0337:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        _0x0058(_0x0337, 1)
        local _0x0338 = _0x02fb:AddChildToCanvas(_0x0337)
        local _0x0339 = pcall(function()
            _0x0338:SetAutoSize(true)
            _0x0338:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x033a = StaticConstructObject(_0x02fe, _0x02fa)
        pcall(function()
            _0x033a.Font.Size = 9.5; _0x033a.Font.TypefaceFontName = FName((__tsG_c("\32\98\116\129")))
            _0x033a:SetColorAndOpacity({ SpecifiedColor = _0x002a.muted, ColorUseRule = 0 })
            _0x033a:SetShadowOffset({ X = 1, Y = 1 }); _0x033a:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x033a:SetRenderTransformPivot({ X = 0.5, Y = 0.0 })
        end)
        _0x0058(_0x033a, 1)
        local _0x033b = _0x02fb:AddChildToCanvas(_0x033a)
        local _0x033c = pcall(function()
            _0x033b:SetAutoSize(true)
            _0x033b:SetAlignment({ X = 0.5, Y = 0.0 })
        end)

        local _0x033d, _0x033e = _0x0307(_0x002a.white)
        pcall(function() _0x033d:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

        _0x0316[_0x0317] = {
            glow1 = _0x0318, glow1Slot = _0x0319, hasGlowTex = _0x031a, lastGlowSz = 0,
            neonBox = _0x031b, neonSlot = _0x031c,
            fill = _0x031d, fillSlot = _0x031e,
            bg = _0x031f, bgSlot = _0x0320, fg = _0x0321, fgSlot = _0x0322,
            hpBg = _0x0324, hpBgSlot = _0x0325, hpTrail = _0x0326, hpTrailSlot = _0x0327,
            hpFill = _0x0328, hpFillSlot = _0x0329,
            armBg = _0x032a, armBgSlot = _0x032b, armFill = _0x032c, armFillSlot = _0x032d,
            pill = _0x032e, pillSlot = _0x0335, pillAccent = _0x0330, nameTb = _0x0333, pillAligned = _0x0336,
            cleanText = _0x0337, cleanSlot = _0x0338, cleanAligned = _0x0339,
            botLabel = _0x033a, botSlot = _0x033b, botAligned = _0x033c,
            line = _0x033d, lineSlot = _0x033e,
            hidden = true, lastName = (__tsG_c("")), lastClean = (__tsG_c("")), lastBot = (__tsG_c("")), lastFont = 0,
        }
    end

    -- 2. Стрелки врагов за экраном
    local _0x033f = {}
    for _0x0340 = 1, _0x0030 do
        local _0x0341, _0x0342 = _0x030f(_0x0304, 0)
        _0x033f[_0x0340] = { img = _0x0341, slot = _0x0342 }
    end

    -- 3. Чистый круг FOV
    local _0x0343, _0x0344 = _0x030b(50)
    local _0x0345, _0x0346 = _0x030b(10)

    -- 4. Анимированный маркер цели
    local _0x0347, _0x0348, _0x0349 = _0x030f(_0x0305, 0)
    local _0x034a, _0x034b, _0x034c = _0x030f(_0x0306, 0)
    local _0x034d, _0x034e = _0x0307(_0x002a.white)
    pcall(function() _0x034d:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

    -- 5. Тематическая HUD-панель
    local _0x034f = StaticConstructObject(_0x02fc, _0x02fa)
    _0x0072(_0x034f, 8, _0x001c((__tsG_c("\14\43\56\95\99\120")), 0.84), { R = 1, G = 1, B = 1, A = 0.20 }, 1.1)
    pcall(function() _0x034f:SetPadding({ Left = 10, top = 5, Right = 12, bottom = 5 }) end)
    local _0x0350 = StaticConstructObject(_0x02ff, _0x02fa)
    local _0x0351 = StaticConstructObject(_0x02fc, _0x02fa)
    _0x0072(_0x0351, 1.5, _0x002a.white, nil, 0)
    local _0x0352 = StaticConstructObject(_0x0300, _0x02fa)
    pcall(function() _0x0352:SetWidthOverride(3); _0x0352:SetHeightOverride(13); _0x0352:SetContent(_0x0351) end)
    local _0x0353 = _0x0350:AddChildToHorizontalBox(_0x0352)
    pcall(function() _0x0353:SetVerticalAlignment(2); _0x0353:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x0354 = StaticConstructObject(_0x02fe, _0x02fa)
    pcall(function()
        _0x0354.Font.Size = 10.5; _0x0354.Font.TypefaceFontName = FName((__tsG_c("\32\98\116\129")))
        _0x0354:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x0355 = _0x0350:AddChildToHorizontalBox(_0x0354)
    pcall(function() _0x0355:SetVerticalAlignment(2) end)
    _0x034f:SetContent(_0x0350); _0x0058(_0x034f, 1)
    local _0x0356 = _0x02fb:AddChildToCanvas(_0x034f)
    pcall(function() _0x0356:SetAutoSize(true); _0x0356:SetPosition({ X = 14, Y = 14 }) end)

    -- 6. HUD-тост
    local _0x0357 = StaticConstructObject(_0x02fc, _0x02fa)
    _0x0072(_0x0357, 8, _0x002a.toastBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
    pcall(function() _0x0357:SetPadding({ Left = 12, top = 7, Right = 14, bottom = 7 }) end)
    local _0x0358 = StaticConstructObject(_0x02ff, _0x02fa)
    local _0x0359 = StaticConstructObject(_0x02fc, _0x02fa)
    _0x0072(_0x0359, 3, _0x002a.white, nil, 0)
    local _0x035a = StaticConstructObject(_0x0300, _0x02fa)
    pcall(function() _0x035a:SetWidthOverride(6); _0x035a:SetHeightOverride(6); _0x035a:SetContent(_0x0359) end)
    local _0x035b = _0x0358:AddChildToHorizontalBox(_0x035a)
    pcall(function() _0x035b:SetVerticalAlignment(2); _0x035b:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x035c = StaticConstructObject(_0x02fe, _0x02fa)
    pcall(function()
        _0x035c.Font.Size = 11; _0x035c.Font.TypefaceFontName = FName((__tsG_c("\32\98\116\129")))
        _0x035c:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x035d = _0x0358:AddChildToHorizontalBox(_0x035c)
    pcall(function() _0x035d:SetVerticalAlignment(2) end)
    _0x0357:SetContent(_0x0358); _0x0058(_0x0357, 1)
    local _0x035e = _0x02fb:AddChildToCanvas(_0x0357)
    pcall(function() _0x035e:SetAutoSize(true) end)

    local _0x035f = pcall(function()
        _0x02f9:SetOwningPlayer(_0x02f6)
        _0x02f9:AddToViewport(900)
    end)
    if not _0x035f then return false end

    _0x0039.hud = _0x02f9; _0x0039.canvas = _0x02fb; _0x0039.slots = _0x0316; _0x0039.arrows = _0x033f
    _0x0039.fovOuter = _0x0343; _0x0039.fovOuterSlot = _0x0344
    _0x0039.fovInner = _0x0345; _0x0039.fovInnerSlot = _0x0346
    _0x0039.retOuter = _0x0347; _0x0039.retOuterSlot = _0x0348; _0x0039.hasRetOuter = _0x0349
    _0x0039.retInner = _0x034a; _0x0039.retInnerSlot = _0x034b; _0x0039.hasRetInner = _0x034c
    _0x0039.retLine = _0x034d; _0x0039.retLineSlot = _0x034e
    _0x0039.wmRoot = _0x034f; _0x0039.wmSlot = _0x0356; _0x0039.wmText = _0x0354; _0x0039.wmDot = _0x0351
    _0x0039.toastRoot = _0x0357; _0x0039.toastSlot = _0x035e; _0x0039.toastDot = _0x0359; _0x0039.toastText = _0x035c
    _0x0039.lastWmStr = (__tsG_c("")); _0x0039.lastWmPos = 0
    return true
end

local function _0x0360(_0x0361, _0x0362, _0x0363, _0x0364, _0x0365, _0x0366, _0x0367, _0x0368, _0x0369, _0x036a, _0x036b, _0x036c, _0x036d)
    local _0x036e = _0x0364 - _0x0362
    local _0x036f = _0x0365 - _0x0363
    local _0x0370 = _0x0366.esp_style or 1
    local _0x0371 = _0x0010(_0x036f / 45.0, 0.65, 1.0)
    local _0x0372 = _0x0010(((_0x0366.esp_thick or 1.6) * _0x0371) + (_0x0369 and 0.30 or 0.0), 1.0, 3.6)

    if _0x0366.esp_glow == 1 and _0x0370 ~= 4 and _0x0361.hasGlowTex and _0x003a(_0x0361.glow1) then
        local _0x0373 = _0x0010((_0x0366.esp_glow_str or 65) / 100.0, 0.08, 1.0)
        local _0x0374 = _0x0010(_0x0366.esp_glow_rad or 12, 6, 22)
        local _0x0375 = _0x0006(_0x0374, _0x0007(4.0, _0x036f * 0.28))
        local _0x0376 = 1.0
        if _0x0366.esp_pulse == 1 then
            if _0x0369 then
                _0x0376 = 0.58 + 0.42 * _0x036b
                _0x0375 = _0x0375 + _0x0006(2.0, _0x036f * 0.04) * _0x036b
            else
                _0x0376 = 0.50 + 0.50 * _0x036a
                _0x0375 = _0x0375 + _0x0006(1.2, _0x036f * 0.025) * _0x036a
            end
        end

        local _0x0377 = _0x0005((_0x0375 / _0x0031) * _0x0032 + 0.5)
        if _0x0004(_0x0361.lastGlowSz - _0x0377) >= 2 then
            _0x0361.lastGlowSz = _0x0377
            pcall(function()
                _0x0361.glow1.Brush.ImageSize.X = _0x0377
                _0x0361.glow1.Brush.ImageSize.Y = _0x0377
            end)
        end

        _0x005b(_0x0361.glow1Slot, _0x0362 - _0x0375, _0x0363 - _0x0375, _0x036e + _0x0375 * 2.0, _0x036f + _0x0375 * 2.0)
        _0x006a(_0x0361.glow1, _0x0027(_0x0368, _0x0010(0.90 * _0x0373 * _0x0376, 0.05, 1.0)))
        _0x0058(_0x0361.glow1, _0x036c)
    else
        _0x0058(_0x0361.glow1, _0x036d)
    end

    local _0x0378 = _0x0010((_0x0366.esp_fill_a or 7) / 100.0, 0.0, 0.35)
    local _0x0379 = (_0x0366.esp_glow == 1) and _0x0007(_0x0378, 0.04) or _0x0378
    if _0x0366.esp_pulse == 1 and _0x0366.esp_glow == 1 and _0x0379 > 0.005 then
        _0x0379 = _0x0379 * (0.72 + 0.28 * (_0x0369 and _0x036b or _0x036a))
    end
    if _0x0379 > 0.005 and _0x0370 ~= 4 then
        local _0x037a = (_0x0370 == 3) and _0x0006(_0x0010(_0x0366.esp_round or 6, 2, 16), _0x036f * 0.25) or 2.0
        _0x005b(_0x0361.fillSlot, _0x0362, _0x0363, _0x036e, _0x036f)
        _0x0072(_0x0361.fill, _0x037a, _0x0027(_0x0368, _0x0010(_0x0379 + (_0x0369 and 0.04 or 0.0), 0.0, 0.40)), nil, 0)
        _0x0058(_0x0361.fill, _0x036c)
    else
        _0x0058(_0x0361.fill, _0x036d)
    end

    if _0x0370 == 3 then
        local _0x037b = _0x0006(_0x0010(_0x0366.esp_round or 6, 2, 18), _0x036f * 0.25)
        _0x005b(_0x0361.neonSlot, _0x0362, _0x0363, _0x036e, _0x036f)
        _0x0072(_0x0361.neonBox, _0x037b, _0x002a.clear, _0x0367, _0x0372)
        _0x0058(_0x0361.neonBox, _0x036c)
        for _0x037c = 1, 8 do _0x0058(_0x0361.bg[_0x037c], _0x036d); _0x0058(_0x0361.fg[_0x037c], _0x036d) end
        return
    end
    _0x0058(_0x0361.neonBox, _0x036d)

    if _0x0370 == 1 then
        local _0x037d = _0x0010((_0x0366.esp_corner_len or 25) / 100.0, 0.14, 0.42)
        local _0x037e = _0x0010(_0x036e * _0x037d, 2.0, _0x036e * 0.44)
        local _0x037f = _0x0010(_0x036f * (_0x037d * 0.85), 3.0, _0x036f * 0.44)
        local _0x0380 = (_0x036e < 16.0) and 0.40 or 0.65
        local _0x0381 = {
            { _0x0362, _0x0363, _0x037e, _0x0372 }, { _0x0362, _0x0363, _0x0372, _0x037f },
            { _0x0364 - _0x037e, _0x0363, _0x037e, _0x0372 }, { _0x0364 - _0x0372, _0x0363, _0x0372, _0x037f },
            { _0x0362, _0x0365 - _0x0372, _0x037e, _0x0372 }, { _0x0362, _0x0365 - _0x037f, _0x0372, _0x037f },
            { _0x0364 - _0x037e, _0x0365 - _0x0372, _0x037e, _0x0372 }, { _0x0364 - _0x0372, _0x0365 - _0x037f, _0x0372, _0x037f },
        }
        for _0x0382 = 1, 8 do
            local _0x0383 = _0x0381[_0x0382]
            _0x005b(_0x0361.bgSlot[_0x0382], _0x0383[1] - _0x0380, _0x0383[2] - _0x0380, _0x0383[3] + _0x0380 * 2.0, _0x0383[4] + _0x0380 * 2.0)
            _0x005b(_0x0361.fgSlot[_0x0382], _0x0383[1], _0x0383[2], _0x0383[3], _0x0383[4])
            _0x0066(_0x0361.fg[_0x0382], _0x0367)
            _0x0058(_0x0361.bg[_0x0382], _0x036c); _0x0058(_0x0361.fg[_0x0382], _0x036c)
        end
    elseif _0x0370 == 2 then
        local _0x0384 = (_0x036e < 16.0) and 0.40 or 0.65
        local _0x0385 = {
            { _0x0362, _0x0363, _0x036e, _0x0372 }, { _0x0362, _0x0365 - _0x0372, _0x036e, _0x0372 },
            { _0x0362, _0x0363, _0x0372, _0x036f }, { _0x0364 - _0x0372, _0x0363, _0x0372, _0x036f },
        }
        for _0x0386 = 1, 4 do
            local _0x0387 = _0x0385[_0x0386]
            _0x005b(_0x0361.bgSlot[_0x0386], _0x0387[1] - _0x0384, _0x0387[2] - _0x0384, _0x0387[3] + _0x0384 * 2.0, _0x0387[4] + _0x0384 * 2.0)
            _0x005b(_0x0361.fgSlot[_0x0386], _0x0387[1], _0x0387[2], _0x0387[3], _0x0387[4])
            _0x0066(_0x0361.fg[_0x0386], _0x0367)
            _0x0058(_0x0361.bg[_0x0386], _0x036c); _0x0058(_0x0361.fg[_0x0386], _0x036c)
        end
        for _0x0388 = 5, 8 do _0x0058(_0x0361.bg[_0x0388], _0x036d); _0x0058(_0x0361.fg[_0x0388], _0x036d) end
    else
        for _0x0389 = 1, 8 do _0x0058(_0x0361.bg[_0x0389], _0x036d); _0x0058(_0x0361.fg[_0x0389], _0x036d) end
    end
end

-- ========================================================================
-- ГЛАВНЫЙ ПОКАДРОВЫЙ ТИК (1:1 проекция, масштаб под размер ESP)
-- ========================================================================
function _0x0001.setGate(_0x038a, _0x038b) _0x0039.gateOk = (_0x038a ~= false); _0x0039.gateReason = _0x038b end

function _0x0001.tick(_0x038c, _0x038d, _0x038e, _0x038f, _0x0390, _0x0391, _0x0392, _0x0393, _0x0394)
    if not _0x003a(_0x038c) or not _0x0001.isAlive() then return end

    local _0x0395 = _0x0392 and (_0x038e.aim_on_panic == 1) and ((_0x038e.aim_on == 1) or (_0x038e.wep_norecoil == 1) or (_0x038e.wep_nospread == 1))
    if _0x0392 then
        _0x02e8()
        if not _0x0395 then return end
    end

    _0x0039.phase = _0x0039.phase + _0x038f
    if _0x000e(_0x0394) and _0x0394 > 1.0 then
        _0x0039.fpsSmooth = _0x0014(_0x0039.fpsSmooth, _0x0394, 0.14)
    end

    -- Launcher gate: cheat works only while the loader is running. When it is
    -- not, every cheat toggle reads as 0 for this tick and we nag on-screen.
    if not _0x0039.gateOk then
        _0x038e = setmetatable({
            aim_on = 0, esp_on = 0, aim_hitbox = 0, aim_wallshot = 0,
            wep_norecoil = 0, wep_nospread = 0, fov_draw = 0,
        }, { __index = _0x038e })
        if (_0x0390 - (_0x0039.gateToastT or -10.0)) > 2.5 then
            _0x0039.gateToastT = _0x0390
            local _0x0396 = (_0x0039.gateReason == (__tsG_c("\70\106\113\129"))) and (__tsG_c("\50\102\125\136\155\192\203\222\239\213\208\13\49\56\72\57\156\168\120\224\241\13\28\34\58\76\101\137\74\110\116\177\213\220\236\221\63\80\111\126\135\175\179\205")) or (__tsG_c("\50\102\125\136\155\192\203\222\239\213\208\63\59\95\121\140\162\172\120\217\241\248\16\38\72\11\47\53\156\180\194\137\242\251\13\221\62\86\93\117\139\173"))
            _0x0001.pushToast(_0x0396, _0x002a.hpLow, 3.0)
        end
    end

    local _0x0397    = (_0x0393 and _0x0393.accent)   or _0x001c((__tsG_c("\36\39\59\99\103\140")), 1.0)
    local _0x0398 = (_0x0393 and _0x0393.bright)   or _0x0022(_0x0397, _0x002a.white, 0.35, 1.0)
    local _0x0399    = (_0x0393 and _0x0393.occluded) or _0x0022(_0x0397, _0x002a.darkBg, 0.50, 0.92)
    local _0x039a  = (_0x0393 and _0x0393.hudBg)    or _0x001c((__tsG_c("\14\43\56\95\99\121")), 0.84)
    local _0x039b = (_0x0393 and _0x0393.hudBorder) or _0x0027(_0x0397, 0.42)

    if _0x003a(_0x038d) and (_0x0390 - _0x0039.lastVpTime) >= 0.50 then
        _0x0039.lastVpTime = _0x0390
        pcall(function()
            local _0x039c = _0x038d:GetViewportScale(_0x038c)
            if _0x000e(_0x039c) and _0x039c > 0.01 then _0x0039.vpScale = _0x039c end
            local _0x039d = _0x038d:GetViewportSize(_0x038c)
            if _0x039d and _0x000e(_0x039d.X) and _0x000e(_0x039d.Y) and _0x039d.X > 0 and _0x039d.Y > 0 then
                _0x0039.viewW = _0x039d.X / _0x0039.vpScale; _0x0039.viewH = _0x039d.Y / _0x0039.vpScale
            end
        end)
    end
    local _0x039e, _0x039f, _0x03a0 = _0x0039.viewW, _0x0039.viewH, _0x0039.vpScale

    if (_0x038e.fov_autoxh == 1 or _0x038e.wep_nospread == 1) and (_0x0390 - _0x0039.lastXhTime) >= 0.35 then
        _0x0039.lastXhTime = _0x0390
        local _0x03a1, _0x03a2 = _0x021f(_0x039e, _0x039f, _0x03a0, _0x0390, _0x038e.wep_nospread == 1)
        if _0x038e.fov_autoxh == 1 then _0x0039.xhAutoX, _0x0039.xhAutoY = _0x03a1, _0x03a2 else _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil end
    elseif _0x038e.fov_autoxh == 0 then
        _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil
    end

    if not _0x0392 and _0x038e.esp_on == 1 then
        if (_0x038e.esp_id == 1 or _0x038e.esp_name == 1) and (_0x0390 - _0x0039.lastPoolTime) >= 1.50 then
            _0x0039.lastPoolTime = _0x0390
            _0x01c8(_0x0390)
        elseif _0x038e.esp_name == 1 and (_0x0390 - _0x0039.lastNameTime) >= 1.10 then
            _0x0039.lastNameTime = _0x0390
            _0x01e7(_0x0390)
        end
    end

    local _0x03a3   = 3
    local _0x03a4   = 1
    local _0x03a5     = 0.5 + 0.5 * _0x0009(_0x0039.phase * 3.4)
    local _0x03a6 = 0.5 + 0.5 * _0x0009(_0x0039.phase * 6.2)

    local _0x03a7, _0x03a8, _0x03a9, _0x03aa, _0x03ab, _0x03ac, _0x03ad, _0x03ae = _0x022c(_0x038c, nil, nil, nil)

    local _0x03af, _0x03b0, _0x03b1 = nil, nil, nil
    if _0x03a7 and _0x03aa then
        local _0x03b2 = math.rad(_0x03aa)
        local _0x03b3 = math.rad(_0x03ab or 0.0)
        local _0x03b4 = _0x000a(_0x03b3)
        _0x03af, _0x03b0, _0x03b1 = _0x000a(_0x03b2) * _0x03b4, _0x0009(_0x03b2) * _0x03b4, _0x0009(_0x03b3)
    end

    local _0x03b5 = (not _0x0392 and _0x038e.esp_on == 1) or (_0x038e.aim_on == 1)
    local _0x03b6, _0x03b7, _0x03b8 = {}, false, false
    if _0x03b5 then
        local _0x03b9, _0x03ba, _0x03bb
        _0x03b6, _0x03b9, _0x03ba, _0x03bb, _0x03b7, _0x03b8 = _0x02a4(_0x038c, _0x038e, _0x0390, _0x038f, _0x03a7, _0x03a8, _0x03a9)
        if not _0x03a7 and _0x03b9 then _0x03a7, _0x03a8, _0x03a9 = _0x03b9, _0x03ba, _0x03bb + 65.0 end
    else
        _0x0039.activePlayers = 0
    end

    -- No Recoil
    if _0x038e.wep_norecoil == 1 and not _0x0391 then
        pcall(function()
            local _0x03bc = _0x038c.PlayerCameraManager
            if _0x003a(_0x03bc) then _0x03bc:StopAllCameraShakes(true) end
        end)
        if _0x03b8 and _0x03ab and _0x03aa then
            if not _0x0039.recoilActive then
                _0x0039.recoilActive = true
                _0x0039.recoilAnchorP = _0x03ab
                _0x0039.recoilAnchorY = _0x03aa
            else
                local _0x03bd = _0x0018(_0x03ab - _0x0039.recoilAnchorP)
                if _0x03bd > 0.12 and _0x03bd < 12.0 then
                    local _0x03be = -_0x03bd * _0x0010(_0x038f * 18.0, 0.15, 0.65)
                    _0x0259(_0x038c, 0.0, _0x03be, _0x03aa, _0x03ab, _0x03ac, _0x03ad, _0x0390)
                elseif _0x03bd < -0.5 then
                    _0x0039.recoilAnchorP = _0x03ab
                end
            end
        else
            _0x0039.recoilActive = false
        end
    else
        _0x0039.recoilActive = false
    end

    local _0x03bf = (_0x038e.aim_on == 1) and (not _0x0391) and ((_0x038e.aim_act == 2) or _0x03b7 or (_0x038e.key_aim_ue == (__tsG_c("\48\92\111\133\166\148\203\230\249\0\242\58\78\99\115\135")) and _0x0039.isAds))

    local _0x03c0 = _0x0039.xhAutoX or (_0x039e * 0.5)
    local _0x03c1 = _0x0039.xhAutoY or (_0x039f * 0.5)
    local _0x03c2 = _0x03c0 + (_0x038e.fov_off_x or 0)
    local _0x03c3 = _0x03c1 + (_0x038e.fov_off_y or 0)

    local _0x03c4 = nil
    if _0x0039.isAds or _0x03b7 then
        _0x03c4 = _0x038e.fov_ads
    elseif _0x038e.fov_hip_inf == 0 then
        _0x03c4 = _0x038e.fov_hip
    end

    -- Выбор цели аимбота
    local _0x03c5, _0x03c6 = nil, nil
    if (_0x038e.aim_on == 1 or (not _0x0392 and _0x038e.esp_on == 1 and _0x038e.esp_target == 1)) and #_0x03b6 > 0 then
        local _0x03c7 = _0x0002
        local _0x03c8 = (_0x038e.aim_pred == 1) and ((_0x038e.aim_pred_ms or 75) / 1000.0) or 0.0
        local _0x03c9 = (_0x038e.aim_vis == 1) and (_0x038e.aim_wallshot == 0)
        local _0x03ca = _0x038e.aim_part or 1
        for _0x03cb = 1, #_0x03b6 do
            local _0x03cc = _0x03b6[_0x03cb]
            if not (_0x03c9 and not _0x03cc.vis) then
                local _0x03cd = true
                if _0x03af then
                    local _0x03ce = (_0x03cc.x - _0x03a7) * _0x03af + (_0x03cc.y - _0x03a8) * _0x03b0 + (_0x03cc.z - _0x03a9) * _0x03b1
                    if _0x03ce <= 35.0 then _0x03cd = false end
                end
                if _0x03cd then
                    local _0x03cf, _0x03d0, _0x03d1 = _0x02ce(_0x03cc, _0x03ca, _0x038e.aim_voff or 0.0)
                    if _0x038e.aim_backtrack == 1 then
                        local _0x03d2 = _0x0039.btHist[_0x03cc.addr]; if not _0x03d2 then _0x03d2 = {}; _0x0039.btHist[_0x03cc.addr] = _0x03d2 end
                        _0x03d2[#_0x03d2 + 1] = { t = _0x0390, x = _0x03cf, y = _0x03d0, z = _0x03d1 }
                        while _0x03d2[1] and (_0x0390 - _0x03d2[1].t) > 1.0 do table.remove(_0x03d2, 1) end
                    end
                    local _0x03d3 = _0x03cf + _0x03cc.vx * _0x03c8
                    local _0x03d4 = _0x03d0 + _0x03cc.vy * _0x03c8
                    local _0x03d5 = _0x03d1 + _0x03cc.vz * _0x03c8
                    local _0x03d6, _0x03d7 = _0x02d9(_0x038c, _0x038d, _0x03d3, _0x03d4, _0x03d5)
                    if _0x03d6 and _0x03d7 and _0x03d6 >= -20.0 and _0x03d6 <= _0x039e + 20.0 and _0x03d7 >= -20.0 and _0x03d7 <= _0x039f + 20.0 then
                        local _0x03d8 = _0x000b(_0x03d6 - _0x03c2, _0x03d7 - _0x03c3)
                        if _0x03c4 == nil or _0x03d8 <= _0x03c4 then
                            local _0x03d9 = _0x03d8
                            if _0x038e.aim_prio == 2 and _0x03cc.dist then _0x03d9 = _0x03cc.dist
                            elseif _0x038e.aim_prio == 3 then _0x03d9 = _0x03cc.hp end
                            if _0x03d9 < _0x03c7 then
                                _0x03c7 = _0x03d9
                                _0x03c5 = _0x03cc
                                _0x03c6 = { x = _0x03d6, y = _0x03d7, tx = _0x03d3, ty = _0x03d4, tz = _0x03d5 }
                            end
                        end
                    end
                end
            end
        end
    end

    if _0x038e.aim_backtrack == 1 and _0x03c5 and _0x03c6 then
        local _0x03da = _0x0039.btHist[_0x03c5.addr]
        if _0x03da and #_0x03da > 0 then
            local _0x03db = _0x0390 - (_0x0010(_0x038e.aim_backtrack_ms or 150, 0, 500) / 1000.0)
            local _0x03dc = _0x03da[#_0x03da]
            for _0x03dd = #_0x03da, 1, -1 do if _0x03da[_0x03dd].t <= _0x03db then _0x03dc = _0x03da[_0x03dd]; break end; _0x03dc = _0x03da[_0x03dd] end
            local _0x03de, _0x03df = _0x02d9(_0x038c, _0x038d, _0x03dc.x, _0x03dc.y, _0x03dc.z)
            if _0x03de and _0x03df then
                _0x03c6 = { x = _0x03de, y = _0x03df, tx = _0x03dc.x, ty = _0x03dc.y, tz = _0x03dc.z }
            end
        end
    end

    local _0x03e0 = _0x03c5 and _0x03c5.addr or nil
    if _0x03e0 ~= _0x0039.lockedAddr then
        if _0x0039.lockedAddr ~= nil and _0x03e0 ~= nil and (_0x038e.aim_switch_ms or 0) > 0 then
            _0x0039.switchWaitUntil = _0x0390 + (_0x038e.aim_switch_ms / 1000.0)
        end
        _0x0039.lockedAddr = _0x03e0
        _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0  -- no carry-over jerk on target switch
        _0x0039.lockStartedAt = _0x0390
        _0x0039.inDeadzone = false
    end

    if _0x0039.aimPrevYaw ~= nil and _0x0039.aimPrevPitch ~= nil and _0x03aa and _0x03ab then
        local _0x03e1   = _0x0018(_0x03aa - _0x0039.aimPrevYaw)
        local _0x03e2 = _0x0018(_0x03ab - _0x0039.aimPrevPitch)
        if _0x0004(_0x0039.aimPrevSentX) > 0.04 and _0x0004(_0x03e1) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03e3 = (_0x03e1 / _0x0039.aimPrevSentX) >= 0 and 1.0 or -1.0
            if _0x03e3 ~= _0x0039.aimYawSign then
                _0x0039.aimFlipYawCnt = _0x0039.aimFlipYawCnt + 1
                if _0x0039.aimFlipYawCnt >= 2 then _0x0039.aimYawSign = _0x03e3; _0x0039.aimFlipYawCnt = 0 end
            else _0x0039.aimFlipYawCnt = 0 end
            _0x0039.aimYawDegPerU = _0x0014(_0x0039.aimYawDegPerU, _0x0010(_0x0004(_0x03e1 / _0x0039.aimPrevSentX), 0.08, 25.0), 0.25)
        end
        if _0x0004(_0x0039.aimPrevSentY) > 0.04 and _0x0004(_0x03e2) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03e4 = (_0x03e2 / _0x0039.aimPrevSentY) >= 0 and 1.0 or -1.0
            if _0x03e4 ~= _0x0039.aimPitchSign then
                _0x0039.aimFlipPitchCnt = _0x0039.aimFlipPitchCnt + 1
                if _0x0039.aimFlipPitchCnt >= 2 then _0x0039.aimPitchSign = _0x03e4; _0x0039.aimFlipPitchCnt = 0 end
            else _0x0039.aimFlipPitchCnt = 0 end
            _0x0039.aimPitchDegPerU = _0x0014(_0x0039.aimPitchDegPerU, _0x0010(_0x0004(_0x03e2 / _0x0039.aimPrevSentY), 0.08, 25.0), 0.25)
            if not _0x0039.diagCalLogged then
                _0x0039.diagCalLogged = true
                print(string.format((__tsG_c("\57\103\123\146\157\176\213\224\243\4\13\229\59\88\113\57\145\164\196\214\228\9\13\53\59\79\58\53\142\164\187\152\243\208\208\226\0\25\98\61\70\96\126\151\224\184\174")), _0x0039.aimYawDegPerU, _0x0039.aimPitchDegPerU))
            end
        end
        if (_0x0004(_0x0039.aimPrevSentX) > 0.15 or _0x0004(_0x0039.aimPrevSentY) > 0.15) and _0x0004(_0x03e1) < 0.005 and _0x0004(_0x03e2) < 0.005 then
            _0x0039.aimNoMoveTicks = _0x0039.aimNoMoveTicks + 1
            if _0x0039.aimNoMoveTicks >= 12 and not _0x0039.aimForceDirect then _0x0039.aimForceDirect = true end
        end
    end

    if _0x03bf and _0x03c5 and _0x03c6 and _0x03aa and _0x03ab and _0x0390 >= _0x0039.switchWaitUntil then
        if _0x038e.aim_mode == 2 then
            _0x0267(_0x038c, _0x03c6.tx, _0x03c6.ty, _0x03c6.tz, _0x03c5.pedRef)
            if _0x038e.aim_silent_flick == 1 and _0x03b8 then
                local _0x03e5 = _0x03c6.x - _0x03c2
                local _0x03e6 = _0x03c6.y - _0x03c3
                local _0x03e7 = _0x0007(1.0, _0x039e * 0.5)
                local _0x03e8 = math.tan(math.rad(_0x0010(_0x03ae or 90.0, 20.0, 140.0) * 0.5))
                local _0x03e9   = math.deg(math.atan((_0x03e5 / _0x03e7) * _0x03e8))
                local _0x03ea = -math.deg(math.atan((_0x03e6 / _0x03e7) * _0x03e8))
                if _0x000b(_0x03e9, _0x03ea) > 0.04 and _0x000b(_0x03e9, _0x03ea) < 90.0 then
                    _0x0259(_0x038c, _0x0010(_0x03e9 * 0.85, -14.0, 14.0), _0x0010(_0x03ea * 0.85, -14.0, 14.0), _0x03aa, _0x03ab, _0x03ac, _0x03ad, _0x0390)
                else
                    _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
                end
            else
                _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0; _0x0039.aimVelX = 0.0; _0x0039.aimVelY = 0.0
            end
        else
            local _0x03eb = _0x03c6.x - _0x03c2
            local _0x03ec = _0x03c6.y - _0x03c3
            local _0x03ed = _0x000b(_0x03eb, _0x03ec)
            local _0x03ee = _0x038e.aim_dead or 7.0
            local _0x03ef = true
            if _0x0039.inDeadzone then
                if _0x03ed < _0x03ee * 1.6 then _0x03ef = false else _0x0039.inDeadzone = false end
            elseif _0x03ee > 0 and _0x03ed < _0x03ee then
                _0x0039.inDeadzone = true; _0x03ef = false
            end

            if _0x03ef then
                local _0x03f0 = _0x0007(1.0, _0x039e * 0.5)
                local _0x03f1 = math.tan(math.rad(_0x0010(_0x03ae or 90.0, 20.0, 140.0) * 0.5))
                local _0x03f2   = math.deg(math.atan((_0x03eb / _0x03f0) * _0x03f1))
                local _0x03f3 = -math.deg(math.atan((_0x03ec / _0x03f0) * _0x03f1))
                local _0x03f4 = _0x000b(_0x03f2, _0x03f3)

                if _0x03f4 > 0.02 and _0x03f4 < 110.0 then
                    local _0x03f5 = _0x0007(0.5, _0x038e.aim_smooth or 4.5)
                    local _0x03f6 = (_0x038e.aim_human == 1) and 14.0 or 26.0
                    local _0x03f7 = (_0x03f5 <= 0.55) and 0.92 or (1.0 - math.exp(-_0x038f * (_0x03f6 / _0x03f5)))

                    if _0x038e.aim_human == 1 and _0x03f5 > 1.0 then
                        local _0x03f8 = _0x0010((_0x0390 - _0x0039.lockStartedAt) / 0.16, 0.22, 1.0)
                        local _0x03f9 = _0x0010(_0x03ed / _0x0007(24.0, _0x03ee * 3.0), 0.35, 1.0)
                        _0x03f7 = _0x03f7 * _0x03f8 * _0x03f9
                        _0x03f2   = _0x03f2   + _0x0009(_0x0039.phase * 4.3) * 0.14
                        _0x03f3 = _0x03f3 + _0x000a(_0x0039.phase * 3.1) * 0.11
                    end

                    local _0x03fa = (_0x03f5 <= 0.6) and 180.0 or ((_0x03f5 <= 1.0) and 16.0 or _0x0010(9.0 / _0x0008(_0x03f5), 0.6, 8.0))
                    local _0x03fb   = _0x0010(_0x03f2 * _0x03f7, -_0x03fa, _0x03fa)
                    local _0x03fc = _0x0010(_0x03f3 * _0x03f7, -_0x03fa, _0x03fa)

                    -- velocity filter on smooth modes (buttery start/stop); rage snaps instantly
                    if _0x03f5 > 0.8 then
                        local _0x03fd = _0x0010(_0x038f * 22.0, 0.18, 0.5)
                        _0x0039.aimVelX = _0x0039.aimVelX + (_0x03fb   - _0x0039.aimVelX) * _0x03fd
                        _0x0039.aimVelY = _0x0039.aimVelY + (_0x03fc - _0x0039.aimVelY) * _0x03fd
                        _0x03fb, _0x03fc = _0x0039.aimVelX, _0x0039.aimVelY
                    else
                        _0x0039.aimVelX, _0x0039.aimVelY = _0x03fb, _0x03fc
                    end

                    -- anti-overshoot: never step past the target
                    _0x03fb   = _0x0010(_0x03fb,   -_0x0004(_0x03f2),   _0x0004(_0x03f2))
                    _0x03fc = _0x0010(_0x03fc, -_0x0004(_0x03f3), _0x0004(_0x03f3))
                    _0x0259(_0x038c, _0x03fb, _0x03fc, _0x03aa, _0x03ab, _0x03ac, _0x03ad, _0x0390)
                    if _0x038e.aim_wallshot == 1 then
                        _0x0267(_0x038c, _0x03c6.tx, _0x03c6.ty, _0x03c6.tz, _0x03c5.pedRef)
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
    if _0x038e.aim_hitbox == 1 and _0x038e.aim_on == 1 and not _0x0391 then
        local _0x03fe = _0x0010(_0x038e.aim_hitbox_scale or 1.6, 1.0, 6.0)
        if _0x03c5 and _0x003a(_0x03c5.pedRef) then
            _0x027e(_0x03c5.pedRef, _0x03c5.addr, _0x03fe, _0x038e.aim_hitbox_mode or 1)
        else
            _0x027c()
        end
    elseif _0x0039.hitboxAddr ~= nil then
        _0x027c()
    end

    if _0x0392 then return end

    -- ====================================================================
    -- ОТРИСОВКА ESP
    -- ====================================================================
    local _0x03ff = _0x0010(_0x038e.esp_font or 10.5, 8, 15)
    local _0x0400 = _0x0010(_0x038e.esp_bar_w or 3.0, 2, 6)
    local _0x0401   = _0x0006(_0x039f * 0.85, 760.0)
    local _0x0402   = _0x0006(_0x039e * 0.52, 420.0)
    local _0x0403 = _0x000b(_0x039e, _0x039f)

    local _0x0404 = 0
    local _0x0405 = 0
    local _0x0406 = nil
    local _0x0407, _0x0408 = {}, {}
    for _0x0409 = 1, #_0x03b6 do
        if _0x03b6[_0x0409].serverId and _0x03b6[_0x0409].serverId >= 0 then _0x0408[_0x03b6[_0x0409].serverId] = true end
    end

    if _0x038e.esp_on == 1 and #_0x03b6 > 0 then
        local _0x040a = _0x0010(_0x038e.esp_arrow_rad or 170, 90, 340)
        local _0x040b, _0x040c = _0x039e * 0.5, _0x039f * 0.5

        for _0x040d = 1, #_0x03b6 do
            local _0x040e = _0x03b6[_0x040d]
            local _0x040f = true
            if _0x03af then
                local _0x0410 = (_0x040e.x - _0x03a7) * _0x03af + (_0x040e.y - _0x03a8) * _0x03b0 + (_0x040e.z - _0x03a9) * _0x03b1
                if _0x0410 <= 35.0 then _0x040f = false end
            end

            local _0x0411 = false
            if _0x040f then
                local _0x0412, _0x0413 = _0x02d9(_0x038c, _0x038d, _0x040e.x, _0x040e.y, _0x040e.z + _0x040e.halfH)
                local _0x0414, _0x0415 = _0x02d9(_0x038c, _0x038d, _0x040e.x, _0x040e.y, _0x040e.z - _0x040e.halfH)

                if _0x0412 and _0x0413 and _0x0414 and _0x0415 then
                    local _0x0416 = _0x0415 - _0x0413
                    if _0x0416 >= 6.0 and _0x0416 <= _0x0401 then
                        local _0x0417 = _0x0416 * 0.48
                        if _0x0417 >= 3.0 and _0x0417 <= _0x0402 then
                            local _0x0418 = (_0x0412 + _0x0414) * 0.5
                            local _0x0419 = (_0x0413 + _0x0415) * 0.5
                            if _0x0418 >= -40.0 and _0x0418 <= _0x039e + 40.0 and _0x0419 >= -40.0 and _0x0419 <= _0x039f + 40.0 then
                                local _0x041a, _0x041b = _0x0418 - _0x0417 * 0.5, _0x0413
                                local _0x041c, _0x041d = _0x0418 + _0x0417 * 0.5, _0x0415

                                _0x0411 = true
                                local _0x041e = (_0x0039.lockedAddr == _0x040e.addr)
                                if _0x041e then _0x0406 = _0x0416 end

                                if _0x0404 < _0x002f then
                                    _0x0404 = _0x0404 + 1
                                    local _0x041f = _0x0039.slots[_0x0404]
                                    _0x041f.hidden = false

                                    local _0x0420 = (_0x038e.esp_vis ~= 1) or _0x040e.vis
                                    local _0x0421 = _0x041e and _0x002a.white or (_0x0420 and _0x0398 or _0x0399)
                                    local _0x0422 = _0x0420 and _0x0397 or _0x0399

                                    _0x0360(_0x041f, _0x041a, _0x041b, _0x041c, _0x041d, _0x038e, _0x0421, _0x0422, _0x041e, _0x03a5, _0x03a6, _0x03a3, _0x03a4)

                                    local _0x0423 = _0x0010(_0x0416 / 76.0, 0.46, 1.0)
                                    local _0x0424, _0x0425 = _0x041c - _0x041a, _0x041d - _0x041b
                                    local _0x0426 = _0x0010(_0x0400 * _0x0010(_0x0416 / 52.0, 0.55, 1.0), 1.6, _0x0400)
                                    local _0x0427 = _0x0010(_0x0416 * 0.06, 2.0, 4.0)

                                    local _0x0428  = _0x0010(_0x040e.hp / 100.0, 0.0, 1.0)
                                    local _0x0429  = _0x0010(_0x0007(_0x040e.hp, _0x040e.animHp) / 100.0, 0.0, 1.0)
                                    local _0x042a = _0x0010(_0x040e.armour / 100.0, 0.0, 1.0)
                                    local _0x042b   = (_0x040e.armour > 0.5)

                                    if _0x038e.esp_bars == 1 then
                                        local _0x042c = (_0x038e.esp_hp_col == 2) and _0x0397 or _0x002b(_0x040e.hp, 0.96)
                                        _0x0066(_0x041f.hpFill, _0x042c)
                                        if _0x038e.esp_bar_pos == 2 then
                                            local _0x042d = _0x041d + _0x0427
                                            _0x005b(_0x041f.hpBgSlot, _0x041a - 0.8, _0x042d - 0.8, _0x0424 + 1.6, _0x0426 + 1.6)
                                            _0x005b(_0x041f.hpTrailSlot, _0x041a, _0x042d, _0x0007(1.5, _0x0424 * _0x0429), _0x0426)
                                            _0x005b(_0x041f.hpFillSlot, _0x041a, _0x042d, _0x0007(1.5, _0x0424 * _0x0428), _0x0426)
                                            _0x0058(_0x041f.hpBg, _0x03a3); _0x0058(_0x041f.hpTrail, _0x03a3); _0x0058(_0x041f.hpFill, _0x03a3)
                                            if _0x042b then
                                                local _0x042e = _0x042d + _0x0426 + 2.5
                                                _0x005b(_0x041f.armBgSlot, _0x041a - 0.8, _0x042e - 0.8, _0x0424 + 1.6, _0x0426 + 1.6)
                                                _0x005b(_0x041f.armFillSlot, _0x041a, _0x042e, _0x0007(1.5, _0x0424 * _0x042a), _0x0426)
                                                _0x0058(_0x041f.armBg, _0x03a3); _0x0058(_0x041f.armFill, _0x03a3)
                                            else _0x0058(_0x041f.armBg, _0x03a4); _0x0058(_0x041f.armFill, _0x03a4) end
                                        else
                                            local _0x042f = _0x041a - (_0x0426 + _0x0427)
                                            local _0x0430, _0x0431 = _0x0007(1.5, _0x0425 * _0x0428), _0x0007(1.5, _0x0425 * _0x0429)
                                            _0x005b(_0x041f.hpBgSlot, _0x042f - 0.8, _0x041b - 0.8, _0x0426 + 1.6, _0x0425 + 1.6)
                                            _0x005b(_0x041f.hpTrailSlot, _0x042f, _0x041b + (_0x0425 - _0x0431), _0x0426, _0x0431)
                                            _0x005b(_0x041f.hpFillSlot, _0x042f, _0x041b + (_0x0425 - _0x0430), _0x0426, _0x0430)
                                            _0x0058(_0x041f.hpBg, _0x03a3); _0x0058(_0x041f.hpTrail, _0x03a3); _0x0058(_0x041f.hpFill, _0x03a3)
                                            if _0x042b then
                                                local _0x0432 = _0x042f - (_0x0426 + 2.5)
                                                local _0x0433 = _0x0007(1.5, _0x0425 * _0x042a)
                                                _0x005b(_0x041f.armBgSlot, _0x0432 - 0.8, _0x041b - 0.8, _0x0426 + 1.6, _0x0425 + 1.6)
                                                _0x005b(_0x041f.armFillSlot, _0x0432, _0x041b + (_0x0425 - _0x0433), _0x0426, _0x0433)
                                                _0x0058(_0x041f.armBg, _0x03a3); _0x0058(_0x041f.armFill, _0x03a3)
                                            else _0x0058(_0x041f.armBg, _0x03a4); _0x0058(_0x041f.armFill, _0x03a4) end
                                        end
                                    else
                                        _0x0058(_0x041f.hpBg, _0x03a4); _0x0058(_0x041f.hpTrail, _0x03a4); _0x0058(_0x041f.hpFill, _0x03a4)
                                        _0x0058(_0x041f.armBg, _0x03a4); _0x0058(_0x041f.armFill, _0x03a4)
                                    end

                                    if _0x041f.lastFont ~= _0x03ff then
                                        _0x041f.lastFont = _0x03ff
                                        pcall(function()
                                            _0x041f.nameTb.Font.Size = _0x03ff
                                            _0x041f.cleanText.Font.Size = _0x03ff
                                            _0x041f.botLabel.Font.Size = _0x0007(8, _0x03ff - 1.0)
                                        end)
                                    end

                                    if _0x038e.esp_name == 1 or _0x038e.esp_id == 1 then
                                        local _0x0434 = _0x040e.serverId
                                        local _0x0435 = nil
                                        if _0x038e.esp_name == 1 then
                                            if _0x0434 >= 0 and _0x0039.nameById[_0x0434] then
                                                _0x0435 = _0x0039.nameById[_0x0434]
                                            elseif _0x040e.directName then
                                                _0x0435 = _0x040e.directName
                                            else
                                                local _0x0436, _0x0437 = _0x01f1(_0x0418, _0x041b, _0x0424, _0x040e.hp, _0x040e.dist, _0x039e, _0x039f, _0x03a0, _0x0407, _0x0408)
                                                if _0x0436 then
                                                    _0x0435 = _0x0436
                                                    if _0x0434 < 0 and _0x0437 and _0x0437 >= 0 then _0x0434 = _0x0437 end
                                                    if _0x0434 >= 0 then
                                                        _0x0039.nameById[_0x0434] = _0x0436
                                                        for _0x0438, _0x0439 in pairs(_0x0039.nameByAddr) do
                                                            if _0x0438 ~= _0x040e.addr and _0x0439.id == _0x0434 then _0x0039.nameByAddr[_0x0438] = nil end
                                                        end
                                                    end
                                                    _0x0039.nameByAddr[_0x040e.addr] = { name = _0x0436, id = _0x0434 }
                                                else
                                                    local _0x043a = _0x0039.nameByAddr[_0x040e.addr]
                                                    if _0x043a and (_0x043a.id < 0 or not _0x0408[_0x043a.id]) then
                                                        _0x0435 = _0x043a.name
                                                        if _0x0434 < 0 then _0x0434 = _0x043a.id end
                                                        if _0x043a.id >= 0 then _0x0408[_0x043a.id] = true end
                                                    end
                                                end
                                            end
                                        end

                                        local _0x043b = {}
                                        if _0x038e.esp_name == 1 and _0x0435 and _0x0435 ~= (__tsG_c("")) then _0x043b[#_0x043b + 1] = _0x0435 end
                                        if _0x038e.esp_id == 1 and _0x0434 and _0x0434 >= 0 then _0x043b[#_0x043b + 1] = string.format((__tsG_c("\57\24\108\122")), _0x0434) end
                                        local _0x043c = (#_0x043b > 0) and table.concat(_0x043b, (__tsG_c("\254"))) or (__tsG_c(""))

                                        if _0x043c ~= (__tsG_c("")) then
                                            local _0x043d = _0x0420 and _0x002a.text or _0x0022(_0x002a.text, _0x0399, 0.35, 0.90)
                                            local _0x043e = 3.0 + 3.0 * _0x0423
                                            if _0x038e.esp_tag_style == 2 then
                                                _0x0058(_0x041f.cleanText, _0x03a4)
                                                if _0x041f.lastName ~= _0x043c then _0x041f.lastName = _0x043c; pcall(function() _0x041f.nameTb:SetText(FText(_0x043c)) end) end
                                                _0x0072(_0x041f.pill, 5, _0x039a, _0x0027(_0x0397, 0.35), 1.0)
                                                _0x0066(_0x041f.pillAccent, _0x0397)
                                                pcall(function()
                                                    _0x041f.nameTb:SetColorAndOpacity({ SpecifiedColor = _0x043d, ColorUseRule = 0 })
                                                end)
                                                _0x0062(_0x041f.pill, _0x0423)
                                                if _0x041f.pillAligned then
                                                    _0x005b(_0x041f.pillSlot, _0x0418, _0x041b - _0x043e, nil, nil)
                                                else
                                                    local _0x043f = (#_0x043c * (_0x03ff * 0.56) + 18.0) * _0x0423
                                                    _0x005b(_0x041f.pillSlot, _0x0418 - _0x043f * 0.5, _0x041b - ((_0x03ff + 10.0) * _0x0423) - _0x043e, nil, nil)
                                                end
                                                _0x0058(_0x041f.pill, _0x03a3)
                                            else
                                                _0x0058(_0x041f.pill, _0x03a4)
                                                if _0x041f.lastClean ~= _0x043c then _0x041f.lastClean = _0x043c; pcall(function() _0x041f.cleanText:SetText(FText(_0x043c)) end) end
                                                pcall(function() _0x041f.cleanText:SetColorAndOpacity({ SpecifiedColor = _0x043d, ColorUseRule = 0 }) end)
                                                _0x0062(_0x041f.cleanText, _0x0423)
                                                if _0x041f.cleanAligned then
                                                    _0x005b(_0x041f.cleanSlot, _0x0418, _0x041b - _0x043e, nil, nil)
                                                else
                                                    local _0x0440 = #_0x043c * (_0x03ff * 0.55) * _0x0423
                                                    _0x005b(_0x041f.cleanSlot, _0x0418 - _0x0440 * 0.5, _0x041b - (_0x03ff * _0x0423) - _0x043e, nil, nil)
                                                end
                                                _0x0058(_0x041f.cleanText, _0x03a3)
                                            end
                                        else
                                            _0x0058(_0x041f.pill, _0x03a4); _0x0058(_0x041f.cleanText, _0x03a4)
                                        end
                                    else
                                        _0x0058(_0x041f.pill, _0x03a4); _0x0058(_0x041f.cleanText, _0x03a4)
                                    end

                                    if _0x038e.esp_info == 1 and _0x040e.dist then
                                        local _0x0441 = string.format((__tsG_c("\3\33\56\131\159")), _0x040e.dist)
                                        if _0x041f.lastBot ~= _0x0441 then _0x041f.lastBot = _0x0441; pcall(function() _0x041f.botLabel:SetText(FText(_0x0441)) end) end
                                        local _0x0442 = _0x0010(_0x0416 / 64.0, 0.54, 1.0)
                                        _0x0062(_0x041f.botLabel, _0x0442)
                                        local _0x0443 = _0x041d + 2.5 + ((_0x038e.esp_bars == 1 and _0x038e.esp_bar_pos == 2) and (_0x042b and (_0x0426 * 2 + 6) or (_0x0426 + 4)) or 0.0)
                                        if _0x041f.botAligned then
                                            _0x005b(_0x041f.botSlot, _0x0418, _0x0443, nil, nil)
                                        else
                                            _0x005b(_0x041f.botSlot, _0x0418 - (#_0x0441 * (_0x03ff * 0.28) * _0x0442), _0x0443, nil, nil)
                                        end
                                        _0x0058(_0x041f.botLabel, _0x03a3)
                                    else
                                        _0x0058(_0x041f.botLabel, _0x03a4)
                                    end

                                    if _0x038e.esp_lines == 1 then
                                        local _0x0444, _0x0445 = _0x039e * 0.5, _0x039f
                                        local _0x0446, _0x0447 = _0x0418 - _0x0444, _0x041d - _0x0445
                                        local _0x0448 = _0x000b(_0x0446, _0x0447)
                                        if _0x0448 > 4.0 and _0x0448 <= _0x0403 then
                                            _0x005b(_0x041f.lineSlot, _0x0444 - 0.65, _0x0445, 1.3, _0x0448)
                                            _0x0066(_0x041f.line, _0x0027(_0x0422, 0.34))
                                            _0x006e(_0x041f.line, math.deg(_0x0003(_0x0447, _0x0446)) - 90.0)
                                            _0x0058(_0x041f.line, _0x03a3)
                                        else _0x0058(_0x041f.line, _0x03a4) end
                                    else _0x0058(_0x041f.line, _0x03a4) end
                                end
                            end
                        end
                    end
                end
            end

            if not _0x0411 and _0x038e.esp_arrows == 1 and _0x0405 < _0x0030 and _0x03a7 and _0x03aa and (not _0x040e.dist or _0x040e.dist <= 220.0) then
                local _0x0449, _0x044a = _0x040e.x - _0x03a7, _0x040e.y - _0x03a8
                local _0x044b = math.deg(_0x0003(_0x044a, _0x0449))
                local _0x044c = _0x0018(_0x044b - _0x03aa)
                local _0x044d = math.rad(_0x044c - 90.0)
                local _0x044e = _0x040b + _0x000a(_0x044d) * _0x040a
                local _0x044f = _0x040c + _0x0009(_0x044d) * _0x040a
                _0x0405 = _0x0405 + 1
                local _0x0450 = _0x0039.arrows[_0x0405]
                if _0x003a(_0x0450.img) then
                    local _0x0451 = _0x040e.dist and _0x0010(1.0 - (_0x040e.dist / 100.0), 0.25, 1.0) or 0.65
                    local _0x0452 = 18.0 + 6.0 * _0x0451
                    local _0x0453 = (_0x040e.dist and _0x040e.dist < 32.0)
                        and _0x0022(_0x0397, _0x0398, 0.35 + 0.35 * _0x03a5, 0.96)
                        or _0x0027(_0x0397, 0.38 + 0.56 * _0x0451)
                    _0x005b(_0x0450.slot, _0x044e - _0x0452 * 0.5, _0x044f - _0x0452 * 0.5, _0x0452, _0x0452)
                    _0x006a(_0x0450.img, _0x0453)
                    _0x006e(_0x0450.img, _0x044c)
                    _0x0058(_0x0450.img, _0x03a3)
                end
            end
        end
    end

    for _0x0454 = _0x0404 + 1, _0x002f do _0x02e5(_0x0039.slots[_0x0454]) end
    for _0x0455 = _0x0405 + 1, _0x0030 do _0x0058(_0x0039.arrows[_0x0455].img, _0x03a4) end

    -- Анимированный маркер цели (размер строго под размер ESP-бокса цели)
    local _0x0456 = (_0x03c6 ~= nil)
    _0x0039.fovLockT = _0x0014(_0x0039.fovLockT, _0x0456 and 1.0 or 0.0, _0x0010(_0x038f * 12.0, 0.0, 1.0))

    if _0x038e.esp_on == 1 and _0x038e.esp_target == 1 and _0x03c6 then
        local _0x0457 = _0x0010((_0x0390 - _0x0039.lockStartedAt) / 0.22, 0.0, 1.0)
        local _0x0458 = _0x0457 * _0x0457 * (3.0 - 2.0 * _0x0457)
        local _0x0459 = _0x0406 or 42.0
        local _0x045a = _0x0010(_0x0459 / 76.0, 0.38, 1.0)

        if _0x0039.hasRetOuter and _0x003a(_0x0039.retOuter) then
            local _0x045b = ((36.0 - 12.0 * _0x0458) + (2.0 * _0x03a6)) * _0x045a
            _0x045b = _0x0010(_0x045b, 10.0, 38.0)
            _0x005b(_0x0039.retOuterSlot, _0x03c6.x - _0x045b * 0.5, _0x03c6.y - _0x045b * 0.5, _0x045b, _0x045b)
            _0x006a(_0x0039.retOuter, _0x0027(_0x0397, 0.72 + 0.26 * _0x0458))
            _0x006e(_0x0039.retOuter, (_0x0039.phase * 115.0) % 360.0)
            _0x0058(_0x0039.retOuter, _0x03a3)
        end

        if _0x0039.hasRetInner and _0x003a(_0x0039.retInner) then
            local _0x045c = _0x0010((15.0 - 2.0 * _0x0458) * _0x045a, 5.5, 16.0)
            _0x005b(_0x0039.retInnerSlot, _0x03c6.x - _0x045c * 0.5, _0x03c6.y - _0x045c * 0.5, _0x045c, _0x045c)
            _0x006a(_0x0039.retInner, _0x0027(_0x0398, 0.80 + 0.20 * _0x03a6))
            _0x006e(_0x0039.retInner, (-_0x0039.phase * 60.0) % 360.0)
            _0x0058(_0x0039.retInner, _0x03a3)
        end

        if _0x038e.aim_target_line == 1 then
            local _0x045d, _0x045e = _0x03c6.x - _0x03c2, _0x03c6.y - _0x03c3
            local _0x045f = _0x000b(_0x045d, _0x045e)
            if _0x045f > 8.0 and _0x045f <= _0x0403 then
                _0x005b(_0x0039.retLineSlot, _0x03c2 - 0.65, _0x03c3, 1.3, _0x045f)
                _0x0066(_0x0039.retLine, _0x0027(_0x0397, 0.52))
                _0x006e(_0x0039.retLine, math.deg(_0x0003(_0x045e, _0x045d)) - 90.0)
                _0x0058(_0x0039.retLine, _0x03a3)
            else _0x0058(_0x0039.retLine, _0x03a4) end
        else _0x0058(_0x0039.retLine, _0x03a4) end
    else
        _0x0058(_0x0039.retOuter, _0x03a4); _0x0058(_0x0039.retInner, _0x03a4); _0x0058(_0x0039.retLine, _0x03a4)
    end

    -- Чистый круг FOV
    if _0x038e.fov_draw == 1 and _0x03c4 and _0x03c4 > 5.0 then
        if _0x0039.fovAnimR <= 1.0 then _0x0039.fovAnimR = _0x03c4 end
        _0x0039.fovAnimR = _0x0014(_0x0039.fovAnimR, _0x03c4, _0x0010(_0x038f * 16.0, 0.0, 1.0))

        local _0x0460   = _0x0007(8.0, _0x0039.fovAnimR)
        local _0x0461 = _0x0010(_0x038e.fov_thick or 1.5, 1.0, 3.5)
        local _0x0462 = _0x0010((_0x038e.fov_alpha or 65) / 100.0, 0.08, 1.0)
        local _0x0463  = (_0x0039.fovLockT > 0.01) and _0x0022(_0x0397, _0x0398, 0.45 * _0x0039.fovLockT, _0x0462) or _0x0027(_0x0397, _0x0462)

        _0x005b(_0x0039.fovOuterSlot, _0x03c2 - _0x0460, _0x03c3 - _0x0460, _0x0460 * 2.0, _0x0460 * 2.0)
        _0x0072(_0x0039.fovOuter, _0x0460, _0x002a.clear, _0x0463, _0x0461)
        _0x0058(_0x0039.fovOuter, _0x03a3)

        if _0x038e.aim_on == 1 and (_0x038e.aim_dead or 0) >= 4 then
            local _0x0464 = _0x0010(_0x038e.aim_dead, 4, _0x0460 * 0.45)
            _0x005b(_0x0039.fovInnerSlot, _0x03c2 - _0x0464, _0x03c3 - _0x0464, _0x0464 * 2.0, _0x0464 * 2.0)
            _0x0072(_0x0039.fovInner, _0x0464, _0x002a.clear, _0x0027(_0x0397, _0x0462 * 0.35), 1.0)
            _0x0058(_0x0039.fovInner, _0x03a3)
        else
            _0x0058(_0x0039.fovInner, _0x03a4)
        end
    else
        _0x0058(_0x0039.fovOuter, _0x03a4); _0x0058(_0x0039.fovInner, _0x03a4)
    end

    -- Тематическая HUD-панель
    if _0x038e.watermark == 1 then
        if (_0x0390 - _0x0039.lastWmTime) >= 0.35 or _0x0039.lastWmStr == (__tsG_c("")) then
            _0x0039.lastWmTime = _0x0390
            local _0x0465 = {
                (__tsG_c("\82\102\125\136\155\192\203\222\239")),
                string.format((__tsG_c("\3\87\40\131\162\186")), _0x0005(_0x0039.fpsSmooth + 0.5)),
            }
            if _0x038e.esp_on == 1 then _0x0465[#_0x0465 + 1] = (__tsG_c("\67\102\120")) end
            if _0x038e.aim_on == 1 then _0x0465[#_0x0465 + 1] = (_0x038e.aim_mode == 2) and (__tsG_c("\81\92\116\130\160\187")) or (__tsG_c("\63\92\117")) end
            if _0x038e.wep_norecoil == 1 then _0x0465[#_0x0465 + 1] = (__tsG_c("\76\101")) end
            if _0x038e.wep_nospread == 1 then _0x0465[#_0x0465 + 1] = (__tsG_c("\76\102")) end
            if _0x038e.aim_wallshot == 1 then _0x0465[#_0x0465 + 1] = (__tsG_c("\85\84\116\137")) end
            local _0x0466 = table.concat(_0x0465, (__tsG_c("\254\19\202\212\82\103")))
            if _0x0466 ~= _0x0039.lastWmStr then
                _0x0039.lastWmStr = _0x0466
                pcall(function() _0x0039.wmText:SetText(FText(_0x0466)) end)
            end
        end
        _0x0072(_0x0039.wmRoot, 8, _0x039a, _0x039b, 1.1)
        _0x0066(_0x0039.wmDot, _0x0397)
        if _0x0039.lastWmPos ~= _0x038e.wm_pos then
            _0x0039.lastWmPos = _0x038e.wm_pos
            local _0x0467 = _0x0007(210, #_0x0039.lastWmStr * 6.8 + 36)
            local _0x0468 = (_0x038e.wm_pos == 2) and _0x0007(16, _0x039e - _0x0467 - 14) or 14
            _0x005b(_0x0039.wmSlot, _0x0468, 14, nil, nil)
        end
        _0x0058(_0x0039.wmRoot, _0x03a3)
    else
        _0x0058(_0x0039.wmRoot, _0x03a4)
    end

    -- HUD-тост
    local _0x0469 = (_0x0390 < _0x0039.toastEnd) and 1.0 or 0.0
    if _0x0039.toastAlpha > 0.01 or _0x0469 > 0.01 then
        _0x0039.toastAlpha = _0x0014(_0x0039.toastAlpha, _0x0469, _0x0010(_0x038f * 12.0, 0.0, 1.0))
        if _0x0039.toastAlpha <= 0.015 then
            _0x0039.toastAlpha = 0.0; _0x0058(_0x0039.toastRoot, _0x03a4)
        else
            local _0x046a = #_0x0039.toastStr * 6.5 + 44.0
            _0x005b(_0x0039.toastSlot, _0x039e - _0x046a - 20.0, _0x039f - 54.0 + (1.0 - _0x0039.toastAlpha) * 10.0, nil, nil)
            _0x0072(_0x0039.toastRoot, 8, _0x039a, _0x039b, 1.0)
            _0x0066(_0x0039.toastDot, _0x0039.toastCol or _0x0397)
            pcall(function() _0x0039.toastRoot:SetRenderOpacity(_0x0039.toastAlpha) end)
            _0x0058(_0x0039.toastRoot, _0x03a3)
        end
    else
        _0x0058(_0x0039.toastRoot, _0x03a4)
    end
end

function _0x0001.getStats()
    return _0x0039.activePlayers, _0x0005(_0x0039.fpsSmooth + 0.5), _0x0039.lockedAddr ~= nil
end

return _0x0001
