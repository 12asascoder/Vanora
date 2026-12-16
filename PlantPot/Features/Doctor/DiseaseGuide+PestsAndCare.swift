import Foundation

/// Pests and care problems; diseases live in `DiseaseGuide.swift`.
extension DiseaseGuide {
    static let pests: [DiseaseGuide] = [
        DiseaseGuide("Spider mites", aka: ["two spotted spider mite", "webbing", "spider mite"],
            cause: "mites (Tetranychus)",
                     sign: "Fine pale speckling on leaves, dull or bronzed foliage and fine webbing.", [
            Step(1, "Rinse the plant", "Shower leaves, especially the undersides, to knock mites off."),
            Step(1, "Isolate it", "Mites walk and drift to neighbouring plants."),
            Step(2, "Spray insecticidal soap or neem", "Coat leaf undersides thoroughly."),
            Step(5, "Repeat", "Spray again every 5 days for three rounds to catch newly hatched mites."),
            Step(7, "Raise humidity", "Mites love dry air; group plants or use a pebble tray."),
            Step(14, "Tap test", "Tap a leaf over white paper; moving specks mean another round.")
        ]),
        DiseaseGuide("Aphids", aka: ["curling", "curled leaves", "sticky leaves", "greenfly"],
            cause: "sap-sucking insects",
                     sign: "Clusters of small green, black or white insects on new shoots; curled, sticky leaves.", [
            Step(1, "Blast them off", "Spray a strong jet of water on shoots and leaf undersides."),
            Step(2, "Spray insecticidal soap", "Direct contact is needed; spray the clusters."),
            Step(4, "Pinch off heavy clusters", "Remove badly infested tips."),
            Step(6, "Repeat the soap spray", "Aphids breed fast; a second round catches the next generation."),
            Step(10, "Ease off nitrogen", "Soft, lush growth attracts them.")
        ]),
        DiseaseGuide("Mealybugs", aka: ["mealybug", "white cotton", "cottony"], cause: "sap-sucking insects",
                     sign: "White cottony clumps in leaf joints and under leaves; sticky residue.", [
            Step(1, "Isolate the plant", "Mealybugs crawl to nearby plants."),
            Step(1, "Dab them with alcohol", "Use a cotton bud dipped in 70% rubbing alcohol on every clump."),
            Step(2, "Spray neem or insecticidal soap", "Cover joints, stems and leaf undersides."),
            Step(7, "Repeat weekly", "Check and treat weekly for a month; eggs hatch in waves."),
            Step(14, "Check the roots", "Root mealybugs look like white dust on roots; repot in fresh mix if present.")
        ]),
        DiseaseGuide("Scale insects", aka: ["scale", "brown bumps"], cause: "armoured or soft scale insects",
                     sign: "Small brown or tan bumps stuck to stems and leaf veins; sticky leaves.", [
            Step(1, "Scrape them off", "Use a fingernail or soft toothbrush dipped in soapy water."),
            Step(2, "Wipe with alcohol", "Wipe stems and veins with 70% alcohol on a cloth."),
            Step(3, "Spray horticultural oil", "Oil smothers young crawlers; test on one leaf first."),
            Step(10, "Repeat", "Treat every 10 days for at least three rounds.")
        ]),
        DiseaseGuide("Whiteflies", aka: ["whitefly", "tiny white flies"], cause: "sap-sucking insects",
                     sign: "Tiny white insects that fly up when the plant is touched; yellowing, sticky leaves.", [
            Step(1, "Hang yellow sticky traps", "Place them just above the plant."),
            Step(1, "Vacuum or rinse", "Gently vacuum adults or rinse leaf undersides."),
            Step(2, "Spray insecticidal soap or neem", "Focus on leaf undersides, where eggs and nymphs sit."),
            Step(5, "Repeat every 5 days", "Three rounds break the life cycle."),
            Step(14, "Check new plants", "Inspect new plants before bringing them home.")
        ]),
        DiseaseGuide("Thrips", aka: ["thrip", "silver streaks"], cause: "tiny rasping insects",
                     sign: "Silvery streaks and black specks on leaves; distorted flowers.", [
            Step(1, "Shower the plant", "Rinse leaves and flowers well."),
            Step(1, "Remove damaged flowers", "Thrips hide inside blooms."),
            Step(2, "Blue sticky traps", "Thrips are drawn to blue."),
            Step(3, "Spray spinosad or neem", "Repeat every 5–7 days for three rounds."),
            Step(14, "Top-dress the soil", "Thrips pupate in soil; replace the top 2 cm of mix.")
        ]),
        DiseaseGuide("Fungus gnats", aka: ["gnats", "small flies in soil"], cause: "larvae in constantly wet soil",
                     sign: "Small black flies around the pot; larvae feed on roots in wet soil.", [
            Step(1, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            Step(1, "Yellow sticky traps", "Push one into the soil to catch adults."),
            Step(3, "Water from below", "Bottom-watering keeps the surface dry."),
            Step(5, "Treat the larvae", "Water with a BTI (mosquito bits) soak or a 1:4 hydrogen peroxide solution."),
            Step(14, "Cover the soil", "A layer of sand or grit stops adults laying eggs.")
        ]),
        DiseaseGuide("Caterpillars", aka: ["holes", "chewed", "bitten", "eaten leaves"],
            cause: "moth and butterfly larvae",
                     sign: "Holes and ragged edges on leaves, droppings on leaves below.", [
            Step(1, "Hand-pick them", "Check leaf undersides at dusk and remove caterpillars and egg clusters."),
            Step(2, "Spray Bt if many", "Bacillus thuringiensis only affects caterpillars."),
            Step(4, "Check again", "Look under leaves for new eggs."),
            Step(7, "Net the plant", "Fine mesh keeps moths from laying eggs.")
        ]),
        DiseaseGuide("Leaf miners", aka: ["leafminer", "squiggly lines", "tunnels"],
            cause: "fly larvae tunnelling inside leaves",
                     sign: "Winding pale trails or blotches inside the leaf.", [
            Step(1, "Remove mined leaves", "Pick and bin leaves with tunnels; larvae are inside."),
            Step(2, "Squash visible larvae", "On lightly mined leaves, pinch the end of the trail."),
            Step(3, "Yellow sticky traps", "Catch the adult flies."),
            Step(7, "Spray neem", "Neem slows new larvae; repeat weekly.")
        ]),
        DiseaseGuide("Sooty mold", aka: ["sooty mould", "black coating"], cause: "fungus growing on insect honeydew",
                     sign: "Black, soot-like film on leaves that wipes off.", [
            Step(1, "Find the insect", "Sooty mold grows on honeydew from aphids, scale, mealybugs or whiteflies."),
            Step(1, "Wipe the leaves", "Clean with a soft cloth and mild soapy water."),
            Step(2, "Treat the insects", "Follow the steps for the pest you find."),
            Step(10, "Check for fresh stickiness", "No new stickiness means the problem is solved.")
        ])
    ]

    static let careProblems: [DiseaseGuide] = [
        DiseaseGuide("Overwatering stress", aka: ["overwatering", "yellow leaves", "yellowing", "waterlogged"],
            cause: "too much water, too little air at the roots",
                     sign: "Soft yellow lower leaves, damp soil that never dries, sometimes drooping.", [
            Step(1, "Stop watering", "Let the top half of the soil dry out completely."),
            Step(1, "Check drainage", "Empty saucers and make sure the pot has holes."),
            Step(3, "Feel the roots", "If the stem base is soft or smells sour, follow the root rot steps."),
            Step(7, "Water by checking first", "Only water when a finger pushed 3 cm in comes out dry."),
            Step(14, "Remove old yellow leaves", "They will not turn green again; new growth should be healthy.")
        ]),
        DiseaseGuide("Underwatering stress", aka: ["underwatering", "wilting", "wilt", "droop", "limp", "dry soil",
            "crispy"], cause: "too little water",
                     sign: "Limp or crispy leaves, dry soil pulling away from the pot edge.", [
            Step(1, "Soak the pot", "Stand it in water for 20–30 minutes until the soil is evenly wet, then drain."),
            Step(2, "Trim crispy tips", "Cut dead tips with clean scissors."),
            Step(3, "Set a watering rhythm", "Check soil every 3–4 days; water when the top 2–3 cm are dry."),
            Step(7, "Consider a bigger pot", "Roots circling the pot dry it fast; repot one size up.")
        ]),
        DiseaseGuide("Sunburn", aka: ["sunscald", "scorched", "bleached", "burnt leaves"], cause: "sudden strong sun",
                     sign: "Pale, bleached or brown crispy patches on the side facing the sun.", [
            Step(1, "Move it out of direct sun", "Give it bright, indirect light."),
            Step(2, "Leave damaged leaves for now", "They still feed the plant; trim only fully dead parts."),
            Step(7, "Re-introduce sun slowly", "Increase direct sun by an hour every few days."),
            Step(14, "Water consistently", "Heat-stressed plants need steady moisture.")
        ]),
        DiseaseGuide("Nutrient deficiency", aka: ["chlorosis", "pale leaves", "pale new leaves"],
            cause: "missing nutrients or wrong soil pH",
                     sign: "Pale or yellow leaves with green veins, or overall pale, slow growth.", [
            Step(1, "Check where the yellow is",
                "Old leaves yellow: nitrogen. New leaves yellow with green veins: iron or magnesium."),
            Step(2, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            Step(3, "Feed at half strength", "Use a balanced feed with micronutrients."),
            Step(14, "Repot if old", "Mix older than a year is spent; repot in fresh mix.")
        ]),
        DiseaseGuide("Cold damage", aka: ["frost", "cold", "chilled"], cause: "temperatures below the plant's range",
                     sign: "Dark, water-soaked or blackened leaves after a cold night.", [
            Step(1, "Move it somewhere warm", "Away from cold windows, doors and air-conditioning."),
            Step(2, "Don't prune yet", "Damaged leaves protect the inner growth for now."),
            Step(7, "Trim dead tissue", "Once new growth starts, cut back the dead parts.")
        ]),
        DiseaseGuide("Healthy", cause: "no problem found",
                     sign: "Leaves look vibrant with no active signs of pests or disease.", [
            Step(1, "Keep the usual care", "Water when the top soil is dry and keep the plant in its usual light."),
            Step(7, "Wipe the leaves", "Dust-free leaves catch more light."),
            Step(14, "Do a quick check", "Look under the leaves every couple of weeks to catch pests early.")
        ])
    ]
}
