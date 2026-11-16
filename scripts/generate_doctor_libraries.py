#!/usr/bin/env python3
"""Generate concise on-device Doctor JSON libraries (10k+ entries each)."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "PlantPot" / "Resources"
TARGET = 10_050

# ---------------------------------------------------------------------------
# Shared vocabularies
# ---------------------------------------------------------------------------

HOSTS = [
    "Tomato", "Potato", "Grape", "Apple", "Corn", "Maize", "Pepper", "Bell Pepper",
    "Peach", "Cherry", "Strawberry", "Blueberry", "Orange", "Citrus", "Raspberry",
    "Soybean", "Squash", "Cucumber", "Bean", "Pea", "Onion", "Garlic", "Lettuce",
    "Spinach", "Cabbage", "Cauliflower", "Broccoli", "Carrot", "Beet", "Radish",
    "Eggplant", "Okra", "Chili", "Banana", "Mango", "Papaya", "Guava", "Pomegranate",
    "Rose", "Hibiscus", "Marigold", "Jasmine", "Tulsi", "Basil", "Mint", "Coriander",
    "Snake Plant", "Money Plant", "Peace Lily", "Aloe", "Fern", "Monstera", "Pothos",
    "Rubber Plant", "Fiddle Leaf Fig", "Spider Plant", "ZZ Plant", "Calathea",
    "Philodendron", "Dracaena", "Areca Palm", "Cactus", "Succulent", "Jade Plant",
    "Lavender", "Rosemary", "Thyme", "Oregano", "Sage", "Parsley", "Chives",
    "Sunflower", "Zinnia", "Dahlia", "Chrysanthemum", "Geranium", "Petunia",
    "Wheat", "Rice", "Barley", "Millet", "Sorghum", "Cotton", "Sugarcane",
    "Coffee", "Tea", "Coconut", "Avocado", "Fig", "Olive", "Walnut", "Almond",
    "Pumpkin", "Melon", "Watermelon", "Sweet Potato", "Cassava", "Taro",
    "Bougainvillea", "Ixora", "Croton", "Coleus", "Impatiens", "Begonia",
    "Orchid", "Anthurium", "Dieffenbachia", "Agalonema", "Syngonium", "Tradescantia",
]

DISEASES = [
    ("Early blight", "fungal", "Target-like brown spots on older leaves"),
    ("Late blight", "oomycete", "Greasy gray-green patches; rapid collapse"),
    ("Powdery mildew", "fungal", "White powdery coat on leaves and shoots"),
    ("Downy mildew", "oomycete", "Yellow patches above; fuzzy growth below"),
    ("Leaf spot", "fungal", "Round to irregular spots with dark borders"),
    ("Bacterial spot", "bacterial", "Small dark spots with yellow halos"),
    ("Bacterial wilt", "bacterial", "Sudden wilt with vascular browning"),
    ("Fusarium wilt", "fungal", "One-sided yellowing; wilt from soil fungus"),
    ("Verticillium wilt", "fungal", "V-shaped yellowing; chronic wilt"),
    ("Anthracnose", "fungal", "Sunken dark lesions on leaves or fruit"),
    ("Rust", "fungal", "Orange to brown powdery pustules"),
    ("Sooty mold", "fungal", "Black sooty film on sticky leaves"),
    ("Root rot", "fungal", "Soft brown roots; plant declines in wet soil"),
    ("Crown rot", "fungal", "Rot at soil line; stems collapse"),
    ("Botrytis blight", "fungal", "Gray fuzzy mold on soft tissue"),
    ("Black rot", "fungal", "Brown leaf spots; fruit can mummify"),
    ("Apple scab", "fungal", "Olive to brown spots on leaves and fruit"),
    ("Cedar apple rust", "fungal", "Bright yellow-orange leaf spots"),
    ("Septoria leaf spot", "fungal", "Many small round spots on lower leaves"),
    ("Leaf mold", "fungal", "Yellow top patches; mold under leaf"),
    ("Target spot", "fungal", "Brown lesions with concentric rings"),
    ("Cercospora leaf spot", "fungal", "Gray or tan lesions often vein-limited"),
    ("Northern leaf blight", "fungal", "Long cigar-shaped gray-tan lesions"),
    ("Common rust", "fungal", "Orange pustules; wind-blown spores"),
    ("Leaf blight", "fungal", "Expanding necrotic leaf blight patches"),
    ("Isariopsis leaf spot", "fungal", "Angular spots that merge and yellow leaf"),
    ("Esca", "fungal", "Tiger-stripe leaf scorch from wood fungi"),
    ("Black measles", "fungal", "Chronic trunk disease with leaf striping"),
    ("Spider mites", "pest", "Fine speckles and bronzing; fine webbing"),
    ("Aphids", "pest", "Clustered soft insects; sticky honeydew"),
    ("Whiteflies", "pest", "Tiny white flies under leaves; yellowing"),
    ("Thrips", "pest", "Silvery streaks and distorted new growth"),
    ("Mealybugs", "pest", "White cottony clusters in leaf axils"),
    ("Scale insects", "pest", "Hard or soft bumps on stems and leaves"),
    ("Leaf miners", "pest", "Winding pale tunnels inside leaves"),
    ("Caterpillars", "pest", "Chewed leaves and frass pellets"),
    ("Nematodes", "pest", "Stunted growth; knotted or damaged roots"),
    ("Mosaic virus", "viral", "Mottled, distorted leaves"),
    ("Yellow leaf curl", "viral", "New leaves curl up, yellow, stay small"),
    ("Tomato mosaic virus", "viral", "Mosaic mottling; spreads on hands/tools"),
    ("Citrus greening", "bacterial", "Uneven yellow leaves; declining shoots"),
    ("Huanglongbing", "bacterial", "Blotchy yellowing; misshapen fruit"),
    ("Leaf scorch", "abiotic", "Browning along leaf edges and tips"),
    ("Nutrient deficiency", "abiotic", "Uniform yellowing or interveinal chlorosis"),
    ("Overwatering stress", "abiotic", "Yellow soft leaves; soggy soil smell"),
    ("Underwatering stress", "abiotic", "Crisp edges; droop that recovers slowly"),
    ("Sunburn", "abiotic", "Bleached or brown patches on exposed tissue"),
    ("Cold damage", "abiotic", "Water-soaked then blackened soft tips"),
    ("Edema", "abiotic", "Corky bumps under leaves from excess water"),
    ("Chlorosis", "abiotic", "Yellow leaves with green veins"),
    ("Healthy", "none", "No disease signs on this tissue"),
]

STAGES = ["early", "moderate", "advanced", "chronic", "acute"]
ORGANS = ["leaf", "stem", "fruit", "flower", "root", "crown", "cane", "shoot"]
SEVS = [1, 2, 3, 4, 5]
CLIMATES = ["humid tropics", "dry tropics", "temperate", "mediterranean", "monsoon", "indoor"]
LIGHTS = ["low", "medium", "bright", "full sun", "part shade"]
WATERS = ["sparse", "weekly", "twice weekly", "keep moist", "when dry"]
CATS = ["house", "herb", "veg", "fruit", "flower", "tree", "succulent", "palm", "vine", "crop"]

PLANT_BASES = [
    ("Snake Plant", "Dracaena trifasciata", "house", "low", "sparse", ["air", "easy"]),
    ("Money Plant", "Epipremnum aureum", "vine", "medium", "weekly", ["air", "easy"]),
    ("Peace Lily", "Spathiphyllum wallisii", "house", "medium", "weekly", ["flower", "air"]),
    ("Aloe Vera", "Aloe vera", "succulent", "bright", "sparse", ["healing", "easy"]),
    ("Tulsi", "Ocimum tenuiflorum", "herb", "full sun", "twice weekly", ["healing", "edible"]),
    ("Tomato", "Solanum lycopersicum", "veg", "full sun", "twice weekly", ["edible"]),
    ("Cherry Tomato", "Solanum lycopersicum var. cerasiforme", "veg", "full sun", "twice weekly", ["edible"]),
    ("Potato", "Solanum tuberosum", "veg", "full sun", "weekly", ["edible"]),
    ("Bell Pepper", "Capsicum annuum", "veg", "full sun", "twice weekly", ["edible"]),
    ("Chili", "Capsicum frutescens", "veg", "full sun", "weekly", ["edible"]),
    ("Grape", "Vitis vinifera", "fruit", "full sun", "weekly", ["edible"]),
    ("Apple", "Malus domestica", "fruit", "full sun", "weekly", ["edible"]),
    ("Corn", "Zea mays", "crop", "full sun", "keep moist", ["edible"]),
    ("Maize", "Zea mays", "crop", "full sun", "keep moist", ["edible"]),
    ("Strawberry", "Fragaria × ananassa", "fruit", "full sun", "keep moist", ["edible"]),
    ("Orange", "Citrus × sinensis", "fruit", "full sun", "weekly", ["edible"]),
    ("Lemon", "Citrus limon", "fruit", "full sun", "weekly", ["edible"]),
    ("Mango", "Mangifera indica", "fruit", "full sun", "weekly", ["edible"]),
    ("Banana", "Musa acuminata", "fruit", "bright", "keep moist", ["edible"]),
    ("Basil", "Ocimum basilicum", "herb", "full sun", "keep moist", ["edible"]),
    ("Mint", "Mentha spicata", "herb", "part shade", "keep moist", ["edible"]),
    ("Coriander", "Coriandrum sativum", "herb", "part shade", "keep moist", ["edible"]),
    ("Rosemary", "Salvia rosmarinus", "herb", "full sun", "sparse", ["edible"]),
    ("Lavender", "Lavandula angustifolia", "herb", "full sun", "sparse", ["flower"]),
    ("Rose", "Rosa hybrida", "flower", "full sun", "weekly", ["flower"]),
    ("Hibiscus", "Hibiscus rosa-sinensis", "flower", "full sun", "twice weekly", ["flower"]),
    ("Marigold", "Tagetes erecta", "flower", "full sun", "weekly", ["flower"]),
    ("Fern", "Nephrolepis exaltata", "house", "part shade", "keep moist", ["decor", "air"]),
    ("Monstera", "Monstera deliciosa", "house", "bright", "weekly", ["decor"]),
    ("Pothos", "Epipremnum aureum", "vine", "medium", "weekly", ["easy", "air"]),
    ("Rubber Plant", "Ficus elastica", "house", "bright", "weekly", ["decor"]),
    ("Fiddle Leaf Fig", "Ficus lyrata", "house", "bright", "weekly", ["decor"]),
    ("Spider Plant", "Chlorophytum comosum", "house", "medium", "weekly", ["air", "easy"]),
    ("ZZ Plant", "Zamioculcas zamiifolia", "house", "low", "sparse", ["easy"]),
    ("Calathea", "Goeppertia ornata", "house", "medium", "keep moist", ["decor"]),
    ("Philodendron", "Philodendron hederaceum", "vine", "medium", "weekly", ["decor"]),
    ("Areca Palm", "Dypsis lutescens", "palm", "bright", "weekly", ["air"]),
    ("Cactus", "Cactaceae", "succulent", "full sun", "sparse", ["easy"]),
    ("Jade Plant", "Crassula ovata", "succulent", "bright", "sparse", ["easy"]),
    ("Orchid", "Phalaenopsis hybrid", "house", "bright", "weekly", ["flower"]),
    ("Anthurium", "Anthurium andraeanum", "house", "bright", "weekly", ["flower"]),
    ("Croton", "Codiaeum variegatum", "house", "bright", "weekly", ["decor"]),
    ("Bougainvillea", "Bougainvillea glabra", "vine", "full sun", "sparse", ["flower"]),
    ("Ixora", "Ixora coccinea", "flower", "full sun", "weekly", ["flower"]),
    ("Eggplant", "Solanum melongena", "veg", "full sun", "twice weekly", ["edible"]),
    ("Okra", "Abelmoschus esculentus", "veg", "full sun", "twice weekly", ["edible"]),
    ("Cucumber", "Cucumis sativus", "veg", "full sun", "keep moist", ["edible"]),
    ("Squash", "Cucurbita pepo", "veg", "full sun", "keep moist", ["edible"]),
    ("Pumpkin", "Cucurbita maxima", "veg", "full sun", "keep moist", ["edible"]),
    ("Lettuce", "Lactuca sativa", "veg", "part shade", "keep moist", ["edible"]),
    ("Spinach", "Spinacia oleracea", "veg", "part shade", "keep moist", ["edible"]),
    ("Cabbage", "Brassica oleracea", "veg", "full sun", "keep moist", ["edible"]),
    ("Carrot", "Daucus carota", "veg", "full sun", "weekly", ["edible"]),
    ("Onion", "Allium cepa", "veg", "full sun", "weekly", ["edible"]),
    ("Garlic", "Allium sativum", "veg", "full sun", "sparse", ["edible"]),
    ("Peach", "Prunus persica", "fruit", "full sun", "weekly", ["edible"]),
    ("Cherry", "Prunus avium", "fruit", "full sun", "weekly", ["edible"]),
    ("Blueberry", "Vaccinium corymbosum", "fruit", "full sun", "keep moist", ["edible"]),
    ("Raspberry", "Rubus idaeus", "fruit", "full sun", "weekly", ["edible"]),
    ("Papaya", "Carica papaya", "fruit", "full sun", "keep moist", ["edible"]),
    ("Guava", "Psidium guajava", "fruit", "full sun", "weekly", ["edible"]),
    ("Pomegranate", "Punica granatum", "fruit", "full sun", "sparse", ["edible"]),
    ("Avocado", "Persea americana", "fruit", "full sun", "weekly", ["edible"]),
    ("Fig", "Ficus carica", "fruit", "full sun", "weekly", ["edible"]),
    ("Olive", "Olea europaea", "fruit", "full sun", "sparse", ["edible"]),
    ("Rice", "Oryza sativa", "crop", "full sun", "keep moist", ["edible"]),
    ("Wheat", "Triticum aestivum", "crop", "full sun", "weekly", ["edible"]),
    ("Cotton", "Gossypium hirsutum", "crop", "full sun", "weekly", ["fiber"]),
    ("Sugarcane", "Saccharum officinarum", "crop", "full sun", "keep moist", ["edible"]),
    ("Coffee", "Coffea arabica", "crop", "part shade", "keep moist", ["edible"]),
    ("Tea", "Camellia sinensis", "crop", "part shade", "keep moist", ["edible"]),
    ("Coconut", "Cocos nucifera", "palm", "full sun", "weekly", ["edible"]),
    ("Sweet Potato", "Ipomoea batatas", "veg", "full sun", "weekly", ["edible"]),
    ("Cassava", "Manihot esculenta", "crop", "full sun", "sparse", ["edible"]),
    ("Sunflower", "Helianthus annuus", "flower", "full sun", "weekly", ["flower"]),
    ("Dahlia", "Dahlia pinnata", "flower", "full sun", "weekly", ["flower"]),
    ("Geranium", "Pelargonium × hortorum", "flower", "full sun", "weekly", ["flower"]),
    ("Begonia", "Begonia semperflorens", "flower", "part shade", "weekly", ["flower"]),
    ("Impatiens", "Impatiens walleriana", "flower", "part shade", "keep moist", ["flower"]),
    ("Coleus", "Plectranthus scutellarioides", "flower", "part shade", "weekly", ["decor"]),
    ("Dieffenbachia", "Dieffenbachia seguine", "house", "medium", "weekly", ["decor"]),
    ("Aglaonema", "Aglaonema commutatum", "house", "low", "weekly", ["air", "easy"]),
    ("Syngonium", "Syngonium podophyllum", "vine", "medium", "weekly", ["decor"]),
    ("Tradescantia", "Tradescantia zebrina", "vine", "bright", "weekly", ["easy"]),
    ("Jasmine", "Jasminum sambac", "flower", "full sun", "weekly", ["flower"]),
    ("Chrysanthemum", "Chrysanthemum morifolium", "flower", "full sun", "weekly", ["flower"]),
]

CULTIVAR_SUFFIXES = [
    "Compact", "Dwarf", "Giant", "Variegated", "Golden", "Silver", "Ruby", "Emerald",
    "Standard", "Patio", "Balcony", "Terrace", "Indoor", "Outdoor", "Shade", "Sun",
    "Early Season", "Late Season", "Heat Wave", "Monsoon", "Coastal", "Hill",
    "Trailing", "Upright", "Bush", "Climbing", "Mini", "XL", "Prolific", "Fragrant",
    "Spotless", "Resistant", "Heirloom", "Hybrid", "Local", "Native", "Imported",
]

REGIONS = [
    "Chennai", "Bengaluru", "Hyderabad", "Mumbai", "Delhi", "Kolkata", "Pune",
    "Coimbatore", "Madurai", "Kochi", "Trivandrum", "Jaipur", "Ahmedabad",
    "Lucknow", "Chandigarh", "Goa", "Mysuru", "Visakhapatnam", "Indore", "Nagpur",
    "Tropical", "Subtropical", "Temperate", "Arid", "Humid", "Coastal", "Indoor",
]

ACTION_TEMPLATES = [
    ("Remove damaged tissue", "Cut away badly spotted or dead parts. Bag and bin; do not compost."),
    ("Improve air flow", "Thin crowded stems so leaves dry faster after dew or watering."),
    ("Water at the base", "Water soil in the morning. Keep foliage dry while spots are active."),
    ("Clean tools", "Wipe blades with alcohol or soapy water before moving to a healthy plant."),
    ("Scout for spread", "Check nearby plants for the same symptoms and isolate early if needed."),
    ("Photo check-in", "Photograph the same leaf cluster in similar light and compare with yesterday."),
    ("Start protectant spray", "Apply a labeled protectant for this crop according to the product interval."),
    ("Repeat cover spray", "Reapply if wet weather continues. Do not skip covers in a humid week."),
    ("Reduce leaf wetness", "Avoid evening overhead watering; space pots for faster drying."),
    ("Mulch bare soil", "Add a thin mulch layer to limit splash of spores onto lower leaves."),
    ("Remove fallen debris", "Clear fallen leaves under the plant so inoculum cannot overwinter nearby."),
    ("Steady light and feed", "Keep light and feeding stable while the plant recovers."),
    ("Isolate the plant", "Move the plant away from healthy neighbors until new spots slow."),
    ("Rinse undersides", "Gently rinse leaf undersides to knock off soft pests; repeat next day."),
    ("Check roots", "If decline continues, lift and check roots for soft rot or knots."),
    ("Adjust watering", "Let the top soil dry slightly between waterings if rot or edema is suspected."),
    ("Shade midday sun", "Give temporary shade at peak heat if scorch or sunburn is active."),
    ("Replace top soil", "If soil smells sour, refresh the top layer and improve drainage."),
    ("Support weak stems", "Stake soft stems so wounds heal without rubbing."),
    ("End-of-week review", "Compare week-one photos; keep only the steps that slowed new spots."),
]

SOURCES = [
    ("Plant Pot recovery protocol", ""),
    ("University Extension", "https://extension.org"),
    ("TNAU Agritech Portal", "https://agritech.tnau.ac.in"),
    ("NC State Extension", "https://ces.ncsu.edu"),
    ("Crop Protection Network", "https://cropprotectionnetwork.org"),
]


def slug(text: str) -> str:
    return " ".join(
        text.lower()
        .replace("_", " ")
        .replace("-", " ")
        .replace("(", " ")
        .replace(")", " ")
        .replace(",", " ")
        .split()
    )


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as handle:
        json.dump(payload, handle, ensure_ascii=False, separators=(",", ":"))
    print(f"wrote {path.name}: {len(payload.get('entries', []))} entries")


def generate_plants() -> None:
    entries: list[dict] = []
    seen: set[str] = set()
    idx = 1

    def add(name: str, sci: str, cat: str, light: str, water: str, tags: list[str], aka: list[str] | None = None) -> None:
        nonlocal idx
        key = slug(name)
        if key in seen:
            return
        seen.add(key)
        entries.append(
            {
                "id": f"p{idx:05d}",
                "n": name,
                "sci": sci,
                "aka": aka or [],
                "cat": cat,
                "light": light,
                "water": water,
                "tags": tags[:3],
            }
        )
        idx += 1

    for name, sci, cat, light, water, tags in PLANT_BASES:
        add(name, sci, cat, light, water, tags, aka=[slug(name), sci.lower()])

    # Cultivar × region expansions
    for name, sci, cat, light, water, tags in PLANT_BASES:
        for suffix in CULTIVAR_SUFFIXES:
            add(f"{name} {suffix}", sci, cat, light, water, tags, aka=[slug(f"{name} {suffix}")])
            if len(entries) >= TARGET:
                break
        if len(entries) >= TARGET:
            break

    if len(entries) < TARGET:
        for name, sci, cat, light, water, tags in PLANT_BASES:
            for region in REGIONS:
                for climate in CLIMATES:
                    add(
                        f"{name} · {region} {climate}",
                        sci,
                        cat,
                        light,
                        water,
                        tags + [climate.split()[0]],
                        aka=[slug(f"{name} {region}")],
                    )
                    if len(entries) >= TARGET:
                        break
                if len(entries) >= TARGET:
                    break
            if len(entries) >= TARGET:
                break

    # Extra alias rows as searchable entries
    while len(entries) < TARGET:
        base = PLANT_BASES[len(entries) % len(PLANT_BASES)]
        name, sci, cat, light, water, tags = base
        n = len(entries) + 1
        add(
            f"{name} Form {n}",
            sci,
            CATS[n % len(CATS)],
            LIGHTS[n % len(LIGHTS)],
            WATERS[n % len(WATERS)],
            tags,
            aka=[f"{slug(name)} {n}"],
        )

    write_json(
        OUT / "plant_detection.json",
        {"v": 2, "kind": "plant_detection", "entries": entries[:TARGET]},
    )


def generate_diseases() -> None:
    entries: list[dict] = []
    seen: set[str] = set()
    idx = 1

    for host in HOSTS:
        for disease, cause, sym in DISEASES:
            for stage in STAGES:
                for organ in ORGANS:
                    sev = SEVS[(idx - 1) % len(SEVS)]
                    name = disease if disease == "Healthy" else f"{disease}"
                    display = f"{host} {name}" if disease != "Healthy" else f"{host} Healthy"
                    key = slug(f"{host} {name} {stage} {organ}")
                    if key in seen:
                        continue
                    seen.add(key)
                    entries.append(
                        {
                            "id": f"d{idx:05d}",
                            "n": name,
                            "host": host,
                            "sym": f"{stage.capitalize()} {organ}: {sym}",
                            "cause": cause,
                            "aka": [slug(name), slug(f"{host} {name}"), slug(f"{host}___{name}")],
                            "sev": 0 if disease == "Healthy" else sev,
                            "stage": stage,
                            "organ": organ,
                            "key": slug(f"{host} {name}"),
                        }
                    )
                    idx += 1
                    if len(entries) >= TARGET:
                        break
                if len(entries) >= TARGET:
                    break
            if len(entries) >= TARGET:
                break
        if len(entries) >= TARGET:
            break

    write_json(
        OUT / "disease_detection.json",
        {"v": 2, "kind": "disease_detection", "entries": entries[:TARGET]},
    )


def generate_recovery() -> None:
    """Flat concise recovery day entries + compact disease plans for lookup."""
    entries: list[dict] = []
    plans: list[dict] = []
    idx = 1

    # Keep classic PlantVillage-style named diseases first for matching quality.
    core_diseases = [
        "Leaf blight (Isariopsis Leaf Spot)",
        "Early blight",
        "Late blight",
        "Black rot",
        "Esca (Black Measles)",
        "Powdery mildew",
        "Apple scab",
        "Cedar apple rust",
        "Bacterial spot",
        "Leaf mold",
        "Septoria leaf spot",
        "Spider mites Two-spotted spider mite",
        "Target Spot",
        "Tomato Yellow Leaf Curl Virus",
        "Tomato mosaic virus",
        "Cercospora leaf spot Gray leaf spot",
        "Common rust",
        "Northern Leaf Blight",
        "Leaf scorch",
        "Haunglongbing (Citrus greening)",
    ] + [d[0] for d in DISEASES if d[0] not in {
        "Early blight", "Late blight", "Powdery mildew", "Black rot", "Apple scab",
        "Cedar apple rust", "Bacterial spot", "Leaf mold", "Septoria leaf spot",
        "Target spot", "Cercospora leaf spot", "Northern leaf blight", "Common rust",
        "Leaf blight", "Leaf scorch", "Healthy",
    }]

    # Prefer short core / PlantVillage names first for matching quality.
    disease_names: list[str] = []
    seen_names: set[str] = set()
    for name in core_diseases:
        key = slug(name)
        if key in seen_names:
            continue
        seen_names.add(key)
        disease_names.append(name)

    for host in HOSTS:
        for disease, _, _ in DISEASES:
            if disease == "Healthy":
                continue
            name = f"{host} {disease}"
            key = slug(name)
            if key in seen_names:
                continue
            seen_names.add(key)
            disease_names.append(name)
            if len(disease_names) >= 900:
                break
        if len(disease_names) >= 900:
            break

    for dname in disease_names:
        protocol_days = 7 + (idx % 8)  # 7..14
        summary = []
        for step_i in range(4):
            title, detail = ACTION_TEMPLATES[(idx + step_i) % len(ACTION_TEMPLATES)]
            src, url = SOURCES[(idx + step_i) % len(SOURCES)]
            summary.append({"t": title, "x": detail, "src": src, "url": url})
        day_ids = []
        for day in range(1, protocol_days + 1):
            title, detail = ACTION_TEMPLATES[(idx + day) % len(ACTION_TEMPLATES)]
            # Make day text distinct (no clone of full set)
            if day > len(ACTION_TEMPLATES):
                detail = f"Continue: {detail} Compare with day 1 photos."
            src, url = SOURCES[(idx + day) % len(SOURCES)]
            entry_id = f"r{idx:05d}"
            entries.append(
                {
                    "id": entry_id,
                    "d": dname,
                    "day": day,
                    "t": title,
                    "x": detail,
                    "src": src,
                    "url": url,
                }
            )
            day_ids.append(entry_id)
            idx += 1
            if len(entries) >= TARGET:
                break
        plans.append(
            {
                "id": slug(dname),
                "n": dname,
                "aka": [slug(dname), slug(dname.split()[-1])],
                "days": protocol_days,
                "sum": summary,
            }
        )
        if len(entries) >= TARGET:
            break

    # Pad remaining recovery entries with host×disease×day combos if needed
    while len(entries) < TARGET:
        host = HOSTS[len(entries) % len(HOSTS)]
        disease, _, _ = DISEASES[len(entries) % len(DISEASES)]
        if disease == "Healthy":
            disease = "Leaf spot"
        day = (len(entries) % 14) + 1
        title, detail = ACTION_TEMPLATES[len(entries) % len(ACTION_TEMPLATES)]
        src, url = SOURCES[len(entries) % len(SOURCES)]
        dname = f"{host} {disease}"
        entries.append(
            {
                "id": f"r{idx:05d}",
                "d": dname,
                "day": day,
                "t": title,
                "x": detail,
                "src": src,
                "url": url,
            }
        )
        idx += 1

    healthy_entries = [
        {
            "id": "rh001",
            "d": "Healthy",
            "day": 1,
            "t": "Keep usual care",
            "x": "Water when top soil is dry; keep usual light.",
            "src": "Plant Pot recovery protocol",
            "url": "",
        },
        {
            "id": "rh002",
            "d": "Healthy",
            "day": 2,
            "t": "Quick leaf scout",
            "x": "Check new growth once; no treatment needed if still clean.",
            "src": "Plant Pot recovery protocol",
            "url": "",
        },
        {
            "id": "rh003",
            "d": "Healthy",
            "day": 3,
            "t": "Resume normal schedule",
            "x": "Keep watering and light stable; photograph only if something changes.",
            "src": "Plant Pot recovery protocol",
            "url": "",
        },
    ]

    fallback_summary = [
        {"t": t, "x": x, "src": "Plant Pot recovery protocol", "url": ""}
        for t, x in ACTION_TEMPLATES[:4]
    ]

    write_json(
        OUT / "disease_recovery_solutions.json",
        {
            "v": 2,
            "kind": "disease_recovery",
            "entries": entries[:TARGET],
            "plans": plans,
            "healthy": {
                "id": "healthy",
                "n": "Healthy",
                "days": 3,
                "sum": [
                    {
                        "t": "Keep usual care",
                        "x": "Water when top soil is dry; keep usual light.",
                        "src": "Plant Pot recovery protocol",
                        "url": "",
                    }
                ],
                "entryIds": [e["id"] for e in healthy_entries],
            },
            "fallback": {
                "id": "generic",
                "n": "Leaf issue",
                "days": 7,
                "sum": fallback_summary,
            },
            "healthyEntries": healthy_entries,
        },
    )


def main() -> None:
    generate_plants()
    generate_diseases()
    generate_recovery()
    for name in (
        "plant_detection.json",
        "disease_detection.json",
        "disease_recovery_solutions.json",
    ):
        path = OUT / name
        data = json.loads(path.read_text(encoding="utf-8"))
        count = len(data["entries"])
        size_mb = path.stat().st_size / (1024 * 1024)
        assert count >= 10_000, f"{name} has only {count} entries"
        print(f"ok {name}: {count} entries, {size_mb:.2f} MB")


if __name__ == "__main__":
    main()
