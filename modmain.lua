local Burst = require("enhancedlunarswindle/burst")
local AllStrings = require("enhancedlunarswindle/strings")

local BURST = GetModConfigData("lunar_burst")
local DAMAGE = GetModConfigData("lunar_burst_damage")
local QUIPS = GetModConfigData("lunar_burst_quips")
local SCYTHE_LINES = GetModConfigData("scythe_wortox_lines")
local SOUL_SCALING = GetModConfigData("lunar_burst_souls")

local Strings = AllStrings[GLOBAL.LOC.GetLocaleCode()] or AllStrings.en

-- Shadow Harvester spends a Soul Echo on each Shadow Reaper hit that splashes
-- (DoShadowAoE in voidcloth_scythe.lua). Then, with the same chance and
-- cooldown as the burst lines, one of five lines is said: Wortox's shadow
-- rhymes, or the scythe's own (it already talks to a shadow-aligned wielder in
-- vanilla). The scythe speaks through its SayRandomLine, which also pushes
-- back its next idle line by 30 s.
--
-- The scythe sends only a list number and a line number; each client looks
-- the text up in its own STRINGS.VOIDCLOTH_SCYTHE_TALK, numbered in pairs()
-- order when voidcloth_scythe_classified loads. So the new list is added on
-- the server and every client alike (the mod is required on clients, and they
-- get the server's options), before any prefab loads, and each language has
-- the same number of lines. The translation pass after mods load only replaces
-- values Klei's .po files know, so these stay in the client's language.
if SCYTHE_LINES then
    local talk = GLOBAL.STRINGS.VOIDCLOTH_SCYTHE_TALK
    talk.wortox = Strings.SCYTHE
    AddPrefabPostInit("voidcloth_scythe", function(inst)
        if not GLOBAL.TheWorld.ismastersim or inst.DoShadowAoE == nil then
            return
        end
        local DoShadowAoE = inst.DoShadowAoE
        inst.DoShadowAoE = function(inst, attacker, target)
            DoShadowAoE(inst, attacker, target)
            if attacker:IsValid() and Burst.QuipReady(attacker) then
                local pick = math.random(#Strings.SHADOW_QUIPS + #Strings.SCYTHE)
                if pick <= #Strings.SHADOW_QUIPS and attacker.components.talker ~= nil then
                    attacker.components.talker:Say(Strings.SHADOW_QUIPS[pick])
                else
                    inst:SayRandomLine(talk.wortox, attacker)
                end
            end
        end
    end)
end

if not BURST then
    return
end

-- Lunar Swindler blocks hits through the `resistance` component Klei puts on
-- these two items (CUSTOM_FUNCTIONS.wortox.SetupLunarResists), which pushes
-- "damageresisted" on the item after each block.
--
-- That block also stops non-combat damage: quake and lunar hail debris,
-- cave-ins, traps and falling rock trees (LunarResists in skilltree_wortox.lua).
-- The burst fires on those too, on purpose: it costs the same Soul Echo, and
-- filtering would mean keeping a copy of Klei's resist list.
local function OnResisted(item)
    local owner = item.components.inventoryitem ~= nil and item.components.inventoryitem.owner or nil
    if owner == nil or not owner:IsValid() then
        return
    end
    local damage = SOUL_SCALING and Burst.SoulScaledDamage(owner, DAMAGE) or DAMAGE
    if Burst.DoBurst(owner, damage) > 0 and QUIPS then
        Burst.TryQuip(owner, Strings.QUIPS)
    end
end

for _, prefab in ipairs({ "armor_lunarplant", "lunarplanthat" }) do
    AddPrefabPostInit(prefab, function(inst)
        if GLOBAL.TheWorld.ismastersim then
            inst:ListenForEvent("damageresisted", OnResisted)
        end
    end)
end

-- The skill tree reads `desc` from the skill definitions when it shows a skill.
-- Patch the definition once the game has finished starting, never earlier:
-- - The game translates STRINGS after mods load, so a new value under the
--   vanilla key would be replaced by the translated vanilla text.
-- - Requiring skilltree_defs (or anything that requires it, such as the
--   skilltreebuilder widget) from modmain would build every character's tree
--   before that translation and leave all of them untranslated.
local lunar_desc = Strings.LUNAR_DESC
AddGamePostInit(function()
    local defs = require("prefabs/skilltree_defs").SKILLTREE_DEFS
    local skill = defs.wortox ~= nil and defs.wortox.wortox_allegiance_lunar or nil
    if skill ~= nil then
        skill.desc = lunar_desc
    end
end)
