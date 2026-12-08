name = "Enhanced Lunar Swindle"
description = "Wortox's Lunar Swindler affinity releases a lunar burst whenever it blocks a hit, dealing planar damage to nearby enemies. Shadow Harvester's AOE now has a Lunar counterpart."
author = "Lmedeiros-leiman"
version = "0.1.0"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false

icon_atlas = "modicon.xml"
icon = "modicon.tex"

-- Clients need it for the skill tree description.
all_clients_require_mod = true
client_only_mod = false

server_filter_tags = { "wortox", "balance" }

local function toggle(name, label, hover)
    return {
        name = name,
        label = label,
        hover = hover,
        options = {
            { description = "On", data = true },
            { description = "Off", data = false },
        },
        default = true,
    }
end

configuration_options = {
    toggle("lunar_burst", "Lunar burst", "Blocking a hit with Lunar Swindler deals planar damage around Wortox."),
    {
        name = "lunar_burst_damage",
        label = "Lunar burst damage",
        hover = "Planar damage to each enemy within range 3.",
        options = {
            { description = "34", data = 34, hover = "1x a base attack" },
            { description = "51", data = 51, hover = "1.5x a base attack, like Soul Decoy III" },
            { description = "68", data = 68, hover = "2x a base attack" },
        },
        default = 51,
    },
    toggle("lunar_burst_souls", "Burst grows with souls", "With Covetous Collector, the burst grows with held souls like Wortox's other soul damage: up to 1.25x at 100 souls."),
    toggle("lunar_burst_quips", "Lunar burst lines", "Wortox sometimes rhymes when the burst hits."),
    toggle("scythe_wortox_lines", "Shadow Harvester lines", "When Shadow Harvester spends a Soul Echo, Wortox or the Shadow Reaper sometimes says a line."),
}
