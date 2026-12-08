local Burst = require("enhancedlunarswindle/burst")
local AllStrings = require("enhancedlunarswindle/strings")

local BURST = GetModConfigData("lunar_burst")
local DAMAGE = GetModConfigData("lunar_burst_damage")
local QUIPS = GetModConfigData("lunar_burst_quips")
local SCYTHE_LINES = GetModConfigData("scythe_wortox_lines")

local Strings = AllStrings[GLOBAL.LOC.GetLocaleCode()] or AllStrings.en

-- The Shadow Reaper talks to whoever wields it while shadow aligned: an
-- "overtime" line every 30 s, and for Woodie a Lucy line 30% of the time
-- (voidcloth_scythe.lua). This gives Wortox his own set the same way.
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
        if not GLOBAL.TheWorld.ismastersim or inst.SayRandomLine == nil then
            return
        end
        local SayRandomLine = inst.SayRandomLine
        inst.SayRandomLine = function(inst, str_list, owner)
            if str_list == talk.overtime and owner ~= nil and owner.prefab == "wortox" and math.random() < 0.3 then
                str_list = talk.wortox
            end
            return SayRandomLine(inst, str_list, owner)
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
    if Burst.DoBurst(owner, DAMAGE) > 0 and QUIPS then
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
local lunar_desc = string.format(Strings.LUNAR_DESC, DAMAGE)
AddGamePostInit(function()
    local defs = require("prefabs/skilltree_defs").SKILLTREE_DEFS
    local skill = defs.wortox ~= nil and defs.wortox.wortox_allegiance_lunar or nil
    if skill ~= nil then
        skill.desc = lunar_desc
    end
end)
