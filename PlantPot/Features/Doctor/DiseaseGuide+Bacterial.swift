import Foundation

extension DiseaseGuide {
    static let moreBacterial: [DiseaseGuide] = [
        DiseaseGuide("Bacterial soft rot", aka: ["soft rot", "slimy stem", "black stem", "oozing stem", "smelly rot"],
                     cause: "bacteria (Pectobacterium / Erwinia)",
                     sign: "Slimy, mushy, foul-smelling stem or tuber that collapses, often turning dark.", [
            Step(1, "Cut out the rotten part", "Slice back to clean, firm tissue with alcohol-wiped scissors."),
            Step(1, "Stop watering", "Let the soil dry; soft rot spreads in wet, warm conditions."),
            Step(2, "Disinfect tools", "Dip scissors in 70% alcohol between cuts."),
            Step(3, "Improve air flow", "Give the plant space and keep the base dry."),
            Step(7, "Check new growth", "If the rot keeps spreading, pull the plant and bin it.")
        ]),
        DiseaseGuide("Fire blight", aka: ["shepherd's crook", "scorched blossoms", "blackened shoots"],
                     cause: "bacteria (Erwinia amylovora)",
                     sign: "Shoot tips bend into a crook; leaves and blossoms turn black as if scorched.", [
            Step(1, "Cut out blighted shoots", "Prune 30 cm below the damage in dry weather."),
            Step(1, "Disinfect tools", "Dip pruners in 70% alcohol after every single cut."),
            Step(2, "Bin the cuttings", "Do not compost them; bacteria survive in the pile."),
            Step(7, "Check for new strikes", "Look at blossom clusters and shoot tips every few days."),
            Step(14, "Feed less nitrogen", "Soft, lush growth is easiest for the bacteria to enter.")
        ]),
        DiseaseGuide("Crown gall", aka: ["galls", "stem gall", "lumpy growths", "swollen bumps"],
                     cause: "bacteria (Agrobacterium tumefaciens)",
                     sign: "Rough, rounded lumps on the stem base or roots that grow larger each season.", [
            Step(1, "Isolate the plant", "Move it away from other plants and avoid sharing tools."),
            Step(2, "Cut out small galls", "Remove them with a clean blade and bin them."),
            Step(3, "Disinfect tools and pots", "Use a 10% bleach solution on blades and pots."),
            Step(14, "Plan to replace", "Heavily galled plants rarely recover; replace with certified clean stock.")
        ]),
        DiseaseGuide("Bacterial canker", aka: ["canker", "birds eye spots", "bird's eye"],
                     cause: "bacteria (Clavibacter / Pseudomonas)",
                     sign: "Small white-ringed spots on fruit, curled leaf edges and sunken streaks on stems.", [
            Step(1, "Remove cankered stems", "Cut affected shoots back to healthy wood and bin them."),
            Step(1, "Disinfect tools", "Dip scissors in 70% alcohol between cuts."),
            Step(2, "Stop overhead watering", "Splashing water spreads the bacteria."),
            Step(3, "Spray copper", "Copper slows spread; repeat every 7–10 days in wet weather."),
            Step(14, "Use clean seed next time", "Buy certified seed and don't save seed from this plant.")
        ]),
        DiseaseGuide("Angular leaf spot", aka: ["angular spots", "angular lesions", "vein limited spots"],
                     cause: "bacteria (Pseudomonas syringae)",
                     sign: "Water-soaked spots with straight edges between the veins that dry and tear out.", [
            Step(1, "Remove spotted leaves", "Pick them off when the plant is dry and bin them."),
            Step(2, "Water the soil only", "Wet leaves let the bacteria spread."),
            Step(3, "Spray copper", "Cover leaf undersides; repeat every 7 days in damp weather."),
            Step(7, "Open up the plant", "Space the plants so leaves dry quickly after rain."),
            Step(14, "Rotate next season", "Do not grow the same crop in the same soil for two years.")
        ])
    ]
}
