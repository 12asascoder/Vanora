"""Short plain-language disease descriptions for diagnosis overlays."""

from __future__ import annotations


def _norm(text: str) -> str:
    return " ".join(
        text.lower().replace("_", " ").replace("(", " ").replace(")", " ").split()
    )


# Keys are normalized disease labels from PlantVillage / knowledge seed.
PROFILES: dict[str, str] = {
    "leaf blight isariopsis leaf spot": (
        "Leaf blight (Isariopsis / Pseudocercospora leaf spot) is a fungal "
        "disease of grape leaves. It starts as small angular or irregular "
        "spots that can enlarge and merge. Surrounding tissue may yellow, "
        "and badly spotted leaves can drop early. Warm, humid, or rainy "
        "weather favors spread. The fungus often survives on fallen leaves "
        "and debris, so wet canopies and crowded vines make outbreaks worse."
    ),
    "black rot": (
        "Black rot is a fungal disease that attacks grape leaves, shoots, "
        "and fruit. Leaf spots are often reddish brown with darker borders. "
        "On berries, infection can turn fruit brown then black and mummified. "
        "Wet spring and early-summer weather drives infection. Spores come "
        "from mummified berries and infected canes left in the planting."
    ),
    "esca black measles": (
        "Esca (black measles) is a complex of wood-rotting fungi in grapevines. "
        "Leaves can show tiger-stripe yellowing or scorching between the veins. "
        "Berries may spot or shrivel. Symptoms often appear in warm weather "
        "on vines already weakened by pruning wounds or drought stress. It is "
        "a chronic trunk disease rather than a simple leaf-spot problem."
    ),
    "powdery mildew": (
        "Powdery mildew is a fungal disease that coats leaves, shoots, and "
        "fruit with a white to gray powdery growth. Leaves can distort, "
        "yellow, or dry at the edges. Unlike many blights, it thrives in "
        "mild temperatures with high humidity even without free water on "
        "the leaf. Dense canopies and poor air flow make it worse."
    ),
    "apple scab": (
        "Apple scab is a fungal disease of apple and crabapple leaves and "
        "fruit. Olive-green to brown velvety spots appear on leaves; severe "
        "infection causes yellowing and early drop. Fruit can crack or "
        "scar. Cool, wet spring weather is the main driver, and the fungus "
        "overwinters in fallen infected leaves."
    ),
    "cedar apple rust": (
        "Cedar apple rust needs both apple and juniper/cedar hosts to "
        "complete its life cycle. On apple leaves it makes bright yellow "
        "to orange spots that may develop tiny tubes on the underside. "
        "Heavy infection weakens leaves and can mark fruit. Spores travel "
        "from nearby junipers in wet spring weather."
    ),
    "bacterial spot": (
        "Bacterial spot causes small water-soaked or dark lesions on leaves "
        "and fruit, often with yellow halos. Spots can merge and tear the "
        "leaf tissue. Warm, wet, windy weather spreads the bacteria by "
        "splash. It is common on peppers and tomatoes and can ruin fruit "
        "quality even when plants survive."
    ),
    "early blight": (
        "Early blight is a fungal disease that starts as target-like brown "
        "spots on older leaves, often with concentric rings. Leaves yellow "
        "and die from the bottom of the plant upward. Fruit can develop "
        "dark leathery lesions near the stem. Warm weather and leaf wetness "
        "favor it, especially on stressed tomato or potato plants."
    ),
    "late blight": (
        "Late blight is a fast-moving disease of tomato and potato caused by "
        "a water mold. Leaves show large greasy gray-green to brown patches, "
        "often with a pale halo, and white growth may appear underneath in "
        "humid air. Stems and fruit can collapse quickly in cool, wet "
        "weather. It can destroy a planting within days."
    ),
    "leaf mold": (
        "Leaf mold mainly affects tomato foliage in humid greenhouses or "
        "tight outdoor plantings. Pale green or yellow patches appear on "
        "upper leaf surfaces; olive to gray-purple mold grows underneath. "
        "Leaves dry and drop, reducing yield. High humidity and poor air "
        "circulation are the usual triggers."
    ),
    "septoria leaf spot": (
        "Septoria leaf spot makes many small circular spots on tomato "
        "leaves, often with dark borders and light centers that may hold "
        "tiny black dots. Infection usually starts on lower leaves and "
        "moves up. Wet leaves and splash from soil spread the fungus. "
        "Severe cases defoliate plants and stress fruit ripening."
    ),
    "spider mites two spotted spider mite": (
        "Two-spotted spider mites are tiny pests, not a fungus. They feed "
        "on the underside of leaves, causing fine speckles, dull bronzing, "
        "and sometimes webbing. Leaves may dry and drop. Hot, dry "
        "conditions favor outbreaks. Damage looks like disease at first "
        "but is caused by mite feeding."
    ),
    "target spot": (
        "Target spot produces brown leaf lesions with concentric rings on "
        "tomato and related crops. Spots can expand, merge, and cause "
        "rapid defoliation in warm, wet weather. Fruit lesions are possible. "
        "The fungus survives on debris and spreads by splash and wind-blown "
        "rain."
    ),
    "tomato yellow leaf curl virus": (
        "Tomato yellow leaf curl virus is spread by whiteflies. New leaves "
        "become small, yellow, and upward-curled; plants are stunted and "
        "set little fruit. It is a virus, so sprays do not cure infected "
        "plants. Managing whiteflies and removing infected plants limits "
        "spread."
    ),
    "tomato mosaic virus": (
        "Tomato mosaic virus causes mottled light-and-dark leaf patterns, "
        "leaf distortion, and sometimes fern-like growth. Fruit can be "
        "marked or uneven. It spreads easily on hands, tools, and infected "
        "seed or transplants. There is no spray cure; sanitation and "
        "resistant varieties are the main defenses."
    ),
    "cercospora leaf spot gray leaf spot": (
        "Cercospora / gray leaf spot makes rectangular to irregular gray "
        "or tan lesions on leaves, often limited by veins. Heavy infection "
        "kills large leaf areas and cuts yield. Warm, humid weather and "
        "leaf wetness favor it. Spores move in wind and rain from infected "
        "residue."
    ),
    "common rust": (
        "Common rust forms powdery orange to reddish pustules on leaves. "
        "Severe cases yellow and dry the foliage. Spores travel long "
        "distances on wind. Cool nights with dew and mild days favor "
        "infection on susceptible corn and related hosts."
    ),
    "northern leaf blight": (
        "Northern leaf blight causes long cigar-shaped gray-green to tan "
        "lesions on leaves. Spots can merge and blight large leaf areas "
        "late in the season. Cool, wet weather and infected residue drive "
        "outbreaks. Yield drops when upper leaves are hit before grain or "
        "fruit fill."
    ),
    "leaf scorch": (
        "Leaf scorch shows as browning or burning along leaf margins and "
        "tips. Causes include bacterial leaf scorch, drought stress, salt, "
        "or root problems depending on the plant. Edges dry while veins "
        "may stay greener at first. Confirming the cause matters because "
        "water stress and infection need different responses."
    ),
    "haunglongbing citrus greening": (
        "Huanglongbing (citrus greening) is a bacterial disease spread by "
        "Asian citrus psyllids. Leaves yellow asymmetrically, shoots "
        "decline, and fruit stay small, bitter, and poorly colored. Trees "
        "slowly decline. There is no field cure; psyllid control and "
        "removing infected trees are the main tactics."
    ),
}


def description_for(disease_name: str) -> str:
    needle = _norm(disease_name)
    if not needle:
        return "No disease name was returned for this scan."
    if needle in PROFILES:
        return PROFILES[needle]
    for key, text in PROFILES.items():
        if key in needle or needle in key:
            return text
    return (
        f"{disease_name} was identified from the photo. It is a plant health "
        "problem that can spot, yellow, or weaken leaves and sometimes fruit "
        "when the weather favors the pathogen or pest. Check the care steps "
        "for sourced actions that match this issue."
    )
