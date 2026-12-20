import Foundation

/// Every disease or problem the app can name, with its own day-by-day next steps.
/// Matched from Core ML labels (`Tomato___Early_blight`), symptom chips and typed notes.
struct DiseaseGuide: Sendable {
    struct Step: Sendable {
        let day: Int
        let title: String
        let detail: String

        init(_ day: Int, _ title: String, _ detail: String) {
            self.day = day
            self.title = title
            self.detail = detail
        }
    }

    let name: String
    /// Extra phrases that point here (model label fragments, everyday words).
    let aliases: [String]
    let cause: String
    let sign: String
    let steps: [Step]

    var isHealthy: Bool { name == "Healthy" }
    var protocolDays: Int { steps.map(\.day).max() ?? 1 }

    static let source = "Plant Pot care guide"

    init(_ name: String, aka: [String] = [], cause: String, sign: String, _ steps: [Step]) {
        self.name = name
        self.aliases = aka
        self.cause = cause
        self.sign = sign
        self.steps = steps
    }

    /// Longest matching name or alias wins, so "Septoria leaf spot" beats "Leaf spot".
    static func match(_ raw: String) -> DiseaseGuide? {
        let key = normalized(raw)
        guard key.isEmpty == false else { return nil }
        var best: (guide: DiseaseGuide, length: Int)?
        for guide in all {
            for phrase in [guide.name] + guide.aliases {
                let needle = normalized(phrase)
                if needle.isEmpty == false, key.contains(needle), needle.count > (best?.length ?? 0) {
                    best = (guide, needle.count)
                }
            }
        }
        return best?.guide
    }

    static func normalized(_ text: String) -> String {
        let cleaned = text.lowercased().map { (char: Character) -> Character in
            char.isLetter || char.isNumber ? char : " "
        }
        return String(cleaned).split(separator: " ").joined(separator: " ")
    }
}

// MARK: - Guide

extension DiseaseGuide {
    static let all: [DiseaseGuide] = fungal + bacterialAndViral + pests + careProblems
        + moreBacterial + moreViral + morePests + moreCare
        + nutrientProblems + moreInsects + physiological
        + houseplantProblems + vegetableProblems + treeAndFruitProblems + lawnProblems + roseAndFlowerProblems

    private static let fungal: [DiseaseGuide] = [
        DiseaseGuide("Early blight", cause: "fungus (Alternaria)",
                     sign: "Brown spots with target-like rings, starting on the oldest, lowest leaves.", [
            Step(1, "Remove the lowest spotted leaves",
                "Snip every ringed leaf from the bottom up and bin it; do not compost it."),
            Step(1, "Mulch the soil",
                "Spread straw or dry leaves on the soil so rain cannot splash spores onto leaves."),
            Step(2, "Water only the soil", "Water at the base in the morning so leaves stay dry through the night."),
            Step(3, "Spray a copper fungicide",
                "Cover both sides of the leaves; repeat every 7 days while new spots appear."),
            Step(7, "Feed lightly", "A weak, balanced feed helps; starved plants get early blight worse."),
            Step(10, "Check new growth",
                "If the top third stays clean, stop spraying and keep removing low spotted leaves.")
        ]),
        DiseaseGuide("Late blight", cause: "water mould (Phytophthora infestans)",
                     sign: "Greasy grey-green patches that turn brown fast, often with white fuzz underneath in damp " +
                         "weather.", [
            Step(1, "Isolate the plant now",
                "Late blight spreads by air in days. Move pots away from tomatoes and potatoes."),
            Step(1, "Cut out every blotched part",
                "Remove affected leaves and stems, seal them in a bag and bin them."),
            Step(2, "Spray a copper fungicide",
                "Protect the healthy leaves; repeat every 5–7 days while weather stays wet."),
            Step(3, "Keep leaves dry", "Stop overhead watering and give the plant space and air."),
            Step(5, "Decide on the plant", "If stems have black lesions, pull the whole plant; it will not recover."),
            Step(7, "Clean up", "Do not save seed or tubers from infected plants; wash pots and stakes.")
        ]),
        DiseaseGuide("Septoria leaf spot", cause: "fungus (Septoria lycopersici)",
                     sign: "Many small round spots with dark edges and pale grey centres, often with tiny black dots.",
                         [
            Step(1, "Strip spotted lower leaves", "Remove them up to the first clean leaf and bin them."),
            Step(2, "Open up the plant", "Prune suckers and stake stems so air moves through the leaves."),
            Step(2, "Water early, at the soil", "Morning watering at the base keeps leaf surfaces dry."),
            Step(3, "Apply a fungicide", "Chlorothalonil or copper, every 7–10 days while spots keep appearing."),
            Step(14, "Rotate next season", "Do not grow tomatoes in the same soil or pot mix for two years.")
        ]),
        DiseaseGuide("Target spot", cause: "fungus (Corynespora cassiicola)",
                     sign: "Brown spots with light and dark rings and a yellow halo, on leaves and fruit.", [
            Step(1, "Remove ringed leaves", "Cut off spotted leaves and any marked fruit."),
            Step(2, "Thin dense foliage", "Remove crowded inner leaves; this fungus loves still, humid air."),
            Step(3, "Spray a protectant fungicide", "Copper or chlorothalonil, repeating every 7–10 days."),
            Step(5, "Lower humidity", "Space pots apart and avoid wetting leaves in the evening."),
            Step(10, "Check fruit", "Harvest healthy fruit early and drop any with sunken spots.")
        ]),
        DiseaseGuide("Leaf mold", aka: ["leaf mould"], cause: "fungus (Passalora fulva)",
                     sign: "Pale yellow patches on top of leaves with olive-green velvet mould underneath.", [
            Step(1, "Ventilate", "Leaf mold needs over 85% humidity. Open windows or run a fan near the plant."),
            Step(1, "Remove mouldy leaves", "Pick off leaves with velvet patches underneath."),
            Step(2, "Water in the morning only", "Keep humidity down overnight."),
            Step(4, "Spray if it spreads", "Use a copper or sulfur product on the undersides of leaves."),
            Step(10, "Grow resistant types next time", "Many tomato varieties are bred to resist leaf mold.")
        ]),
        DiseaseGuide("Powdery mildew", aka: ["white powder", "mildew"], cause: "fungi (Erysiphales)",
                     sign: "White, flour-like powder on leaves and stems that wipes off.", [
            Step(1, "Wipe off and remove the worst leaves",
                "Bin heavily coated leaves; wipe lightly dusted ones with a damp cloth."),
            Step(1, "Spray milk or baking soda",
                "1 part milk to 9 parts water, or 1 tsp baking soda + a drop of soap per litre, on both leaf sides."),
            Step(3, "Move to more light and air", "Mildew thrives in shade and still air, not in wet leaves."),
            Step(5, "Repeat the spray", "Spray again every 5–7 days until new leaves stay clean."),
            Step(7, "Cut back nitrogen", "Soft, fast new growth is most prone; pause high-nitrogen feeds.")
        ]),
        DiseaseGuide("Downy mildew", cause: "water mould (Peronosporaceae)",
                     sign: "Yellow, angular patches on top of leaves with grey-purple fuzz underneath.", [
            Step(1, "Remove infected leaves", "Bin them; spores spread with water splash and wind."),
            Step(2, "Water at the base, early", "Downy mildew needs wet leaves to infect."),
            Step(2, "Improve air flow", "Space plants and prune crowded growth."),
            Step(3, "Spray copper", "Cover leaf undersides; repeat every 7 days in damp weather."),
            Step(10, "Clear debris", "Remove fallen leaves where the mould survives.")
        ]),
        DiseaseGuide("Rust", aka: ["orange spots", "orange powder"], cause: "rust fungi (Pucciniales)",
                     sign: "Orange, brown or yellow powdery pustules, mostly on the undersides of leaves.", [
            Step(1, "Remove leaves with pustules", "Pick them off carefully so the spores do not fly; bag them."),
            Step(2, "Keep leaves dry", "Water the soil only and avoid misting."),
            Step(3, "Spray sulfur or a rust fungicide", "Repeat every 7–10 days while new pustules appear."),
            Step(7, "Thin the plant", "More air between leaves slows the next round."),
            Step(14, "Clear fallen leaves", "Rust survives on debris; keep the pot surface clean.")
        ]),
        DiseaseGuide("Common rust", aka: ["common rust"], cause: "fungus (Puccinia sorghi)",
                     sign: "Brick-red, powdery pustules on both sides of corn leaves.", [
            Step(1, "Check how far up it is", "Rust on lower leaves after tasselling rarely hurts the harvest."),
            Step(2, "Remove the worst leaves", "Strip heavily covered lower leaves."),
            Step(3, "Spray only young plants",
                "If pustules reach the upper leaves before tasselling, use a labelled fungicide."),
            Step(10, "Plant resistant corn next time", "Resistant hybrids are the main control.")
        ]),
        DiseaseGuide("Northern leaf blight", cause: "fungus (Exserohilum turcicum)",
                     sign: "Long, cigar-shaped grey-green to tan lesions on corn leaves.", [
            Step(1, "Remove lesioned leaves", "Take off lower leaves with cigar-shaped lesions."),
            Step(3, "Fungicide before tasselling", "If lesions reach the ear leaf early, spray a labelled fungicide."),
            Step(7, "Keep spacing open", "Dense planting holds dew longer."),
            Step(14, "Clear stalks after harvest", "The fungus overwinters on corn debris; remove it.")
        ]),
        DiseaseGuide("Gray leaf spot", aka: ["cercospora", "grey leaf spot"], cause: "fungus (Cercospora zeae-maydis)",
                     sign: "Narrow, rectangular grey-tan spots running between the leaf veins.", [
            Step(1, "Remove spotted lower leaves", "Bin them; do not leave them on the soil."),
            Step(3, "Reduce leaf wetness", "Water at the base and avoid crowding."),
            Step(5, "Spray if it climbs", "Use a labelled fungicide if spots reach the upper leaves."),
            Step(14, "Rotate the spot", "Do not grow corn in the same soil next season.")
        ]),
        DiseaseGuide("Apple scab", cause: "fungus (Venturia inaequalis)",
                     sign: "Olive-green to black velvety spots on leaves and corky scabs on fruit.", [
            Step(1, "Pick off scabbed leaves and fruit", "Bin them to cut the spore load."),
            Step(3, "Prune for air", "Open the centre of the tree so leaves dry quickly after rain."),
            Step(4, "Spray sulfur or captan", "Most effective from bud break; repeat every 7–10 days in wet spells."),
            Step(14, "Rake fallen leaves", "The fungus overwinters in leaf litter; remove or shred it in autumn.")
        ]),
        DiseaseGuide("Black rot", cause: "fungus (Botryosphaeria / Guignardia)",
                     sign: "Brown leaf spots with purple edges ('frog-eye'), rotting fruit that dries into black " +
                         "mummies.", [
            Step(1, "Remove mummified fruit", "Pick every shrivelled black fruit off the plant and the ground."),
            Step(2, "Cut out cankered wood",
                "Prune dead or sunken branches 15 cm below the damage; disinfect the blades."),
            Step(4, "Spray a fungicide", "Captan or myclobutanil from bloom, every 10–14 days in wet weather."),
            Step(14, "Clean up in autumn", "Remove all mummies and prunings before winter.")
        ]),
        DiseaseGuide("Cedar apple rust", cause: "fungus (Gymnosporangium juniperi-virginianae)",
                     sign: "Bright yellow-orange spots on apple leaves, sometimes with tiny tubes underneath.", [
            Step(1, "Remove badly spotted leaves", "Light spotting is cosmetic; remove only heavy clusters."),
            Step(3, "Look for nearby junipers",
                "The fungus needs junipers or red cedars; remove orange galls from them in spring."),
            Step(5, "Spray in spring", "Myclobutanil or sulfur from pink bud through petal fall."),
            Step(14, "Choose resistant apples", "Many varieties resist this rust.")
        ]),
        DiseaseGuide("Black measles", aka: ["esca"], cause: "trunk fungi (Phaeomoniella and others)",
                     sign: "Tiger-stripe yellow or red bands between grape-leaf veins and dark speckled berries.", [
            Step(1, "Mark the vine", "Esca lives in the wood; note which vines show stripes."),
            Step(3, "Cut back to clean wood",
                "In dry weather, prune out dead arms until the cut shows no dark streaks."),
            Step(3, "Seal big cuts", "Protect large pruning wounds with a wound sealant."),
            Step(14, "Prune late and dry", "Prune in dry weather, late in dormancy, to keep spores out of fresh cuts.")
        ]),
        DiseaseGuide("Isariopsis leaf spot", aka: ["leaf blight isariopsis", "isariopsis"],
            cause: "fungus (Pseudocercospora vitis)",
                     sign: "Angular dark-brown spots on grape leaves that can merge and dry the leaf.", [
            Step(1, "Remove spotted leaves", "Pick them off and bin them."),
            Step(3, "Thin the canopy", "Remove extra shoots so the leaves dry quickly."),
            Step(4, "Spray copper or mancozeb", "Repeat every 10–14 days in humid weather."),
            Step(14, "Clear fallen leaves", "Remove litter under the vine.")
        ]),
        DiseaseGuide("Leaf scorch", aka: ["strawberry leaf scorch"], cause: "fungus (Diplocarpon earlianum)",
                     sign: "Many small purple spots on strawberry leaves that merge until the leaf looks burnt.", [
            Step(1, "Remove scorched leaves", "Cut off spotted leaves at the base."),
            Step(2, "Water the soil only", "Use drip or careful watering under the leaves."),
            Step(4, "Spray if it spreads", "A copper fungicide every 10 days while new spots appear."),
            Step(14, "Renew the bed", "After harvest, mow or trim old foliage and thin crowded runners.")
        ]),
        DiseaseGuide("Leaf spot", aka: ["brown spots", "brown spot", "spots on leaves"], cause: "fungus or bacteria",
                     sign: "Brown or black spots, often with a yellow halo, scattered on the leaves.", [
            Step(1, "Remove spotted leaves", "Snip them off with clean scissors and bin them."),
            Step(1, "Stop misting", "Wet leaves spread leaf spot. Water only the soil."),
            Step(3, "Give the plant space", "Move it away from other plants for better air flow."),
            Step(5, "Spray copper if spots keep coming",
                "Follow the label; most houseplants need just one or two rounds."),
            Step(10, "Compare new leaves", "If new growth stays clean, the problem is under control.")
        ]),
        DiseaseGuide("Grey mould", aka: ["botrytis", "gray mold", "grey mold", "fuzzy mould"],
            cause: "fungus (Botrytis cinerea)",
                     sign: "Soft brown rot covered in fluffy grey mould, on flowers, buds and fruit.", [
            Step(1, "Cut out every mouldy part",
                "Remove flowers, leaves and fruit with grey fuzz; bag them carefully."),
            Step(1, "Clear fallen petals", "Dead petals on the soil are where botrytis starts."),
            Step(2, "Lower humidity", "Increase air flow and stop misting."),
            Step(3, "Water in the morning", "Let the surface dry before night."),
            Step(7, "Watch new flowers", "Deadhead spent blooms promptly from now on.")
        ]),
        DiseaseGuide("Root rot", aka: ["rotten roots", "mushy stem", "mushy roots", "soggy soil"],
            cause: "fungi in waterlogged soil (Pythium, Phytophthora)",
                     sign: "Wilting despite wet soil, yellow leaves, a soft dark stem base and a sour smell.", [
            Step(1, "Unpot and inspect", "Healthy roots are firm and white; rotten ones are brown, mushy and smell."),
            Step(1, "Cut away rotten roots", "Trim back to firm tissue with clean scissors."),
            Step(1, "Repot in fresh, dry mix",
                "Use a pot with drainage holes and a free-draining mix; never reuse the old soil."),
            Step(2, "Hold off watering", "Wait until the top few centimetres are dry before the first watering."),
            Step(7, "Keep it in bright, indirect light", "No feeding until new leaves appear."),
            Step(21, "Check for new roots", "New growth means it has recovered; water less often than before.")
        ])
    ]

    private static let bacterialAndViral: [DiseaseGuide] = [
        DiseaseGuide("Bacterial spot", cause: "bacteria (Xanthomonas)",
                     sign: "Small dark, water-soaked spots on leaves and raised scabby spots on fruit.", [
            Step(1, "Remove spotted leaves and fruit",
                "Work only when leaves are dry; bacteria spread on wet hands and tools."),
            Step(1, "Disinfect tools", "Dip scissors in 70% alcohol between cuts."),
            Step(2, "Stop overhead watering", "Splashing water moves the bacteria."),
            Step(3, "Spray copper", "Copper slows spread; repeat every 7 days in warm, wet weather."),
            Step(14, "Use clean seed next time", "Buy certified seed and don't save seed from this plant.")
        ]),
        DiseaseGuide("Bacterial wilt", cause: "bacteria (Ralstonia / Erwinia)",
                     sign: "Sudden wilting of green leaves; a cut stem placed in water oozes milky threads.", [
            Step(1, "Do the glass test", "Cut a stem and hold it in water; milky streaming confirms bacterial wilt."),
            Step(1, "Remove the plant", "There is no cure; pull it with its roots and bin it."),
            Step(2, "Do not reuse the soil", "Throw away the potting mix and wash the pot with bleach solution."),
            Step(7, "Control beetles", "In cucumbers, cucumber beetles carry it; cover young plants with mesh.")
        ]),
        DiseaseGuide("Citrus greening", aka: ["huanglongbing", "haunglongbing", "hlb"],
            cause: "bacteria spread by psyllid insects",
                     sign: "Blotchy, uneven yellowing across leaf veins; small, lopsided, bitter fruit.", [
            Step(1, "Report it",
                "Citrus greening is a notifiable disease in many places; contact your local agriculture office."),
            Step(1, "Isolate the tree", "Keep it away from other citrus."),
            Step(2, "Check for psyllids",
                "Look for tiny insects and white waxy tubes on new shoots; spray horticultural oil."),
            Step(7, "Feed the tree well",
                "Balanced citrus feed with micronutrients slows decline but does not cure it."),
            Step(30, "Plan to replace", "Infected trees decline over a few years; replace with certified clean stock.")
        ]),
        DiseaseGuide("Mosaic virus", aka: ["tomato mosaic virus", "mosaic", "mottled leaves"],
            cause: "virus (Tobamovirus and others)",
                     sign: "Light and dark green mottling, puckered or narrow leaves and stunted growth.", [
            Step(1, "Isolate or remove the plant", "Viruses cannot be cured; remove badly affected plants."),
            Step(1, "Wash your hands", "Mosaic virus spreads on hands and tools; tobacco users should wash first."),
            Step(2, "Disinfect tools and pots", "Use a 10% bleach solution."),
            Step(5, "Control aphids", "Aphids spread many mosaic viruses; check nearby plants."),
            Step(14, "Choose resistant varieties", "Look for 'TMV' or 'ToMV' resistance on seed packets.")
        ]),
        DiseaseGuide("Yellow leaf curl virus", aka: ["tomato yellow leaf curl virus", "leaf curl virus"],
            cause: "virus spread by whiteflies",
                     sign: "Upward-curling, cupped leaves with yellow edges and a stunted, bushy top.", [
            Step(1, "Remove the infected plant",
                "It will not recover; bag it before moving it so whiteflies don't fly off."),
            Step(1, "Hang yellow sticky traps", "Catch the whiteflies that carry the virus."),
            Step(3, "Treat whiteflies", "Spray insecticidal soap or neem on leaf undersides every 5 days."),
            Step(14, "Protect new plants",
                "Cover young tomatoes with insect mesh and choose TYLCV-resistant varieties.")
        ])
    ]
}
