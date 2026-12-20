import Foundation

extension DiseaseGuide {
    static let vegetableProblems: [DiseaseGuide] = [
        DiseaseGuide("Club root", aka: ["clubroot", "swollen distorted roots", "cabbage club root"],
                     cause: "soil-borne organism (Plasmodiophora brassicae)",
                     sign: "Cabbage family plants wilt by day, with swollen, knobbly, distorted roots.", [
            Step(1, "Remove the plant", "Pull it with its roots intact and bin it; never compost."),
            Step(2, "Do not reuse the soil", "The organism lives in soil for up to 20 years."),
            Step(3, "Lime the soil", "Raise pH to 7.2 or above where you grow brassicas."),
            Step(14, "Rotate next season", "Do not grow brassicas in that soil for at least seven years.")
        ]),
        DiseaseGuide("White rust", aka: ["white blisters", "white pustules", "white blister rust"],
                     cause: "water mould (Albugo)",
                     sign: "Chalky white raised blisters under leaves with pale patches on top.", [
            Step(1, "Remove infected leaves", "Bag them before moving so spores don't fly."),
            Step(2, "Water at the base, early", "Wet leaves help it spread."),
            Step(3, "Improve air flow", "Space plants so leaves dry quickly."),
            Step(14, "Rotate next season", "Do not grow crucifers in the same soil for two years.")
        ]),
        DiseaseGuide("Carrot fly", aka: ["carrot root fly", "rusty tunnels in carrots", "carrot maggot"],
                     cause: "small flies that lay eggs near carrots",
                     sign: "Rusty tunnels in roots, wilting or reddish foliage, and small white maggots.", [
            Step(1, "Net the plant", "Cover with fine mesh at least 60 cm high so low-flying flies cannot reach it."),
            Step(2, "Thin in the evening", "Thinning releases scent that attracts flies."),
            Step(3, "Harvest early", "Pull affected carrots and bin the damaged ones."),
            Step(14, "Rotate next season", "Sow carrots in a different bed and a sheltered, breezy spot.")
        ]),
        DiseaseGuide("Cabbage root fly", aka: ["root fly", "brassica root fly", "wilting brassica seedlings"],
                     cause: "flies laying eggs at the base of brassicas",
                     sign: "Young cabbage plants wilt and turn blue-grey, with maggots eating the roots.", [
            Step(1, "Protect the stem", "Put a collar of card or carpet underlay around each stem."),
            Step(2, "Net the plant", "Fine mesh keeps egg-laying flies off."),
            Step(3, "Remove damaged plants", "Pull plants with chewed roots and bin them."),
            Step(14, "Rotate next season", "Do not plant brassicas in the same soil.")
        ]),
        DiseaseGuide("Onion white rot", aka: ["onion rot", "white rot", "allium white rot", "leek rot", "garlic rot"],
                     cause: "soil fungus (Stromatinia cepivora)",
                     sign: "Yellow wilting leaves and a fluffy white mould with tiny black dots at the bulb base.", [
            Step(1, "Remove the plant", "Lift it carefully with its roots and bin it."),
            Step(2, "Do not reuse the soil", "Sclerotia survive for 20 years; do not move the soil elsewhere."),
            Step(3, "Disinfect tools and pots", "Use a 10% bleach solution."),
            Step(14, "Grow in containers", "Use fresh pots of compost for onions, garlic and leeks.")
        ]),
        DiseaseGuide("Basil downy mildew", aka: ["basil mildew", "basil yellow leaves black underneath",
            "basil blight"],
                     cause: "water mould (Peronospora belbahrii)",
                     sign: "Basil leaves yellow between the veins with grey-black fuzz underneath.", [
            Step(1, "Remove infected leaves", "Bag them and bin them; spores spread with water splash and wind."),
            Step(2, "Water at the base, early", "Downy mildew needs wet leaves to infect."),
            Step(3, "Improve air flow", "Space plants and keep leaves dry."),
            Step(14, "Choose resistant varieties", "Look for downy mildew resistant basil next time.")
        ]),
        DiseaseGuide("Herb bolting", aka: ["herb bolting", "basil flowering", "coriander bolting", "cilantro bolting"],
                     cause: "heat or stress making herbs flower early",
                     sign: "Herbs shoot up a flower stalk and the leaves turn small, bitter or tough.", [
            Step(1, "Harvest now", "Pick the leaves at once; they only get tougher."),
            Step(2, "Pinch out flower buds", "Pinch the tops off basil and mint to keep them leafy."),
            Step(3, "Shade midday sun", "Give coriander and parsley afternoon shade."),
            Step(14, "Plant again", "Sow a fresh batch every few weeks.")
        ])
    ]
}
