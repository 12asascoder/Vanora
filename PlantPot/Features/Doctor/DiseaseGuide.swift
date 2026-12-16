// swiftlint:disable line_length file_length type_body_length
import Foundation

/// Every disease or problem the app can name, with its own day-by-day next steps.
/// Matched from Core ML labels (`Tomato___Early_blight`), symptom chips and typed notes.
struct DiseaseGuide: Sendable {
    struct Step: Sendable {
        let day: Int
        let title: String
        let detail: String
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

    private init(_ name: String, aka: [String] = [], cause: String, sign: String, _ steps: [(Int, String, String)]) {
        self.name = name
        self.aliases = aka
        self.cause = cause
        self.sign = sign
        self.steps = steps.map { Step(day: $0.0, title: $0.1, detail: $0.2) }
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

    private static let fungal: [DiseaseGuide] = [
        DiseaseGuide("Early blight", cause: "fungus (Alternaria)",
                     sign: "Brown spots with target-like rings, starting on the oldest, lowest leaves.", [
            (1, "Remove the lowest spotted leaves", "Snip every ringed leaf from the bottom up and bin it; do not compost it."),
            (1, "Mulch the soil", "Spread straw or dry leaves on the soil so rain cannot splash spores onto leaves."),
            (2, "Water only the soil", "Water at the base in the morning so leaves stay dry through the night."),
            (3, "Spray a copper fungicide", "Cover both sides of the leaves; repeat every 7 days while new spots appear."),
            (7, "Feed lightly", "A weak, balanced feed helps; starved plants get early blight worse."),
            (10, "Check new growth", "If the top third stays clean, stop spraying and keep removing low spotted leaves.")
        ]),
        DiseaseGuide("Late blight", cause: "water mould (Phytophthora infestans)",
                     sign: "Greasy grey-green patches that turn brown fast, often with white fuzz underneath in damp weather.", [
            (1, "Isolate the plant now", "Late blight spreads by air in days. Move pots away from tomatoes and potatoes."),
            (1, "Cut out every blotched part", "Remove affected leaves and stems, seal them in a bag and bin them."),
            (2, "Spray a copper fungicide", "Protect the healthy leaves; repeat every 5–7 days while weather stays wet."),
            (3, "Keep leaves dry", "Stop overhead watering and give the plant space and air."),
            (5, "Decide on the plant", "If stems have black lesions, pull the whole plant; it will not recover."),
            (7, "Clean up", "Do not save seed or tubers from infected plants; wash pots and stakes.")
        ]),
        DiseaseGuide("Septoria leaf spot", cause: "fungus (Septoria lycopersici)",
                     sign: "Many small round spots with dark edges and pale grey centres, often with tiny black dots.", [
            (1, "Strip spotted lower leaves", "Remove them up to the first clean leaf and bin them."),
            (2, "Open up the plant", "Prune suckers and stake stems so air moves through the leaves."),
            (2, "Water early, at the soil", "Morning watering at the base keeps leaf surfaces dry."),
            (3, "Apply a fungicide", "Chlorothalonil or copper, every 7–10 days while spots keep appearing."),
            (14, "Rotate next season", "Do not grow tomatoes in the same soil or pot mix for two years.")
        ]),
        DiseaseGuide("Target spot", cause: "fungus (Corynespora cassiicola)",
                     sign: "Brown spots with light and dark rings and a yellow halo, on leaves and fruit.", [
            (1, "Remove ringed leaves", "Cut off spotted leaves and any marked fruit."),
            (2, "Thin dense foliage", "Remove crowded inner leaves; this fungus loves still, humid air."),
            (3, "Spray a protectant fungicide", "Copper or chlorothalonil, repeating every 7–10 days."),
            (5, "Lower humidity", "Space pots apart and avoid wetting leaves in the evening."),
            (10, "Check fruit", "Harvest healthy fruit early and drop any with sunken spots.")
        ]),
        DiseaseGuide("Leaf mold", aka: ["leaf mould"], cause: "fungus (Passalora fulva)",
                     sign: "Pale yellow patches on top of leaves with olive-green velvet mould underneath.", [
            (1, "Ventilate", "Leaf mold needs over 85% humidity. Open windows or run a fan near the plant."),
            (1, "Remove mouldy leaves", "Pick off leaves with velvet patches underneath."),
            (2, "Water in the morning only", "Keep humidity down overnight."),
            (4, "Spray if it spreads", "Use a copper or sulfur product on the undersides of leaves."),
            (10, "Grow resistant types next time", "Many tomato varieties are bred to resist leaf mold.")
        ]),
        DiseaseGuide("Powdery mildew", aka: ["white powder", "mildew"], cause: "fungi (Erysiphales)",
                     sign: "White, flour-like powder on leaves and stems that wipes off.", [
            (1, "Wipe off and remove the worst leaves", "Bin heavily coated leaves; wipe lightly dusted ones with a damp cloth."),
            (1, "Spray milk or baking soda", "1 part milk to 9 parts water, or 1 tsp baking soda + a drop of soap per litre, on both leaf sides."),
            (3, "Move to more light and air", "Mildew thrives in shade and still air, not in wet leaves."),
            (5, "Repeat the spray", "Spray again every 5–7 days until new leaves stay clean."),
            (7, "Cut back nitrogen", "Soft, fast new growth is most prone; pause high-nitrogen feeds.")
        ]),
        DiseaseGuide("Downy mildew", cause: "water mould (Peronosporaceae)",
                     sign: "Yellow, angular patches on top of leaves with grey-purple fuzz underneath.", [
            (1, "Remove infected leaves", "Bin them; spores spread with water splash and wind."),
            (2, "Water at the base, early", "Downy mildew needs wet leaves to infect."),
            (2, "Improve air flow", "Space plants and prune crowded growth."),
            (3, "Spray copper", "Cover leaf undersides; repeat every 7 days in damp weather."),
            (10, "Clear debris", "Remove fallen leaves where the mould survives.")
        ]),
        DiseaseGuide("Rust", aka: ["orange spots", "orange powder"], cause: "rust fungi (Pucciniales)",
                     sign: "Orange, brown or yellow powdery pustules, mostly on the undersides of leaves.", [
            (1, "Remove leaves with pustules", "Pick them off carefully so the spores do not fly; bag them."),
            (2, "Keep leaves dry", "Water the soil only and avoid misting."),
            (3, "Spray sulfur or a rust fungicide", "Repeat every 7–10 days while new pustules appear."),
            (7, "Thin the plant", "More air between leaves slows the next round."),
            (14, "Clear fallen leaves", "Rust survives on debris; keep the pot surface clean.")
        ]),
        DiseaseGuide("Common rust", aka: ["common rust"], cause: "fungus (Puccinia sorghi)",
                     sign: "Brick-red, powdery pustules on both sides of corn leaves.", [
            (1, "Check how far up it is", "Rust on lower leaves after tasselling rarely hurts the harvest."),
            (2, "Remove the worst leaves", "Strip heavily covered lower leaves."),
            (3, "Spray only young plants", "If pustules reach the upper leaves before tasselling, use a labelled fungicide."),
            (10, "Plant resistant corn next time", "Resistant hybrids are the main control.")
        ]),
        DiseaseGuide("Northern leaf blight", cause: "fungus (Exserohilum turcicum)",
                     sign: "Long, cigar-shaped grey-green to tan lesions on corn leaves.", [
            (1, "Remove lesioned leaves", "Take off lower leaves with cigar-shaped lesions."),
            (3, "Fungicide before tasselling", "If lesions reach the ear leaf early, spray a labelled fungicide."),
            (7, "Keep spacing open", "Dense planting holds dew longer."),
            (14, "Clear stalks after harvest", "The fungus overwinters on corn debris; remove it.")
        ]),
        DiseaseGuide("Gray leaf spot", aka: ["cercospora", "grey leaf spot"], cause: "fungus (Cercospora zeae-maydis)",
                     sign: "Narrow, rectangular grey-tan spots running between the leaf veins.", [
            (1, "Remove spotted lower leaves", "Bin them; do not leave them on the soil."),
            (3, "Reduce leaf wetness", "Water at the base and avoid crowding."),
            (5, "Spray if it climbs", "Use a labelled fungicide if spots reach the upper leaves."),
            (14, "Rotate the spot", "Do not grow corn in the same soil next season.")
        ]),
        DiseaseGuide("Apple scab", cause: "fungus (Venturia inaequalis)",
                     sign: "Olive-green to black velvety spots on leaves and corky scabs on fruit.", [
            (1, "Pick off scabbed leaves and fruit", "Bin them to cut the spore load."),
            (3, "Prune for air", "Open the centre of the tree so leaves dry quickly after rain."),
            (4, "Spray sulfur or captan", "Most effective from bud break; repeat every 7–10 days in wet spells."),
            (14, "Rake fallen leaves", "The fungus overwinters in leaf litter; remove or shred it in autumn.")
        ]),
        DiseaseGuide("Black rot", cause: "fungus (Botryosphaeria / Guignardia)",
                     sign: "Brown leaf spots with purple edges ('frog-eye'), rotting fruit that dries into black mummies.", [
            (1, "Remove mummified fruit", "Pick every shrivelled black fruit off the plant and the ground."),
            (2, "Cut out cankered wood", "Prune dead or sunken branches 15 cm below the damage; disinfect the blades."),
            (4, "Spray a fungicide", "Captan or myclobutanil from bloom, every 10–14 days in wet weather."),
            (14, "Clean up in autumn", "Remove all mummies and prunings before winter.")
        ]),
        DiseaseGuide("Cedar apple rust", cause: "fungus (Gymnosporangium juniperi-virginianae)",
                     sign: "Bright yellow-orange spots on apple leaves, sometimes with tiny tubes underneath.", [
            (1, "Remove badly spotted leaves", "Light spotting is cosmetic; remove only heavy clusters."),
            (3, "Look for nearby junipers", "The fungus needs junipers or red cedars; remove orange galls from them in spring."),
            (5, "Spray in spring", "Myclobutanil or sulfur from pink bud through petal fall."),
            (14, "Choose resistant apples", "Many varieties resist this rust.")
        ]),
        DiseaseGuide("Black measles", aka: ["esca"], cause: "trunk fungi (Phaeomoniella and others)",
                     sign: "Tiger-stripe yellow or red bands between grape-leaf veins and dark speckled berries.", [
            (1, "Mark the vine", "Esca lives in the wood; note which vines show stripes."),
            (3, "Cut back to clean wood", "In dry weather, prune out dead arms until the cut shows no dark streaks."),
            (3, "Seal big cuts", "Protect large pruning wounds with a wound sealant."),
            (14, "Prune late and dry", "Prune in dry weather, late in dormancy, to keep spores out of fresh cuts.")
        ]),
        DiseaseGuide("Isariopsis leaf spot", aka: ["leaf blight isariopsis", "isariopsis"], cause: "fungus (Pseudocercospora vitis)",
                     sign: "Angular dark-brown spots on grape leaves that can merge and dry the leaf.", [
            (1, "Remove spotted leaves", "Pick them off and bin them."),
            (3, "Thin the canopy", "Remove extra shoots so the leaves dry quickly."),
            (4, "Spray copper or mancozeb", "Repeat every 10–14 days in humid weather."),
            (14, "Clear fallen leaves", "Remove litter under the vine.")
        ]),
        DiseaseGuide("Leaf scorch", aka: ["strawberry leaf scorch"], cause: "fungus (Diplocarpon earlianum)",
                     sign: "Many small purple spots on strawberry leaves that merge until the leaf looks burnt.", [
            (1, "Remove scorched leaves", "Cut off spotted leaves at the base."),
            (2, "Water the soil only", "Use drip or careful watering under the leaves."),
            (4, "Spray if it spreads", "A copper fungicide every 10 days while new spots appear."),
            (14, "Renew the bed", "After harvest, mow or trim old foliage and thin crowded runners.")
        ]),
        DiseaseGuide("Leaf spot", aka: ["brown spots", "brown spot", "spots on leaves"], cause: "fungus or bacteria",
                     sign: "Brown or black spots, often with a yellow halo, scattered on the leaves.", [
            (1, "Remove spotted leaves", "Snip them off with clean scissors and bin them."),
            (1, "Stop misting", "Wet leaves spread leaf spot. Water only the soil."),
            (3, "Give the plant space", "Move it away from other plants for better air flow."),
            (5, "Spray copper if spots keep coming", "Follow the label; most houseplants need just one or two rounds."),
            (10, "Compare new leaves", "If new growth stays clean, the problem is under control.")
        ]),
        DiseaseGuide("Grey mould", aka: ["botrytis", "gray mold", "grey mold", "fuzzy mould"], cause: "fungus (Botrytis cinerea)",
                     sign: "Soft brown rot covered in fluffy grey mould, on flowers, buds and fruit.", [
            (1, "Cut out every mouldy part", "Remove flowers, leaves and fruit with grey fuzz; bag them carefully."),
            (1, "Clear fallen petals", "Dead petals on the soil are where botrytis starts."),
            (2, "Lower humidity", "Increase air flow and stop misting."),
            (3, "Water in the morning", "Let the surface dry before night."),
            (7, "Watch new flowers", "Deadhead spent blooms promptly from now on.")
        ]),
        DiseaseGuide("Root rot", aka: ["rotten roots", "mushy stem", "mushy roots", "soggy soil"], cause: "fungi in waterlogged soil (Pythium, Phytophthora)",
                     sign: "Wilting despite wet soil, yellow leaves, a soft dark stem base and a sour smell.", [
            (1, "Unpot and inspect", "Healthy roots are firm and white; rotten ones are brown, mushy and smell."),
            (1, "Cut away rotten roots", "Trim back to firm tissue with clean scissors."),
            (1, "Repot in fresh, dry mix", "Use a pot with drainage holes and a free-draining mix; never reuse the old soil."),
            (2, "Hold off watering", "Wait until the top few centimetres are dry before the first watering."),
            (7, "Keep it in bright, indirect light", "No feeding until new leaves appear."),
            (21, "Check for new roots", "New growth means it has recovered; water less often than before.")
        ])
    ]

    private static let bacterialAndViral: [DiseaseGuide] = [
        DiseaseGuide("Bacterial spot", cause: "bacteria (Xanthomonas)",
                     sign: "Small dark, water-soaked spots on leaves and raised scabby spots on fruit.", [
            (1, "Remove spotted leaves and fruit", "Work only when leaves are dry; bacteria spread on wet hands and tools."),
            (1, "Disinfect tools", "Dip scissors in 70% alcohol between cuts."),
            (2, "Stop overhead watering", "Splashing water moves the bacteria."),
            (3, "Spray copper", "Copper slows spread; repeat every 7 days in warm, wet weather."),
            (14, "Use clean seed next time", "Buy certified seed and don't save seed from this plant.")
        ]),
        DiseaseGuide("Bacterial wilt", cause: "bacteria (Ralstonia / Erwinia)",
                     sign: "Sudden wilting of green leaves; a cut stem placed in water oozes milky threads.", [
            (1, "Do the glass test", "Cut a stem and hold it in water; milky streaming confirms bacterial wilt."),
            (1, "Remove the plant", "There is no cure; pull it with its roots and bin it."),
            (2, "Do not reuse the soil", "Throw away the potting mix and wash the pot with bleach solution."),
            (7, "Control beetles", "In cucumbers, cucumber beetles carry it; cover young plants with mesh.")
        ]),
        DiseaseGuide("Citrus greening", aka: ["huanglongbing", "haunglongbing", "hlb"], cause: "bacteria spread by psyllid insects",
                     sign: "Blotchy, uneven yellowing across leaf veins; small, lopsided, bitter fruit.", [
            (1, "Report it", "Citrus greening is a notifiable disease in many places; contact your local agriculture office."),
            (1, "Isolate the tree", "Keep it away from other citrus."),
            (2, "Check for psyllids", "Look for tiny insects and white waxy tubes on new shoots; spray horticultural oil."),
            (7, "Feed the tree well", "Balanced citrus feed with micronutrients slows decline but does not cure it."),
            (30, "Plan to replace", "Infected trees decline over a few years; replace with certified clean stock.")
        ]),
        DiseaseGuide("Mosaic virus", aka: ["tomato mosaic virus", "mosaic", "mottled leaves"], cause: "virus (Tobamovirus and others)",
                     sign: "Light and dark green mottling, puckered or narrow leaves and stunted growth.", [
            (1, "Isolate or remove the plant", "Viruses cannot be cured; remove badly affected plants."),
            (1, "Wash your hands", "Mosaic virus spreads on hands and tools; tobacco users should wash first."),
            (2, "Disinfect tools and pots", "Use a 10% bleach solution."),
            (5, "Control aphids", "Aphids spread many mosaic viruses; check nearby plants."),
            (14, "Choose resistant varieties", "Look for 'TMV' or 'ToMV' resistance on seed packets.")
        ]),
        DiseaseGuide("Yellow leaf curl virus", aka: ["tomato yellow leaf curl virus", "leaf curl virus"], cause: "virus spread by whiteflies",
                     sign: "Upward-curling, cupped leaves with yellow edges and a stunted, bushy top.", [
            (1, "Remove the infected plant", "It will not recover; bag it before moving it so whiteflies don't fly off."),
            (1, "Hang yellow sticky traps", "Catch the whiteflies that carry the virus."),
            (3, "Treat whiteflies", "Spray insecticidal soap or neem on leaf undersides every 5 days."),
            (14, "Protect new plants", "Cover young tomatoes with insect mesh and choose TYLCV-resistant varieties.")
        ])
    ]

    private static let pests: [DiseaseGuide] = [
        DiseaseGuide("Spider mites", aka: ["two spotted spider mite", "webbing", "spider mite"], cause: "mites (Tetranychus)",
                     sign: "Fine pale speckling on leaves, dull or bronzed foliage and fine webbing.", [
            (1, "Rinse the plant", "Shower leaves, especially the undersides, to knock mites off."),
            (1, "Isolate it", "Mites walk and drift to neighbouring plants."),
            (2, "Spray insecticidal soap or neem", "Coat leaf undersides thoroughly."),
            (5, "Repeat", "Spray again every 5 days for three rounds to catch newly hatched mites."),
            (7, "Raise humidity", "Mites love dry air; group plants or use a pebble tray."),
            (14, "Tap test", "Tap a leaf over white paper; moving specks mean another round.")
        ]),
        DiseaseGuide("Aphids", aka: ["curling", "curled leaves", "sticky leaves", "greenfly"], cause: "sap-sucking insects",
                     sign: "Clusters of small green, black or white insects on new shoots; curled, sticky leaves.", [
            (1, "Blast them off", "Spray a strong jet of water on shoots and leaf undersides."),
            (2, "Spray insecticidal soap", "Direct contact is needed; spray the clusters."),
            (4, "Pinch off heavy clusters", "Remove badly infested tips."),
            (6, "Repeat the soap spray", "Aphids breed fast; a second round catches the next generation."),
            (10, "Ease off nitrogen", "Soft, lush growth attracts them.")
        ]),
        DiseaseGuide("Mealybugs", aka: ["mealybug", "white cotton", "cottony"], cause: "sap-sucking insects",
                     sign: "White cottony clumps in leaf joints and under leaves; sticky residue.", [
            (1, "Isolate the plant", "Mealybugs crawl to nearby plants."),
            (1, "Dab them with alcohol", "Use a cotton bud dipped in 70% rubbing alcohol on every clump."),
            (2, "Spray neem or insecticidal soap", "Cover joints, stems and leaf undersides."),
            (7, "Repeat weekly", "Check and treat weekly for a month; eggs hatch in waves."),
            (14, "Check the roots", "Root mealybugs look like white dust on roots; repot in fresh mix if present.")
        ]),
        DiseaseGuide("Scale insects", aka: ["scale", "brown bumps"], cause: "armoured or soft scale insects",
                     sign: "Small brown or tan bumps stuck to stems and leaf veins; sticky leaves.", [
            (1, "Scrape them off", "Use a fingernail or soft toothbrush dipped in soapy water."),
            (2, "Wipe with alcohol", "Wipe stems and veins with 70% alcohol on a cloth."),
            (3, "Spray horticultural oil", "Oil smothers young crawlers; test on one leaf first."),
            (10, "Repeat", "Treat every 10 days for at least three rounds.")
        ]),
        DiseaseGuide("Whiteflies", aka: ["whitefly", "tiny white flies"], cause: "sap-sucking insects",
                     sign: "Tiny white insects that fly up when the plant is touched; yellowing, sticky leaves.", [
            (1, "Hang yellow sticky traps", "Place them just above the plant."),
            (1, "Vacuum or rinse", "Gently vacuum adults or rinse leaf undersides."),
            (2, "Spray insecticidal soap or neem", "Focus on leaf undersides, where eggs and nymphs sit."),
            (5, "Repeat every 5 days", "Three rounds break the life cycle."),
            (14, "Check new plants", "Inspect new plants before bringing them home.")
        ]),
        DiseaseGuide("Thrips", aka: ["thrip", "silver streaks"], cause: "tiny rasping insects",
                     sign: "Silvery streaks and black specks on leaves; distorted flowers.", [
            (1, "Shower the plant", "Rinse leaves and flowers well."),
            (1, "Remove damaged flowers", "Thrips hide inside blooms."),
            (2, "Blue sticky traps", "Thrips are drawn to blue."),
            (3, "Spray spinosad or neem", "Repeat every 5–7 days for three rounds."),
            (14, "Top-dress the soil", "Thrips pupate in soil; replace the top 2 cm of mix.")
        ]),
        DiseaseGuide("Fungus gnats", aka: ["gnats", "small flies in soil"], cause: "larvae in constantly wet soil",
                     sign: "Small black flies around the pot; larvae feed on roots in wet soil.", [
            (1, "Let the soil dry", "Allow the top 3–5 cm to dry fully between waterings."),
            (1, "Yellow sticky traps", "Push one into the soil to catch adults."),
            (3, "Water from below", "Bottom-watering keeps the surface dry."),
            (5, "Treat the larvae", "Water with a BTI (mosquito bits) soak or a 1:4 hydrogen peroxide solution."),
            (14, "Cover the soil", "A layer of sand or grit stops adults laying eggs.")
        ]),
        DiseaseGuide("Caterpillars", aka: ["holes", "chewed", "bitten", "eaten leaves"], cause: "moth and butterfly larvae",
                     sign: "Holes and ragged edges on leaves, droppings on leaves below.", [
            (1, "Hand-pick them", "Check leaf undersides at dusk and remove caterpillars and egg clusters."),
            (2, "Spray Bt if many", "Bacillus thuringiensis only affects caterpillars."),
            (4, "Check again", "Look under leaves for new eggs."),
            (7, "Net the plant", "Fine mesh keeps moths from laying eggs.")
        ]),
        DiseaseGuide("Leaf miners", aka: ["leafminer", "squiggly lines", "tunnels"], cause: "fly larvae tunnelling inside leaves",
                     sign: "Winding pale trails or blotches inside the leaf.", [
            (1, "Remove mined leaves", "Pick and bin leaves with tunnels; larvae are inside."),
            (2, "Squash visible larvae", "On lightly mined leaves, pinch the end of the trail."),
            (3, "Yellow sticky traps", "Catch the adult flies."),
            (7, "Spray neem", "Neem slows new larvae; repeat weekly.")
        ]),
        DiseaseGuide("Sooty mold", aka: ["sooty mould", "black coating"], cause: "fungus growing on insect honeydew",
                     sign: "Black, soot-like film on leaves that wipes off.", [
            (1, "Find the insect", "Sooty mold grows on honeydew from aphids, scale, mealybugs or whiteflies."),
            (1, "Wipe the leaves", "Clean with a soft cloth and mild soapy water."),
            (2, "Treat the insects", "Follow the steps for the pest you find."),
            (10, "Check for fresh stickiness", "No new stickiness means the problem is solved.")
        ])
    ]

    private static let careProblems: [DiseaseGuide] = [
        DiseaseGuide("Overwatering stress", aka: ["overwatering", "yellow leaves", "yellowing", "waterlogged"], cause: "too much water, too little air at the roots",
                     sign: "Soft yellow lower leaves, damp soil that never dries, sometimes drooping.", [
            (1, "Stop watering", "Let the top half of the soil dry out completely."),
            (1, "Check drainage", "Empty saucers and make sure the pot has holes."),
            (3, "Feel the roots", "If the stem base is soft or smells sour, follow the root rot steps."),
            (7, "Water by checking first", "Only water when a finger pushed 3 cm in comes out dry."),
            (14, "Remove old yellow leaves", "They will not turn green again; new growth should be healthy.")
        ]),
        DiseaseGuide("Underwatering stress", aka: ["underwatering", "wilting", "wilt", "droop", "limp", "dry soil", "crispy"], cause: "too little water",
                     sign: "Limp or crispy leaves, dry soil pulling away from the pot edge.", [
            (1, "Soak the pot", "Stand it in water for 20–30 minutes until the soil is evenly wet, then drain."),
            (2, "Trim crispy tips", "Cut dead tips with clean scissors."),
            (3, "Set a watering rhythm", "Check soil every 3–4 days; water when the top 2–3 cm are dry."),
            (7, "Consider a bigger pot", "Roots circling the pot dry it fast; repot one size up.")
        ]),
        DiseaseGuide("Sunburn", aka: ["sunscald", "scorched", "bleached", "burnt leaves"], cause: "sudden strong sun",
                     sign: "Pale, bleached or brown crispy patches on the side facing the sun.", [
            (1, "Move it out of direct sun", "Give it bright, indirect light."),
            (2, "Leave damaged leaves for now", "They still feed the plant; trim only fully dead parts."),
            (7, "Re-introduce sun slowly", "Increase direct sun by an hour every few days."),
            (14, "Water consistently", "Heat-stressed plants need steady moisture.")
        ]),
        DiseaseGuide("Nutrient deficiency", aka: ["chlorosis", "pale leaves", "pale new leaves"], cause: "missing nutrients or wrong soil pH",
                     sign: "Pale or yellow leaves with green veins, or overall pale, slow growth.", [
            (1, "Check where the yellow is", "Old leaves yellow: nitrogen. New leaves yellow with green veins: iron or magnesium."),
            (2, "Flush the soil", "Run plenty of water through the pot to clear salt build-up."),
            (3, "Feed at half strength", "Use a balanced feed with micronutrients."),
            (14, "Repot if old", "Mix older than a year is spent; repot in fresh mix.")
        ]),
        DiseaseGuide("Cold damage", aka: ["frost", "cold", "chilled"], cause: "temperatures below the plant's range",
                     sign: "Dark, water-soaked or blackened leaves after a cold night.", [
            (1, "Move it somewhere warm", "Away from cold windows, doors and air-conditioning."),
            (2, "Don't prune yet", "Damaged leaves protect the inner growth for now."),
            (7, "Trim dead tissue", "Once new growth starts, cut back the dead parts.")
        ]),
        DiseaseGuide("Healthy", cause: "no problem found",
                     sign: "Leaves look vibrant with no active signs of pests or disease.", [
            (1, "Keep the usual care", "Water when the top soil is dry and keep the plant in its usual light."),
            (7, "Wipe the leaves", "Dust-free leaves catch more light."),
            (14, "Do a quick check", "Look under the leaves every couple of weeks to catch pests early.")
        ])
    ]
}
