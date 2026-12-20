import Foundation

extension DiseaseGuide {
    static let houseplantProblems: [DiseaseGuide] = [
        DiseaseGuide("Etiolated succulents", aka: ["etiolated succulent", "stretched succulent", "leggy succulent",
                     "succulent stretching"], cause: "not enough light",
                     sign: "Succulent rosettes stretch tall and pale, with leaves spaced apart and leaning to the "
                         + "light.", [
            Step(1, "Move it to more light", "Put it in the brightest spot; succulents need several hours of strong "
                + "light."),
            Step(2, "Don't prune yet", "Stretched growth will not shrink; wait for the new rosette to form."),
            Step(7, "Turn it weekly", "A quarter turn keeps growth even."),
            Step(14, "Behead and re-root", "Cut the rosette, let it callus for a few days, then set it on dry "
                + "gritty mix.")
        ]),
        DiseaseGuide("Succulent rot", aka: ["mushy succulent", "succulent root rot", "translucent leaves",
            "mushy leaves"],
                     cause: "too much water for a plant built to store it",
                     sign: "Soft, translucent, mushy leaves or a black, squishy base that collapses.", [
            Step(1, "Stop watering", "Let the soil dry out completely; do not water again for now."),
            Step(1, "Unpot and inspect", "Look for black, mushy roots and a soft stem base."),
            Step(2, "Cut away rotten roots", "Trim back to firm tissue with clean scissors and let the cut dry for "
                + "days."),
            Step(5, "Repot in fresh, dry mix", "Use a gritty cactus mix and a pot with drainage holes."),
            Step(14, "Hold off watering", "Wait a week before the first light watering.")
        ]),
        DiseaseGuide("Cactus corking", aka: ["cactus corking", "brown base of cactus", "cork base",
            "woody cactus base"],
                     cause: "natural ageing of the lower stem",
                     sign: "Firm, dry, brown bark-like patches at the base of an otherwise green cactus.", [
            Step(1, "Check the firmness", "Corking is hard and dry; rot is soft, dark and damp."),
            Step(2, "Keep the usual care", "Corking is normal and needs no treatment."),
            Step(7, "Water by checking first", "Only water when the soil is completely dry."),
            Step(14, "Do a quick check", "Look at the base monthly for soft or spreading patches.")
        ]),
        DiseaseGuide("Orchid root rot", aka: ["orchid rot", "mushy orchid roots", "brown orchid roots",
            "orchid roots rotting"],
                     cause: "wet, packed bark and roots that cannot breathe",
                     sign: "Brown, mushy, hollow roots and limp, wrinkled leaves despite regular watering.", [
            Step(1, "Unpot and inspect", "Healthy roots are firm, green or silvery; rotten ones are brown and "
                + "squishy."),
            Step(1, "Cut away rotten roots", "Trim back to firm tissue with alcohol-wiped scissors."),
            Step(2, "Repot in fresh, dry mix", "Use fresh orchid bark in a clear pot with drainage holes."),
            Step(3, "Hold off watering", "Wait until the bark and roots look silvery before watering."),
            Step(14, "Check for new roots", "New green root tips mean it is recovering.")
        ]),
        DiseaseGuide("Orchid bud blast", aka: ["bud blast", "orchid buds falling", "orchid buds dropping"],
                     cause: "a sudden change in light, temperature or humidity",
                     sign: "Orchid buds yellow, shrivel and fall before they open.", [
            Step(1, "Keep the usual care", "Stop moving the plant; steady conditions protect new buds."),
            Step(2, "Move it away from heat", "Keep it away from radiators, vents and ripening fruit."),
            Step(3, "Raise humidity", "Group plants together or use a pebble tray with water."),
            Step(14, "Watch new flowers", "New buds should open if conditions stay steady.")
        ]),
        DiseaseGuide("Fern frond browning", aka: ["fern browning", "crispy fern fronds", "brown fern tips",
            "fern fronds drying"],
                     cause: "dry air or soil that dried out",
                     sign: "Fern fronds turn crisp and brown from the tips, and the plant sheds small leaflets.", [
            Step(1, "Soak the pot", "Stand it in water for 20–30 minutes until the soil is evenly wet, then drain."),
            Step(2, "Raise humidity", "Group plants together or use a pebble tray with water."),
            Step(3, "Cut back brown fronds", "Remove fully brown fronds at the base with clean scissors."),
            Step(14, "Water consistently", "Ferns like evenly moist soil, never bone dry or soggy.")
        ]),
        DiseaseGuide("Calathea leaf curl", aka: ["calathea curling", "prayer plant curling", "curling calathea",
                     "maranta curling"], cause: "thirst, dry air or tap water minerals",
                     sign: "Calathea or prayer plant leaves curl inward and develop crispy brown edges.", [
            Step(1, "Check the soil", "Water if the top 2 cm is dry; curling often means thirst."),
            Step(2, "Use better water", "Use rainwater or tap water left out overnight."),
            Step(3, "Raise humidity", "Group plants together or use a pebble tray with water."),
            Step(14, "Move it out of direct sun", "Give it bright, indirect light.")
        ]),
        DiseaseGuide("Brown leaf tips on spider plant", aka: ["spider plant brown tips", "spider plant tips"],
                     cause: "fluoride and salts in tap water or dry air",
                     sign: "Spider plant leaf tips turn brown and crisp while the rest of the leaf stays green.", [
            Step(1, "Trim crispy tips", "Cut just below the brown with clean scissors, following the leaf shape."),
            Step(2, "Use better water", "Use rainwater or filtered water for fluoride-sensitive plants."),
            Step(3, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            Step(14, "Feed at half strength", "Use a balanced feed at half the label strength, less often.")
        ])
    ]
}
