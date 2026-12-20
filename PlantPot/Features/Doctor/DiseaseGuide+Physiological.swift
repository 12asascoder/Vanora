import Foundation

extension DiseaseGuide {
    static let physiological: [DiseaseGuide] = [
        DiseaseGuide("Algae and moss on soil", aka: ["green slime on soil", "algae", "moss on soil", "green crust"],
                     cause: "constantly damp, poorly lit soil surface",
                     sign: "Green slime or moss on the soil surface and the pot sides.", [
            Step(1, "Scrape it off", "Remove the green layer and about 1 cm of soil."),
            Step(2, "Top-dress the soil", "Add fresh, dry mix or a layer of grit."),
            Step(3, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            Step(14, "Move it to more light", "Brighter, airier spots dry the surface faster.")
        ]),
        DiseaseGuide("White mould on soil", aka: ["white fuzz on soil", "mould on soil", "mold on soil", "soil mould"],
                     cause: "harmless decay fungi in damp, still conditions",
                     sign: "White fluffy patches on the soil surface, often with a musty smell.", [
            Step(1, "Scrape it off", "Remove the mould and about 2 cm of soil and bin it."),
            Step(2, "Improve air flow", "Open a window or run a fan on low nearby."),
            Step(3, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            Step(7, "Top-dress the soil", "Add fresh, dry mix to the top.")
        ]),
        DiseaseGuide("Poor drainage", aka: ["waterlogged pot", "soggy soil", "pot with no holes", "heavy soil"],
                     cause: "heavy soil or a pot without drainage holes",
                     sign: "Water pools on top, soil stays wet for days and the pot feels heavy.", [
            Step(1, "Check drainage", "Empty saucers and make sure the pot has holes."),
            Step(2, "Unpot and inspect", "Look for brown, mushy roots before you repot."),
            Step(3, "Repot in fresh, dry mix", "Add perlite or grit so water drains freely."),
            Step(7, "Water by checking first", "Only water when a finger pushed 3 cm in comes out dry.")
        ]),
        DiseaseGuide("Compacted soil", aka: ["hard soil", "water runs off", "soil shrunk from pot"],
                     cause: "old mix that has packed down and shrunk",
                     sign: "Water runs straight down the side or beads on top without soaking in.", [
            Step(1, "Soak the pot", "Stand it in water for 20–30 minutes until the soil is evenly wet, then drain."),
            Step(2, "Loosen the surface", "Gently break the crust with a fork."),
            Step(7, "Repot if old", "Mix older than a year is spent; repot in fresh mix."),
            Step(14, "Water by checking first", "Check the soil with a finger before every watering.")
        ]),
        DiseaseGuide("Wrong soil pH", aka: ["soil ph", "alkaline soil", "acidic soil", "lime induced"],
                     cause: "soil too acidic or too alkaline for the plant",
                     sign: "Pale new leaves with green veins and poor growth even though you feed and water well.", [
            Step(1, "Check the plant’s needs", "Find out whether it prefers acid, neutral or alkaline soil."),
            Step(2, "Test the soil", "Use a cheap pH kit on a water and soil mix."),
            Step(3, "Repot in fresh, dry mix", "Use a mix made for the plant, such as ericaceous for acid lovers."),
            Step(14, "Use better water", "Use rainwater if your tap water is hard.")
        ]),
        DiseaseGuide("Pot too big", aka: ["oversized pot", "too large pot", "slow growth in big pot"],
                     cause: "too much soil holding water the roots cannot use",
                     sign: "Slow growth, yellow leaves and soil that stays wet long after watering.", [
            Step(1, "Unpot and inspect", "Check for brown, mushy roots in the wet soil."),
            Step(2, "Repot in fresh, dry mix", "Use a pot only 2–3 cm wider than the root ball."),
            Step(3, "Hold off watering", "Wait until the top few centimetres are dry before the first watering."),
            Step(14, "Check for new roots", "New growth means it is settling in.")
        ]),
        DiseaseGuide("Draught damage", aka: ["cold draught", "draft damage", "air conditioning damage"],
                     cause: "blasts of hot or cold air from vents, doors or windows",
                     sign: "Leaves on one side curl, brown or drop, near a door, vent or radiator.", [
            Step(1, "Move it somewhere warm", "Away from cold windows, doors and air-conditioning."),
            Step(2, "Keep it away from heat", "Keep it away from radiators, vents and heaters."),
            Step(3, "Leave damaged leaves for now", "They still feed the plant; trim only fully dead parts."),
            Step(14, "Check new growth", "New leaves should come in clean.")
        ]),
        DiseaseGuide("Flower bud drop", aka: ["bud drop", "buds falling", "buds not opening", "blasting buds"],
                     cause: "a sudden change in light, water or temperature",
                     sign: "Flower buds shrivel, turn brown or fall before opening.", [
            Step(1, "Keep the usual care", "Stop moving the plant; steady conditions protect new buds."),
            Step(2, "Water consistently", "Keep the soil lightly and evenly moist."),
            Step(3, "Move it somewhere warm", "Away from cold windows and heaters."),
            Step(14, "Watch new flowers", "New buds should open if conditions stay steady.")
        ]),
        DiseaseGuide("Fruit cracking", aka: ["cracked fruit", "split fruit", "splitting tomatoes"],
                     cause: "sudden heavy watering after a dry spell",
                     sign: "Skin splits in rings or lines around the stem end as fruit swells.", [
            Step(1, "Pick split fruit", "Harvest cracked fruit and use it quickly before it rots."),
            Step(2, "Water consistently", "Keep the soil evenly moist; avoid dry spells then floods."),
            Step(3, "Mulch the soil", "Mulch keeps moisture steady."),
            Step(14, "Check new fruit", "New fruit should stay smooth.")
        ]),
        DiseaseGuide("Fruit sunscald", aka: ["sunscald fruit", "white patch on fruit", "leathery fruit patch"],
                     cause: "fruit exposed to hot sun after leaves are lost",
                     sign: "Pale, papery or leathery patches on the side of fruit facing the sun.", [
            Step(1, "Shade the fruit", "Use shade cloth or leave leaves over exposed fruit."),
            Step(2, "Pick damaged fruit", "Harvest affected fruit and use the good parts."),
            Step(3, "Protect the leaves", "Keep foliage healthy so it shades the fruit."),
            Step(14, "Check new fruit", "New fruit should stay clean once shaded.")
        ]),
        DiseaseGuide("Bolting", aka: ["bolted", "going to seed", "flowering early", "premature flowering"],
                     cause: "heat or stress pushing the plant to flower and seed",
                     sign: "A tall flower stalk shoots up and leaves turn bitter or tough.", [
            Step(1, "Harvest now", "Pick the leaves at once; they only get tougher."),
            Step(2, "Cut the flower stalk", "Pinch it out to buy time if the plant is still young."),
            Step(3, "Shade midday sun", "Give lettuce and leafy herbs afternoon shade."),
            Step(14, "Plant again", "Sow a fresh batch in cooler weather or partial shade.")
        ]),
        DiseaseGuide("Loss of variegation", aka: ["variegation loss", "reverting to green", "losing white patterns"],
                     cause: "low light or a shoot reverting to plain green",
                     sign: "White or cream leaf patterns fade, and new leaves come in plain green.", [
            Step(1, "Move it to more light", "Put it near a bright window with indirect light."),
            Step(2, "Cut out plain green shoots", "Trim fully green stems back to a variegated node."),
            Step(7, "Turn it weekly", "A quarter turn keeps light even."),
            Step(14, "Check new growth", "New leaves should show the pattern again.")
        ]),
        DiseaseGuide("Dust on leaves", aka: ["dusty leaves", "dull leaves", "dirty leaves"],
                     cause: "dust blocking light on leaf surfaces",
                     sign: "Dull, grey-looking leaves with a visible film of dust.", [
            Step(1, "Wipe the leaves", "Clean with a soft cloth and mild soapy water."),
            Step(2, "Shower the plant", "Rinse the leaves with lukewarm water and let it drain."),
            Step(14, "Do a quick check", "Look under the leaves for pests while you clean.")
        ])
    ]
}
