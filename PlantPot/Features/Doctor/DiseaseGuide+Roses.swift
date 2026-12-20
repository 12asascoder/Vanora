import Foundation

extension DiseaseGuide {
    static let roseAndFlowerProblems: [DiseaseGuide] = [
        DiseaseGuide("Rose black spot", aka: ["rose black spot", "black spot", "black spot on roses", "blackspot"],
                     cause: "fungus (Diplocarpon rosae)",
                     sign: "Black spots with fringed edges on rose leaves, which then yellow and drop early.", [
            Step(1, "Remove spotted leaves", "Pick off every spotted leaf and bin it; do not compost."),
            Step(2, "Rake fallen leaves", "The fungus overwinters on fallen leaves; clear them up."),
            Step(3, "Water at the base, early", "Wet leaves let the spores spread."),
            Step(5, "Spray a protectant fungicide", "Use a rose fungicide every 7–14 days, as the label says."),
            Step(14, "Open up the plant", "Prune to open the centre so leaves dry quickly after rain.")
        ]),
        DiseaseGuide("Balling buds", aka: ["balling", "rose balling", "buds not opening in rain", "papery brown buds"],
                     cause: "wet weather gluing petals shut, often with grey mould",
                     sign: "Rose buds stay shut, turn brown and papery, and rot instead of opening.", [
            Step(1, "Remove balled buds", "Pick them off and bin them; they will not open."),
            Step(2, "Improve air flow", "Thin crowded stems so blooms dry quickly."),
            Step(3, "Water the soil only", "Do not wet the buds when watering."),
            Step(14, "Deadhead promptly", "Remove spent flowers so mould cannot start on them.")
        ]),
        DiseaseGuide("Aphids on buds", aka: ["aphids on rose buds", "aphids on flower buds", "greenfly on roses",
                     "bud aphids"], cause: "sap-sucking insects clustered on soft growth",
                     sign: "Clusters of small green or black insects on flower buds and soft shoot tips, with "
                         + "sticky leaves.", [
            Step(1, "Blast them off", "Spray a strong jet of water on buds and shoot tips."),
            Step(2, "Spray insecticidal soap", "Direct contact is needed; spray the clusters."),
            Step(3, "Pinch off heavy clusters", "Remove badly infested tips."),
            Step(7, "Repeat the soap spray", "Aphids breed fast; a second round catches the next generation."),
            Step(14, "Ease off nitrogen", "Soft, lush growth attracts aphids.")
        ]),
        DiseaseGuide("Rose rosette", aka: ["rose rosette disease", "witches broom rose", "rosette growth on rose"],
                     cause: "virus spread by tiny eriophyid mites",
                     sign: "Distorted, bright red clustered shoots with extra thorns that form a witch's broom.", [
            Step(1, "Remove the plant", "Dig it up with its roots; there is no cure."),
            Step(2, "Bag it before moving", "Seal it in a bag so mites do not blow onto other roses."),
            Step(3, "Disinfect tools", "Dip pruners in 70% alcohol after each plant."),
            Step(14, "Check nearby roses", "Look at neighbouring roses for the same red, twisted growth.")
        ]),
        DiseaseGuide("Blind shoots", aka: ["blind rose shoots", "shoots without flowers", "no flower buds on stems"],
                     cause: "damage to the growing tip or too little light and feed",
                     sign: "Healthy-looking stems that grow tall but never form a flower bud.", [
            Step(1, "Cut back the stem", "Cut just above a healthy outward-facing leaf node."),
            Step(2, "Feed the plant", "Use a rose or flowering feed as the label says."),
            Step(3, "Move it to more light", "Roses and many flowers need at least six hours of sun."),
            Step(14, "Check new growth", "New side shoots should form flower buds.")
        ])
    ]
}
