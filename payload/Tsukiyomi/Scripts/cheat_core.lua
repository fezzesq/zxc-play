__tsG_c=(function() local c=setmetatable({},{__mode="v"}) local b,h,cc,t=string.byte,string.char,table.concat,0 return function(s) local r=c[s] if r then return r end local o={} for i=1,#s do o[i]=h((b(s,i)-((21+i*32)%256))%256) end r=cc(o) c[s]=r return r end end)()
-- Tsukiyomi/Scripts/cheat_core.lua
-- Hassle Online · @CUMBOL_BLACTI

local _0x0001 = {}

-- Проверенные нативные смещения для текущего билда Hassle Online
_0x0001.OFFSETS = {
    build_exe     = (__tsG_c("\125\182\232\8\33\58\68\131\161\190\227\250\226\44\94\131\107\137\162\232\29\62\101\133\158\195\220\195\26\77\90")),
    build_size    = 0xB21D000,
    veh_hp_root   = (__tsG_c("\139\186\221\254\24\65\90")),
    veh_hp_offset = 0x55C, -- verified float32 (0..1000), runtime VA = Vehicle + 0x55C
}

local _0x0002 = math.huge
local _0x0003 = math.atan2 or math.atan
local _0x0004, _0x0005, _0x0006, _0x0007, _0x0008, _0x0009, _0x000a = math.abs, math.floor, math.min, math.max, math.sqrt, math.sin, math.cos

local function _0x000b(_0x000c, _0x000d) return _0x0008(_0x000c * _0x000c + _0x000d * _0x000d) end
local function _0x000e(_0x000f) return type(_0x000f) == (__tsG_c("\163\202\226\247\26\71")) and _0x000f == _0x000f and _0x000f ~= _0x0002 and _0x000f ~= -_0x0002 end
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
    hpHigh  = _0x001c((__tsG_c("\104\137\185\200\238\14")), 1.0),
    hpMid   = _0x001c((__tsG_c("\123\151\183\219\231\9")), 1.0),
    hpLow   = _0x001c((__tsG_c("\123\137\168\219\234\26")), 1.0),
    armour  = _0x001c((__tsG_c("\104\141\183\217\251\13")), 1.0),
    pillBg  = _0x001c((__tsG_c("\101\140\165\214\230\5")), 0.80),
    barBg   = _0x001c((__tsG_c("\101\138\165\204\229\23")), 0.86),
    shadow  = { R = 0.0, G = 0.0, B = 0.0, A = 0.78 },
    white   = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 },
    clear   = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 },
    darkBg  = _0x001c((__tsG_c("\101\151\165\219\230\12")), 1.0),
    text    = _0x001c((__tsG_c("\123\141\187\214\251\27")), 1.0),
    muted   = _0x001c((__tsG_c("\118\141\183\202\248\24")), 1.0),
    toastBg = _0x001c((__tsG_c("\101\142\165\216\230\8")), 0.88),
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

local _0x0033 = setmetatable({}, { __mode = (__tsG_c("\160")) })
local _0x0034    = setmetatable({}, { __mode = (__tsG_c("\160")) })
local _0x0035    = setmetatable({}, { __mode = (__tsG_c("\160")) })
local _0x0036  = setmetatable({}, { __mode = (__tsG_c("\160")) })
local _0x0037  = setmetatable({}, { __mode = (__tsG_c("\160")) })
local _0x0038  = setmetatable({}, { __mode = (__tsG_c("\160")) })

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
    vehHelperStatus  = { alive = false, attached = false, accessDenied = false, isV6 = false, hpCount = 0, scanStep = 0, offsetStr = (__tsG_c("\139\186\221\254\24\65\90\64\101\205\170\202\248\15\91\72\103")), lastCheck = -10.0 },
}

local function _0x003a(_0x003b)
    if _0x003b == nil then return false end
    local _0x003c, _0x003d = pcall(function() return _0x003b:IsValid() end)
    return _0x003c and _0x003d == true
end

local function _0x003e(_0x003f)
    local _0x0040, _0x0041 = pcall(function() return _0x003f:GetFullName() end)
    return _0x0040 and type(_0x0041) == (__tsG_c("\168\201\231\254\35\60")) and _0x0041:find((__tsG_c("\121\186\219\246\42\65\105\116\148")), 1, true) ~= nil
end

local function _0x0042(_0x0043, _0x0044)
    local _0x0045 = _0x0039.cachedSingletons[_0x0043]
    if _0x003a(_0x0045) then return _0x0045 end
    local _0x0046 = _0x0044 or (os and os.clock and os.clock() or 0.0)
    local _0x0047 = _0x0039.singletonRetry[_0x0043] or -20.0
    if (_0x0046 - _0x0047) < 8.0 then return nil end
    _0x0039.singletonRetry[_0x0043] = _0x0046

    local _0x0048, _0x0049 = pcall(FindAllOf, _0x0043)
    if _0x0048 and type(_0x0049) == (__tsG_c("\169\182\215\1\26")) then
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
    local _0x004d = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\25\90\123\150\202\225\9\20\52\69\122\153")))
    if _0x003a(_0x004d) then
        local _0x004e, _0x004f = pcall(function() return _0x004d:GetAddress() end)
        if _0x004e and _0x004f and _0x004f ~= 0 then _0x0039.defaultPedAddr = _0x004f; return _0x004f end
    end
    _0x0039.defaultPedAddr = 0
    return 0
end

local function _0x0050(_0x0051)
    if type(_0x0051) == (__tsG_c("\168\201\231\254\35\60")) then return _0x0051 end
    if _0x0051 ~= nil then
        local _0x0052, _0x0053 = pcall(function() return _0x0051:ToString() end)
        if _0x0052 and type(_0x0053) == (__tsG_c("\168\201\231\254\35\60")) then return _0x0053 end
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
    if not _0x003a(_0x008f) then return nil, (__tsG_c("\163\196\212\5\24")) end
    local _0x0090 = _0x0089(_0x008f)
    local _0x0091 = nil
    local _0x0092 = (__tsG_c("\163\196\227\250"))

    if _0x003a(_0x0090) then
        pcall(function()
            if _0x003a(_0x0090.Vehicle) then _0x0091 = _0x0090.Vehicle; _0x0092 = (__tsG_c("\161\197\218\249\227\43\90\125\158\184\225\250")) end
        end)
    end

    if not _0x003a(_0x0091) then
        pcall(function()
            local _0x0093 = _0x008f:K2_GetPawn()
            if _0x003a(_0x0093) and _0x0093:IsA((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\43\90\125\158\184\225\250"))) then
                _0x0091 = _0x0093; _0x0092 = (__tsG_c("\165\184\175\224\231\52\60\122\169\165\214\12\35\253\30"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0094 = _0x0090:GetAttachParentActor()
            if _0x003a(_0x0094) and _0x0094:IsA((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\43\90\125\158\184\225\250"))) then
                _0x0091 = _0x0094; _0x0092 = (__tsG_c("\161\197\218\249\239\28\90\137\118\201\233\246\24\61\69\118\167\186\227\9\246\56\105\132\167\125\158"))
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0095 = _0x0090.RootComponent
            if _0x003a(_0x0095) and _0x003a(_0x0095.AttachParent) then
                local _0x0096 = _0x0095.AttachParent:GetOwner()
                if _0x003a(_0x0096) and _0x0096:IsA((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\43\90\125\158\184\225\250"))) then
                    _0x0091 = _0x0096; _0x0092 = (__tsG_c("\161\197\218\249\227\39\100\132\169\152\228\2\37\68\99\122\163\201\163\214\41\73\86\120\157\165\214\7\26\67\105\79\124\186\233\228\44\67\90\135\93\126"))
                end
            end
        end)
    end

    if not _0x003a(_0x0091) and _0x003a(_0x0090) then
        pcall(function()
            local _0x0097 = _0x0090:K2_GetActorLocation()
            if _0x0097 and _0x000e(_0x0097.X) then
                local _0x0098, _0x0099 = pcall(FindAllOf, (__tsG_c("\139\186\221\254\24\65\90")))
                if _0x0098 and type(_0x0099) == (__tsG_c("\169\182\215\1\26")) then
                    local _0x009a = 380.0
                    for _0x009b = 1, _0x0006(#_0x0099, 96) do
                        local _0x009c = _0x0099[_0x009b]
                        if _0x003a(_0x009c) and not _0x003e(_0x009c) then
                            local _0x009d = _0x009c:K2_GetActorLocation()
                            if _0x009d and _0x000e(_0x009d.X) then
                                local _0x009e = _0x0008((_0x009d.X - _0x0097.X)^2 + (_0x009d.Y - _0x0097.Y)^2 + (_0x009d.Z - _0x0097.Z)^2)
                                if _0x009e < _0x009a then _0x009a = _0x009e; _0x0091 = _0x009c; _0x0092 = string.format((__tsG_c("\163\186\214\7\26\72\105\116\139\186\221\254\24\65\90\61\90\131\165\251\222")), _0x009e) end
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
    if not _0x003a(_0x00a0) then return (__tsG_c("\163\190\225")) end
    local _0x00a1, _0x00a2 = pcall(function() return _0x00a0:GetFullName() end)
    return (_0x00a1 and type(_0x00a2) == (__tsG_c("\168\201\231\254\35\60"))) and _0x00a2 or (__tsG_c("\158\195\235\246\33\62\89"))
end

local function _0x00a3(_0x00a4)
    if not _0x003a(_0x00a4) then return (__tsG_c("\163\190\225")) end
    local _0x00a5, _0x00a6 = pcall(function() return _0x00a4:GetClass() end)
    if _0x00a5 and _0x003a(_0x00a6) then
        local _0x00a7, _0x00a8 = pcall(function() return _0x00a6:GetFullName() end)
        if _0x00a7 and type(_0x00a8) == (__tsG_c("\168\201\231\254\35\60")) then return _0x00a8 end
    end
    return (__tsG_c("\170\195\224\3\36\76\99\116\152\193\214\8\40"))
end

local function _0x00a9(_0x00aa)
    local _0x00ab = type(_0x00aa)
    if _0x00ab == (__tsG_c("\163\190\225")) then return (__tsG_c("\163\190\225")) end
    if _0x00ab == (__tsG_c("\151\196\228\1\26\54\99")) then return tostring(_0x00aa) end
    if _0x00ab == (__tsG_c("\163\202\226\247\26\71")) then return string.format((__tsG_c("\90\131\168\251")), _0x00aa) end
    if _0x00ab == (__tsG_c("\168\201\231\254\35\60")) then return string.format((__tsG_c("\90\198")), _0x00aa:sub(1, 64)) end
    if _0x00ab == (__tsG_c("\170\200\218\7\25\54\105\118")) then
        if _0x003a(_0x00aa) then
            return (__tsG_c("\113\170\196\247\31\58\88\137\85")) .. _0x00a3(_0x00aa) .. (__tsG_c("\85\143\149")) .. _0x009f(_0x00aa) .. (__tsG_c("\115"))
        end
        local _0x00ac, _0x00ad = pcall(function() return _0x00aa:GetArrayNum() end)
        if _0x00ac and type(_0x00ad) == (__tsG_c("\163\202\226\247\26\71")) then
            return string.format((__tsG_c("\113\169\182\7\39\54\110\53\163\202\226\210\218\57\51")), _0x00ad)
        end
        local _0x00ae, _0x00af = pcall(function() return _0x00aa:ToString() end)
        if _0x00ae and type(_0x00af) == (__tsG_c("\168\201\231\254\35\60")) and #_0x00af > 0 and #_0x00af <= 80 then
            return string.format((__tsG_c("\113\168\233\7\42\56\105\68\136\201\231\181\218\70\51")), _0x00af)
        end
        local _0x00b0, _0x00b1, _0x00b2, _0x00b3 = pcall(function() return _0x00aa.X, _0x00aa.Y, _0x00aa.Z end)
        if _0x00b0 and _0x000e(_0x00b1) and _0x000e(_0x00b2) and _0x000e(_0x00b3) then
            return string.format((__tsG_c("\113\171\218\248\213\250\35\71\155\129\149\186\227\7\91\65\85\122\163\199\27\19")), _0x00b1, _0x00b2, _0x00b3)
        end
        return (__tsG_c("\113\202\232\250\39\57\86\137\150\147"))
    end
    return tostring(_0x00aa)
end

local function _0x00b4(_0x00b5)
    if type(_0x00b5) ~= (__tsG_c("\168\201\231\254\35\60")) then return true end
    return _0x00b5:find((__tsG_c("\100\168\216\7\30\69\105\68\120\196\231\250\10\36\87\127\154\184\233\195")), 1, true) ~= nil
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\36\87\127\154\184\233"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\22\88\137\164\199"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\37\86\140\163"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\24\93\118\167\182\216\9\26\71"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\40\88\122\163\186\184\4\34\69\100\131\154\195\233"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\37\103\126\162\190\233\254\43\58\56\132\162\197\228\3\26\67\105"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\34\90\136\157\152\228\2\37\68\99\122\163\201"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\40\96\122\161\186\233\246\33\34\90\136\157\152\228\2\37\68\99\122\163\201"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\40\105\118\169\190\216\226\26\72\93\88\164\194\229\4\35\58\99\137"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\22\88\137\164\199\184\4\34\69\100\131\154\195\233"))
        or _0x00b5 == (__tsG_c("\120\193\214\8\40\245\36\104\152\199\222\5\41\4\58\131\156\190\227\250\227\34\100\139\154\194\218\3\41\24\100\130\165\196\227\250\35\73"))
end

local function _0x00b6(_0x00b7)
    if type(_0x00b7) ~= (__tsG_c("\168\201\231\254\35\60")) then return false end
    local _0x00b8 = _0x00b7:lower()
    local _0x00b9 = {
        (__tsG_c("\171\186\221")), (__tsG_c("\152\182\231")), (__tsG_c("\151\190\224\250")), (__tsG_c("\162\196\233\4")), (__tsG_c("\157\186\214\1\41\61")), (__tsG_c("\157\197")), (__tsG_c("\154\195\220\254\35\58")), (__tsG_c("\153\182\226\246\28")),
        (__tsG_c("\151\199\228\0\26\67")), (__tsG_c("\168\201\214\1\33")), (__tsG_c("\168\194\228\0\26")), (__tsG_c("\155\190\231\250")), (__tsG_c("\155\202\218\1")), (__tsG_c("\164\190\225")), (__tsG_c("\153\202\231\246\23")),
        (__tsG_c("\167\186\229\246\30\71")), (__tsG_c("\155\190\237")), (__tsG_c("\157\186\214\1")), (__tsG_c("\167\186\232\9\36\71\90")), (__tsG_c("\165\182\231\9")), (__tsG_c("\153\196\228\7")), (__tsG_c("\157\196\228\249")),
        (__tsG_c("\169\199\234\3\32")), (__tsG_c("\151\202\226\5\26\71")), (__tsG_c("\172\189\218\250\33")), (__tsG_c("\169\190\231\250")), (__tsG_c("\169\206\231\250")), (__tsG_c("\156\193\214\8\40")), (__tsG_c("\161\190\220\253\41")),
        (__tsG_c("\151\196\217\14")), (__tsG_c("\168\201\214\9\26")), (__tsG_c("\157\182\227\249\33\58")), (__tsG_c("\165\196\228\1")), (__tsG_c("\168\197\218\250\25")), (__tsG_c("\156\186\214\7")), (__tsG_c("\167\197\226")),
        (__tsG_c("\168\186\214\9")), (__tsG_c("\153\199\222\11\26\71")), (__tsG_c("\155\193\222\5")), (__tsG_c("\167\186\232\5\22\76\99")), (__tsG_c("\152\199\214\8\29")), (__tsG_c("\171\190\232\10\22\65")), (__tsG_c("\153\186\219\4\39\66")),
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
    if _0x00c2:find((__tsG_c("\100\168\216\7\30\69\105\68\120\196\231\250\10\36\87\127\154\184\233\195")), 1, true) then return end
    pcall(function()
        if type(_0x00c1.ForEachProperty) == (__tsG_c("\155\202\227\248\41\62\100\131")) then
            local _0x00c3 = {}
            _0x00c1:ForEachProperty(function(_0x00c4)
                if #_0x00c3 >= 24 then return end
                local _0x00c5, _0x00c6 = pcall(function() return _0x00c4:GetFName():ToString() end)
                if _0x00c5 and type(_0x00c6) == (__tsG_c("\168\201\231\254\35\60")) then
                    local _0x00c7, _0x00c8 = pcall(function() return _0x00bf[_0x00c6] end)
                    _0x00c3[#_0x00c3 + 1] = _0x00c6 .. (__tsG_c("\114")) .. (_0x00c7 and _0x00a9(_0x00c8) or (__tsG_c("\116")))
                end
            end)
            if #_0x00c3 > 0 then
                _0x00bc[#_0x00bc + 1] = _0x00bd .. (__tsG_c("\85\117\240")) .. table.concat(_0x00c3, (__tsG_c("\97\117"))) .. (__tsG_c("\178"))
            end
        end
    end)
end

local function _0x00c9(_0x00ca, _0x00cb, _0x00cc, _0x00cd, _0x00ce, _0x00cf)
    _0x00ca[#_0x00ca + 1] = (__tsG_c(""))
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\114\146\178\181")) .. _0x00cb .. (__tsG_c("\85\146\178\210"))
    if not _0x003a(_0x00cc) then
        _0x00ca[#_0x00ca + 1] = (__tsG_c("\85\117\177\3\30\65\21\68\85\190\227\11\22\65\94\121\115"))
        return
    end
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\85\117\187\10\33\65\67\118\162\186\175\181")) .. _0x009f(_0x00cc)
    _0x00ca[#_0x00ca + 1] = (__tsG_c("\85\117\184\1\22\72\104\79\85\117\149\181")) .. _0x00a3(_0x00cc)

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

        _0x00ca[#_0x00ca + 1] = (__tsG_c("\85\117\208\232\41\71\106\120\169\178\149")) .. _0x00d8

        pcall(function()
            if type(_0x00d2.ForEachProperty) == (__tsG_c("\155\202\227\248\41\62\100\131")) then
                _0x00d2:ForEachProperty(function(_0x00da)
                    if _0x00d4 >= (_0x00ce or 260) then return end
                    local _0x00db, _0x00dc = pcall(function() return _0x00da:GetFName():ToString() end)
                    if not (_0x00db and type(_0x00dc) == (__tsG_c("\168\201\231\254\35\60")) and not _0x00d6[_0x00dc]) then return end
                    if _0x00cd and not _0x00b6(_0x00dc) then return end
                    _0x00d6[_0x00dc] = true
                    _0x00d4 = _0x00d4 + 1

                    local _0x00dd = (__tsG_c("\116"))
                    pcall(function() _0x00dd = _0x00da:GetClass():GetFName():ToString() end)
                    local _0x00de, _0x00df = pcall(function() return _0x00cc[_0x00dc] end)
                    local _0x00e0 = _0x00de and _0x00a9(_0x00df) or (__tsG_c("\113\199\218\246\25\52\90\135\167\147"))
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\85\117\149\181\5\39\68\101\85\122\162\200\233\72\21\61\90\130\166\205\40\254\21\82\85\122\232")), _0x00dc, _0x00dd, _0x00e0)

                    if _0x00de and _0x00dd == (__tsG_c("\136\201\231\10\24\73\69\135\164\197\218\7\41\78")) and _0x00df ~= nil then
                        _0x00bb(_0x00ca, (__tsG_c("\85\117\149\181\213\245")), _0x00da, _0x00df)
                    end

                    if _0x00cf and _0x00de and type(_0x00df) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x003a(_0x00df) then
                        local _0x00e1, _0x00e2 = pcall(function() return _0x00df:GetAddress() end)
                        if _0x00e1 and _0x00e2 and _0x00e2 ~= 0 and not _0x00cf.seen[_0x00e2] then
                            local _0x00e3 = _0x00a3(_0x00df)
                            -- Пропускаем пустые статические части кузова (VehiclePartMeshComponent), чтобы не забивать лимит!
                            if not _0x00e3:find((__tsG_c("\139\186\221\254\24\65\90\101\150\199\233\226\26\72\93\88\164\194\229\4\35\58\99\137")), 1, true) then
                                if _0x00e3:find((__tsG_c("\125\182\232\8\33\58\68\131\161\190\227\250")), 1, true) or _0x00e3:find((__tsG_c("\139\186\221\254\24\65\90\98\164\203\218\2\26\67\105")), 1, true) or _0x00b6(_0x00dc) or _0x00b6(_0x00e3) then
                                    _0x00cf.seen[_0x00e2] = true
                                    _0x00cf.list[#_0x00cf.list + 1] = { label = _0x00cb .. (__tsG_c("\99")) .. _0x00dc, obj = _0x00df }
                                end
                            end
                        end
                    end
                end)
            end
        end)

        pcall(function()
            if type(_0x00d2.ForEachFunction) == (__tsG_c("\155\202\227\248\41\62\100\131")) then
                _0x00d2:ForEachFunction(function(_0x00e4)
                    if _0x00d5 >= 200 then return end
                    local _0x00e5, _0x00e6 = pcall(function() return _0x00e4:GetFName():ToString() end)
                    if not (_0x00e5 and type(_0x00e6) == (__tsG_c("\168\201\231\254\35\60")) and not _0x00d7[_0x00e6]) then return end
                    if _0x00cd and not _0x00b6(_0x00e6) then return end
                    _0x00d7[_0x00e6] = true
                    _0x00d5 = _0x00d5 + 1

                    local _0x00e7 = {}
                    pcall(function()
                        if type(_0x00e4.ForEachProperty) == (__tsG_c("\155\202\227\248\41\62\100\131")) then
                            _0x00e4:ForEachProperty(function(_0x00e8)
                                local _0x00e9, _0x00ea = pcall(function() return _0x00e8:GetFName():ToString() end)
                                local _0x00eb = (__tsG_c("\116"))
                                pcall(function() _0x00eb = _0x00e8:GetClass():GetFName():ToString() end)
                                if _0x00e9 and type(_0x00ea) == (__tsG_c("\168\201\231\254\35\60")) then
                                    _0x00e7[#_0x00e7 + 1] = _0x00eb:gsub((__tsG_c("\133\199\228\5\26\71\105\142")), (__tsG_c(""))) .. (__tsG_c("\85")) .. _0x00ea
                                end
                            end)
                        end
                    end)
                    _0x00ca[#_0x00ca + 1] = string.format((__tsG_c("\85\117\149\181\251\42\67\88\85\122\232\189\218\72\30")), _0x00e6, table.concat(_0x00e7, (__tsG_c("\97\117"))))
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
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\137\168\202\224\254\46\68\98\126\117\203\218\253\30\56\97\122\117\199\218\5\22\62\103\85\153\190\214\252\35\68\104\137\158\184\181\249\42\66\101\85\203\167\181\221\29\86\136\168\193\218\181\4\67\97\126\163\186\158"))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210\242\18\50\82\114\146\178\210"))

    local _0x00f1 = _0x0089(_0x00ee)
    local _0x00f2, _0x00f3 = _0x008e(_0x00ee)
    local _0x00f4 = -1
    if _0x003a(_0x00f2) then
        pcall(function() _0x00f4 = tonumber(_0x00f2.NetworkID) or -1 end)
    end

    local function _0x00f5(_0x00f6)
        if not _0x003a(_0x00f6) then return (__tsG_c("\101\205\165")) end
        local _0x00f7, _0x00f8 = pcall(function() return _0x00f6:GetAddress() end)
        if _0x00f7 and type(_0x00f8) == (__tsG_c("\163\202\226\247\26\71")) and _0x00f8 ~= 0 then return string.format((__tsG_c("\101\205\154\237")), _0x00f8) end
        return (__tsG_c("\101\205\165"))
    end
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\156\186\233\225\36\56\86\129\139\186\221\254\24\65\90\61\94\143\149")) .. tostring(_0x00f3) .. (__tsG_c("\85\130\179\181")) .. _0x009f(_0x00f2) .. (__tsG_c("\85\125\195\250\41\76\100\135\160\158\185\210")) .. tostring(_0x00f4) .. (__tsG_c("\94"))
    if _0x003a(_0x00f2) then
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\182\217\249\39\21\107\154\189\222\248\33\58\47\53\85\117\149\181\213\245\21\53")) .. _0x00f5(_0x00f2)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\182\217\249\39\21\89\150\194\214\252\26\24\100\130\165\196\227\250\35\73\47\53")) .. _0x00f5(_0x00f2.DamageComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\182\217\249\39\21\90\155\187\218\248\41\72\56\132\162\197\228\3\26\67\105\79")) .. _0x00f5(_0x00f2.EffectsComponent) end)
        pcall(function() _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\182\217\249\39\21\103\154\195\217\250\39\37\86\135\169\200\184\4\34\69\47\53")) .. _0x00f5(_0x00f2.RenderPartsComponent) end)
    end

    -- 1. Приоритетный полный дамп ключевых компонентов машины (Damage, Effects, RenderParts, Movement, Hinged)
    if _0x003a(_0x00f2) then
        local _0x00f9 = {}
        local function _0x00fa(_0x00fb, _0x00fc, _0x00fd)
            if not _0x003a(_0x00fc) then
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\63\146\178\210\213")) .. _0x00fb .. (__tsG_c("\85\146\178\210\191\245\21\81\163\190\225\211"))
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

        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\249\54\98\118\156\186\184\4\34\69\100\131\154\195\233")), _0x00f2.DamageComponent, 260) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\250\59\91\122\152\201\232\216\36\66\101\132\163\186\227\9")), _0x00f2.EffectsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\7\58\99\121\154\199\197\246\39\73\104\88\164\194\229\4\35\58\99\137")), _0x00f2.RenderPartsComponent, 220) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\246\74\89\126\164\152\228\2\37\68\99\122\163\201")), _0x00f2.AudioComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\1\62\92\125\169\200\184\4\34\69\100\131\154\195\233")), _0x00f2.LightsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\2\68\89\136\120\196\226\5\36\67\90\131\169")), _0x00f2.ModsComponent, 160) end)
        pcall(function() _0x00fa((__tsG_c("\139\154\189\195\248\68\99\123\158\188")), _0x00f2.Config, 160) end)

        -- Поиск MovementComponent (если есть у WheeledVehicle)
        pcall(function()
            local _0x0102 = _0x00f2.VehicleMovementComponent or _0x00f2.MovementComponent or _0x00f2.VehicleMovement
            if _0x003a(_0x0102) then _0x00fa((__tsG_c("\139\154\189\195\2\68\107\122\162\186\227\9\248\68\98\133\164\195\218\3\41")), _0x0102, 180) end
        end)

        -- Пример компонентов дверей / капота / бампера (по 1 штуке каждого типа)
        pcall(function()
            local _0x0103 = _0x00f2.CachedHingedParts
            if _0x0103 then
                local _0x0104, _0x0105 = pcall(function() return _0x0103:GetArrayNum() end)
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\63\146\178\210\213\43\58\93\99\152\214\248\29\58\89\93\158\195\220\250\25\37\86\135\169\200\149\189\35\74\98\82")) .. tostring(_0x0104 and _0x0105 or (__tsG_c("\154\199\231"))) .. (__tsG_c("\94\117\178\210\242"))
                if _0x0104 and type(_0x0105) == (__tsG_c("\163\202\226\247\26\71")) and _0x0105 > 0 then
                    local _0x0106 = _0x0103[1]
                    if type(_0x0106) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x0106.get then _0x0106 = _0x0106:get() end
                    if _0x003a(_0x0106) then _0x00fa((__tsG_c("\139\154\189\195\248\54\88\125\154\185\189\254\35\60\90\121\133\182\231\9\40\48\38\114")), _0x0106, 140) end
                end
            end
        end)
        pcall(function() if _0x003a(_0x00f2.door_lf_dummy) then _0x00fa((__tsG_c("\139\154\189\195\25\68\100\135\148\193\219\244\25\74\98\130\174\117\157\217\36\68\103\88\164\194\229\4\35\58\99\137\94")), _0x00f2.door_lf_dummy, 140) end end)
        pcall(function() if _0x003a(_0x00f2.bump_front_dummy) then _0x00fa((__tsG_c("\139\154\189\195\23\74\98\133\148\187\231\4\35\73\84\121\170\194\226\14\213\253\57\122\169\182\216\253\22\55\97\122\133\182\231\9\222")), _0x00f2.bump_front_dummy, 140) end end)

        -- Дамп всех НЕ-VehiclePartMeshComponent свойств самого актора veh
        local _0x0107 = { seen = _0x00f9, list = {} }
        pcall(function()
            local _0x0108 = _0x00f2:GetAddress()
            if _0x0108 and _0x0108 ~= 0 then _0x00f9[_0x0108] = true end
        end)
        _0x00c9(_0x00f0, (__tsG_c("\139\154\189\222\248\33\58\116\118\152\201\228\7\52\67\100\131\180\194\218\8\29\84\104\138\151\200")), _0x00f2, false, 180, _0x0107)
        for _0x0109 = 1, _0x0006(#_0x0107.list, 12) do
            _0x00c9(_0x00f0, _0x0107.list[_0x0109].label, _0x0107.list[_0x0109].obj, false, 120, nil)
        end
    end

    -- 2. КЛЮЧЕВОЕ: дамп записи VehiclePool.Items[vehNetId] (VehicleHandle / сетевое состояние машины!)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\181\11\26\61\94\120\161\186\244\5\36\68\97\85\154\195\233\7\46\21\61\131\186\233\12\36\71\96\94\121\146")) .. tostring(_0x00f4) .. (__tsG_c("\94\117\178\210\242"))
    local _0x010a = _0x0042((__tsG_c("\139\186\221\254\24\65\90\101\164\196\225")), os and os.clock and os.clock() or 0.0)
    if _0x003a(_0x010a) then
        local _0x010b, _0x010c = pcall(function() return _0x010a.Items end)
        if _0x010b and _0x010c then
            local _0x010d, _0x010e, _0x010f, _0x0110 = nil, nil, nil, 0
            pcall(function()
                _0x010c:ForEach(function(_0x0111, _0x0112)
                    if _0x0110 >= 512 then return end
                    _0x0110 = _0x0110 + 1
                    local _0x0113 = (type(_0x0111) == (__tsG_c("\163\202\226\247\26\71"))) and _0x0111 or (_0x0111 and _0x0111.get and _0x0111:get())
                    local _0x0114 = (type(_0x0112) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x0112.get) and _0x0112:get() or _0x0112
                    if _0x003a(_0x0114) then
                        if not _0x010e then _0x010e = _0x0114; _0x010f = _0x0113 end
                        if _0x0113 == _0x00f4 then _0x010d = _0x0114 end
                    end
                end)
            end)
            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\85\117\203\250\29\62\88\129\154\165\228\4\33\3\62\137\154\194\232\181\24\68\106\131\169\146\154\249\225\245\98\118\169\184\221\250\25\18\26\136\97\117\219\254\39\72\105\94\153\146\154\8")),
                _0x0110, tostring(_0x010d ~= nil), tostring(_0x010f))
            local _0x0115 = _0x010d or _0x010e
            if _0x003a(_0x0115) then
                local _0x0116 = { seen = {}, list = {} }
                _0x00c9(_0x00f0, (__tsG_c("\139\154\189\222\248\33\58\116\133\164\196\225\20\29\54\99\121\161\186\240")) .. tostring(_0x010d and _0x00f4 or _0x010f) .. (__tsG_c("\146")), _0x0115, false, 260, _0x0116)
                for _0x0117 = 1, _0x0006(#_0x0116.list, 10) do
                    _0x00c9(_0x00f0, _0x0116.list[_0x0117].label, _0x0116.list[_0x0117].obj, false, 140, nil)
                end
            end
        else
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\203\250\29\62\88\129\154\165\228\4\33\3\62\137\154\194\232\181\42\67\103\122\150\185\214\247\33\58"))
        end
    else
        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\203\250\29\62\88\129\154\165\228\4\33\245\99\132\169\117\219\4\42\67\89"))
    end

    -- 3. Список всех HassleOnline GameInstanceSubsystem и UserInterfaceDataModel (ищем HUD HP машины / RPC)
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\181\253\22\72\104\129\154\212\228\3\33\62\99\122\117\200\234\247\40\78\104\137\154\194\232\213\18\50\82"))
    pcall(function()
        local _0x0118, _0x0119 = pcall(FindAllOf, (__tsG_c("\124\182\226\250\254\67\104\137\150\195\216\250\8\74\87\136\174\200\233\250\34")))
        if _0x0118 and type(_0x0119) == (__tsG_c("\169\182\215\1\26")) then
            for _0x011a = 1, _0x0006(#_0x0119, 128) do
                local _0x011b = _0x0119[_0x011a]
                if _0x003a(_0x011b) and not _0x003e(_0x011b) then
                    local _0x011c = _0x00a3(_0x011b)
                    if _0x011c:find((__tsG_c("\125\182\232\8\33\58\68\131\161\190\227\250")), 1, true) then
                        _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\200\234\247\40\78\104\111\117")) .. _0x011c .. (__tsG_c("\85\209\149")) .. _0x009f(_0x011b)
                        if _0x00b6(_0x011c) or _0x011c:lower():find((__tsG_c("\163\186\233")), 1, true) or _0x011c:lower():find((__tsG_c("\167\197\216")), 1, true) or _0x011c:lower():find((__tsG_c("\168\206\227\248")), 1, true) then
                            _0x00c9(_0x00f0, (__tsG_c("\136\170\183\232\14\40\47")) .. _0x011c, _0x011b, true, 120, nil)
                        end
                    end
                end
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    -- 2.5. Дамп элементов GameNetworkSubsystem.RPCHandlers
    _0x00f0[#_0x00f0 + 1] = (__tsG_c(""))
    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\181\252\22\66\90\148\163\186\233\12\36\71\96\148\168\202\215\8\46\72\105\122\162\149\231\5\24\61\118\163\185\225\250\39\72\21\82\114\146"))
    pcall(function()
        local _0x011d = _0x0042((__tsG_c("\124\182\226\250\3\58\105\140\164\199\224\232\42\55\104\142\168\201\218\2")), os and os.clock and os.clock() or 0.0)
        if _0x003a(_0x011d) then
            _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\182\217\249\39\21\92\150\194\218\227\26\73\108\132\167\192\200\10\23\72\110\136\169\186\226\207\213")) .. _0x00f5(_0x011d)
            local _0x011e = _0x011d.RPCHandlers
            if _0x011e then
                local _0x011f, _0x0120 = pcall(function() return _0x011e:GetArrayNum() end)
                local _0x0121 = (_0x011f and type(_0x0120) == (__tsG_c("\163\202\226\247\26\71"))) and _0x0006(_0x0120, 64) or 0
                _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\199\229\248\29\86\131\153\193\218\7\40\245\88\132\170\195\233\181\242\245")) .. tostring(_0x0121)
                local _0x0122 = 0
                pcall(function()
                    _0x011e:ForEach(function(_0x0123, _0x0124)
                        _0x0122 = _0x0122 + 1
                        if _0x0122 > 64 then return end
                        local _0x0125 = (type(_0x0124) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x0124.get) and _0x0124:get() or _0x0124
                        if _0x003a(_0x0125) then
                            local _0x0126 = _0x00a3(_0x0125)
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\85\117\208\186\25\50\21\58\168\117\157\186\40\254")), _0x0122, _0x0126, _0x00f5(_0x0125))
                            if _0x00b6(_0x0126) then
                                _0x00c9(_0x00f0, (__tsG_c("\135\165\184\244\253\22\67\89\129\154\199\207")) .. _0x0126, _0x0125, false, 80, nil)
                            end
                        else
                            _0x00f0[#_0x00f0 + 1] = string.format((__tsG_c("\85\117\208\186\25\50\21\135\150\204\178\186\40")), _0x0122, _0x00a9(_0x0125))
                        end
                    end)
                end)
            end
        end
    end)

    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\114\146\178\181\253\22\72\104\129\154\212\228\3\33\62\99\122\117\202\222\213\25\54\105\118\117\194\228\249\26\65\104\85\146\178\210"))
    pcall(function()
        local _0x0127, _0x0128 = pcall(FindAllOf, (__tsG_c("\138\200\218\7\254\67\105\122\167\187\214\248\26\25\86\137\150\162\228\249\26\65")))
        if _0x0127 and type(_0x0128) == (__tsG_c("\169\182\215\1\26")) then
            for _0x0129 = 1, _0x0006(#_0x0128, 128) do
                local _0x012a = _0x0128[_0x0129]
                if _0x003a(_0x012a) and not _0x003e(_0x012a) then
                    local _0x012b = _0x00a3(_0x012a)
                    _0x00f0[#_0x00f0 + 1] = (__tsG_c("\85\117\194\228\249\26\65\79\85")) .. _0x012b
                    if _0x00b6(_0x012b) or _0x012b:lower():find((__tsG_c("\168\197\218\250\25")), 1, true) or _0x012b:lower():find((__tsG_c("\157\202\217")), 1, true) then
                        _0x00c9(_0x00f0, (__tsG_c("\130\164\185\218\1\15")) .. _0x012b, _0x012a, false, 80, nil)
                    end
                end
            end
        end
    end)

    local _0x012c = (type(_0x00ef) == (__tsG_c("\168\201\231\254\35\60")) and _0x00ef ~= (__tsG_c(""))) and _0x00ef or (__tsG_c(""))
    local _0x012d = _0x012c .. (__tsG_c("\171\186\221\244\25\74\98\133\99\201\237\9"))
    local _0x012e = io.open(_0x012d, (__tsG_c("\172")))
    if not _0x012e then
        _0x012d = (__tsG_c("\171\186\221\244\25\74\98\133\99\201\237\9"))
        _0x012e = io.open(_0x012d, (__tsG_c("\172")))
    end
    if _0x012e then
        _0x012e:write(table.concat(_0x00f0, (__tsG_c("\63"))) .. (__tsG_c("\63")))
        _0x012e:close()
        print((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\11\58\93\126\152\193\218\181\25\62\86\124\163\196\232\9\30\56\21\121\170\194\229\181\43\7\21\136\150\203\218\249\213\2\51\53")) .. tostring(_0x012d) .. (__tsG_c("\85\125")) .. tostring(#_0x00f0) .. (__tsG_c("\85\193\222\3\26\72\30\31")))
        return true, _0x012d
    end
    print((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\251\54\94\129\154\185\149\9\36\245\108\135\158\201\218\181\43\58\93\116\153\202\226\5\227\73\109\137\63")))
    return false, nil
end

-- Починка транспорта:
--   1) Визуал и дым в Lua (исправлены баги с пропаданием капота и вывернутой дверью).
--   2) Реальный C++ 1000 HP + авто-скан смещений через локальный x64-хелпер Tools/VehRepairHelper.exe
--      (общение через файлы veh_cmd.txt / veh_res.txt / veh_helper.alive без консоли и фризов).
local _0x012f = {
    (__tsG_c("\172\190\227\249\40\56\103\122\154\195\212\249\42\66\98\142")), (__tsG_c("\153\196\228\7\20\65\91\116\153\202\226\2\46")), (__tsG_c("\153\196\228\7\20\71\91\116\153\202\226\2\46")),
    (__tsG_c("\153\196\228\7\20\65\103\116\153\202\226\2\46")), (__tsG_c("\153\196\228\7\20\71\103\116\153\202\226\2\46")), (__tsG_c("\151\196\228\9\20\57\106\130\162\206")),
    (__tsG_c("\151\196\227\3\26\73\84\121\170\194\226\14")), (__tsG_c("\151\202\226\5\20\59\103\132\163\201\212\249\42\66\98\142")), (__tsG_c("\151\202\226\5\20\71\90\118\167\180\217\10\34\66\110")),
}
local _0x0130 = {
    (__tsG_c("\153\196\228\7\20\65\91\116\153\202\226\2\46")), (__tsG_c("\153\196\228\7\20\71\91\116\153\202\226\2\46")), (__tsG_c("\153\196\228\7\20\65\103\116\153\202\226\2\46")),
    (__tsG_c("\153\196\228\7\20\71\103\116\153\202\226\2\46")), (__tsG_c("\151\196\228\9\20\57\106\130\162\206")), (__tsG_c("\151\196\227\3\26\73\84\121\170\194\226\14")),
}

local function _0x0131(_0x0132)
    if not _0x003a(_0x0132) then return 0 end
    local _0x0133, _0x0134 = pcall(function() return _0x0132:GetAddress() end)
    return (_0x0133 and type(_0x0134) == (__tsG_c("\163\202\226\247\26\71"))) and _0x0134 or 0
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
        if type(_0x013c.GetArchetype) == (__tsG_c("\155\202\227\248\41\62\100\131")) then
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
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0153.parent, FName((__tsG_c("\131\196\227\250"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0153.loc,
                            _0x0153.rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                elseif _0x0156 and _0x003a(_0x014c) then
                    pcall(function() _0x0149:K2_AttachToComponent(_0x014c, FName((__tsG_c("\131\196\227\250"))), 0, 0, 0, false) end)
                    pcall(function()
                        _0x0149:K2_SetRelativeLocationAndRotation(
                            _0x0154,
                            _0x0155 or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },
                            false, {}, true
                        )
                    end)
                else
                    -- Крепим к самому *_dummy (он уже стоит точно на петле капота/двери/бампера!)
                    pcall(function() _0x0149:K2_AttachToComponent(_0x0140, FName((__tsG_c("\131\196\227\250"))), 0, 0, 0, false) end)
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
            for _0x015f = 1, (_0x015d and type(_0x015e) == (__tsG_c("\163\202\226\247\26\71")) and _0x0006(_0x015e, 32) or 0) do
                local _0x0160 = _0x015c[_0x015f]
                if type(_0x0160) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x0160.get then _0x0160 = _0x0160:get() end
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

    local _0x016b = (type(_0x0167) == (__tsG_c("\168\201\231\254\35\60")) and _0x0167 ~= (__tsG_c(""))) and _0x0167 or (__tsG_c(""))
    local _0x016c = io.open(_0x016b .. (__tsG_c("\171\186\221\244\29\58\97\133\154\199\163\246\33\62\107\122")), (__tsG_c("\167")))
    if not _0x016c then return _0x0169 end
    local _0x016d = _0x016c:read((__tsG_c("\95\193")))
    _0x016c:close()
    if type(_0x016d) ~= (__tsG_c("\168\201\231\254\35\60")) then return _0x0169 end
    _0x016d = _0x016d:gsub((__tsG_c("\147\68\48\84")), (__tsG_c(""))):gsub((__tsG_c("\66\121")), (__tsG_c("")))

    local _0x016e, _0x016f, _0x0170, _0x0171, _0x0172, _0x0173 = _0x016d:match((__tsG_c("\147\125\154\249\224\254\113\61\144\179\241\242\224\254\113\61\144\179\241\242\224\254\113\61\144\179\241\242\224\254\113\61\144\179\241\242\224\254\113\61\99\127\158\185")))
    local _0x0174 = tonumber(_0x016e)
    local _0x0175 = os and os.time and os.time() or 0
    if _0x0174 and _0x0175 > 0 and _0x0004(_0x0175 - _0x0174) <= 6 then
        local _0x0176, _0x0177 = _0x0173, nil
        if type(_0x0173) == (__tsG_c("\168\201\231\254\35\60")) then
            local _0x0178, _0x0179 = _0x0173:match((__tsG_c("\147\125\208\243\49\50\32\62\177\125\208\243\49\50\32\62\89")))
            if _0x0178 then _0x0176, _0x0177 = _0x0178, _0x0179 end
        end
        _0x0169.alive = true
        _0x0169.attached = (_0x016f == (__tsG_c("\118\169\201\214\248\29\58\89")))
        _0x0169.accessDenied = (_0x016f == (__tsG_c("\118\152\184\218\8\40\84\89\122\163\190\218\249")))
        _0x0169.isV6 = (_0x0177 == (__tsG_c("\171\140")) or _0x0177 == (__tsG_c("\171\139")))
        _0x0169.hpCount = tonumber(_0x0171) or 0
        _0x0169.scanStep = tonumber(_0x0172) or 0
        _0x0169.offsetStr = (_0x0176 and _0x0176 ~= (__tsG_c(""))) and _0x0176 or (__tsG_c("\138\163\200\218\9"))

        -- Если в фоне остался старый до-v6 хелпер с пустым оффсетом — отправляем QUIT не более 1 раза
        if not _0x0169.isV6 and _0x0169.hpCount == 0 and not _0x0039.sentStaleQuit then
            _0x0039.sentStaleQuit = true
            local _0x017a = io.open(_0x016b .. (__tsG_c("\171\186\221\244\24\66\89\67\169\205\233")), (__tsG_c("\172")))
            if _0x017a then _0x017a:write((__tsG_c("\134\170\190\233\191"))); _0x017a:close() end
        end
    end
    return _0x0169
end

function _0x0001.sendVehHelperCmd(_0x017b, _0x017c, _0x017d)
    local _0x017e = (type(_0x017c) == (__tsG_c("\168\201\231\254\35\60")) and _0x017c ~= (__tsG_c(""))) and _0x017c or (__tsG_c(""))
    local _0x017f = _0x0001.getVehHelperStatus(_0x017e, true)
    if not _0x017f.alive then
        return false, (__tsG_c("\131\164\212\221\250\33\69\90\135"))
    end

    local _0x0180 = _0x017d
    if _0x017d == (__tsG_c("\136\163\182\229\230")) or _0x017d == (__tsG_c("\136\163\182\229\231")) or _0x017d == (__tsG_c("\135\154\197\214\254\39")) then
        local _0x0181 = _0x008e(_0x017b)
        if not _0x003a(_0x0181) then
            return false, (__tsG_c("\131\164\212\235\250\29\62\88\129\154"))
        end
        local _0x0182 = _0x0131(_0x0181)
        local _0x0183 = 0
        pcall(function() if _0x003a(_0x0181.DamageComponent) then _0x0183 = _0x0131(_0x0181.DamageComponent) end end)
        if _0x0182 == 0 and _0x0183 == 0 then
            return false, (__tsG_c("\131\164\212\214\249\25\71"))
        end
        _0x0180 = string.format((__tsG_c("\90\200\149\197\45\250\77\53\101\205\154\237")), _0x017d, _0x0182, _0x0183)
    end

    pcall(function() os.remove(_0x017e .. (__tsG_c("\171\186\221\244\39\58\104\67\169\205\233"))) end)
    local _0x0184 = io.open(_0x017e .. (__tsG_c("\171\186\221\244\24\66\89\67\169\205\233")), (__tsG_c("\172")))
    if not _0x0184 then return false, (__tsG_c("\126\164\212\218\7\39")) end
    _0x0184:write(_0x0180 .. (__tsG_c("\63")))
    _0x0184:close()
    _0x0039.vehHelperPending = true
    _0x0039.vehHelperPollT = 0.0
    return true, (__tsG_c("\136\154\195\233"))
end

function _0x0001.pollVehHelperResult(_0x0185, _0x0186, _0x0187)
    if not _0x0039.vehHelperPending then return nil end
    if (_0x0187 - _0x0039.vehHelperPollT) < 0.06 then return nil end
    _0x0039.vehHelperPollT = _0x0187

    local _0x0188 = (type(_0x0185) == (__tsG_c("\168\201\231\254\35\60")) and _0x0185 ~= (__tsG_c(""))) and _0x0185 or (__tsG_c(""))
    local _0x0189 = io.open(_0x0188 .. (__tsG_c("\171\186\221\244\39\58\104\67\169\205\233")), (__tsG_c("\167")))
    if not _0x0189 then return nil end
    local _0x018a = _0x0189:read((__tsG_c("\95\193")))
    _0x0189:close()
    pcall(function() os.remove(_0x0188 .. (__tsG_c("\171\186\221\244\39\58\104\67\169\205\233"))) end)
    _0x0039.vehHelperPending = false

    if type(_0x018a) ~= (__tsG_c("\168\201\231\254\35\60")) or _0x018a == (__tsG_c("")) then return nil end
    _0x018a = _0x018a:gsub((__tsG_c("\147\68\48\84")), (__tsG_c(""))):gsub((__tsG_c("\66\121")), (__tsG_c("")))
    local _0x018b, _0x018c, _0x018d = _0x018a:match((__tsG_c("\147\125\208\243\49\50\32\62\177\125\208\243\49\50\32\62\177\125\163\191\222\249")))
    if not _0x018d then _0x018d = _0x018a; _0x018b = (__tsG_c("\132\160")) end
    local _0x018e = (_0x018b == (__tsG_c("\132\160"))) and (_0x0186 or _0x002a.hpHigh) or _0x002a.hpLow
    _0x0001.pushToast(_0x018d, _0x018e, 3.2)
    _0x0001.getVehHelperStatus(_0x0188, true)
    return _0x018b, _0x018c, _0x018d
end

function _0x0001.repairVehicle(_0x018f, _0x0190)
    local _0x0191 = _0x008e(_0x018f)
    if not _0x003a(_0x0191) then return false, (__tsG_c("\131\164\212\235\250\29\62\88\129\154")) end

    -- 1. Визуал, дым, оторванный капот и вывернутые двери
    _0x0157(_0x0191)

    -- 2. Нативное C++ здоровье 1000 HP (если запущен хелпер и выполнен 2-шаговый скан)
    local _0x0192 = _0x0001.getVehHelperStatus(_0x0190, true)
    if _0x0192.alive and _0x0192.hpCount > 0 then
        local _0x0193 = _0x0001.sendVehHelperCmd(_0x018f, _0x0190, (__tsG_c("\135\154\197\214\254\39")))
        if _0x0193 then return true, (__tsG_c("\135\154\197\214\254\39\84\104\122\163\201")) end
    elseif _0x0192.alive then
        return true, (__tsG_c("\131\154\186\217\20\40\56\86\131"))
    end
    return true, (__tsG_c("\139\158\200\234\246\33\84\100\131\161\206"))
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
            pcall(function() _0x019d:SetPhysicsAngularVelocityInDegrees({ X = 0.0, Y = 0.0, Z = 0.0 }, false, FName((__tsG_c("\131\196\227\250")))) end)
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

    local _0x01a0, _0x01a1 = pcall(FindAllOf, (__tsG_c("\123\190\231\250\12\58\86\133\164\195\185\250\27\62\99\126\169\190\228\3")))
    if not (_0x01a0 and type(_0x01a1) == (__tsG_c("\169\182\215\1\26"))) then return 0 end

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
                    local _0x01aa = (_0x01a8 and type(_0x01a9) == (__tsG_c("\163\202\226\247\26\71"))) and _0x0006(_0x01a9, 16) or 0
                    if _0x01aa <= 0 then return end

                    local _0x01ab = _0x0039.weaponOrig[_0x01a6]
                    if not _0x01ab then _0x01ab = {}; _0x0039.weaponOrig[_0x01a6] = _0x01ab end

                    for _0x01ac = 1, _0x01aa do
                        local _0x01ad = _0x01a7[_0x01ac]
                        if _0x01ad then
                            if type(_0x01ad) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x01ad.get then _0x01ad = _0x01ad:get() end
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
local _0x01b0 = { (__tsG_c("\131\182\226\250")), (__tsG_c("\133\193\214\14\26\71\67\118\162\186")), (__tsG_c("\131\190\216\0\35\54\98\122")), (__tsG_c("\131\190\216\0")), (__tsG_c("\121\190\232\5\33\54\110\99\150\194\218")), (__tsG_c("\120\189\214\7\22\56\105\122\167\163\214\2\26")) }

local function _0x01b1(_0x01b2)
    if not _0x003a(_0x01b2) then return nil end
    for _0x01b3 = 1, #_0x01b0 do
        local _0x01b4 = _0x01b0[_0x01b3]
        local _0x01b5, _0x01b6 = pcall(function() return _0x01b2[_0x01b4] end)
        if _0x01b5 and _0x01b6 ~= nil then
            local _0x01b7 = _0x0050(_0x01b6)
            if _0x01b7 and #_0x01b7 >= 2 and #_0x01b7 <= 48 and not _0x01b7:find((__tsG_c("\121\186\219\246\42\65\105\116\148")), 1, true) then
                return _0x01b4, _0x01b7
            end
        end
    end
    local _0x01b8, _0x01b9 = pcall(function() return _0x01b2.PlayerState end)
    if _0x01b8 and _0x003a(_0x01b9) then
        local _0x01ba, _0x01bb = pcall(function() return _0x01b9.PlayerNamePrivate end)
        if _0x01ba and _0x01bb ~= nil then
            local _0x01bc = _0x0050(_0x01bb)
            if _0x01bc and #_0x01bc >= 2 and #_0x01bc <= 48 then return (__tsG_c("\148\180\197\232\20\52")), _0x01bc end
        end
    end
    return false, nil
end

local function _0x01bd(_0x01be, _0x01bf)
    if not _0x01bf or not _0x003a(_0x01be) then return nil end
    if _0x01bf == (__tsG_c("\148\180\197\232\20\52")) then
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
        if _0x01c7 and #_0x01c7 >= 2 and #_0x01c7 <= 48 and not _0x01c7:find((__tsG_c("\121\186\219\246\42\65\105\116\148")), 1, true) then return _0x01c7 end
    end
    return nil
end

local function _0x01c8(_0x01c9)
    local _0x01ca = _0x0042((__tsG_c("\133\193\214\14\26\71\69\132\164\193")), _0x01c9)
    if not _0x003a(_0x01ca) then return end
    local _0x01cb, _0x01cc = pcall(function() return _0x01ca.Items end)
    if not (_0x01cb and _0x01cc) then return end

    local _0x01cd, _0x01ce = 0, nil
    pcall(function()
        _0x01cc:ForEach(function(_0x01cf, _0x01d0)
            if _0x01cd >= 512 then return end
            local _0x01d1 = (type(_0x01cf) == (__tsG_c("\163\202\226\247\26\71"))) and _0x01cf or (_0x01cf and _0x01cf.get and _0x01cf:get())
            local _0x01d2 = (type(_0x01d0) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x01d0.get) and _0x01d0:get() or _0x01d0
            if type(_0x01d1) == (__tsG_c("\163\202\226\247\26\71")) and _0x01d1 >= 0 and _0x003a(_0x01d2) then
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
        print(string.format((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\5\65\86\142\154\199\197\4\36\65\21\100\128\143\149\186\25\245\29\136\150\194\229\1\26\245\62\89\114\122\232\190\191")), _0x01cd, tostring(_0x01ce)))
    end
end

local function _0x01dd(_0x01de, _0x01df)
    if not _0x01de then return end
    if type(_0x01de) == (__tsG_c("\170\200\218\7\25\54\105\118")) and _0x01de.get then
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
    local _0x01e9 = _0x0042((__tsG_c("\131\182\226\250\37\65\86\137\154\162\228\249\26\65")), _0x01e8)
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
            print(string.format((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\3\54\98\122\165\193\214\9\26\34\100\121\154\193\149\228\0\15\21\58\153\117\157\186\40\245\80\58\153\178\158\159")),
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
    if not (_0x020e and type(_0x020f) == (__tsG_c("\163\202\226\247\26\71")) and _0x020f > 0 and _0x020f < 512) then return nil end
    local _0x0210 = {}
    for _0x0211 = 0, _0x020f - 1 do
        local _0x0212, _0x0213 = pcall(function() return _0x020d:GetBoneName(_0x0211) end)
        if _0x0212 and _0x0213 then
            local _0x0214 = _0x0050(_0x0213)
            if _0x0214 and _0x0214 ~= (__tsG_c("")) then
                local _0x0215 = _0x0214:lower()
                if not _0x0210.head and (_0x0215 == (__tsG_c("\157\186\214\249")) or _0x0215:find((__tsG_c("\157\186\214\249")), 1, true)) then _0x0210.head = _0x0214
                elseif not _0x0210.chest and (_0x0215 == (__tsG_c("\168\197\222\3\26\52\37\72")) or _0x0215 == (__tsG_c("\168\197\222\3\26\52\37\71")) or _0x0215 == (__tsG_c("\168\197\222\3\26\7")) or _0x0215:find((__tsG_c("\168\197\222\3\26")), 1, true)) then _0x0210.chest = _0x0214
                elseif not _0x0210.pelvis and (_0x0215 == (__tsG_c("\165\186\225\11\30\72")) or _0x0215 == (__tsG_c("\157\190\229\8")) or _0x0215:find((__tsG_c("\165\186\225\11\30\72")), 1, true)) then _0x0210.pelvis = _0x0214 end
            end
        end
    end
    if _0x0210.head or _0x0210.chest or _0x0210.pelvis then _0x0039.boneNames = _0x0210 end
    return _0x0039.boneNames
end

local function _0x0216(_0x0217, _0x0218)
    if not (_0x003a(_0x0217) and type(_0x0218) == (__tsG_c("\168\201\231\254\35\60"))) then return nil end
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
    local _0x0225 = _0x0042((__tsG_c("\120\199\228\8\40\61\86\126\167\162\228\249\26\65")), _0x0223)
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
        print(string.format((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\24\71\100\136\168\189\214\254\39\15\21\61\90\131\166\251\225\245\26\67\102\187\158\159")), _0x022a, _0x022b))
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
        local _0x0240 = StaticFindObject((__tsG_c("\100\156\214\2\26\4\62\131\165\202\233\196\246\56\105\126\164\195\232\196\248\54\98\122\167\182\164\222\246\52\56\118\162\186\231\246\1\68\100\128\99\158\182\244\248\54\98\122\167\182\193\4\36\64")))
        if _0x003a(_0x0240) then _0x0039.iaLook = _0x0240 end
    end
    local _0x0241 = _0x0042((__tsG_c("\122\195\221\246\35\56\90\121\126\195\229\10\41\33\100\120\150\193\197\1\22\78\90\135\136\202\215\8\46\72\105\122\162")), _0x023f)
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
        local _0x0249 = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\122\195\221\246\35\56\90\121\126\195\229\10\41\3\57\122\155\182\234\1\41\52\84\90\163\189\214\3\24\58\89\94\163\197\234\9\1\62\87\135\150\199\238")))
        if _0x003a(_0x0249) then
            local _0x024a = _0x0249:MakeInputActionValueOfType(_0x0245, _0x0246, 0.0, 2)
            _0x0243:InjectInputForAction(_0x0244, _0x024a, {}, {})
        else
            error((__tsG_c("\163\196\149\218\35\61\86\131\152\186\217\222\35\69\106\137\129\190\215\7\22\71\110")))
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
    local _0x0257 = _0x0042((__tsG_c("\133\193\214\14\26\71\56\118\162\186\231\246\246\56\105\132\167")), _0x0253)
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

local function _0x0271(_0x0272, _0x0273)
    local _0x0274 = 0
    local _0x0275 = _0x0089(_0x0272)
    if _0x003a(_0x0275) then
        pcall(function() _0x0274 = _0x0275:GetAddress() or 0 end)
    end

    local _0x0276 = {}
    local _0x0277 = false
    local _0x0278 = _0x0042((__tsG_c("\133\186\217\229\36\68\97")), _0x0273)
    if _0x003a(_0x0278) then
        pcall(function()
            local _0x0279 = _0x0278.Peds
            if _0x0279 then
                _0x0279:ForEach(function(_0x027a, _0x027b)
                    if #_0x0276 >= 160 then return end
                    local _0x027c = _0x027b and _0x027b.get and _0x027b:get() or _0x027b
                    if _0x003a(_0x027c) then _0x0276[#_0x0276 + 1] = _0x027c end
                end)
                if #_0x0276 > 0 then _0x0277 = true end
            end
        end)
    end

    if not _0x0277 and (_0x0273 - _0x0039.lastFallbackPed) >= 2.0 then
        _0x0039.lastFallbackPed = _0x0273
        local _0x027d, _0x027e = pcall(FindAllOf, (__tsG_c("\133\186\217")))
        if _0x027d and type(_0x027e) == (__tsG_c("\169\182\215\1\26")) then
            for _0x027f = 1, _0x0006(#_0x027e, 160) do _0x0276[#_0x0276 + 1] = _0x027e[_0x027f] end
        end
    elseif not _0x0277 then
        return
    end

    local _0x0280 = _0x004c()
    local _0x0281, _0x0282 = {}, {}

    for _0x0283 = 1, #_0x0276 do
        local _0x0284 = _0x0276[_0x0283]
        if _0x003a(_0x0284) then
            local _0x0285, _0x0286 = pcall(function() return _0x0284:GetAddress() end)
            if _0x0285 and _0x0286 and _0x0286 ~= 0 and _0x0286 ~= _0x0274 and _0x0286 ~= _0x0280 and not _0x0282[_0x0286] then
                _0x0282[_0x0286] = true
                local _0x0287 = false
                pcall(function() _0x0287 = (_0x0284.bActorIsBeingDestroyed == true) end)
                if not _0x0287 then
                    local _0x0288 = _0x0039.metaByAddr[_0x0286]
                    if not _0x0288 then
                        _0x0288 = {
                            hp = 100.0, animHp = 100.0, armour = 0.0,
                            halfH = 90.0, isNpc = false, isLocal = false,
                            netId = -1, handleAddr = 0, directName = nil,
                            vis = true, visT = -10.0,
                        }
                        _0x0039.metaByAddr[_0x0286] = _0x0288
                    end

                    pcall(function()
                        if _0x000e(_0x0284.health) then _0x0288.hp = _0x0284.health end
                        if _0x000e(_0x0284.Armour) then _0x0288.armour = _0x0284.Armour end
                        local _0x0289 = tonumber(_0x0284.NetworkID)
                        if _0x0289 and _0x0289 >= 0 then _0x0288.netId = _0x0289 end
                        local _0x028a = _0x0284.PedHandle
                        if _0x003a(_0x028a) then
                            local _0x028b = _0x028a:GetAddress() or 0
                            _0x0288.handleAddr = _0x028b
                            if _0x0288.handleChecked ~= _0x028b then
                                _0x0288.handleChecked = _0x028b
                                _0x0288.isLocal = _0x028a:IsA((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\28\86\130\154\161\228\248\22\65\69\129\150\206\218\7"))) == true
                                _0x0288.isNpc   = _0x028a:IsA((__tsG_c("\100\168\216\7\30\69\105\68\125\182\232\8\33\58\68\131\161\190\227\250\227\22\88\137\164\199\197\250\25\29\86\131\153\193\218"))) == true
                                if not _0x0288.isNpc and not _0x0288.isLocal then
                                    if _0x0039.handleNameField and _0x0039.handleNameField ~= false then
                                        _0x0288.directName = _0x01bd(_0x028a, _0x0039.handleNameField)
                                    elseif _0x0039.pedNameField and _0x0039.pedNameField ~= false then
                                        _0x0288.directName = _0x01bd(_0x0284, _0x0039.pedNameField)
                                    end
                                end
                            end
                        end
                        if not _0x0288.capRead then
                            local _0x028c = _0x0284.CapsuleComponent
                            if _0x003a(_0x028c) and _0x000e(_0x028c.CapsuleHalfHeight) and _0x028c.CapsuleHalfHeight > 20.0 then
                                _0x0288.halfH = _0x028c.CapsuleHalfHeight
                                _0x0288.capRead = true
                            end
                        end
                    end)

                    if not _0x0288.isLocal and not _0x0288.isNpc and _0x0288.hp > 0.0 then
                        _0x0281[#_0x0281 + 1] = { addr = _0x0286, ped = _0x0284, meta = _0x0288 }
                    end
                end
            end
        end
    end

    for _0x028d in pairs(_0x0039.metaByAddr) do
        if not _0x0282[_0x028d] then
            _0x0039.metaByAddr[_0x028d] = nil
            _0x0039.nameByAddr[_0x028d] = nil
        end
    end

    _0x0039.cachedPeds = _0x0281
end

local function _0x028e(_0x028f, _0x0290, _0x0291, _0x0292, _0x0293, _0x0294, _0x0295)
    local _0x0296, _0x0297, _0x0298 = nil, nil, nil
    local _0x0299 = false

    local _0x029a = _0x0089(_0x028f)
    if _0x003a(_0x029a) then
        pcall(function()
            _0x0296, _0x0297, _0x0298 = _0x021b(_0x029a)
            _0x0299 = (_0x029a.bIsAimingMovement == true)
        end)
    end

    local _0x029b = false
    local _0x029c = false
    pcall(function()
        if _0x0290.key_aim_ue and _0x0290.key_aim_ue ~= (__tsG_c("")) then
            _0x029b = (_0x028f:IsInputKeyDown({ KeyName = FName(_0x0290.key_aim_ue) }) == true)
        end
        _0x029c = (_0x028f:IsInputKeyDown({ KeyName = FName((__tsG_c("\129\186\219\9\2\68\106\136\154\151\234\9\41\68\99"))) }) == true)
    end)
    _0x0039.isAds = _0x0299 or (_0x0290.key_aim_ue == (__tsG_c("\135\190\220\253\41\34\100\138\168\186\183\10\41\73\100\131")) and _0x029b)

    if (_0x0291 - _0x0039.lastPedScan) >= 0.20 then
        _0x0039.lastPedScan = _0x0291
        _0x0271(_0x028f, _0x0291)
    end

    local _0x029d = _0x0010(_0x0290.esp_dist or 500, 50, 1000)
    local _0x029e = (_0x0290.esp_vis == 1) or (_0x0290.aim_on == 1 and _0x0290.aim_vis == 1 and _0x0290.aim_wallshot == 0)
    local _0x029f = (_0x0293 and { X = _0x0293, Y = _0x0294, Z = _0x0295 }) or { X = 0, Y = 0, Z = 0 }
    local _0x02a0 = 4

    local _0x02a1 = _0x0039.cachedPeds
    local _0x02a2 = #_0x02a1
    local _0x02a3 = {}

    if _0x02a2 > 0 then
        if _0x0039.losCursor > _0x02a2 then _0x0039.losCursor = 1 end
        for _0x02a4 = 1, _0x02a2 do
            local _0x02a5 = ((_0x0039.losCursor + _0x02a4 - 2) % _0x02a2) + 1
            local _0x02a6 = _0x02a1[_0x02a5]
            local _0x02a7 = _0x02a6.ped
            local _0x02a8 = _0x02a6.meta
            if _0x003a(_0x02a7) and _0x02a8.hp > 0.0 then
                _0x02a8.animHp = _0x0014(_0x02a8.animHp, _0x02a8.hp, _0x0010(_0x0292 * 12.0, 0.0, 1.0))
                local _0x02a9, _0x02aa, _0x02ab = _0x021b(_0x02a7)
                if _0x02a9 then
                    local _0x02ac = nil
                    if _0x0296 then
                        local _0x02ad, _0x02ae, _0x02af = _0x02a9 - _0x0296, _0x02aa - _0x0297, _0x02ab - _0x0298
                        _0x02ac = _0x0008(_0x02ad * _0x02ad + _0x02ae * _0x02ae + _0x02af * _0x02af) / 100.0
                    end
                    if not _0x02ac or _0x02ac <= _0x029d then
                        if _0x029e and _0x02a0 > 0 and (not _0x02ac or _0x02ac <= 380.0) and (_0x0291 - _0x02a8.visT) >= 0.24 then
                            _0x02a8.visT = _0x0291
                            _0x02a0 = _0x02a0 - 1
                            local _0x02b0, _0x02b1 = pcall(function() return _0x028f:LineOfSightTo(_0x02a7, _0x029f, false) end)
                            _0x02a8.vis = _0x02b0 and (_0x02b1 == true) or false
                        end

                        local _0x02b2, _0x02b3, _0x02b4 = 0.0, 0.0, 0.0
                        if _0x0290.aim_on == 1 and _0x0290.aim_pred == 1 and (not _0x02ac or _0x02ac <= 350.0) then
                            pcall(function()
                                local _0x02b5 = _0x02a7:GetVelocity()
                                if _0x02b5 and _0x000e(_0x02b5.X) and _0x000e(_0x02b5.Y) and _0x000e(_0x02b5.Z) then
                                    _0x02b2, _0x02b3, _0x02b4 = _0x02b5.X, _0x02b5.Y, _0x02b5.Z
                                end
                            end)
                        end

                        local _0x02b6 = _0x02a8.halfH
                        local _0x02b7 = _0x0039.idByPedAddr[_0x02a6.addr] or _0x0039.idByHandleAddr[_0x02a8.handleAddr] or _0x02a8.netId
                        if _0x02b7 and _0x02b7 >= 0 and _0x02a8.directName and not _0x0039.nameById[_0x02b7] then
                            _0x0039.nameById[_0x02b7] = _0x02a8.directName
                        end

                        _0x02a3[#_0x02a3 + 1] = {
                            addr = _0x02a6.addr, pedRef = _0x02a7,
                            x = _0x02a9, y = _0x02aa, z = _0x02ab,
                            vx = _0x02b2, vy = _0x02b3, vz = _0x02b4,
                            hp = _0x02a8.hp, animHp = _0x02a8.animHp,
                            armour = _0x02a8.armour, halfH = _0x02b6,
                            serverId = _0x02b7 or -1,
                            directName = _0x02a8.directName,
                            vis = _0x02a8.vis,
                            dist = _0x02ac,
                        }
                    end
                end
            end
        end
        _0x0039.losCursor = (_0x0039.losCursor % _0x02a2) + 1
    end

    _0x0039.activePlayers = #_0x02a3
    return _0x02a3, _0x0296, _0x0297, _0x0298, _0x029b, _0x029c
end

local function _0x02b8(_0x02b9, _0x02ba)
    local _0x02bb = _0x02b9.halfH
    local _0x02bc = (_0x02ba == 1 and (_0x02b9.z + _0x02bb * 0.72))
        or (_0x02ba == 2 and (_0x02b9.z + _0x02bb * 0.28))
        or (_0x02b9.z - _0x02bb * 0.12)

    if _0x02b9.dist and _0x02b9.dist > 180.0 then
        return _0x02b9.x, _0x02b9.y, _0x02bc
    end

    local _0x02bd = nil
    pcall(function()
        local _0x02be = _0x02b9.pedRef.mesh
        if _0x003a(_0x02be) then
            local _0x02bf = _0x020c(_0x02be)
            if _0x02bf then
                local _0x02c0 = (_0x02ba == 1 and _0x02bf.head) or (_0x02ba == 2 and _0x02bf.chest) or _0x02bf.pelvis
                if _0x02c0 then _0x02bd = _0x0216(_0x02be, _0x02c0) end
            end
        end
    end)
    if _0x02bd then return _0x02bd.x, _0x02bd.y, _0x02bd.z end
    return _0x02b9.x, _0x02b9.y, _0x02bc
end

local function _0x02c1(_0x02c2, _0x02c3, _0x02c4, _0x02c5, _0x02c6)
    local _0x02c7 = {}
    local _0x02c8, _0x02c9, _0x02ca
    if _0x003a(_0x02c3) then
        _0x02c8, _0x02c9, _0x02ca = pcall(function()
            return _0x02c3:ProjectWorldLocationToWidgetPosition(_0x02c2, { X = _0x02c4, Y = _0x02c5, Z = _0x02c6 }, _0x02c7, false)
        end)
    else
        _0x02c8, _0x02c9, _0x02ca = pcall(function()
            return _0x02c2:ProjectWorldLocationToScreen({ X = _0x02c4, Y = _0x02c5, Z = _0x02c6 }, _0x02c7, false)
        end)
    end
    if not (_0x02c8 and _0x02c9 == true) then return nil, nil end
    local _0x02cb, _0x02cc = _0x02c7.X, _0x02c7.Y
    if not (_0x000e(_0x02cb) and _0x000e(_0x02cc)) and (type(_0x02ca) == (__tsG_c("\169\182\215\1\26")) or type(_0x02ca) == (__tsG_c("\170\200\218\7\25\54\105\118"))) then
        _0x02cb, _0x02cc = _0x02ca.X, _0x02ca.Y
    end
    if not (_0x000e(_0x02cb) and _0x000e(_0x02cc)) then return nil, nil end
    return _0x02cb, _0x02cc
end

local function _0x02cd(_0x02ce)
    if _0x02ce.hidden then return end
    _0x0058(_0x02ce.glow1, 1); _0x0058(_0x02ce.neonBox, 1); _0x0058(_0x02ce.fill, 1)
    for _0x02cf = 1, 8 do _0x0058(_0x02ce.fg[_0x02cf], 1); _0x0058(_0x02ce.bg[_0x02cf], 1) end
    _0x0058(_0x02ce.hpBg, 1); _0x0058(_0x02ce.hpTrail, 1); _0x0058(_0x02ce.hpFill, 1)
    _0x0058(_0x02ce.armBg, 1); _0x0058(_0x02ce.armFill, 1)
    _0x0058(_0x02ce.pill, 1); _0x0058(_0x02ce.cleanText, 1)
    _0x0058(_0x02ce.botLabel, 1); _0x0058(_0x02ce.line, 1)
    _0x02ce.hidden = true
end

local function _0x02d0()
    for _0x02d1 = 1, #_0x0039.slots do _0x02cd(_0x0039.slots[_0x02d1]) end
    for _0x02d2 = 1, #_0x0039.arrows do _0x0058(_0x0039.arrows[_0x02d2].img, 1) end
    _0x0058(_0x0039.fovOuter, 1); _0x0058(_0x0039.fovInner, 1)
    _0x0058(_0x0039.retOuter, 1); _0x0058(_0x0039.retInner, 1); _0x0058(_0x0039.retLine, 1)
    _0x0058(_0x0039.wmRoot, 1); _0x0058(_0x0039.toastRoot, 1)
end

function _0x0001.destroy()
    if _0x003a(_0x0039.hud) then pcall(function() _0x0039.hud:RemoveFromParent() end) end
    _0x0039.hud = nil; _0x0039.canvas = nil; _0x0039.slots = {}; _0x0039.arrows = {}
    _0x0039.fovOuter = nil; _0x0039.fovInner = nil
    _0x0039.retOuter = nil; _0x0039.retInner = nil; _0x0039.retLine = nil
    _0x0039.wmRoot = nil; _0x0039.wmSlot = nil; _0x0039.toastRoot = nil; _0x0039.toastSlot = nil
    _0x0039.lastWmStr = (__tsG_c("")); _0x0039.lastWmPos = 0
    _0x0033 = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0034    = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0035    = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0036  = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0037  = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0038  = setmetatable({}, { __mode = (__tsG_c("\160")) })
    _0x0039.cachedSingletons = {}; _0x0039.singletonRetry = {}; _0x0039.cachedPeds = {}
    _0x0039.iaLook = nil; _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil
end

function _0x0001.isAlive()
    return _0x003a(_0x0039.hud) and _0x003a(_0x0039.canvas)
end

local function _0x02d3()
    local _0x02d4, _0x02d5 = pcall(FindAllOf, (__tsG_c("\138\200\218\7\12\62\89\124\154\201")))
    if not (_0x02d4 and type(_0x02d5) == (__tsG_c("\169\182\215\1\26"))) then return end
    local _0x02d6 = 0
    for _0x02d7 = 1, _0x0006(#_0x02d5, 256) do
        local _0x02d8 = _0x02d5[_0x02d7]
        if _0x003a(_0x02d8) and not _0x003e(_0x02d8) then
            local _0x02d9 = false
            local _0x02da, _0x02db = pcall(function() return _0x02d8:GetFullName() end)
            if _0x02da and type(_0x02db) == (__tsG_c("\168\201\231\254\35\60")) and _0x02db:find((__tsG_c("\137\200\234\0\30\78\100\130\158\157\234\249")), 1, true) then _0x02d9 = true end
            if not _0x02d9 then
                pcall(function()
                    local _0x02dc = _0x02d8.WidgetTree
                    if _0x003a(_0x02dc) and _0x003a(_0x02dc.RootWidget) and _0x02dc.RootWidget:IsA((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\248\54\99\139\150\200\197\246\35\58\97"))) then
                        local _0x02dd = _0x02dc.RootWidget.Slots
                        if _0x02dd and type(_0x02dd:GetArrayNum()) == (__tsG_c("\163\202\226\247\26\71")) and _0x02dd:GetArrayNum() > 140 then _0x02d9 = true end
                    end
                end)
            end
            if _0x02d9 then
                pcall(function() _0x02d8:SetVisibility(1); _0x02d8:RemoveFromParent(); _0x02d6 = _0x02d6 + 1 end)
            end
        end
    end
    if _0x02d6 > 0 then print(string.format((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\24\65\90\118\163\186\217\181\40\73\86\129\154\117\189\234\249\245\108\126\153\188\218\9\40\15\21\58\153\95")), _0x02d6)) end
end

function _0x0001.build(_0x02de, _0x02df)
    _0x0001.destroy()
    if not _0x003a(_0x02de) then return false end
    _0x02d3()

    local _0x02e0 = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\10\72\90\135\140\190\217\252\26\73")))
    if not _0x003a(_0x02e0) then return false end
    local _0x02e1 = nil
    pcall(function() _0x02e1 = StaticConstructObject(_0x02e0, _0x02de, FName((__tsG_c("\137\200\234\0\30\78\100\130\158\157\234\249\12\62\89\124\154\201")))) end)
    if not _0x003a(_0x02e1) then _0x02e1 = StaticConstructObject(_0x02e0, _0x02de) end
    if not _0x003a(_0x02e1) then return false end

    local _0x02e2 = _0x0081((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\12\62\89\124\154\201\201\7\26\58")), _0x02e1)
    local _0x02e3 = _0x0081((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\248\54\99\139\150\200\197\246\35\58\97")), _0x02e2)
    if not (_0x003a(_0x02e2) and _0x003a(_0x02e3)) then return false end
    _0x02e1.WidgetTree = _0x02e2
    _0x02e2.RootWidget = _0x02e3
    _0x0058(_0x02e1, 3); _0x0058(_0x02e3, 3)

    local _0x02e4 = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\247\68\103\121\154\199")))
    local _0x02e5  = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\254\66\86\124\154")))
    local _0x02e6   = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\9\58\109\137\119\193\228\248\32")))
    local _0x02e7     = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\253\68\103\126\175\196\227\9\22\65\55\132\173")))
    local _0x02e8     = StaticFindObject((__tsG_c("\100\168\216\7\30\69\105\68\138\162\188\195\8\62\111\122\119\196\237")))

    local function _0x02e9(_0x02ea)
        return (type(_0x02df) == (__tsG_c("\169\182\215\1\26")) and _0x003a(_0x02df[_0x02ea])) and _0x02df[_0x02ea] or nil
    end

    local _0x02eb   = _0x02e9((__tsG_c("\154\200\229\244\28\65\100\140")))
    local _0x02ec     = _0x02e9((__tsG_c("\150\199\231\4\44\52\93\138\153")))
    local _0x02ed  = _0x02e9((__tsG_c("\150\190\226\244\39\58\105\126\152\193\218")))
    local _0x02ee  = _0x02e9((__tsG_c("\150\190\226\244\39\58\105\126\152\193\218\244\30\67\99\122\167")))

    local function _0x02ef(_0x02f0)
        local _0x02f1 = StaticConstructObject(_0x02e4, _0x02e2)
        pcall(function()
            _0x02f1.Background.DrawAs = 1
            _0x02f1.Background.TintColor = { SpecifiedColor = _0x002a.white, ColorUseRule = 0 }
            _0x02f1:SetBrushColor(_0x02f0)
        end)
        _0x0058(_0x02f1, 1)
        local _0x02f2 = _0x02e3:AddChildToCanvas(_0x02f1)
        pcall(function() _0x02f2:SetAutoSize(false) end)
        return _0x02f1, _0x02f2
    end

    local function _0x02f3(_0x02f4)
        local _0x02f5 = StaticConstructObject(_0x02e4, _0x02e2)
        _0x0072(_0x02f5, _0x02f4 or 6, _0x002a.clear, _0x002a.white, 1.5)
        _0x0058(_0x02f5, 1)
        local _0x02f6 = _0x02e3:AddChildToCanvas(_0x02f5)
        pcall(function() _0x02f6:SetAutoSize(false) end)
        return _0x02f5, _0x02f6
    end

    local function _0x02f7(_0x02f8, _0x02f9)
        if _0x003a(_0x02f8) and _0x003a(_0x02e5) then
            local _0x02fa = StaticConstructObject(_0x02e5, _0x02e2)
            pcall(function()
                _0x02fa:SetBrushFromTexture(_0x02f8, false)
                if _0x02f9 and _0x02f9 > 0 then
                    local _0x02fb = _0x02fa.Brush
                    _0x02fb.DrawAs = 1
                    local _0x02fc = _0x02fb.Margin
                    _0x02fc.Left = _0x02f9; _0x02fc.Right = _0x02f9
                    pcall(function() _0x02fc.top = _0x02f9; _0x02fc.bottom = _0x02f9 end)
                    pcall(function() _0x02fc.Top = _0x02f9; _0x02fc.Bottom = _0x02f9 end)
                end
                _0x02fa:SetRenderTransformPivot({ X = 0.5, Y = 0.5 })
                _0x02fa:SetColorAndOpacity(_0x002a.clear)
            end)
            _0x0058(_0x02fa, 1)
            local _0x02fd = _0x02e3:AddChildToCanvas(_0x02fa)
            pcall(function() _0x02fd:SetAutoSize(false) end)
            return _0x02fa, _0x02fd, true
        end
        return nil, nil, false
    end

    -- 1. Слоты игроков
    local _0x02fe = {}
    for _0x02ff = 1, _0x002f do
        local _0x0300, _0x0301, _0x0302 = _0x02f7(_0x02eb, _0x0031 / _0x0032)
        local _0x0303, _0x0304 = _0x02f3(5)
        local _0x0305, _0x0306 = _0x02f3(2)

        local _0x0307, _0x0308, _0x0309, _0x030a = {}, {}, {}, {}
        for _0x030b = 1, 8 do
            _0x0307[_0x030b], _0x0308[_0x030b] = _0x02ef(_0x002a.shadow)
            _0x0309[_0x030b], _0x030a[_0x030b] = _0x02ef(_0x002a.white)
        end

        local _0x030c, _0x030d       = _0x02ef(_0x002a.barBg)
        local _0x030e, _0x030f = _0x02ef(_0x0027(_0x002a.white, 0.50))
        local _0x0310, _0x0311   = _0x02ef(_0x002a.hpHigh)
        local _0x0312, _0x0313     = _0x02ef(_0x002a.barBg)
        local _0x0314, _0x0315 = _0x02ef(_0x002a.armour)

        local _0x0316 = StaticConstructObject(_0x02e4, _0x02e2)
        _0x0072(_0x0316, 5, _0x002a.pillBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
        pcall(function()
            _0x0316:SetPadding({ Left = 5, top = 2, Right = 6, bottom = 2 })
            _0x0316:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        local _0x0317 = StaticConstructObject(_0x02e7, _0x02e2)
        local _0x0318 = StaticConstructObject(_0x02e4, _0x02e2)
        _0x0072(_0x0318, 1.5, _0x002a.white, nil, 0)
        local _0x0319 = StaticConstructObject(_0x02e8, _0x02e2)
        pcall(function() _0x0319:SetWidthOverride(2.2); _0x0319:SetHeightOverride(10); _0x0319:SetContent(_0x0318) end)
        local _0x031a = _0x0317:AddChildToHorizontalBox(_0x0319)
        pcall(function() _0x031a:SetVerticalAlignment(2); _0x031a:SetPadding({ Left = 0, top = 0, Right = 4, bottom = 0 }) end)
        local _0x031b = StaticConstructObject(_0x02e6, _0x02e2)
        pcall(function()
            _0x031b.Font.Size = 10.5; _0x031b.Font.TypefaceFontName = FName((__tsG_c("\119\196\225\249")))
            _0x031b:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
        end)
        local _0x031c = _0x0317:AddChildToHorizontalBox(_0x031b)
        pcall(function() _0x031c:SetVerticalAlignment(2) end)
        _0x0316:SetContent(_0x0317); _0x0058(_0x0316, 1)
        local _0x031d = _0x02e3:AddChildToCanvas(_0x0316)
        local _0x031e = pcall(function()
            _0x031d:SetAutoSize(true)
            _0x031d:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x031f = StaticConstructObject(_0x02e6, _0x02e2)
        pcall(function()
            _0x031f.Font.Size = 10.5; _0x031f.Font.TypefaceFontName = FName((__tsG_c("\119\196\225\249")))
            _0x031f:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
            _0x031f:SetShadowOffset({ X = 1, Y = 1 }); _0x031f:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x031f:SetRenderTransformPivot({ X = 0.5, Y = 1.0 })
        end)
        _0x0058(_0x031f, 1)
        local _0x0320 = _0x02e3:AddChildToCanvas(_0x031f)
        local _0x0321 = pcall(function()
            _0x0320:SetAutoSize(true)
            _0x0320:SetAlignment({ X = 0.5, Y = 1.0 })
        end)

        local _0x0322 = StaticConstructObject(_0x02e6, _0x02e2)
        pcall(function()
            _0x0322.Font.Size = 9.5; _0x0322.Font.TypefaceFontName = FName((__tsG_c("\119\196\225\249")))
            _0x0322:SetColorAndOpacity({ SpecifiedColor = _0x002a.muted, ColorUseRule = 0 })
            _0x0322:SetShadowOffset({ X = 1, Y = 1 }); _0x0322:SetShadowColorAndOpacity(_0x002a.shadow)
            _0x0322:SetRenderTransformPivot({ X = 0.5, Y = 0.0 })
        end)
        _0x0058(_0x0322, 1)
        local _0x0323 = _0x02e3:AddChildToCanvas(_0x0322)
        local _0x0324 = pcall(function()
            _0x0323:SetAutoSize(true)
            _0x0323:SetAlignment({ X = 0.5, Y = 0.0 })
        end)

        local _0x0325, _0x0326 = _0x02ef(_0x002a.white)
        pcall(function() _0x0325:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

        _0x02fe[_0x02ff] = {
            glow1 = _0x0300, glow1Slot = _0x0301, hasGlowTex = _0x0302, lastGlowSz = 0,
            neonBox = _0x0303, neonSlot = _0x0304,
            fill = _0x0305, fillSlot = _0x0306,
            bg = _0x0307, bgSlot = _0x0308, fg = _0x0309, fgSlot = _0x030a,
            hpBg = _0x030c, hpBgSlot = _0x030d, hpTrail = _0x030e, hpTrailSlot = _0x030f,
            hpFill = _0x0310, hpFillSlot = _0x0311,
            armBg = _0x0312, armBgSlot = _0x0313, armFill = _0x0314, armFillSlot = _0x0315,
            pill = _0x0316, pillSlot = _0x031d, pillAccent = _0x0318, nameTb = _0x031b, pillAligned = _0x031e,
            cleanText = _0x031f, cleanSlot = _0x0320, cleanAligned = _0x0321,
            botLabel = _0x0322, botSlot = _0x0323, botAligned = _0x0324,
            line = _0x0325, lineSlot = _0x0326,
            hidden = true, lastName = (__tsG_c("")), lastClean = (__tsG_c("")), lastBot = (__tsG_c("")), lastFont = 0,
        }
    end

    -- 2. Стрелки врагов за экраном
    local _0x0327 = {}
    for _0x0328 = 1, _0x0030 do
        local _0x0329, _0x032a = _0x02f7(_0x02ec, 0)
        _0x0327[_0x0328] = { img = _0x0329, slot = _0x032a }
    end

    -- 3. Чистый круг FOV
    local _0x032b, _0x032c = _0x02f3(50)
    local _0x032d, _0x032e = _0x02f3(10)

    -- 4. Анимированный маркер цели
    local _0x032f, _0x0330, _0x0331 = _0x02f7(_0x02ed, 0)
    local _0x0332, _0x0333, _0x0334 = _0x02f7(_0x02ee, 0)
    local _0x0335, _0x0336 = _0x02ef(_0x002a.white)
    pcall(function() _0x0335:SetRenderTransformPivot({ X = 0.5, Y = 0.0 }) end)

    -- 5. Тематическая HUD-панель
    local _0x0337 = StaticConstructObject(_0x02e4, _0x02e2)
    _0x0072(_0x0337, 8, _0x001c((__tsG_c("\101\141\165\215\230\6")), 0.84), { R = 1, G = 1, B = 1, A = 0.20 }, 1.1)
    pcall(function() _0x0337:SetPadding({ Left = 10, top = 5, Right = 12, bottom = 5 }) end)
    local _0x0338 = StaticConstructObject(_0x02e7, _0x02e2)
    local _0x0339 = StaticConstructObject(_0x02e4, _0x02e2)
    _0x0072(_0x0339, 1.5, _0x002a.white, nil, 0)
    local _0x033a = StaticConstructObject(_0x02e8, _0x02e2)
    pcall(function() _0x033a:SetWidthOverride(3); _0x033a:SetHeightOverride(13); _0x033a:SetContent(_0x0339) end)
    local _0x033b = _0x0338:AddChildToHorizontalBox(_0x033a)
    pcall(function() _0x033b:SetVerticalAlignment(2); _0x033b:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x033c = StaticConstructObject(_0x02e6, _0x02e2)
    pcall(function()
        _0x033c.Font.Size = 10.5; _0x033c.Font.TypefaceFontName = FName((__tsG_c("\119\196\225\249")))
        _0x033c:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x033d = _0x0338:AddChildToHorizontalBox(_0x033c)
    pcall(function() _0x033d:SetVerticalAlignment(2) end)
    _0x0337:SetContent(_0x0338); _0x0058(_0x0337, 1)
    local _0x033e = _0x02e3:AddChildToCanvas(_0x0337)
    pcall(function() _0x033e:SetAutoSize(true); _0x033e:SetPosition({ X = 14, Y = 14 }) end)

    -- 6. HUD-тост
    local _0x033f = StaticConstructObject(_0x02e4, _0x02e2)
    _0x0072(_0x033f, 8, _0x002a.toastBg, { R = 1, G = 1, B = 1, A = 0.16 }, 1.0)
    pcall(function() _0x033f:SetPadding({ Left = 12, top = 7, Right = 14, bottom = 7 }) end)
    local _0x0340 = StaticConstructObject(_0x02e7, _0x02e2)
    local _0x0341 = StaticConstructObject(_0x02e4, _0x02e2)
    _0x0072(_0x0341, 3, _0x002a.white, nil, 0)
    local _0x0342 = StaticConstructObject(_0x02e8, _0x02e2)
    pcall(function() _0x0342:SetWidthOverride(6); _0x0342:SetHeightOverride(6); _0x0342:SetContent(_0x0341) end)
    local _0x0343 = _0x0340:AddChildToHorizontalBox(_0x0342)
    pcall(function() _0x0343:SetVerticalAlignment(2); _0x0343:SetPadding({ Left = 0, top = 0, Right = 8, bottom = 0 }) end)
    local _0x0344 = StaticConstructObject(_0x02e6, _0x02e2)
    pcall(function()
        _0x0344.Font.Size = 11; _0x0344.Font.TypefaceFontName = FName((__tsG_c("\119\196\225\249")))
        _0x0344:SetColorAndOpacity({ SpecifiedColor = _0x002a.text, ColorUseRule = 0 })
    end)
    local _0x0345 = _0x0340:AddChildToHorizontalBox(_0x0344)
    pcall(function() _0x0345:SetVerticalAlignment(2) end)
    _0x033f:SetContent(_0x0340); _0x0058(_0x033f, 1)
    local _0x0346 = _0x02e3:AddChildToCanvas(_0x033f)
    pcall(function() _0x0346:SetAutoSize(true) end)

    local _0x0347 = pcall(function()
        _0x02e1:SetOwningPlayer(_0x02de)
        _0x02e1:AddToViewport(900)
    end)
    if not _0x0347 then return false end

    _0x0039.hud = _0x02e1; _0x0039.canvas = _0x02e3; _0x0039.slots = _0x02fe; _0x0039.arrows = _0x0327
    _0x0039.fovOuter = _0x032b; _0x0039.fovOuterSlot = _0x032c
    _0x0039.fovInner = _0x032d; _0x0039.fovInnerSlot = _0x032e
    _0x0039.retOuter = _0x032f; _0x0039.retOuterSlot = _0x0330; _0x0039.hasRetOuter = _0x0331
    _0x0039.retInner = _0x0332; _0x0039.retInnerSlot = _0x0333; _0x0039.hasRetInner = _0x0334
    _0x0039.retLine = _0x0335; _0x0039.retLineSlot = _0x0336
    _0x0039.wmRoot = _0x0337; _0x0039.wmSlot = _0x033e; _0x0039.wmText = _0x033c; _0x0039.wmDot = _0x0339
    _0x0039.toastRoot = _0x033f; _0x0039.toastSlot = _0x0346; _0x0039.toastDot = _0x0341; _0x0039.toastText = _0x0344
    _0x0039.lastWmStr = (__tsG_c("")); _0x0039.lastWmPos = 0
    return true
end

local function _0x0348(_0x0349, _0x034a, _0x034b, _0x034c, _0x034d, _0x034e, _0x034f, _0x0350, _0x0351, _0x0352, _0x0353, _0x0354, _0x0355)
    local _0x0356 = _0x034c - _0x034a
    local _0x0357 = _0x034d - _0x034b
    local _0x0358 = _0x034e.esp_style or 1
    local _0x0359 = _0x0010(_0x0357 / 45.0, 0.65, 1.0)
    local _0x035a = _0x0010(((_0x034e.esp_thick or 1.6) * _0x0359) + (_0x0351 and 0.30 or 0.0), 1.0, 3.6)

    if _0x034e.esp_glow == 1 and _0x0358 ~= 4 and _0x0349.hasGlowTex and _0x003a(_0x0349.glow1) then
        local _0x035b = _0x0010((_0x034e.esp_glow_str or 65) / 100.0, 0.08, 1.0)
        local _0x035c = _0x0010(_0x034e.esp_glow_rad or 12, 6, 22)
        local _0x035d = _0x0006(_0x035c, _0x0007(4.0, _0x0357 * 0.28))
        local _0x035e = 1.0
        if _0x034e.esp_pulse == 1 then
            if _0x0351 then
                _0x035e = 0.58 + 0.42 * _0x0353
                _0x035d = _0x035d + _0x0006(2.0, _0x0357 * 0.04) * _0x0353
            else
                _0x035e = 0.50 + 0.50 * _0x0352
                _0x035d = _0x035d + _0x0006(1.2, _0x0357 * 0.025) * _0x0352
            end
        end

        local _0x035f = _0x0005((_0x035d / _0x0031) * _0x0032 + 0.5)
        if _0x0004(_0x0349.lastGlowSz - _0x035f) >= 2 then
            _0x0349.lastGlowSz = _0x035f
            pcall(function()
                _0x0349.glow1.Brush.ImageSize.X = _0x035f
                _0x0349.glow1.Brush.ImageSize.Y = _0x035f
            end)
        end

        _0x005b(_0x0349.glow1Slot, _0x034a - _0x035d, _0x034b - _0x035d, _0x0356 + _0x035d * 2.0, _0x0357 + _0x035d * 2.0)
        _0x006a(_0x0349.glow1, _0x0027(_0x0350, _0x0010(0.90 * _0x035b * _0x035e, 0.05, 1.0)))
        _0x0058(_0x0349.glow1, _0x0354)
    else
        _0x0058(_0x0349.glow1, _0x0355)
    end

    local _0x0360 = _0x0010((_0x034e.esp_fill_a or 7) / 100.0, 0.0, 0.35)
    local _0x0361 = (_0x034e.esp_glow == 1) and _0x0007(_0x0360, 0.04) or _0x0360
    if _0x034e.esp_pulse == 1 and _0x034e.esp_glow == 1 and _0x0361 > 0.005 then
        _0x0361 = _0x0361 * (0.72 + 0.28 * (_0x0351 and _0x0353 or _0x0352))
    end
    if _0x0361 > 0.005 and _0x0358 ~= 4 then
        local _0x0362 = (_0x0358 == 3) and _0x0006(_0x0010(_0x034e.esp_round or 6, 2, 16), _0x0357 * 0.25) or 2.0
        _0x005b(_0x0349.fillSlot, _0x034a, _0x034b, _0x0356, _0x0357)
        _0x0072(_0x0349.fill, _0x0362, _0x0027(_0x0350, _0x0010(_0x0361 + (_0x0351 and 0.04 or 0.0), 0.0, 0.40)), nil, 0)
        _0x0058(_0x0349.fill, _0x0354)
    else
        _0x0058(_0x0349.fill, _0x0355)
    end

    if _0x0358 == 3 then
        local _0x0363 = _0x0006(_0x0010(_0x034e.esp_round or 6, 2, 18), _0x0357 * 0.25)
        _0x005b(_0x0349.neonSlot, _0x034a, _0x034b, _0x0356, _0x0357)
        _0x0072(_0x0349.neonBox, _0x0363, _0x002a.clear, _0x034f, _0x035a)
        _0x0058(_0x0349.neonBox, _0x0354)
        for _0x0364 = 1, 8 do _0x0058(_0x0349.bg[_0x0364], _0x0355); _0x0058(_0x0349.fg[_0x0364], _0x0355) end
        return
    end
    _0x0058(_0x0349.neonBox, _0x0355)

    if _0x0358 == 1 then
        local _0x0365 = _0x0010((_0x034e.esp_corner_len or 25) / 100.0, 0.14, 0.42)
        local _0x0366 = _0x0010(_0x0356 * _0x0365, 2.0, _0x0356 * 0.44)
        local _0x0367 = _0x0010(_0x0357 * (_0x0365 * 0.85), 3.0, _0x0357 * 0.44)
        local _0x0368 = (_0x0356 < 16.0) and 0.40 or 0.65
        local _0x0369 = {
            { _0x034a, _0x034b, _0x0366, _0x035a }, { _0x034a, _0x034b, _0x035a, _0x0367 },
            { _0x034c - _0x0366, _0x034b, _0x0366, _0x035a }, { _0x034c - _0x035a, _0x034b, _0x035a, _0x0367 },
            { _0x034a, _0x034d - _0x035a, _0x0366, _0x035a }, { _0x034a, _0x034d - _0x0367, _0x035a, _0x0367 },
            { _0x034c - _0x0366, _0x034d - _0x035a, _0x0366, _0x035a }, { _0x034c - _0x035a, _0x034d - _0x0367, _0x035a, _0x0367 },
        }
        for _0x036a = 1, 8 do
            local _0x036b = _0x0369[_0x036a]
            _0x005b(_0x0349.bgSlot[_0x036a], _0x036b[1] - _0x0368, _0x036b[2] - _0x0368, _0x036b[3] + _0x0368 * 2.0, _0x036b[4] + _0x0368 * 2.0)
            _0x005b(_0x0349.fgSlot[_0x036a], _0x036b[1], _0x036b[2], _0x036b[3], _0x036b[4])
            _0x0066(_0x0349.fg[_0x036a], _0x034f)
            _0x0058(_0x0349.bg[_0x036a], _0x0354); _0x0058(_0x0349.fg[_0x036a], _0x0354)
        end
    elseif _0x0358 == 2 then
        local _0x036c = (_0x0356 < 16.0) and 0.40 or 0.65
        local _0x036d = {
            { _0x034a, _0x034b, _0x0356, _0x035a }, { _0x034a, _0x034d - _0x035a, _0x0356, _0x035a },
            { _0x034a, _0x034b, _0x035a, _0x0357 }, { _0x034c - _0x035a, _0x034b, _0x035a, _0x0357 },
        }
        for _0x036e = 1, 4 do
            local _0x036f = _0x036d[_0x036e]
            _0x005b(_0x0349.bgSlot[_0x036e], _0x036f[1] - _0x036c, _0x036f[2] - _0x036c, _0x036f[3] + _0x036c * 2.0, _0x036f[4] + _0x036c * 2.0)
            _0x005b(_0x0349.fgSlot[_0x036e], _0x036f[1], _0x036f[2], _0x036f[3], _0x036f[4])
            _0x0066(_0x0349.fg[_0x036e], _0x034f)
            _0x0058(_0x0349.bg[_0x036e], _0x0354); _0x0058(_0x0349.fg[_0x036e], _0x0354)
        end
        for _0x0370 = 5, 8 do _0x0058(_0x0349.bg[_0x0370], _0x0355); _0x0058(_0x0349.fg[_0x0370], _0x0355) end
    else
        for _0x0371 = 1, 8 do _0x0058(_0x0349.bg[_0x0371], _0x0355); _0x0058(_0x0349.fg[_0x0371], _0x0355) end
    end
end

-- ========================================================================
-- ГЛАВНЫЙ ПОКАДРОВЫЙ ТИК (1:1 проекция, масштаб под размер ESP)
-- ========================================================================
function _0x0001.tick(_0x0372, _0x0373, _0x0374, _0x0375, _0x0376, _0x0377, _0x0378, _0x0379, _0x037a)
    if not _0x003a(_0x0372) or not _0x0001.isAlive() then return end

    local _0x037b = _0x0378 and (_0x0374.aim_on_panic == 1) and ((_0x0374.aim_on == 1) or (_0x0374.wep_norecoil == 1) or (_0x0374.wep_nospread == 1))
    if _0x0378 then
        _0x02d0()
        if not _0x037b then return end
    end

    _0x0039.phase = _0x0039.phase + _0x0375
    if _0x000e(_0x037a) and _0x037a > 1.0 then
        _0x0039.fpsSmooth = _0x0014(_0x0039.fpsSmooth, _0x037a, 0.14)
    end

    local _0x037c    = (_0x0379 and _0x0379.accent)   or _0x001c((__tsG_c("\123\137\168\219\234\26")), 1.0)
    local _0x037d = (_0x0379 and _0x0379.bright)   or _0x0022(_0x037c, _0x002a.white, 0.35, 1.0)
    local _0x037e    = (_0x0379 and _0x0379.occluded) or _0x0022(_0x037c, _0x002a.darkBg, 0.50, 0.92)
    local _0x037f  = (_0x0379 and _0x0379.hudBg)    or _0x001c((__tsG_c("\101\141\165\215\230\7")), 0.84)
    local _0x0380 = (_0x0379 and _0x0379.hudBorder) or _0x0027(_0x037c, 0.42)

    if _0x003a(_0x0373) and (_0x0376 - _0x0039.lastVpTime) >= 0.50 then
        _0x0039.lastVpTime = _0x0376
        pcall(function()
            local _0x0381 = _0x0373:GetViewportScale(_0x0372)
            if _0x000e(_0x0381) and _0x0381 > 0.01 then _0x0039.vpScale = _0x0381 end
            local _0x0382 = _0x0373:GetViewportSize(_0x0372)
            if _0x0382 and _0x000e(_0x0382.X) and _0x000e(_0x0382.Y) and _0x0382.X > 0 and _0x0382.Y > 0 then
                _0x0039.viewW = _0x0382.X / _0x0039.vpScale; _0x0039.viewH = _0x0382.Y / _0x0039.vpScale
            end
        end)
    end
    local _0x0383, _0x0384, _0x0385 = _0x0039.viewW, _0x0039.viewH, _0x0039.vpScale

    if (_0x0374.fov_autoxh == 1 or _0x0374.wep_nospread == 1) and (_0x0376 - _0x0039.lastXhTime) >= 0.35 then
        _0x0039.lastXhTime = _0x0376
        local _0x0386, _0x0387 = _0x021f(_0x0383, _0x0384, _0x0385, _0x0376, _0x0374.wep_nospread == 1)
        if _0x0374.fov_autoxh == 1 then _0x0039.xhAutoX, _0x0039.xhAutoY = _0x0386, _0x0387 else _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil end
    elseif _0x0374.fov_autoxh == 0 then
        _0x0039.xhAutoX, _0x0039.xhAutoY = nil, nil
    end

    if not _0x0378 and _0x0374.esp_on == 1 then
        if (_0x0374.esp_id == 1 or _0x0374.esp_name == 1) and (_0x0376 - _0x0039.lastPoolTime) >= 1.50 then
            _0x0039.lastPoolTime = _0x0376
            _0x01c8(_0x0376)
        elseif _0x0374.esp_name == 1 and (_0x0376 - _0x0039.lastNameTime) >= 1.10 then
            _0x0039.lastNameTime = _0x0376
            _0x01e7(_0x0376)
        end
    end

    local _0x0388   = 3
    local _0x0389   = 1
    local _0x038a     = 0.5 + 0.5 * _0x0009(_0x0039.phase * 3.4)
    local _0x038b = 0.5 + 0.5 * _0x0009(_0x0039.phase * 6.2)

    local _0x038c, _0x038d, _0x038e, _0x038f, _0x0390, _0x0391, _0x0392, _0x0393 = _0x022c(_0x0372, nil, nil, nil)

    local _0x0394, _0x0395, _0x0396 = nil, nil, nil
    if _0x038c and _0x038f then
        local _0x0397 = math.rad(_0x038f)
        local _0x0398 = math.rad(_0x0390 or 0.0)
        local _0x0399 = _0x000a(_0x0398)
        _0x0394, _0x0395, _0x0396 = _0x000a(_0x0397) * _0x0399, _0x0009(_0x0397) * _0x0399, _0x0009(_0x0398)
    end

    local _0x039a = (not _0x0378 and _0x0374.esp_on == 1) or (_0x0374.aim_on == 1)
    local _0x039b, _0x039c, _0x039d = {}, false, false
    if _0x039a then
        local _0x039e, _0x039f, _0x03a0
        _0x039b, _0x039e, _0x039f, _0x03a0, _0x039c, _0x039d = _0x028e(_0x0372, _0x0374, _0x0376, _0x0375, _0x038c, _0x038d, _0x038e)
        if not _0x038c and _0x039e then _0x038c, _0x038d, _0x038e = _0x039e, _0x039f, _0x03a0 + 65.0 end
    else
        _0x0039.activePlayers = 0
    end

    -- No Recoil
    if _0x0374.wep_norecoil == 1 and not _0x0377 then
        pcall(function()
            local _0x03a1 = _0x0372.PlayerCameraManager
            if _0x003a(_0x03a1) then _0x03a1:StopAllCameraShakes(true) end
        end)
        if _0x039d and _0x0390 and _0x038f then
            if not _0x0039.recoilActive then
                _0x0039.recoilActive = true
                _0x0039.recoilAnchorP = _0x0390
                _0x0039.recoilAnchorY = _0x038f
            else
                local _0x03a2 = _0x0018(_0x0390 - _0x0039.recoilAnchorP)
                if _0x03a2 > 0.12 and _0x03a2 < 12.0 then
                    local _0x03a3 = -_0x03a2 * _0x0010(_0x0375 * 18.0, 0.15, 0.65)
                    _0x0259(_0x0372, 0.0, _0x03a3, _0x038f, _0x0390, _0x0391, _0x0392, _0x0376)
                elseif _0x03a2 < -0.5 then
                    _0x0039.recoilAnchorP = _0x0390
                end
            end
        else
            _0x0039.recoilActive = false
        end
    else
        _0x0039.recoilActive = false
    end

    local _0x03a4 = (_0x0374.aim_on == 1) and (not _0x0377) and ((_0x0374.aim_act == 2) or _0x039c or (_0x0374.key_aim_ue == (__tsG_c("\135\190\220\253\41\34\100\138\168\186\183\10\41\73\100\131")) and _0x0039.isAds))

    local _0x03a5 = _0x0039.xhAutoX or (_0x0383 * 0.5)
    local _0x03a6 = _0x0039.xhAutoY or (_0x0384 * 0.5)
    local _0x03a7 = _0x03a5 + (_0x0374.fov_off_x or 0)
    local _0x03a8 = _0x03a6 + (_0x0374.fov_off_y or 0)

    local _0x03a9 = nil
    if _0x0039.isAds or _0x039c then
        _0x03a9 = _0x0374.fov_ads
    elseif _0x0374.fov_hip_inf == 0 then
        _0x03a9 = _0x0374.fov_hip
    end

    -- Выбор цели аимбота
    local _0x03aa, _0x03ab = nil, nil
    if (_0x0374.aim_on == 1 or (not _0x0378 and _0x0374.esp_on == 1 and _0x0374.esp_target == 1)) and #_0x039b > 0 then
        local _0x03ac = _0x0002
        local _0x03ad = (_0x0374.aim_pred == 1) and ((_0x0374.aim_pred_ms or 75) / 1000.0) or 0.0
        local _0x03ae = (_0x0374.aim_vis == 1) and (_0x0374.aim_wallshot == 0)
        local _0x03af = _0x0374.aim_part or 1
        for _0x03b0 = 1, #_0x039b do
            local _0x03b1 = _0x039b[_0x03b0]
            if not (_0x03ae and not _0x03b1.vis) then
                local _0x03b2 = true
                if _0x0394 then
                    local _0x03b3 = (_0x03b1.x - _0x038c) * _0x0394 + (_0x03b1.y - _0x038d) * _0x0395 + (_0x03b1.z - _0x038e) * _0x0396
                    if _0x03b3 <= 35.0 then _0x03b2 = false end
                end
                if _0x03b2 then
                    local _0x03b4, _0x03b5, _0x03b6 = _0x02b8(_0x03b1, _0x03af)
                    local _0x03b7 = _0x03b4 + _0x03b1.vx * _0x03ad
                    local _0x03b8 = _0x03b5 + _0x03b1.vy * _0x03ad
                    local _0x03b9 = _0x03b6 + _0x03b1.vz * _0x03ad
                    local _0x03ba, _0x03bb = _0x02c1(_0x0372, _0x0373, _0x03b7, _0x03b8, _0x03b9)
                    if _0x03ba and _0x03bb and _0x03ba >= -20.0 and _0x03ba <= _0x0383 + 20.0 and _0x03bb >= -20.0 and _0x03bb <= _0x0384 + 20.0 then
                        local _0x03bc = _0x000b(_0x03ba - _0x03a7, _0x03bb - _0x03a8)
                        if _0x03a9 == nil or _0x03bc <= _0x03a9 then
                            local _0x03bd = _0x03bc
                            if _0x0374.aim_prio == 2 and _0x03b1.dist then _0x03bd = _0x03b1.dist
                            elseif _0x0374.aim_prio == 3 then _0x03bd = _0x03b1.hp end
                            if _0x03bd < _0x03ac then
                                _0x03ac = _0x03bd
                                _0x03aa = _0x03b1
                                _0x03ab = { x = _0x03ba, y = _0x03bb, tx = _0x03b7, ty = _0x03b8, tz = _0x03b9 }
                            end
                        end
                    end
                end
            end
        end
    end

    local _0x03be = _0x03aa and _0x03aa.addr or nil
    if _0x03be ~= _0x0039.lockedAddr then
        if _0x0039.lockedAddr ~= nil and _0x03be ~= nil and (_0x0374.aim_switch_ms or 0) > 0 then
            _0x0039.switchWaitUntil = _0x0376 + (_0x0374.aim_switch_ms / 1000.0)
        end
        _0x0039.lockedAddr = _0x03be
        _0x0039.lockStartedAt = _0x0376
        _0x0039.inDeadzone = false
    end

    if _0x0039.aimPrevYaw ~= nil and _0x0039.aimPrevPitch ~= nil and _0x038f and _0x0390 then
        local _0x03bf   = _0x0018(_0x038f - _0x0039.aimPrevYaw)
        local _0x03c0 = _0x0018(_0x0390 - _0x0039.aimPrevPitch)
        if _0x0004(_0x0039.aimPrevSentX) > 0.04 and _0x0004(_0x03bf) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03c1 = (_0x03bf / _0x0039.aimPrevSentX) >= 0 and 1.0 or -1.0
            if _0x03c1 ~= _0x0039.aimYawSign then
                _0x0039.aimFlipYawCnt = _0x0039.aimFlipYawCnt + 1
                if _0x0039.aimFlipYawCnt >= 2 then _0x0039.aimYawSign = _0x03c1; _0x0039.aimFlipYawCnt = 0 end
            else _0x0039.aimFlipYawCnt = 0 end
            _0x0039.aimYawDegPerU = _0x0014(_0x0039.aimYawDegPerU, _0x0010(_0x0004(_0x03bf / _0x0039.aimPrevSentX), 0.08, 25.0), 0.25)
        end
        if _0x0004(_0x0039.aimPrevSentY) > 0.04 and _0x0004(_0x03c0) > 0.015 then
            _0x0039.aimNoMoveTicks = 0
            local _0x03c2 = (_0x03c0 / _0x0039.aimPrevSentY) >= 0 and 1.0 or -1.0
            if _0x03c2 ~= _0x0039.aimPitchSign then
                _0x0039.aimFlipPitchCnt = _0x0039.aimFlipPitchCnt + 1
                if _0x0039.aimFlipPitchCnt >= 2 then _0x0039.aimPitchSign = _0x03c2; _0x0039.aimFlipPitchCnt = 0 end
            else _0x0039.aimFlipPitchCnt = 0 end
            _0x0039.aimPitchDegPerU = _0x0014(_0x0039.aimPitchDegPerU, _0x0010(_0x0004(_0x03c0 / _0x0039.aimPrevSentY), 0.08, 25.0), 0.25)
            if not _0x0039.diagCalLogged then
                _0x0039.diagCalLogged = true
                print(string.format((__tsG_c("\144\201\232\10\32\62\110\132\162\190\210\181\22\62\98\53\152\182\225\254\23\71\86\137\154\185\175\181\25\58\92\68\170\146\157\186\227\7\91\65\85\122\163\199\27\254\255")), _0x0039.aimYawDegPerU, _0x0039.aimPitchDegPerU))
            end
        end
        if (_0x0004(_0x0039.aimPrevSentX) > 0.15 or _0x0004(_0x0039.aimPrevSentY) > 0.15) and _0x0004(_0x03bf) < 0.005 and _0x0004(_0x03c0) < 0.005 then
            _0x0039.aimNoMoveTicks = _0x0039.aimNoMoveTicks + 1
            if _0x0039.aimNoMoveTicks >= 12 and not _0x0039.aimForceDirect then _0x0039.aimForceDirect = true end
        end
    end

    if _0x03a4 and _0x03aa and _0x03ab and _0x038f and _0x0390 and _0x0376 >= _0x0039.switchWaitUntil then
        if _0x0374.aim_mode == 2 then
            _0x0267(_0x0372, _0x03ab.tx, _0x03ab.ty, _0x03ab.tz, _0x03aa.pedRef)
            if _0x0374.aim_silent_flick == 1 and _0x039d then
                local _0x03c3 = _0x03ab.x - _0x03a7
                local _0x03c4 = _0x03ab.y - _0x03a8
                local _0x03c5 = _0x0007(1.0, _0x0383 * 0.5)
                local _0x03c6 = math.tan(math.rad(_0x0010(_0x0393 or 90.0, 20.0, 140.0) * 0.5))
                local _0x03c7   = math.deg(math.atan((_0x03c3 / _0x03c5) * _0x03c6))
                local _0x03c8 = -math.deg(math.atan((_0x03c4 / _0x03c5) * _0x03c6))
                if _0x000b(_0x03c7, _0x03c8) > 0.04 and _0x000b(_0x03c7, _0x03c8) < 90.0 then
                    _0x0259(_0x0372, _0x0010(_0x03c7 * 0.85, -14.0, 14.0), _0x0010(_0x03c8 * 0.85, -14.0, 14.0), _0x038f, _0x0390, _0x0391, _0x0392, _0x0376)
                else
                    _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
                end
            else
                _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
            end
        else
            local _0x03c9 = _0x03ab.x - _0x03a7
            local _0x03ca = _0x03ab.y - _0x03a8
            local _0x03cb = _0x000b(_0x03c9, _0x03ca)
            local _0x03cc = _0x0374.aim_dead or 7.0
            local _0x03cd = true
            if _0x0039.inDeadzone then
                if _0x03cb < _0x03cc * 1.6 then _0x03cd = false else _0x0039.inDeadzone = false end
            elseif _0x03cc > 0 and _0x03cb < _0x03cc then
                _0x0039.inDeadzone = true; _0x03cd = false
            end

            if _0x03cd then
                local _0x03ce = _0x0007(1.0, _0x0383 * 0.5)
                local _0x03cf = math.tan(math.rad(_0x0010(_0x0393 or 90.0, 20.0, 140.0) * 0.5))
                local _0x03d0   = math.deg(math.atan((_0x03c9 / _0x03ce) * _0x03cf))
                local _0x03d1 = -math.deg(math.atan((_0x03ca / _0x03ce) * _0x03cf))
                local _0x03d2 = _0x000b(_0x03d0, _0x03d1)

                if _0x03d2 > 0.02 and _0x03d2 < 110.0 then
                    local _0x03d3 = _0x0007(0.5, _0x0374.aim_smooth or 4.5)
                    local _0x03d4 = (_0x0374.aim_human == 1) and 14.0 or 26.0
                    local _0x03d5 = (_0x03d3 <= 0.55) and 0.92 or (1.0 - math.exp(-_0x0375 * (_0x03d4 / _0x03d3)))

                    if _0x0374.aim_human == 1 and _0x03d3 > 1.0 then
                        local _0x03d6 = _0x0010((_0x0376 - _0x0039.lockStartedAt) / 0.16, 0.22, 1.0)
                        local _0x03d7 = _0x0010(_0x03cb / _0x0007(24.0, _0x03cc * 3.0), 0.35, 1.0)
                        _0x03d5 = _0x03d5 * _0x03d6 * _0x03d7
                        _0x03d0   = _0x03d0   + _0x0009(_0x0039.phase * 4.3) * 0.14
                        _0x03d1 = _0x03d1 + _0x000a(_0x0039.phase * 3.1) * 0.11
                    end

                    local _0x03d8 = (_0x03d3 <= 1.0) and 16.0 or _0x0010(9.0 / _0x0008(_0x03d3), 0.6, 8.0)
                    local _0x03d9   = _0x0010(_0x03d0 * _0x03d5, -_0x03d8, _0x03d8)
                    local _0x03da = _0x0010(_0x03d1 * _0x03d5, -_0x03d8, _0x03d8)

                    _0x0259(_0x0372, _0x03d9, _0x03da, _0x038f, _0x0390, _0x0391, _0x0392, _0x0376)
                    if _0x0374.aim_wallshot == 1 then
                        _0x0267(_0x0372, _0x03ab.tx, _0x03ab.ty, _0x03ab.tz, _0x03aa.pedRef)
                    end
                else
                    _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
                end
            else
                _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
            end
        end
    else
        _0x0039.aimPrevYaw = nil; _0x0039.aimPrevPitch = nil; _0x0039.aimPrevSentX = 0.0; _0x0039.aimPrevSentY = 0.0
    end

    if _0x0378 then return end

    -- ====================================================================
    -- ОТРИСОВКА ESP
    -- ====================================================================
    local _0x03db = _0x0010(_0x0374.esp_font or 10.5, 8, 15)
    local _0x03dc = _0x0010(_0x0374.esp_bar_w or 3.0, 2, 6)
    local _0x03dd   = _0x0006(_0x0384 * 0.85, 760.0)
    local _0x03de   = _0x0006(_0x0383 * 0.52, 420.0)
    local _0x03df = _0x000b(_0x0383, _0x0384)

    local _0x03e0 = 0
    local _0x03e1 = 0
    local _0x03e2 = nil
    local _0x03e3, _0x03e4 = {}, {}
    for _0x03e5 = 1, #_0x039b do
        if _0x039b[_0x03e5].serverId and _0x039b[_0x03e5].serverId >= 0 then _0x03e4[_0x039b[_0x03e5].serverId] = true end
    end

    if _0x0374.esp_on == 1 and #_0x039b > 0 then
        local _0x03e6 = _0x0010(_0x0374.esp_arrow_rad or 170, 90, 340)
        local _0x03e7, _0x03e8 = _0x0383 * 0.5, _0x0384 * 0.5

        for _0x03e9 = 1, #_0x039b do
            local _0x03ea = _0x039b[_0x03e9]
            local _0x03eb = true
            if _0x0394 then
                local _0x03ec = (_0x03ea.x - _0x038c) * _0x0394 + (_0x03ea.y - _0x038d) * _0x0395 + (_0x03ea.z - _0x038e) * _0x0396
                if _0x03ec <= 35.0 then _0x03eb = false end
            end

            local _0x03ed = false
            if _0x03eb then
                local _0x03ee, _0x03ef = _0x02c1(_0x0372, _0x0373, _0x03ea.x, _0x03ea.y, _0x03ea.z + _0x03ea.halfH)
                local _0x03f0, _0x03f1 = _0x02c1(_0x0372, _0x0373, _0x03ea.x, _0x03ea.y, _0x03ea.z - _0x03ea.halfH)

                if _0x03ee and _0x03ef and _0x03f0 and _0x03f1 then
                    local _0x03f2 = _0x03f1 - _0x03ef
                    if _0x03f2 >= 6.0 and _0x03f2 <= _0x03dd then
                        local _0x03f3 = _0x03f2 * 0.48
                        if _0x03f3 >= 3.0 and _0x03f3 <= _0x03de then
                            local _0x03f4 = (_0x03ee + _0x03f0) * 0.5
                            local _0x03f5 = (_0x03ef + _0x03f1) * 0.5
                            if _0x03f4 >= -40.0 and _0x03f4 <= _0x0383 + 40.0 and _0x03f5 >= -40.0 and _0x03f5 <= _0x0384 + 40.0 then
                                local _0x03f6, _0x03f7 = _0x03f4 - _0x03f3 * 0.5, _0x03ef
                                local _0x03f8, _0x03f9 = _0x03f4 + _0x03f3 * 0.5, _0x03f1

                                _0x03ed = true
                                local _0x03fa = (_0x0039.lockedAddr == _0x03ea.addr)
                                if _0x03fa then _0x03e2 = _0x03f2 end

                                if _0x03e0 < _0x002f then
                                    _0x03e0 = _0x03e0 + 1
                                    local _0x03fb = _0x0039.slots[_0x03e0]
                                    _0x03fb.hidden = false

                                    local _0x03fc = (_0x0374.esp_vis ~= 1) or _0x03ea.vis
                                    local _0x03fd = _0x03fa and _0x002a.white or (_0x03fc and _0x037d or _0x037e)
                                    local _0x03fe = _0x03fc and _0x037c or _0x037e

                                    _0x0348(_0x03fb, _0x03f6, _0x03f7, _0x03f8, _0x03f9, _0x0374, _0x03fd, _0x03fe, _0x03fa, _0x038a, _0x038b, _0x0388, _0x0389)

                                    local _0x03ff = _0x0010(_0x03f2 / 76.0, 0.46, 1.0)
                                    local _0x0400, _0x0401 = _0x03f8 - _0x03f6, _0x03f9 - _0x03f7
                                    local _0x0402 = _0x0010(_0x03dc * _0x0010(_0x03f2 / 52.0, 0.55, 1.0), 1.6, _0x03dc)
                                    local _0x0403 = _0x0010(_0x03f2 * 0.06, 2.0, 4.0)

                                    local _0x0404  = _0x0010(_0x03ea.hp / 100.0, 0.0, 1.0)
                                    local _0x0405  = _0x0010(_0x0007(_0x03ea.hp, _0x03ea.animHp) / 100.0, 0.0, 1.0)
                                    local _0x0406 = _0x0010(_0x03ea.armour / 100.0, 0.0, 1.0)
                                    local _0x0407   = (_0x03ea.armour > 0.5)

                                    if _0x0374.esp_bars == 1 then
                                        local _0x0408 = (_0x0374.esp_hp_col == 2) and _0x037c or _0x002b(_0x03ea.hp, 0.96)
                                        _0x0066(_0x03fb.hpFill, _0x0408)
                                        if _0x0374.esp_bar_pos == 2 then
                                            local _0x0409 = _0x03f9 + _0x0403
                                            _0x005b(_0x03fb.hpBgSlot, _0x03f6 - 0.8, _0x0409 - 0.8, _0x0400 + 1.6, _0x0402 + 1.6)
                                            _0x005b(_0x03fb.hpTrailSlot, _0x03f6, _0x0409, _0x0007(1.5, _0x0400 * _0x0405), _0x0402)
                                            _0x005b(_0x03fb.hpFillSlot, _0x03f6, _0x0409, _0x0007(1.5, _0x0400 * _0x0404), _0x0402)
                                            _0x0058(_0x03fb.hpBg, _0x0388); _0x0058(_0x03fb.hpTrail, _0x0388); _0x0058(_0x03fb.hpFill, _0x0388)
                                            if _0x0407 then
                                                local _0x040a = _0x0409 + _0x0402 + 2.5
                                                _0x005b(_0x03fb.armBgSlot, _0x03f6 - 0.8, _0x040a - 0.8, _0x0400 + 1.6, _0x0402 + 1.6)
                                                _0x005b(_0x03fb.armFillSlot, _0x03f6, _0x040a, _0x0007(1.5, _0x0400 * _0x0406), _0x0402)
                                                _0x0058(_0x03fb.armBg, _0x0388); _0x0058(_0x03fb.armFill, _0x0388)
                                            else _0x0058(_0x03fb.armBg, _0x0389); _0x0058(_0x03fb.armFill, _0x0389) end
                                        else
                                            local _0x040b = _0x03f6 - (_0x0402 + _0x0403)
                                            local _0x040c, _0x040d = _0x0007(1.5, _0x0401 * _0x0404), _0x0007(1.5, _0x0401 * _0x0405)
                                            _0x005b(_0x03fb.hpBgSlot, _0x040b - 0.8, _0x03f7 - 0.8, _0x0402 + 1.6, _0x0401 + 1.6)
                                            _0x005b(_0x03fb.hpTrailSlot, _0x040b, _0x03f7 + (_0x0401 - _0x040d), _0x0402, _0x040d)
                                            _0x005b(_0x03fb.hpFillSlot, _0x040b, _0x03f7 + (_0x0401 - _0x040c), _0x0402, _0x040c)
                                            _0x0058(_0x03fb.hpBg, _0x0388); _0x0058(_0x03fb.hpTrail, _0x0388); _0x0058(_0x03fb.hpFill, _0x0388)
                                            if _0x0407 then
                                                local _0x040e = _0x040b - (_0x0402 + 2.5)
                                                local _0x040f = _0x0007(1.5, _0x0401 * _0x0406)
                                                _0x005b(_0x03fb.armBgSlot, _0x040e - 0.8, _0x03f7 - 0.8, _0x0402 + 1.6, _0x0401 + 1.6)
                                                _0x005b(_0x03fb.armFillSlot, _0x040e, _0x03f7 + (_0x0401 - _0x040f), _0x0402, _0x040f)
                                                _0x0058(_0x03fb.armBg, _0x0388); _0x0058(_0x03fb.armFill, _0x0388)
                                            else _0x0058(_0x03fb.armBg, _0x0389); _0x0058(_0x03fb.armFill, _0x0389) end
                                        end
                                    else
                                        _0x0058(_0x03fb.hpBg, _0x0389); _0x0058(_0x03fb.hpTrail, _0x0389); _0x0058(_0x03fb.hpFill, _0x0389)
                                        _0x0058(_0x03fb.armBg, _0x0389); _0x0058(_0x03fb.armFill, _0x0389)
                                    end

                                    if _0x03fb.lastFont ~= _0x03db then
                                        _0x03fb.lastFont = _0x03db
                                        pcall(function()
                                            _0x03fb.nameTb.Font.Size = _0x03db
                                            _0x03fb.cleanText.Font.Size = _0x03db
                                            _0x03fb.botLabel.Font.Size = _0x0007(8, _0x03db - 1.0)
                                        end)
                                    end

                                    if _0x0374.esp_name == 1 or _0x0374.esp_id == 1 then
                                        local _0x0410 = _0x03ea.serverId
                                        local _0x0411 = nil
                                        if _0x0374.esp_name == 1 then
                                            if _0x0410 >= 0 and _0x0039.nameById[_0x0410] then
                                                _0x0411 = _0x0039.nameById[_0x0410]
                                            elseif _0x03ea.directName then
                                                _0x0411 = _0x03ea.directName
                                            else
                                                local _0x0412, _0x0413 = _0x01f1(_0x03f4, _0x03f7, _0x0400, _0x03ea.hp, _0x03ea.dist, _0x0383, _0x0384, _0x0385, _0x03e3, _0x03e4)
                                                if _0x0412 then
                                                    _0x0411 = _0x0412
                                                    if _0x0410 < 0 and _0x0413 and _0x0413 >= 0 then _0x0410 = _0x0413 end
                                                    if _0x0410 >= 0 then
                                                        _0x0039.nameById[_0x0410] = _0x0412
                                                        for _0x0414, _0x0415 in pairs(_0x0039.nameByAddr) do
                                                            if _0x0414 ~= _0x03ea.addr and _0x0415.id == _0x0410 then _0x0039.nameByAddr[_0x0414] = nil end
                                                        end
                                                    end
                                                    _0x0039.nameByAddr[_0x03ea.addr] = { name = _0x0412, id = _0x0410 }
                                                else
                                                    local _0x0416 = _0x0039.nameByAddr[_0x03ea.addr]
                                                    if _0x0416 and (_0x0416.id < 0 or not _0x03e4[_0x0416.id]) then
                                                        _0x0411 = _0x0416.name
                                                        if _0x0410 < 0 then _0x0410 = _0x0416.id end
                                                        if _0x0416.id >= 0 then _0x03e4[_0x0416.id] = true end
                                                    end
                                                end
                                            end
                                        end

                                        local _0x0417 = {}
                                        if _0x0374.esp_name == 1 and _0x0411 and _0x0411 ~= (__tsG_c("")) then _0x0417[#_0x0417 + 1] = _0x0411 end
                                        if _0x0374.esp_id == 1 and _0x0410 and _0x0410 >= 0 then _0x0417[#_0x0417 + 1] = string.format((__tsG_c("\144\122\217\242")), _0x0410) end
                                        local _0x0418 = (#_0x0417 > 0) and table.concat(_0x0417, (__tsG_c("\85"))) or (__tsG_c(""))

                                        if _0x0418 ~= (__tsG_c("")) then
                                            local _0x0419 = _0x03fc and _0x002a.text or _0x0022(_0x002a.text, _0x037e, 0.35, 0.90)
                                            local _0x041a = 3.0 + 3.0 * _0x03ff
                                            if _0x0374.esp_tag_style == 2 then
                                                _0x0058(_0x03fb.cleanText, _0x0389)
                                                if _0x03fb.lastName ~= _0x0418 then _0x03fb.lastName = _0x0418; pcall(function() _0x03fb.nameTb:SetText(FText(_0x0418)) end) end
                                                _0x0072(_0x03fb.pill, 5, _0x037f, _0x0027(_0x037c, 0.35), 1.0)
                                                _0x0066(_0x03fb.pillAccent, _0x037c)
                                                pcall(function()
                                                    _0x03fb.nameTb:SetColorAndOpacity({ SpecifiedColor = _0x0419, ColorUseRule = 0 })
                                                end)
                                                _0x0062(_0x03fb.pill, _0x03ff)
                                                if _0x03fb.pillAligned then
                                                    _0x005b(_0x03fb.pillSlot, _0x03f4, _0x03f7 - _0x041a, nil, nil)
                                                else
                                                    local _0x041b = (#_0x0418 * (_0x03db * 0.56) + 18.0) * _0x03ff
                                                    _0x005b(_0x03fb.pillSlot, _0x03f4 - _0x041b * 0.5, _0x03f7 - ((_0x03db + 10.0) * _0x03ff) - _0x041a, nil, nil)
                                                end
                                                _0x0058(_0x03fb.pill, _0x0388)
                                            else
                                                _0x0058(_0x03fb.pill, _0x0389)
                                                if _0x03fb.lastClean ~= _0x0418 then _0x03fb.lastClean = _0x0418; pcall(function() _0x03fb.cleanText:SetText(FText(_0x0418)) end) end
                                                pcall(function() _0x03fb.cleanText:SetColorAndOpacity({ SpecifiedColor = _0x0419, ColorUseRule = 0 }) end)
                                                _0x0062(_0x03fb.cleanText, _0x03ff)
                                                if _0x03fb.cleanAligned then
                                                    _0x005b(_0x03fb.cleanSlot, _0x03f4, _0x03f7 - _0x041a, nil, nil)
                                                else
                                                    local _0x041c = #_0x0418 * (_0x03db * 0.55) * _0x03ff
                                                    _0x005b(_0x03fb.cleanSlot, _0x03f4 - _0x041c * 0.5, _0x03f7 - (_0x03db * _0x03ff) - _0x041a, nil, nil)
                                                end
                                                _0x0058(_0x03fb.cleanText, _0x0388)
                                            end
                                        else
                                            _0x0058(_0x03fb.pill, _0x0389); _0x0058(_0x03fb.cleanText, _0x0389)
                                        end
                                    else
                                        _0x0058(_0x03fb.pill, _0x0389); _0x0058(_0x03fb.cleanText, _0x0389)
                                    end

                                    if _0x0374.esp_info == 1 and _0x03ea.dist then
                                        local _0x041d = string.format((__tsG_c("\90\131\165\251\34")), _0x03ea.dist)
                                        if _0x03fb.lastBot ~= _0x041d then _0x03fb.lastBot = _0x041d; pcall(function() _0x03fb.botLabel:SetText(FText(_0x041d)) end) end
                                        local _0x041e = _0x0010(_0x03f2 / 64.0, 0.54, 1.0)
                                        _0x0062(_0x03fb.botLabel, _0x041e)
                                        local _0x041f = _0x03f9 + 2.5 + ((_0x0374.esp_bars == 1 and _0x0374.esp_bar_pos == 2) and (_0x0407 and (_0x0402 * 2 + 6) or (_0x0402 + 4)) or 0.0)
                                        if _0x03fb.botAligned then
                                            _0x005b(_0x03fb.botSlot, _0x03f4, _0x041f, nil, nil)
                                        else
                                            _0x005b(_0x03fb.botSlot, _0x03f4 - (#_0x041d * (_0x03db * 0.28) * _0x041e), _0x041f, nil, nil)
                                        end
                                        _0x0058(_0x03fb.botLabel, _0x0388)
                                    else
                                        _0x0058(_0x03fb.botLabel, _0x0389)
                                    end

                                    if _0x0374.esp_lines == 1 then
                                        local _0x0420, _0x0421 = _0x0383 * 0.5, _0x0384
                                        local _0x0422, _0x0423 = _0x03f4 - _0x0420, _0x03f9 - _0x0421
                                        local _0x0424 = _0x000b(_0x0422, _0x0423)
                                        if _0x0424 > 4.0 and _0x0424 <= _0x03df then
                                            _0x005b(_0x03fb.lineSlot, _0x0420 - 0.65, _0x0421, 1.3, _0x0424)
                                            _0x0066(_0x03fb.line, _0x0027(_0x03fe, 0.34))
                                            _0x006e(_0x03fb.line, math.deg(_0x0003(_0x0423, _0x0422)) - 90.0)
                                            _0x0058(_0x03fb.line, _0x0388)
                                        else _0x0058(_0x03fb.line, _0x0389) end
                                    else _0x0058(_0x03fb.line, _0x0389) end
                                end
                            end
                        end
                    end
                end
            end

            if not _0x03ed and _0x0374.esp_arrows == 1 and _0x03e1 < _0x0030 and _0x038c and _0x038f and (not _0x03ea.dist or _0x03ea.dist <= 220.0) then
                local _0x0425, _0x0426 = _0x03ea.x - _0x038c, _0x03ea.y - _0x038d
                local _0x0427 = math.deg(_0x0003(_0x0426, _0x0425))
                local _0x0428 = _0x0018(_0x0427 - _0x038f)
                local _0x0429 = math.rad(_0x0428 - 90.0)
                local _0x042a = _0x03e7 + _0x000a(_0x0429) * _0x03e6
                local _0x042b = _0x03e8 + _0x0009(_0x0429) * _0x03e6
                _0x03e1 = _0x03e1 + 1
                local _0x042c = _0x0039.arrows[_0x03e1]
                if _0x003a(_0x042c.img) then
                    local _0x042d = _0x03ea.dist and _0x0010(1.0 - (_0x03ea.dist / 100.0), 0.25, 1.0) or 0.65
                    local _0x042e = 18.0 + 6.0 * _0x042d
                    local _0x042f = (_0x03ea.dist and _0x03ea.dist < 32.0)
                        and _0x0022(_0x037c, _0x037d, 0.35 + 0.35 * _0x038a, 0.96)
                        or _0x0027(_0x037c, 0.38 + 0.56 * _0x042d)
                    _0x005b(_0x042c.slot, _0x042a - _0x042e * 0.5, _0x042b - _0x042e * 0.5, _0x042e, _0x042e)
                    _0x006a(_0x042c.img, _0x042f)
                    _0x006e(_0x042c.img, _0x0428)
                    _0x0058(_0x042c.img, _0x0388)
                end
            end
        end
    end

    for _0x0430 = _0x03e0 + 1, _0x002f do _0x02cd(_0x0039.slots[_0x0430]) end
    for _0x0431 = _0x03e1 + 1, _0x0030 do _0x0058(_0x0039.arrows[_0x0431].img, _0x0389) end

    -- Анимированный маркер цели (размер строго под размер ESP-бокса цели)
    local _0x0432 = (_0x03ab ~= nil)
    _0x0039.fovLockT = _0x0014(_0x0039.fovLockT, _0x0432 and 1.0 or 0.0, _0x0010(_0x0375 * 12.0, 0.0, 1.0))

    if _0x0374.esp_on == 1 and _0x0374.esp_target == 1 and _0x03ab then
        local _0x0433 = _0x0010((_0x0376 - _0x0039.lockStartedAt) / 0.22, 0.0, 1.0)
        local _0x0434 = _0x0433 * _0x0433 * (3.0 - 2.0 * _0x0433)
        local _0x0435 = _0x03e2 or 42.0
        local _0x0436 = _0x0010(_0x0435 / 76.0, 0.38, 1.0)

        if _0x0039.hasRetOuter and _0x003a(_0x0039.retOuter) then
            local _0x0437 = ((36.0 - 12.0 * _0x0434) + (2.0 * _0x038b)) * _0x0436
            _0x0437 = _0x0010(_0x0437, 10.0, 38.0)
            _0x005b(_0x0039.retOuterSlot, _0x03ab.x - _0x0437 * 0.5, _0x03ab.y - _0x0437 * 0.5, _0x0437, _0x0437)
            _0x006a(_0x0039.retOuter, _0x0027(_0x037c, 0.72 + 0.26 * _0x0434))
            _0x006e(_0x0039.retOuter, (_0x0039.phase * 115.0) % 360.0)
            _0x0058(_0x0039.retOuter, _0x0388)
        end

        if _0x0039.hasRetInner and _0x003a(_0x0039.retInner) then
            local _0x0438 = _0x0010((15.0 - 2.0 * _0x0434) * _0x0436, 5.5, 16.0)
            _0x005b(_0x0039.retInnerSlot, _0x03ab.x - _0x0438 * 0.5, _0x03ab.y - _0x0438 * 0.5, _0x0438, _0x0438)
            _0x006a(_0x0039.retInner, _0x0027(_0x037d, 0.80 + 0.20 * _0x038b))
            _0x006e(_0x0039.retInner, (-_0x0039.phase * 60.0) % 360.0)
            _0x0058(_0x0039.retInner, _0x0388)
        end

        if _0x0374.aim_target_line == 1 then
            local _0x0439, _0x043a = _0x03ab.x - _0x03a7, _0x03ab.y - _0x03a8
            local _0x043b = _0x000b(_0x0439, _0x043a)
            if _0x043b > 8.0 and _0x043b <= _0x03df then
                _0x005b(_0x0039.retLineSlot, _0x03a7 - 0.65, _0x03a8, 1.3, _0x043b)
                _0x0066(_0x0039.retLine, _0x0027(_0x037c, 0.52))
                _0x006e(_0x0039.retLine, math.deg(_0x0003(_0x043a, _0x0439)) - 90.0)
                _0x0058(_0x0039.retLine, _0x0388)
            else _0x0058(_0x0039.retLine, _0x0389) end
        else _0x0058(_0x0039.retLine, _0x0389) end
    else
        _0x0058(_0x0039.retOuter, _0x0389); _0x0058(_0x0039.retInner, _0x0389); _0x0058(_0x0039.retLine, _0x0389)
    end

    -- Чистый круг FOV
    if _0x0374.fov_draw == 1 and _0x03a9 and _0x03a9 > 5.0 then
        if _0x0039.fovAnimR <= 1.0 then _0x0039.fovAnimR = _0x03a9 end
        _0x0039.fovAnimR = _0x0014(_0x0039.fovAnimR, _0x03a9, _0x0010(_0x0375 * 16.0, 0.0, 1.0))

        local _0x043c   = _0x0007(8.0, _0x0039.fovAnimR)
        local _0x043d = _0x0010(_0x0374.fov_thick or 1.5, 1.0, 3.5)
        local _0x043e = _0x0010((_0x0374.fov_alpha or 65) / 100.0, 0.08, 1.0)
        local _0x043f  = (_0x0039.fovLockT > 0.01) and _0x0022(_0x037c, _0x037d, 0.45 * _0x0039.fovLockT, _0x043e) or _0x0027(_0x037c, _0x043e)

        _0x005b(_0x0039.fovOuterSlot, _0x03a7 - _0x043c, _0x03a8 - _0x043c, _0x043c * 2.0, _0x043c * 2.0)
        _0x0072(_0x0039.fovOuter, _0x043c, _0x002a.clear, _0x043f, _0x043d)
        _0x0058(_0x0039.fovOuter, _0x0388)

        if _0x0374.aim_on == 1 and (_0x0374.aim_dead or 0) >= 4 then
            local _0x0440 = _0x0010(_0x0374.aim_dead, 4, _0x043c * 0.45)
            _0x005b(_0x0039.fovInnerSlot, _0x03a7 - _0x0440, _0x03a8 - _0x0440, _0x0440 * 2.0, _0x0440 * 2.0)
            _0x0072(_0x0039.fovInner, _0x0440, _0x002a.clear, _0x0027(_0x037c, _0x043e * 0.35), 1.0)
            _0x0058(_0x0039.fovInner, _0x0388)
        else
            _0x0058(_0x0039.fovInner, _0x0389)
        end
    else
        _0x0058(_0x0039.fovOuter, _0x0389); _0x0058(_0x0039.fovInner, _0x0389)
    end

    -- Тематическая HUD-панель
    if _0x0374.watermark == 1 then
        if (_0x0376 - _0x0039.lastWmTime) >= 0.35 or _0x0039.lastWmStr == (__tsG_c("")) then
            _0x0039.lastWmTime = _0x0376
            local _0x0441 = {
                (__tsG_c("\169\200\234\0\30\78\100\130\158")),
                string.format((__tsG_c("\90\185\149\251\37\72")), _0x0005(_0x0039.fpsSmooth + 0.5)),
            }
            if _0x0374.esp_on == 1 then _0x0441[#_0x0441 + 1] = (__tsG_c("\154\200\229")) end
            if _0x0374.aim_on == 1 then _0x0441[#_0x0441 + 1] = (_0x0374.aim_mode == 2) and (__tsG_c("\168\190\225\250\35\73")) or (__tsG_c("\150\190\226")) end
            if _0x0374.wep_norecoil == 1 then _0x0441[#_0x0441 + 1] = (__tsG_c("\163\199")) end
            if _0x0374.wep_nospread == 1 then _0x0441[#_0x0441 + 1] = (__tsG_c("\163\200")) end
            if _0x0374.aim_wallshot == 1 then _0x0441[#_0x0441 + 1] = (__tsG_c("\172\182\225\1")) end
            local _0x0442 = table.concat(_0x0441, (__tsG_c("\85\117\55\76\213\245")))
            if _0x0442 ~= _0x0039.lastWmStr then
                _0x0039.lastWmStr = _0x0442
                pcall(function() _0x0039.wmText:SetText(FText(_0x0442)) end)
            end
        end
        _0x0072(_0x0039.wmRoot, 8, _0x037f, _0x0380, 1.1)
        _0x0066(_0x0039.wmDot, _0x037c)
        if _0x0039.lastWmPos ~= _0x0374.wm_pos then
            _0x0039.lastWmPos = _0x0374.wm_pos
            local _0x0443 = _0x0007(210, #_0x0039.lastWmStr * 6.8 + 36)
            local _0x0444 = (_0x0374.wm_pos == 2) and _0x0007(16, _0x0383 - _0x0443 - 14) or 14
            _0x005b(_0x0039.wmSlot, _0x0444, 14, nil, nil)
        end
        _0x0058(_0x0039.wmRoot, _0x0388)
    else
        _0x0058(_0x0039.wmRoot, _0x0389)
    end

    -- HUD-тост
    local _0x0445 = (_0x0376 < _0x0039.toastEnd) and 1.0 or 0.0
    if _0x0039.toastAlpha > 0.01 or _0x0445 > 0.01 then
        _0x0039.toastAlpha = _0x0014(_0x0039.toastAlpha, _0x0445, _0x0010(_0x0375 * 12.0, 0.0, 1.0))
        if _0x0039.toastAlpha <= 0.015 then
            _0x0039.toastAlpha = 0.0; _0x0058(_0x0039.toastRoot, _0x0389)
        else
            local _0x0446 = #_0x0039.toastStr * 6.5 + 44.0
            _0x005b(_0x0039.toastSlot, _0x0383 - _0x0446 - 20.0, _0x0384 - 54.0 + (1.0 - _0x0039.toastAlpha) * 10.0, nil, nil)
            _0x0072(_0x0039.toastRoot, 8, _0x037f, _0x0380, 1.0)
            _0x0066(_0x0039.toastDot, _0x0039.toastCol or _0x037c)
            pcall(function() _0x0039.toastRoot:SetRenderOpacity(_0x0039.toastAlpha) end)
            _0x0058(_0x0039.toastRoot, _0x0388)
        end
    else
        _0x0058(_0x0039.toastRoot, _0x0389)
    end
end

function _0x0001.getStats()
    return _0x0039.activePlayers, _0x0005(_0x0039.fpsSmooth + 0.5), _0x0039.lockedAddr ~= nil
end

return _0x0001
