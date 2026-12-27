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

function ns.PlaceColumns(e)
    if not e or (InCombatLockdown and InCombatLockdown()) then return 0 end
    local engine = ns.Engine()
    if not (engine and engine.GetData and engine.Add) then return 0 end
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    local x = ns.EntryCentre(e, W, H)
    local n = 0
    for _, pack in ipairs(ns.packs or {}) do
        local d = COLUMN_PACK[pack.key] and ns.Installed(pack)
        local data = d and d.id and engine.GetData(d.id)
        if data and (data.anchorFrameType == nil or data.anchorFrameType == "SCREEN") then
            -- 1.2.1: the column grows upward from the bottom of its aura: that bottom sits on the bottom of the place
            local kid = data.controlledChildren and data.controlledChildren[1] and engine.GetData(data.controlledChildren[1])
            local h = (kid and tonumber(kid.height)) or e.h
            local y = math.floor(-H / 2 + (e.y or 0) + h / 2 + 0.5)
            data.selfPoint, data.anchorPoint, data.xOffset, data.yOffset = "CENTER", "CENTER", x, y
            if pcall(engine.Add, data) then n = n + 1 end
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
    if not data or not (data.anchorFrameType == nil or data.anchorFrameType == "SCREEN") then return 0 end
    local low
    for _, id in ipairs(data.controlledChildren or {}) do
        local kid = engine.GetData(id)
        if kid and kid.uid ~= BOLT then
            local b = (tonumber(kid.yOffset) or 0) - (tonumber(kid.height) or 0) / 2
            if not low or b < low then low = b end
        end
    end
    if not low then return 0 end
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    data.selfPoint, data.anchorPoint = "CENTER", "CENTER"
    data.xOffset, data.yOffset = ns.EntryCentre(e, W, H), -H / 2 + (e.y or 0) - low
    return pcall(engine.Add, data) and 1 or 0
end

-- PlaceColumns does nothing in a fight. A layout applied during one (login, reload, a layout change)
-- is placed again when the fight ends, so the columns never stay where they were.
local lastLayout
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if lastLayout then ns.PlaceColumns(lastLayout["FA:column"]); ns.PlaceRogue(lastLayout["FA:rogue"]) end
        return
    end
    local LFL = LibStub and LibStub("LibFreeLayout-1.0", true)
    if LFL and LFL.RegisterApplier then
        LFL:RegisterApplier(ADDON, function(layout)
            lastLayout = layout
            ns.PlaceColumns(layout["FA:column"])
            ns.PlaceRogue(layout["FA:rogue"])
        end)
    end
end)
