import Foundation

extension DiseaseGuide {
    static let nutrientProblems: [DiseaseGuide] = [
        DiseaseGuide("Nitrogen deficiency", aka: ["nitrogen deficiency", "lower leaves yellow", "old leaves yellow"],
                     cause: "not enough nitrogen in the soil",
                     sign: "Older, lower leaves turn evenly pale yellow and growth is slow and weak.", [
            Step(1, "Check where the yellow is", "Old leaves yellow all over points to nitrogen."),
            Step(2, "Feed at half strength", "Use a balanced feed at half the label strength."),
            Step(7, "Water consistently", "Steady moisture helps roots take the feed up."),
            Step(14, "Check new growth", "New leaves should come through a healthy green.")
        ]),
        DiseaseGuide("Magnesium deficiency", aka: ["magnesium deficiency", "yellow between veins"],
                     cause: "too little magnesium, often from leached or acidic soil",
                     sign: "Older leaves yellow between the veins while the veins stay green.", [
            Step(1, "Check where the yellow is", "Old leaves yellow between green veins points to magnesium."),
            Step(2, "Feed with Epsom salt", "Dissolve 1 tsp Epsom salt in 1 litre of water and water the soil."),
            Step(7, "Repeat monthly", "Do it once a month while symptoms last."),
            Step(14, "Repot if old", "Mix older than a year is spent; repot in fresh mix.")
        ]),
        DiseaseGuide("Potassium deficiency", aka: ["potassium deficiency", "scorched leaf edges"],
                     cause: "too little potassium",
                     sign: "Older leaves get yellow, then brown, scorched-looking edges and weak stems.", [
            Step(1, "Check where the yellow is", "Yellow then brown leaf margins on old leaves point to potassium."),
            Step(2, "Feed at half strength", "Use a feed higher in potassium, such as a tomato feed."),
            Step(7, "Water consistently", "Dry spells make the problem worse."),
            Step(14, "Check new growth", "New leaves should stay green to the edge.")
        ]),
        DiseaseGuide("Phosphorus deficiency", aka: ["phosphorus deficiency", "purple leaves", "purplish leaves"],
                     cause: "too little phosphorus or soil that is too cold",
                     sign: "Dark green leaves with a purple or bronze tint and stunted growth.", [
            Step(1, "Check the temperature", "Cold roots cannot take up phosphorus; move the plant somewhere warm."),
            Step(2, "Feed at half strength", "Use a balanced feed with phosphorus, at half the label strength."),
            Step(7, "Water consistently", "Keep the soil evenly moist, not soggy."),
            Step(14, "Check new growth", "New leaves should lose the purple tint.")
        ]),
        DiseaseGuide("Calcium deficiency", aka: ["calcium deficiency", "distorted new leaves", "tip burn new leaves"],
                     cause: "calcium not reaching new growth, usually from uneven watering",
                     sign: "Distorted, curled new leaves with brown dead tips and weak growing points.", [
            Step(1, "Water consistently", "Even moisture moves calcium to new growth."),
            Step(2, "Mulch the soil", "Mulch keeps moisture steady."),
            Step(3, "Feed at half strength", "Use a balanced feed that includes calcium."),
            Step(14, "Check new growth", "New leaves should unfurl flat and green.")
        ]),
        DiseaseGuide("Zinc and manganese deficiency", aka: ["zinc deficiency", "manganese deficiency", "little leaf"],
                     cause: "trace elements locked up in high-pH or waterlogged soil",
                     sign: "Small, narrow new leaves with pale mottling between veins and short stem gaps.", [
            Step(1, "Hold off watering", "Soggy soil locks trace elements up; let the top layer dry."),
            Step(2, "Feed with trace elements", "Use a micronutrient feed as labelled."),
            Step(3, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            Step(14, "Repot if old", "Mix older than a year is spent; repot in fresh mix.")
        ]),
        DiseaseGuide("Overfeeding", aka: ["too much fertiliser", "too much fertilizer", "overfertilised"],
                     cause: "feeding too often or at too high a strength",
                     sign: "Very dark green, soft, floppy growth, then yellow or brown leaf edges.", [
            Step(1, "Stop feeding", "Do not feed again for at least a month."),
            Step(2, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            Step(7, "Trim crispy tips", "Cut dead tips with clean scissors."),
            Step(14, "Feed at half strength", "When you restart, use half the label strength, less often.")
        ])
    ]
}
