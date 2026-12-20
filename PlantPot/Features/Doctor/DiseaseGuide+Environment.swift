import Foundation

extension DiseaseGuide {
    static let moreCare: [DiseaseGuide] = [
        DiseaseGuide("Fertiliser burn", aka: ["fertilizer burn", "salt burn", "white crust on soil", "salt crust"],
                     cause: "too much feed or salt building up in the soil",
                     sign: "Brown crispy leaf edges, white crust on the soil and sudden wilting after feeding.", [
            Step(1, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            Step(2, "Trim crispy tips", "Cut dead tips with clean scissors."),
            Step(3, "Hold off watering", "Wait until the top few centimetres are dry before the next watering."),
            Step(14, "Feed at half strength", "Use a balanced feed at half the label strength, less often.")
        ]),
        DiseaseGuide("Root-bound plant", aka: ["rootbound", "pot bound", "roots circling", "stunted growth"],
                     cause: "roots with no room left in the pot",
                     sign: "Roots circling the pot or poking out of the holes; water runs straight through.", [
            Step(1, "Unpot and inspect", "A dense mat of circling roots means it is pot-bound."),
            Step(1, "Loosen the roots", "Tease the outer roots apart gently with your fingers."),
            Step(2, "Repot in fresh, dry mix", "Use a pot one size up with drainage holes."),
            Step(3, "Water by checking first", "Only water when a finger pushed 3 cm in comes out dry.")
        ]),
        DiseaseGuide("Transplant shock", aka: ["repotting shock", "after repotting", "after moving", "newly planted"],
                     cause: "root disturbance after repotting or planting",
                     sign: "Drooping or yellowing leaves for a week or two after repotting or moving.", [
            Step(1, "Keep it in bright, indirect light", "No direct sun and no feeding until new leaves appear."),
            Step(2, "Water consistently", "Keep the soil lightly moist, never soggy."),
            Step(3, "Leave damaged leaves for now", "They still feed the plant; trim only fully dead parts."),
            Step(14, "Check for new roots", "New growth means it has recovered.")
        ]),
        DiseaseGuide("Low light", aka: ["leggy growth", "leggy", "stretching", "etiolation", "reaching for light"],
                     cause: "not enough light",
                     sign: "Long, thin, pale stems with small, widely spaced leaves, leaning to the window.", [
            Step(1, "Move it to more light", "Put it near a bright window with indirect light."),
            Step(2, "Turn it weekly", "A quarter turn keeps growth even."),
            Step(7, "Trim leggy stems", "Cut back long stems above a leaf node to encourage bushy growth."),
            Step(14, "Water by checking first", "Plants in low light need less water; check the soil first.")
        ]),
        DiseaseGuide("Low humidity", aka: ["dry air", "brown tips", "crispy tips", "brown leaf tips"],
                     cause: "air that is too dry, often near heaters",
                     sign: "Brown, crisp leaf tips and edges, curling leaves and dry air in the room.", [
            Step(1, "Raise humidity", "Group plants together or use a pebble tray with water."),
            Step(2, "Move it away from heat", "Keep it away from radiators, vents and heaters."),
            Step(3, "Trim crispy tips", "Cut just below the brown with clean scissors."),
            Step(7, "Water consistently", "Steady moisture helps the plant cope with dry air.")
        ]),
        DiseaseGuide("Edema", aka: ["oedema", "blisters", "water blisters", "corky bumps"],
                     cause: "roots taking up more water than leaves can release",
                     sign: "Small blister-like bumps on leaf undersides that turn corky or brown.", [
            Step(1, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            Step(2, "Improve air flow", "Give the plant space and open a window for a few hours."),
            Step(3, "Move it to more light", "Edema is worse in dim, damp, cool rooms."),
            Step(14, "Check new growth", "New leaves should come through smooth.")
        ]),
        DiseaseGuide("Blossom end rot", aka: ["blossom end", "black bottom", "sunken black fruit", "dark fruit base"],
                     cause: "uneven watering that blocks calcium reaching the fruit",
                     sign: "Dark, sunken, leathery patch at the bottom end of tomatoes, peppers or squash.", [
            Step(1, "Remove affected fruit", "Pick them off so the plant puts energy into healthy fruit."),
            Step(2, "Water consistently", "Keep the soil evenly moist; do not swing between dry and soggy."),
            Step(3, "Mulch the soil", "Mulch keeps moisture steady."),
            Step(14, "Check new fruit", "New fruit should stay clean once watering is even.")
        ]),
        DiseaseGuide("Sudden leaf drop", aka: ["leaf drop", "dropping leaves", "losing leaves", "leaves falling"],
                     cause: "a sudden change in light, temperature or watering",
                     sign: "Many leaves fall within days, often after moving the plant or a cold draught.", [
            Step(1, "Move it somewhere warm", "Away from cold windows, doors and air-conditioning."),
            Step(2, "Keep the usual care", "Stop changing things; steady conditions let it recover."),
            Step(3, "Water by checking first", "Only water when a finger pushed 3 cm in comes out dry."),
            Step(14, "Check new growth", "Look for fresh buds along the stems.")
        ]),
        DiseaseGuide("Heat stress", aka: ["heat damage", "heat wave", "too hot", "baked"],
                     cause: "temperatures above the plant's comfort range",
                     sign: "Drooping, curling leaves in the afternoon and crisp edges after very hot days.", [
            Step(1, "Move it out of direct sun", "Give it bright, indirect light and shade in the afternoon."),
            Step(1, "Water consistently", "Heat-stressed plants need steady moisture; water in the morning."),
            Step(3, "Leave damaged leaves for now", "They still shade the plant; trim only fully dead parts."),
            Step(7, "Re-introduce sun slowly", "Increase direct sun by an hour every few days.")
        ]),
        DiseaseGuide("Hard water build-up", aka: ["hard water", "tap water damage", "chlorine damage", "mineral crust"],
                     cause: "minerals or chlorine in tap water",
                     sign: "White chalky crust on soil and pot rims, leaf-tip burn and white spots from splashes.", [
            Step(1, "Flush the soil", "Run plenty of water through the pot to clear mineral build-up."),
            Step(2, "Top-dress the soil", "Replace the top 2 cm of mix if there is a visible crust."),
            Step(3, "Use better water", "Use rainwater or tap water left out overnight."),
            Step(14, "Wipe the leaves", "Clean with a soft damp cloth to remove spots.")
        ]),
        DiseaseGuide("Iron deficiency", aka: ["iron chlorosis", "yellow new leaves", "green veins yellow leaf"],
                     cause: "iron locked out of the soil, often by high pH or overwatering",
                     sign: "Yellow new leaves with sharp green veins while older leaves stay green.", [
            Step(1, "Check where the yellow is", "New leaves yellow with green veins points to iron."),
            Step(2, "Hold off watering", "Soggy soil locks iron up; let the top layer dry."),
            Step(3, "Feed with chelated iron", "Use a chelated iron or acid-loving plant feed as labelled."),
            Step(14, "Repot if old", "Mix older than a year is spent; repot in fresh mix.")
        ])
    ]
}
