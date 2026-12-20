import Foundation

extension DiseaseGuide {
    static let morePests: [DiseaseGuide] = [
        DiseaseGuide("Slugs and snails", aka: ["slug", "snail", "slime trail", "slime trails", "ragged holes"],
                     cause: "feeding mollusks active at night and in damp weather",
                     sign: "Large ragged holes in soft leaves, shiny slime trails and seedlings eaten overnight.", [
            Step(1, "Hand-pick them", "Go out after dark with a torch and remove them from leaves and pots."),
            Step(2, "Clear hiding places", "Lift pots, boards and debris where they shelter by day."),
            Step(3, "Set a beer trap", "Sink a cup of beer to the rim near the plants and empty it daily."),
            Step(7, "Water in the morning", "Dry soil by evening gives them less to travel over."),
            Step(14, "Check again", "Look at leaf edges and the pot rim after rain.")
        ]),
        DiseaseGuide("Vine weevils", aka: ["vine weevil", "notched leaf edges", "c shaped grubs", "root grubs"],
                     cause: "beetle adults and soil grubs",
                     sign: "Neat notches around leaf edges and plants that wilt because grubs eat the roots.", [
            Step(1, "Unpot and inspect", "Look for plump white C-shaped grubs among the roots."),
            Step(1, "Remove the grubs", "Pick them out and wash the roots in lukewarm water."),
            Step(2, "Repot in fresh mix", "Use a clean pot and fresh mix; never reuse the old soil."),
            Step(7, "Hand-pick them", "Check at dusk for adult beetles on leaves and remove them."),
            Step(14, "Check again", "Look for new notches on leaf edges.")
        ]),
        DiseaseGuide("Root-knot nematodes", aka: ["nematode", "nematodes", "root knots", "knotted roots"],
                     cause: "microscopic soil worms",
                     sign: "Swollen knots on roots, stunted yellow plants that wilt in the heat.", [
            Step(1, "Unpot and inspect", "Knotted, swollen roots confirm it; healthy roots are smooth."),
            Step(1, "Remove the plant", "There is no cure; pull it with its roots and bin it."),
            Step(2, "Do not reuse the soil", "Throw away the potting mix and wash the pot with bleach solution."),
            Step(14, "Rotate next season", "Plant a different family in that bed for two years.")
        ]),
        DiseaseGuide("Lace bugs", aka: ["lace bug", "bleached stippling", "tar spots underneath"],
                     cause: "sap-sucking insects on leaf undersides",
                     sign: "Pale stippled leaves on top with dark, tar-like droppings underneath.", [
            Step(1, "Rinse the plant", "Shower leaves, especially the undersides, to knock them off."),
            Step(2, "Spray insecticidal soap", "Coat leaf undersides thoroughly."),
            Step(5, "Repeat the soap spray", "A second round catches the next generation."),
            Step(14, "Check again", "Look under leaves for new droppings.")
        ]),
        DiseaseGuide("Leafhoppers", aka: ["leafhopper", "hopper burn", "jumping insects"],
                     cause: "small jumping sap-feeding insects",
                     sign: "Pale speckled leaves with curled edges and tiny insects that jump when disturbed.", [
            Step(1, "Blast them off", "Spray a strong jet of water on shoots and leaf undersides."),
            Step(2, "Hang yellow sticky traps", "Catch the adults that hop off."),
            Step(3, "Spray insecticidal soap", "Direct contact is needed; spray the clusters."),
            Step(7, "Repeat the soap spray", "A second round catches the next generation.")
        ]),
        DiseaseGuide("Cutworms", aka: ["cutworm", "seedlings cut at base", "cut stems at soil"],
                     cause: "moth caterpillars that feed at night",
                     sign: "Young plants chopped off at soil level overnight, with curled grey grubs in the soil.", [
            Step(1, "Hand-pick them", "Dig lightly around the stem base after dark and remove the grubs."),
            Step(2, "Protect the stem", "Put a collar of card or a cut cup around each seedling stem."),
            Step(3, "Spray Bt if many", "Bacillus thuringiensis only affects caterpillars."),
            Step(7, "Check again", "Look at the soil near each plant in the morning.")
        ]),
        DiseaseGuide("Sawfly larvae", aka: ["sawfly", "sawflies", "false caterpillars", "skeletonised leaves"],
                     cause: "caterpillar-like larvae of sawflies",
                     sign: "Leaves stripped to the veins by groups of green larvae that curl their tails.", [
            Step(1, "Hand-pick them", "Check leaf undersides and remove clusters into soapy water."),
            Step(2, "Spray neem", "Neem slows new larvae; repeat weekly."),
            Step(7, "Check again", "Look under leaves for new egg rows."),
            Step(14, "Net the plant", "Fine mesh keeps adults from laying eggs.")
        ]),
        DiseaseGuide("Broad mites", aka: ["broad mite", "cyclamen mites", "twisted new growth", "hardened leaves"],
                     cause: "microscopic mites in new growth",
                     sign: "Twisted, hard, bronzed new leaves and distorted buds that never open.", [
            Step(1, "Isolate it", "Mites drift to neighbouring plants; move it away."),
            Step(1, "Remove distorted growth", "Cut off twisted shoots and bag them."),
            Step(2, "Spray insecticidal soap or neem", "Coat growing tips thoroughly."),
            Step(7, "Repeat every 5 days", "Three rounds break the life cycle."),
            Step(14, "Compare new leaves", "If new growth stays clean, the problem is under control.")
        ])
    ]
}
