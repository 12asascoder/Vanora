import Foundation

extension DiseaseGuide {
    static let treeAndFruitProblems: [DiseaseGuide] = [
        DiseaseGuide("Peach leaf curl", aka: ["leaf curl", "curled peach leaves", "red blistered leaves",
            "puckered leaves"],
                     cause: "fungus (Taphrina deformans)",
                     sign: "New leaves pucker, thicken and turn red or pink, then pale and fall.", [
            Step(1, "Remove curled leaves", "Pick them off by hand and bin them before they release spores."),
            Step(2, "Rake fallen leaves", "Spores overwinter on debris; clear it up."),
            Step(3, "Feed the tree well", "A balanced feed and water help it grow a second flush of leaves."),
            Step(14, "Cover the tree", "Rain cover from winter to spring keeps new buds dry and stops the infection.")
        ]),
        DiseaseGuide("Black knot", aka: ["black knot fungus", "black lumps on branches", "black swellings plum"],
                     cause: "fungus (Apiosporina morbosa)",
                     sign: "Hard, rough black swellings on plum and cherry twigs that grow longer each year.", [
            Step(1, "Cut out the knots", "Prune 10 cm below each swelling in late winter, when dry."),
            Step(1, "Disinfect tools", "Dip pruners in 70% alcohol between cuts."),
            Step(2, "Bin the cuttings", "Do not leave prunings near the tree; burn or bag them."),
            Step(14, "Check again", "Look over branches every few months for new swellings.")
        ]),
        DiseaseGuide("Coral spot", aka: ["coral spot fungus", "pink pustules on dead wood",
            "orange pink dots on twigs"],
                     cause: "fungus (Nectria cinnabarina)",
                     sign: "Bright coral-pink pimples on dead twigs and branches, spreading into live wood.", [
            Step(1, "Cut back to clean wood", "Prune dead and infected shoots until the cut shows no dark streaks."),
            Step(1, "Disinfect tools", "Dip pruners in 70% alcohol between cuts."),
            Step(2, "Bin the cuttings", "Remove them from the area; do not compost them."),
            Step(14, "Prune late and dry", "Prune in dry weather to keep spores out of fresh cuts.")
        ]),
        DiseaseGuide("Canker on roses and shrubs", aka: ["rose canker", "shrub canker", "stem canker", "dieback canker",
                     "sunken bark patch"], cause: "fungi or bacteria entering wounds",
                     sign: "Sunken, cracked or discoloured patches on stems, with shoots dying beyond them.", [
            Step(1, "Cut out cankered wood", "Prune 15 cm below the damage into clean wood with alcohol-wiped "
                + "pruners."),
            Step(2, "Bin the cuttings", "Do not leave pruned wood near the plant."),
            Step(3, "Seal big cuts", "Protect large pruning wounds with a wound sealant."),
            Step(14, "Feed lightly", "Do not over-feed with nitrogen; stressed plants canker worse.")
        ]),
        DiseaseGuide("Silver leaf", aka: ["silverleaf", "silvery leaves on plum", "silvered foliage"],
                     cause: "fungus (Chondrostereum purpureum)",
                     sign: "Leaves take on a silvery sheen and branches die back, with brown staining inside the "
                         + "wood.", [
            Step(1, "Cut back to clean wood", "Prune in dry summer weather until the cut shows no brown stain."),
            Step(2, "Disinfect tools", "Dip pruners in 70% alcohol between cuts."),
            Step(3, "Bin the cuttings", "Remove all prunings; the fungus fruits on dead wood."),
            Step(14, "Prune late and dry", "Never prune plums and cherries in winter.")
        ]),
        DiseaseGuide("Brown rot", aka: ["fruit brown rot", "blossom wilt", "mummified fruit rings",
            "rotting stone fruit"],
                     cause: "fungus (Monilinia)",
                     sign: "Soft brown patches on fruit with rings of grey-buff spores, drying into shrivelled "
                         + "mummies.", [
            Step(1, "Remove mummified fruit", "Pick every shrivelled fruit off the tree and the ground."),
            Step(2, "Cut out cankered wood", "Prune out dead blossom and twigs back into clean wood."),
            Step(3, "Thin the fruit", "Fruit that touches spreads rot; thin so fruit does not touch."),
            Step(14, "Clean up in autumn", "Remove all mummies and prunings before winter.")
        ]),
        DiseaseGuide("Shot hole disease", aka: ["shothole", "shot hole", "holes in cherry leaves",
            "leaves with holes in spots"],
                     cause: "fungus or bacteria on stone fruit",
                     sign: "Small purple-brown spots that drop out, leaving neat round holes in the leaf.", [
            Step(1, "Remove spotted leaves", "Pick off affected leaves and bin them."),
            Step(2, "Cut out cankered wood", "Prune out twigs with sunken lesions in dry weather."),
            Step(3, "Spray copper", "Spray in autumn at leaf fall; repeat in spring at bud swell."),
            Step(14, "Rake fallen leaves", "The disease overwinters in leaf litter.")
        ])
    ]
}
