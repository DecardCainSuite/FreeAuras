-- Free Auras - Free UI layout (1.2.1): the class column of the installed pack goes to the place the Free UI layout
-- keeps for it ("FA:column": above the cast bar, under the character), so it no longer sits on the cast bar and the
-- swing timers. Only the one-column packs (the classes, the Rogue and Shaman columns); the Shaman storm keeps its own
-- place. 1.4.0: the Rogue pack (six auras) goes to its own place too ("FA:rogue"). The group's position is changed through ForeverAuras (out of combat).

local ADDON, ns = ...
local COLUMN_PACK = { warrior = true, paladin = true, hunter = true, mage = true, priest = true, warlock = true, druid = true,
                      roguecol = true, shamancol = true }

-- centre-relative offset of a layout entry's centre (pure)
function ns.EntryCentre(e, W, H)
    local ax = e.point:find("LEFT") and -W / 2 or (e.point:find("RIGHT") and W / 2 or 0)
    local ay = e.point:find("BOTTOM") and -H / 2 or (e.point:find("TOP") and H / 2 or 0)
    local cx = ax + (e.x or 0) + (e.point:find("LEFT") and e.w / 2 or (e.point:find("RIGHT") and -e.w / 2 or 0))
    local cy = ay + (e.y or 0) + (e.point:find("BOTTOM") and e.h / 2 or (e.point:find("TOP") and -e.h / 2 or 0))
    return math.floor(cx + 0.5), math.floor(cy + 0.5)
end

-- ------------------------------------------------------------ the place, remembered
-- 1.4.0: ForeverAuras keeps a group by its distance to the CENTRE of the screen, so the right number depends on the
-- height of the interface at that moment, and an import puts the group back at the pack's own place. The place is
-- therefore kept from the BOTTOM of the screen (FreeAurasDB.place[uid] = { x, dy, off, offx }: dy = bottom of the
-- screen to the group's centre, off/offx = the offsets last written) and checked again after each login, change of
-- scale or resolution, import and fight. A group the player has moved since is left alone.
local function Near(a, b, tol) return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 0.05) end

-- offset from the centre for a place counted from the bottom (pure); a group's offsets are in its own scale
function ns.OffsetFor(dy, H, scale) return (dy - H / 2) / (scale or 1) end

local function Scale(data)
    local s = tonumber(data.scale)
    return s and s > 0 and s or 1
end
local function OnScreen(data) return data.anchorFrameType == nil or data.anchorFrameType == "SCREEN" end

-- is the group drawn where its settings say? (nil = cannot tell)
local function DrawnRight(engine, data)
    local ok, right, seen = pcall(function()
        local r = engine.GetRegion and engine.GetRegion(data.id)
        if not (r and r.GetCenter) then return nil end
        local _, cy = r:GetCenter()
        local _, uy = UIParent:GetCenter()
        if not (cy and uy) then return nil end
        local s = r:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local off = cy * s - uy
        return Near(off, data.yOffset * Scale(data), 1.5), math.floor(off * 10 + 0.5) / 10
    end)
    if ok then return right, seen end
end

-- writes the offsets and has ForeverAuras draw the group again
local function Write(engine, data, rec)
    local s = Scale(data)
    data.selfPoint, data.anchorPoint = "CENTER", "CENTER"
    data.xOffset, data.yOffset = rec.x / s, ns.OffsetFor(rec.dy, UIParent:GetHeight(), s)
    rec.offx, rec.off = data.xOffset, data.yOffset
    if not pcall(engine.Add, data) then return false end
    if DrawnRight(engine, data) == false then
        pcall(function() engine.GetRegion(data.id):SetOffset(data.xOffset, data.yOffset) end)
    end
    return true
end

local function Remember(engine, data, x, dy)
    local rec = { x = x, dy = dy }
    local db = ns.GetDB and ns.GetDB()
    if db and data.uid then db.place = db.place or {}; db.place[data.uid] = rec end
    return Write(engine, data, rec)
end

-- all the auras of the group are there (an import adds them one after the other)
local function Whole(engine, data)
    for _, id in ipairs(data.controlledChildren or {}) do if not engine.GetData(id) then return false end end
    return true
end

-- the pack's own place, as imported
local function IsPackPlace(pack, data)
    local t = ns.DecodePack and ns.DecodePack(pack)
    local d = t and t.d
    return d ~= nil and Near(data.yOffset, d.yOffset or 0) and Near(data.xOffset, d.xOffset or 0)
end

local pending
function ns.CheckPlaces()
    local db = ns.GetDB and ns.GetDB()
    if not (db and type(db.place) == "table") then return end
    if InCombatLockdown and InCombatLockdown() then pending = true; return end
    pending = nil
    local engine = ns.Engine()
    if not (engine and engine.GetData and engine.Add) then return end
    for _, pack in ipairs(ns.packs or {}) do
        local rec = db.place[pack.uid]
        local d = rec and ns.Installed(pack)
        local data = d and d.id and engine.GetData(d.id)
        if data and Whole(engine, data) then
            local ours = Near(data.yOffset, rec.off) and Near(data.xOffset, rec.offx)
            if not OnScreen(data) or not (ours or IsPackPlace(pack, data)) then
                db.place[pack.uid] = nil   -- moved by the player: theirs from now on
            else
                local right, seen = DrawnRight(engine, data)
                if not ours or right == false or not Near(data.yOffset, ns.OffsetFor(rec.dy, UIParent:GetHeight(), Scale(data))) then
                    rec.fixed = string.format("%s had %s drawn %s height %s", date and date("%m-%d %H:%M:%S") or "", tostring(data.yOffset), tostring(seen), tostring(UIParent:GetHeight()))
                    Write(engine, data, rec)
                end
            end
        end
    end
end

-- after an import window was opened: the group goes to its place whenever the player clicks Import (five minutes)
local watch = 0
function ns.WatchImport()
    if not (C_Timer and C_Timer.After) then return end
    watch = watch + 1
    local mine, tries = watch, 0
    local function Look()
        tries = tries + 1
        if mine ~= watch then return end
        ns.CheckPlaces()
        if tries < 150 then C_Timer.After(2, Look) end
    end
    C_Timer.After(2, Look)
end

function ns.PlaceColumns(e)
    if not e or (InCombatLockdown and InCombatLockdown()) then return 0 end
    local engine = ns.Engine()
    if not (engine and engine.GetData and engine.Add) then return 0 end
    local x = ns.EntryCentre(e, UIParent:GetWidth(), UIParent:GetHeight())
    local n = 0
    for _, pack in ipairs(ns.packs or {}) do
        local d = COLUMN_PACK[pack.key] and ns.Installed(pack)
        local data = d and d.id and engine.GetData(d.id)
        if data and OnScreen(data) then
            -- 1.2.1: the column grows upward from the bottom of its aura: that bottom sits on the bottom of the place
            local kid = data.controlledChildren and data.controlledChildren[1] and engine.GetData(data.controlledChildren[1])
            local h = (kid and tonumber(kid.height)) or e.h
            if Remember(engine, data, x, (e.y or 0) + h / 2 * Scale(data)) then n = n + 1 end
        end
    end
    return n
end

-- 1.4.0: the Rogue pack: the group is moved so that the bottom of its lowest aura in use sits on the bottom of the
-- place. The Slice and Dice bolt is left out: it only shows with another display style, under the pack.
local BOLT = "FAuRogBlt01"
function ns.PlaceRogue(e)
    if not e or (InCombatLockdown and InCombatLockdown()) then return 0 end
    local engine = ns.Engine()
    if not (engine and engine.GetData and engine.Add) then return 0 end
    local pack
    for _, p in ipairs(ns.packs or {}) do if p.key == "rogue" then pack = p end end
    local d = pack and ns.Installed(pack)
    local data = d and d.id and engine.GetData(d.id)
    if not data or not OnScreen(data) then return 0 end
    local low
    for _, id in ipairs(data.controlledChildren or {}) do
        local kid = engine.GetData(id)
        if kid and kid.uid ~= BOLT then
            local b = (tonumber(kid.yOffset) or 0) - (tonumber(kid.height) or 0) / 2
            if not low or b < low then low = b end
        end
    end
    if not low then return 0 end
    local x = ns.EntryCentre(e, UIParent:GetWidth(), UIParent:GetHeight())
    return Remember(engine, data, x, (e.y or 0) - low * Scale(data)) and 1 or 0
end

-- PlaceColumns does nothing in a fight. A layout applied during one (login, reload, a layout change)
-- is placed again when the fight ends, so the columns never stay where they were.
local lastLayout
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("UI_SCALE_CHANGED")
f:RegisterEvent("DISPLAY_SIZE_CHANGED")
local due
local function CheckSoon(delay)
    if not (C_Timer and C_Timer.After) then ns.CheckPlaces(); return end
    C_Timer.After(delay, ns.CheckPlaces)
end
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if lastLayout then ns.PlaceColumns(lastLayout["FA:column"]); ns.PlaceRogue(lastLayout["FA:rogue"]); lastLayout = nil end
        if pending then ns.CheckPlaces() end
        return
    end
    if event ~= "PLAYER_LOGIN" then
        if not due then
            due = true
            if C_Timer and C_Timer.After then C_Timer.After(0.5, function() due = nil; ns.CheckPlaces() end) else due = nil; ns.CheckPlaces() end
        end
        return
    end
    CheckSoon(3); CheckSoon(10)   -- ForeverAuras draws its groups during the first seconds
    local LFL = LibStub and LibStub("LibFreeLayout-1.0", true)
    if LFL and LFL.RegisterApplier then
        LFL:RegisterApplier(ADDON, function(layout)
            lastLayout = InCombatLockdown and InCombatLockdown() and layout or nil
            ns.PlaceColumns(layout["FA:column"])
            ns.PlaceRogue(layout["FA:rogue"])
        end)
    end
end)
