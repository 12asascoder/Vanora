import Foundation

extension DiseaseGuide {
    static let lawnProblems: [DiseaseGuide] = [
        DiseaseGuide("Dollar spot", aka: ["lawn dollar spot", "silver dollar spots", "straw coloured spots lawn"],
                     cause: "fungus (Clarireedia)",
                     sign: "Small straw-coloured patches the size of a coin that join into larger, sunken areas.", [
            Step(1, "Water deeply and early", "Water once or twice a week in the early morning, not a little every "
                + "day."),
            Step(2, "Feed the lawn", "A balanced lawn feed helps it grow out of the patches."),
            Step(3, "Mow with a sharp blade", "Dull blades tear grass and leave it open to infection."),
            Step(14, "Improve air flow", "Trim nearby shrubs so the lawn dries quickly after dew.")
        ]),
        DiseaseGuide("Red thread", aka: ["lawn red thread", "pink threads on grass", "red needles in lawn"],
                     cause: "fungus (Laetisaria fuciformis)",
                     sign: "Irregular pink-tinged patches with fine red threads sticking out of the grass blades.", [
            Step(1, "Feed the lawn", "Red thread loves hungry lawns; apply a nitrogen lawn feed."),
            Step(2, "Mow with a sharp blade", "Collect and bin the clippings from affected patches."),
            Step(3, "Improve air flow", "Aerate with a fork to help the soil breathe."),
            Step(14, "Check again", "Patches should green up within a few weeks of feeding.")
        ]),
        DiseaseGuide("Moss in lawns", aka: ["moss in lawn", "lawn moss", "mossy lawn", "mossy grass"],
                     cause: "shade, wet soil, compaction or low feed",
                     sign: "Green or brown cushions of moss crowding out grass in thin, damp or shady lawn areas.", [
            Step(1, "Rake out the moss", "Use a spring-tine rake to pull out the moss and bin it."),
            Step(2, "Improve drainage", "Spike the lawn with a fork to open compacted soil."),
            Step(3, "Overseed the gaps", "Sow shade-tolerant grass seed into the bare patches."),
            Step(14, "Feed the lawn", "A spring and autumn feed keeps grass thick enough to shade out moss.")
        ]),
        DiseaseGuide("Brown patch", aka: ["lawn brown patch", "rhizoctonia lawn", "smoke ring lawn"],
                     cause: "fungus (Rhizoctonia) in hot, humid weather",
                     sign: "Circular brown patches that can reach a metre wide, sometimes with a grey outer ring.", [
            Step(1, "Water in the morning", "Wet grass overnight feeds the fungus; water at dawn."),
            Step(2, "Cut back nitrogen", "Heavy nitrogen in hot weather makes it worse."),
            Step(3, "Mow with a sharp blade", "Do not mow when the lawn is wet."),
            Step(14, "Improve air flow", "Aerate and trim nearby shrubs for airflow.")
        ]),
        DiseaseGuide("Leatherjackets and chafer grubs", aka: ["leatherjackets", "chafer grubs", "lawn grubs",
                     "birds digging up lawn"], cause: "soil grubs eating grass roots",
                     sign: "Yellow dying patches that peel back like carpet, with fat grubs underneath and birds "
                         + "digging.", [
            Step(1, "Check the roots", "Lift a flap of turf and look for grey-brown or C-shaped grubs."),
            Step(2, "Water the lawn", "Soak it well and cover with black plastic overnight; grubs surface by morning."),
            Step(3, "Scoop the grubs", "Collect the grubs from the surface and bin them."),
            Step(14, "Repair the patches", "Rake the damaged turf, then reseed or turf the bare areas.")
        ]),
        DiseaseGuide("Fairy rings", aka: ["fairy ring", "ring of mushrooms in lawn", "dark green ring lawn"],
                     cause: "soil fungus feeding on organic matter",
                     sign: "Rings of dark green grass or mushrooms, sometimes with a dead zone just inside.", [
            Step(1, "Water deeply", "Spike the ring with a fork and soak so water reaches dry, hydrophobic soil."),
            Step(2, "Remove the mushrooms", "Pick or mow them off before they release spores."),
            Step(3, "Feed the lawn", "A balanced feed hides the ring while the grass fills in."),
            Step(14, "Check again", "Rings are cosmetic; keep up deep, regular watering.")
        ]),
        DiseaseGuide("Lawn weeds", aka: ["dandelions in lawn", "clover in lawn", "daisies in lawn", "weedy lawn"],
                     cause: "thin turf leaving room for weeds",
                     sign: "Rosettes of dandelion, daisy, plantain or clover among the grass.", [
            Step(1, "Dig out the weeds", "Lift each weed with its whole taproot using a daisy grubber."),
            Step(2, "Overseed the gaps", "Sow grass seed into the bare spots before weeds return."),
            Step(3, "Feed the lawn", "A thick, well-fed lawn crowds weeds out."),
            Step(14, "Mow higher", "Raise the blade; taller grass shades weed seedlings.")
        ])
    ]
}
