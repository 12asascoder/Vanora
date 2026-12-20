import Foundation

extension DiseaseGuide {
    static let moreInsects: [DiseaseGuide] = [
        DiseaseGuide("Earwigs", aka: ["earwig", "pincer insects", "chewed petals"],
                     cause: "night-feeding insects that hide by day",
                     sign: "Ragged chewed petals and leaves, with brown pincered insects hiding in folds.", [
            Step(1, "Set a rolled-paper trap", "Roll damp newspaper near the plant and empty it each morning."),
            Step(2, "Hand-pick them", "Check flowers and leaf folds at dusk and remove them."),
            Step(3, "Clear hiding places", "Lift debris, boards and pots where they shelter."),
            Step(7, "Check again", "Look at petals and leaf edges for new chewing.")
        ]),
        DiseaseGuide("Stink bugs", aka: ["stink bug", "shield bugs", "dimpled fruit", "pinprick fruit"],
                     cause: "shield-shaped sap-sucking bugs",
                     sign: "Dimpled, discoloured spots on fruit and leaves, with shield-shaped bugs on the plant.", [
            Step(1, "Hand-pick them", "Drop them into soapy water in the morning when they are slow."),
            Step(2, "Remove damaged fruit", "Pick affected fruit and bin it."),
            Step(3, "Net the plant", "Fine mesh keeps adults off developing fruit."),
            Step(7, "Check again", "Look under leaves for new egg clusters.")
        ]),
        DiseaseGuide("Fruit flies", aka: ["fruit fly", "drosophila", "flies around ripe fruit"],
                     cause: "small flies attracted to ripe or rotting fruit",
                     sign: "Clouds of tiny flies around ripe fruit, with soft spots and wrinkled skin.", [
            Step(1, "Pick ripe fruit", "Harvest ripe fruit promptly and remove any that are soft."),
            Step(2, "Clear fallen fruit", "Rotting fruit on the soil breeds more flies."),
            Step(3, "Set a vinegar trap", "Cover a cup of apple cider vinegar and a drop of soap with a pierced lid."),
            Step(7, "Check again", "Look for new soft spots on fruit.")
        ]),
        DiseaseGuide("Ants on plants", aka: ["ants farming aphids", "ant trails", "ant nest in pot"],
                     cause: "ants protecting honeydew-making insects",
                     sign: "Lines of ants on stems, often with aphids or scale insects, and nests in the pot.", [
            Step(1, "Find the insect", "Ants usually guard aphids, scale or mealybugs; check the stems."),
            Step(2, "Rinse the plant", "Shower leaves and stems to wash off insects and honeydew."),
            Step(3, "Soak the pot", "Stand it in water for 20–30 minutes to flood out a nest, then drain."),
            Step(7, "Spray insecticidal soap", "Treat whichever sap-sucking insect you found.")
        ]),
        DiseaseGuide("Flea beetles", aka: ["flea beetle", "shot holes", "tiny round holes", "jumping beetles"],
                     cause: "tiny jumping beetles",
                     sign: "Many tiny round holes in leaves, like shotgun pellets, and beetles that jump away.", [
            Step(1, "Net the plant", "Fine mesh keeps beetles off young plants."),
            Step(2, "Water consistently", "Stressed plants suffer more; keep the soil evenly moist."),
            Step(3, "Spray neem", "Neem slows feeding; repeat weekly."),
            Step(7, "Check again", "Look at young leaves for new holes.")
        ]),
        DiseaseGuide("Japanese beetles", aka: ["japanese beetle", "skeletonised foliage", "metallic beetles"],
                     cause: "metallic green and copper beetles",
                     sign: "Leaves chewed to lace between the veins, with shiny metallic beetles on top.", [
            Step(1, "Hand-pick them", "Knock them into soapy water in the morning when they are slow."),
            Step(2, "Net the plant", "Fine mesh protects prized plants while adults feed."),
            Step(3, "Spray neem", "Neem slows feeding; repeat weekly."),
            Step(14, "Check the lawn", "Grubs in nearby lawn feed the next generation.")
        ]),
        DiseaseGuide("Borers", aka: ["stem borer", "borer", "frass", "sawdust at stem base", "tunnelled stems"],
                     cause: "grubs that tunnel inside stems",
                     sign: "Sudden wilting of one shoot, with sawdust-like frass and small holes at the stem base.", [
            Step(1, "Find the entry hole", "Look for frass at the stem base or along a wilting shoot."),
            Step(1, "Cut out the shoot", "Cut well below the damage and bin it."),
            Step(2, "Disinfect tools", "Dip scissors in 70% alcohol between cuts."),
            Step(7, "Check again", "Look for new frass and wilting shoots.")
        ]),
        DiseaseGuide("Bagworms", aka: ["bagworm", "hanging bags", "cone shaped bags"],
                     cause: "caterpillars that live inside silk bags",
                     sign: "Small hanging cone-shaped bags covered in plant bits, with leaves stripped around them.", [
            Step(1, "Hand-pick the bags", "Pick them off and drop them in soapy water."),
            Step(2, "Bin them", "Do not leave bags on the ground; eggs overwinter inside."),
            Step(3, "Spray Bt if many", "Bacillus thuringiensis only affects caterpillars."),
            Step(14, "Check again", "Look at branch tips for new bags.")
        ]),
        DiseaseGuide("Springtails", aka: ["springtail", "tiny jumping specks", "white specks on soil"],
                     cause: "tiny harmless soil insects that boom in wet soil",
                     sign: "Tiny white or grey specks that jump on damp soil when you water.", [
            Step(1, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            Step(2, "Check drainage", "Empty saucers and make sure the pot has holes."),
            Step(3, "Top-dress the soil", "Replace the top 2 cm of mix with dry, fresh mix."),
            Step(7, "Check again", "Water by checking first; numbers drop as the soil dries out.")
        ])
    ]
}
