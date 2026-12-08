-- Tests for the mod, outside the game: lua5.1 tests/run.lua (from the mod root).
-- Stubs only the game pieces the mod touches.
package.path = "scripts/?.lua;" .. package.path

local failures, count = 0, 0
local function test(name, fn)
    count = count + 1
    local ok, err = pcall(fn)
    if not ok then
        failures = failures + 1
        print("FAIL " .. name .. ": " .. tostring(err))
    end
end
local function eq(actual, expected, what)
    if actual ~= expected then
        error((what or "value") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
    end
end

-- World ----------------------------------------------------------------------

local world   -- every entity FindEntities can return
local pvp = false
local now = 0

TheNet = { GetPVPEnabled = function() return pvp end }
GetTime = function() return now end
TUNING = { SKILLS = { WORTOX = { SOUL_DAMAGE_MAX_SOULS = 100, SOUL_DAMAGE_SOULS_BONUS_MULT = 1.25 } } }
TheSim = {
    FindEntities = function(_, x, y, z, radius, must, cant)
        local found = {}
        for _, e in ipairs(world) do
            local ex, _, ez = e.Transform:GetWorldPosition()
            local ok = (ex - x) ^ 2 + (ez - z) ^ 2 <= radius * radius
            for _, t in ipairs(must or {}) do ok = ok and e:HasTag(t) end
            for _, t in ipairs(cant or {}) do ok = ok and not e:HasTag(t) end
            if ok then found[#found + 1] = e end
        end
        return found
    end,
}

local function entity(opts)
    local e = { tags = {}, components = {}, hits = {} }
    for _, t in ipairs(opts.tags or {}) do e.tags[t] = true end
    e.tags._combat = true
    local x, z = opts.x or 0, opts.z or 0
    e.Transform = { GetWorldPosition = function() return x, 0, z end }
    function e:HasTag(t) return self.tags[t] == true end
    function e:IsValid() return true end
    e.dead = opts.dead
    e.ally = opts.ally
    e.components.combat = {
        GetAttacked = function(_, attacker, damage, weapon, stimuli, spdamage)
            e.hits[#e.hits + 1] = { attacker = attacker, damage = damage, planar = spdamage and spdamage.planar }
        end,
    }
    world[#world + 1] = e
    return e
end

local function wortox(opts)
    local w = entity({ tags = { "player" } })
    w.components.combat.IsValidTarget = function(_, t) return not t.dead end
    w.components.combat.IsAlly = function(_, t) return t.ally == true end
    if opts and opts.vs_shadow then
        w.components.damagetypebonus = { GetBonus = function(_, t) return t:HasTag("shadow_aligned") and opts.vs_shadow or 1 end }
    end
    w.said = {}
    w.components.talker = { Say = function(_, line) w.said[#w.said + 1] = line end }
    return w
end

local function reset()
    world, pvp, now = {}, false, 0
    package.loaded["enhancedlunarswindle/burst"] = nil
end

-- Burst ----------------------------------------------------------------------

test("hits enemies in range with planar damage only", function()
    reset()
    local Burst = require("enhancedlunarswindle/burst")
    local w = wortox()
    local near = entity({ x = 2 })
    local edge = entity({ x = 3 })
    local far = entity({ x = 3.1 })
    eq(Burst.DoBurst(w, 51), 2, "hits")
    eq(#near.hits, 1, "near hits"); eq(near.hits[1].planar, 51, "planar"); eq(near.hits[1].damage, 0, "physical")
    eq(near.hits[1].attacker, w, "attacker")
    eq(#edge.hits, 1, "edge hits")
    eq(#far.hits, 0, "far hits")
    eq(#w.hits, 0, "wortox hits himself")
end)

test("skips what Shadow's splash skips, without PvP", function()
    reset()
    local Burst = require("enhancedlunarswindle/burst")
    local w = wortox()
    local skipped = {
        entity({ tags = { "player" } }), entity({ tags = { "wall" } }), entity({ tags = { "companion" } }),
        entity({ tags = { "decoy" } }), entity({ tags = { "INLIMBO" } }), entity({ tags = { "playerghost" } }),
        entity({ tags = { "notarget" } }), entity({ ally = true }), entity({ dead = true }),
    }
    eq(Burst.DoBurst(w, 51), 0, "hits")
    for i, e in ipairs(skipped) do eq(#e.hits, 0, "skipped #" .. i) end
end)

test("with PvP on, players and walls are hit", function()
    reset()
    pvp = true
    local Burst = require("enhancedlunarswindle/burst")
    local w = wortox()
    local player = entity({ tags = { "player" } })
    local wall = entity({ tags = { "wall" } })
    local companion = entity({ tags = { "companion" } })
    eq(Burst.DoBurst(w, 51), 2, "hits")
    eq(#player.hits, 1, "player"); eq(#wall.hits, 1, "wall"); eq(#companion.hits, 0, "companion")
end)

test("Lunar Swindler's bonus vs shadow aligned scales the burst", function()
    reset()
    local Burst = require("enhancedlunarswindle/burst")
    local w = wortox({ vs_shadow = 1.1 })
    local shadow = entity({ tags = { "shadow_aligned" } })
    local plain = entity({})
    Burst.DoBurst(w, 51)
    eq(string.format("%.2f", shadow.hits[1].planar), "56.10", "shadow aligned")
    eq(plain.hits[1].planar, 51, "plain")
end)

test("quips: 10% chance, then 60 s cooldown", function()
    reset()
    local Burst = require("enhancedlunarswindle/burst")
    local w = wortox()
    local lines = { "a", "b" }
    local real_random = math.random
    local rolls = {}
    math.random = function(n) local r = table.remove(rolls, 1); return n and r or r end
    rolls = { 0.1 }
    eq(Burst.TryQuip(w, lines), nil, "roll 0.1 is outside the 10%")
    rolls = { 0.09, 2 }
    eq(Burst.TryQuip(w, lines), "b", "roll 0.09 speaks")
    now = 59.9; rolls = { 0, 1 }
    eq(Burst.TryQuip(w, lines), nil, "inside the cooldown")
    now = 60; rolls = { 0, 1 }
    eq(Burst.TryQuip(w, lines), "a", "after the cooldown")
    math.random = real_random
    eq(#w.said, 2, "lines said")
end)

-- modmain ----------------------------------------------------------------------

-- Runs modmain.lua with `config` and `locale`; returns what it registered.
local function load_modmain(config, locale)
    reset()
    local reg = { prefabs = {}, gamepostinit = {} }
    reg.talk = { overtime = { "o" }, onharvest = { "h" }, lucy = { "l" } }
    local lunar_skill = { desc = "vanilla" }
    package.loaded["prefabs/skilltree_defs"] = { SKILLTREE_DEFS = { wortox = { wortox_allegiance_lunar = lunar_skill } } }
    local env = setmetatable({
        GetModConfigData = function(k) return config[k] end,
        AddPrefabPostInit = function(p, fn) reg.prefabs[p] = fn end,
        AddGamePostInit = function(fn) reg.gamepostinit[#reg.gamepostinit + 1] = fn end,
        GLOBAL = { LOC = { GetLocaleCode = function() return locale or "en" end }, TheWorld = { ismastersim = true }, STRINGS = { VOIDCLOTH_SCYTHE_TALK = reg.talk } },
    }, { __index = _G })
    local chunk = assert(loadfile("modmain.lua"))
    setfenv(chunk, env)
    chunk()
    for _, fn in ipairs(reg.gamepostinit) do fn() end
    reg.skill = lunar_skill
    return reg
end

local ON = { lunar_burst = true, lunar_burst_damage = 51, lunar_burst_quips = true }

-- An equipped Brightshade item worn by `owner`, set up by the mod's postinit.
local function brightshade(reg, prefab, owner)
    local item = { components = { inventoryitem = { owner = owner } }, listeners = {} }
    function item:ListenForEvent(ev, fn) self.listeners[ev] = fn end
    reg.prefabs[prefab](item)
    return item
end

-- A Shadow Reaper set up by the mod's postinit. Returns it, the splashes the
-- vanilla DoShadowAoE did, and the lists its SayRandomLine was called with.
local function scythe(reg)
    local splashes, said = {}, {}
    local inst = {
        DoShadowAoE = function(_, attacker, target) splashes[#splashes + 1] = target end,
        SayRandomLine = function(_, list, owner) said[#said + 1] = list end,
    }
    reg.prefabs.voidcloth_scythe(inst)
    return inst, splashes, said
end

test("Shadow Harvester splash: 10% chance, 60 s cooldown, one of five lines from Wortox or the scythe", function()
    local reg = load_modmain({ scythe_wortox_lines = true }, "pt")
    local pt = require("enhancedlunarswindle/strings").pt
    eq(reg.talk.wortox, pt.SCYTHE, "scythe list added in the client's language")
    local inst, splashes, said = scythe(reg)
    local w = wortox()
    local real_random = math.random
    local rolls = {}
    math.random = function(n) local r = table.remove(rolls, 1); return n and r or r end
    rolls = { 0.1 }
    inst:DoShadowAoE(w, "t1")
    eq(#said + #w.said, 0, "roll 0.1 stays quiet")
    rolls = { 0.09, 2 }
    inst:DoShadowAoE(w, "t2")
    eq(w.said[1], pt.SHADOW_QUIPS[2], "pick 2 of 5: Wortox's second line")
    now = 59.9; rolls = { 0, 1 }
    inst:DoShadowAoE(w, "t3")
    eq(#said + #w.said, 1, "inside the cooldown")
    now = 60; rolls = { 0.09, 4 }
    inst:DoShadowAoE(w, "t4")
    math.random = real_random
    eq(said[1], reg.talk.wortox, "pick 4 of 5: the scythe")
    eq(#w.said, 1, "Wortox spoke once")
    eq(#splashes, 4, "vanilla splash runs every time")
    eq(splashes[4], "t4", "target passed through")
end)

test("Shadow Reaper lines off: no new list, no hook", function()
    local reg = load_modmain({ scythe_wortox_lines = false })
    eq(reg.talk.wortox, nil, "list")
    eq(reg.prefabs.voidcloth_scythe, nil, "hook")
end)

test("every language has as many lines as English", function()
    local all = require("enhancedlunarswindle/strings")
    for code, s in pairs(all) do
        eq(#s.SCYTHE, #all.en.SCYTHE, code .. " scythe lines")
        eq(#s.QUIPS, #all.en.QUIPS, code .. " quips")
        eq(type(s.LUNAR_DESC), "string", code .. " description")
        eq(#s.SHADOW_QUIPS, #all.en.SHADOW_QUIPS, code .. " shadow quips")
    end
end)

test("a block on either Brightshade item fires the burst", function()
    for _, prefab in ipairs({ "armor_lunarplant", "lunarplanthat" }) do
        local reg = load_modmain({ lunar_burst = true, lunar_burst_damage = 68, lunar_burst_quips = false })
        local w = wortox()
        local enemy = entity({ x = 1 })
        local item = brightshade(reg, prefab, w)
        item.listeners.damageresisted(item, {})
        eq(#enemy.hits, 1, prefab .. " hits"); eq(enemy.hits[1].planar, 68, prefab .. " damage")
        eq(#w.said, 0, prefab .. " quips off")
    end
end)

test("Covetous Collector scales the burst with held souls, up to 1.25x at 100", function()
    local cases = {
        { skill = false, souls = 100, option = true, want = 51 },
        { skill = true, souls = 0, option = true, want = 51 },
        { skill = true, souls = 40, option = true, want = 51 * 1.1 },
        { skill = true, souls = 100, option = true, want = 63.75 },
        { skill = true, souls = 250, option = true, want = 63.75 },
        { skill = true, souls = 100, option = false, want = 51 },
    }
    for i, c in ipairs(cases) do
        local reg = load_modmain({ lunar_burst = true, lunar_burst_damage = 51, lunar_burst_quips = false, lunar_burst_souls = c.option })
        local w = wortox()
        w.soulcount = c.souls
        w.components.skilltreeupdater = { IsActivated = function(_, s) return c.skill and s == "wortox_souljar_3" end }
        local enemy = entity({ x = 1 })
        local item = brightshade(reg, "armor_lunarplant", w)
        item.listeners.damageresisted(item, {})
        eq(string.format("%.4f", enemy.hits[1].planar), string.format("%.4f", c.want), "case " .. i)
    end
end)

test("burst off: no Brightshade hooks, vanilla description; Shadow Harvester lines keep their own option", function()
    local reg = load_modmain({ lunar_burst = false, lunar_burst_damage = 51, lunar_burst_quips = true, scythe_wortox_lines = true })
    eq(reg.prefabs.armor_lunarplant, nil, "armor hook")
    eq(reg.prefabs.lunarplanthat, nil, "helm hook")
    eq(reg.skill.desc, "vanilla", "desc")
    assert(reg.prefabs.voidcloth_scythe ~= nil, "scythe lines still on")
    local off = load_modmain({ lunar_burst = false, lunar_burst_damage = 51, lunar_burst_quips = true, scythe_wortox_lines = false })
    eq(next(off.prefabs), nil, "both off: nothing registered")
end)

test("description adds the burst, in the client's language", function()
    local en = load_modmain(ON, "en")
    assert(en.skill.desc:find("burst out at close enemies", 1, true), en.skill.desc)
    local pt = load_modmain(ON, "pt")
    assert(pt.skill.desc:find("explodirão contra inimigos próximos", 1, true), pt.skill.desc)
    local fr = load_modmain(ON, "fr")
    eq(fr.skill.desc, en.skill.desc, "unknown locale falls back to English")
end)

test("no quip when the burst hits nothing", function()
    local reg = load_modmain(ON)
    local w = wortox()
    local item = brightshade(reg, "armor_lunarplant", w)
    local real_random = math.random
    math.random = function(n) return n and 1 or 0 end
    item.listeners.damageresisted(item, {})
    eq(#w.said, 0, "no targets")
    entity({ x = 1 })
    item.listeners.damageresisted(item, {})
    math.random = real_random
    eq(#w.said, 1, "one target")
end)

print(string.format("%d tests, %d failed", count, failures))
os.exit(failures == 0 and 0 or 1)
