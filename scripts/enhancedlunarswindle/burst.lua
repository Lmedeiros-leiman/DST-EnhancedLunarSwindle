-- The lunar burst: planar damage around Wortox when Lunar Swindler blocks a hit.
-- Runs on the server only. Uses the game globals TheSim, TheNet and GetTime.
local M = {}

M.RADIUS = 3
M.QUIP_CHANCE = 0.25
M.QUIP_COOLDOWN = 30 -- seconds

-- Same targets as Shadow Harvester's Shadow Reaper splash: no players or walls
-- unless PvP is on, and never ghosts, companions or decoys.
local MUST_TAGS = { "_combat" }
local CANT_TAGS_PVP = { "INLIMBO", "playerghost", "FX", "NOCLICK", "DECOR", "notarget", "companion", "decoy" }
local CANT_TAGS = { "INLIMBO", "playerghost", "FX", "NOCLICK", "DECOR", "notarget", "companion", "decoy", "player", "wall" }

-- Hits every valid target within RADIUS of owner for `damage` planar damage,
-- scaled by owner's damage type bonuses (Lunar Swindler's +10% vs shadow
-- aligned). Returns how many targets it hit.
function M.DoBurst(owner, damage)
    local combat = owner.components.combat
    if combat == nil then
        return 0
    end
    local bonus = owner.components.damagetypebonus
    local x, y, z = owner.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, M.RADIUS, MUST_TAGS, TheNet:GetPVPEnabled() and CANT_TAGS_PVP or CANT_TAGS)
    local hits = 0
    for _, ent in ipairs(ents) do
        if ent ~= owner
            and ent:IsValid()
            and ent.components.combat ~= nil
            and combat:IsValidTarget(ent)
            and not combat:IsAlly(ent) then
            local planar = damage * (bonus ~= nil and bonus:GetBonus(ent) or 1)
            ent.components.combat:GetAttacked(owner, 0, nil, nil, { planar = planar })
            hits = hits + 1
        end
    end
    return hits
end

-- Says one of `lines` QUIP_CHANCE of the time, at most once per QUIP_COOLDOWN.
-- Returns the line said, or nil.
function M.TryQuip(owner, lines)
    local now = GetTime()
    if owner.enhancedlunarswindle_quiptime ~= nil and now - owner.enhancedlunarswindle_quiptime < M.QUIP_COOLDOWN then
        return nil
    end
    if owner.components.talker == nil or math.random() >= M.QUIP_CHANCE then
        return nil
    end
    owner.enhancedlunarswindle_quiptime = now
    local line = lines[math.random(#lines)]
    owner.components.talker:Say(line)
    return line
end

return M
