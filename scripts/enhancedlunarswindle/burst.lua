-- The lunar burst: planar damage around Wortox when Lunar Swindler blocks a hit.
-- Runs on the server only. Uses the game globals TheSim, TheNet, GetTime and TUNING.
local M = {}

M.RADIUS = 3
M.QUIP_CHANCE = 0.1
M.QUIP_COOLDOWN = 60 -- seconds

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

-- `damage` scaled the way Covetous Collector scales Wortox's other soul damage
-- (Soul Pierce, Soul Decoy thorns and explosion in wortox.lua): with the skill,
-- up to SOUL_DAMAGE_SOULS_BONUS_MULT (1.25x) at SOUL_DAMAGE_MAX_SOULS (100)
-- held souls, counting the ones in Soul Jars (owner.soulcount).
function M.SoulScaledDamage(owner, damage)
    local skills = owner.components.skilltreeupdater
    if skills == nil or not skills:IsActivated("wortox_souljar_3") then
        return damage
    end
    local T = TUNING.SKILLS.WORTOX
    local percent = math.min(owner.soulcount or 0, T.SOUL_DAMAGE_MAX_SOULS) / T.SOUL_DAMAGE_MAX_SOULS
    return damage * (1 + (T.SOUL_DAMAGE_SOULS_BONUS_MULT - 1) * percent)
end

-- True QUIP_CHANCE of the time, at most once per QUIP_COOLDOWN for `owner`
-- (the cooldown starts when it returns true). Shared by Wortox's burst lines
-- and the Shadow Reaper's lines: he can't be lunar and shadow at once.
function M.QuipReady(owner)
    local now = GetTime()
    if owner.enhancedlunarswindle_quiptime ~= nil and now - owner.enhancedlunarswindle_quiptime < M.QUIP_COOLDOWN then
        return false
    end
    if math.random() >= M.QUIP_CHANCE then
        return false
    end
    owner.enhancedlunarswindle_quiptime = now
    return true
end

-- Has owner say one of `lines`. Returns the line said, or nil without a talker.
function M.SayLine(owner, lines)
    if owner.components.talker == nil then
        return nil
    end
    local line = lines[math.random(#lines)]
    owner.components.talker:Say(line)
    return line
end

-- Has owner say one of `lines` when QuipReady allows. Returns the line said, or nil.
function M.TryQuip(owner, lines)
    if owner.components.talker == nil or not M.QuipReady(owner) then
        return nil
    end
    return M.SayLine(owner, lines)
end

return M
