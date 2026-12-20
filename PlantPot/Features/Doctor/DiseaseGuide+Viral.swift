import Foundation

extension DiseaseGuide {
    static let moreViral: [DiseaseGuide] = [
        DiseaseGuide("Cucumber mosaic virus", aka: ["cucumber mosaic", "shoestring leaves", "fern leaf"],
                     cause: "virus spread by aphids",
                     sign: "Mottled yellow-green leaves, narrow stringy new growth and stunted plants.", [
            Step(1, "Isolate or remove the plant", "Viruses cannot be cured; remove badly affected plants."),
            Step(2, "Control aphids", "Aphids spread it; check nearby plants and rinse or spray them off."),
            Step(3, "Disinfect tools and pots", "Use a 10% bleach solution."),
            Step(14, "Choose resistant varieties", "Look for mosaic resistance on seed packets.")
        ]),
        DiseaseGuide("Ringspot virus", aka: ["ring spot", "ringspots", "ring pattern", "concentric rings"],
                     cause: "virus spread by nematodes, thrips or seed",
                     sign: "Pale or yellow rings and line patterns on leaves, sometimes with stunting.", [
            Step(1, "Isolate or remove the plant", "Viruses cannot be cured; keep it away from healthy plants."),
            Step(2, "Wash your hands", "It spreads on hands and tools; wash after handling it."),
            Step(3, "Treat thrips", "Spray insecticidal soap or neem on leaf undersides every 5 days."),
            Step(14, "Use clean seed next time", "Buy certified seed and don't save seed from this plant.")
        ]),
        DiseaseGuide("Spotted wilt virus", aka: ["tomato spotted wilt", "tswv", "bronzing", "bronze spots"],
                     cause: "virus spread by thrips",
                     sign: "Bronze or purple-brown spots and rings on leaves, wilting tips and dark fruit rings.", [
            Step(1, "Remove the infected plant", "It will not recover; bag it before moving it."),
            Step(2, "Blue sticky traps", "Thrips are drawn to blue; hang traps near the plants."),
            Step(3, "Spray spinosad or neem", "Repeat every 5–7 days for three rounds."),
            Step(14, "Protect new plants", "Cover young plants with fine insect mesh.")
        ]),
        DiseaseGuide("Leaf roll virus", aka: ["leafroll", "rolled leaves", "upward rolling", "leathery leaves"],
                     cause: "virus spread by aphids",
                     sign: "Leaves roll upward into tight tubes and feel stiff and leathery, with pale new growth.", [
            Step(1, "Isolate or remove the plant", "Viruses cannot be cured; remove badly affected plants."),
            Step(2, "Control aphids", "Aphids carry it; check nearby plants."),
            Step(3, "Ease off nitrogen", "Soft, lush growth attracts the aphids that spread it."),
            Step(14, "Choose resistant varieties", "Buy certified virus-free plants next time.")
        ])
    ]
}
