"""Write sourced cure steps for PlantVillage disease labels.

Each row must include disease_name, title, detail, source_name, source_url,
and licence. Optional protocol_days sets how long the recovery track runs.
The diagnose API only returns rows that pass the source checks.
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "knowledge" / "accepted.jsonl"

TNAU = "TNAU Agritech Portal"
TNAU_LICENCE = "Educational use — Tamil Nadu Agricultural University"
NCSU = "NC State Extension"
NCSU_LICENCE = "© NC State Extension — educational use"
UKY = "University of Kentucky Extension"
UKY_LICENCE = "Educational use — University of Kentucky"
USDA = "USDA / NIFA educational materials"
USDA_LICENCE = "Public domain / U.S. government work where applicable"
CPN = "Crop Protection Network"
CPN_LICENCE = "Educational use — Crop Protection Network"


def cure(
    disease_name: str,
    title: str,
    detail: str,
    source_name: str,
    source_url: str,
    licence: str,
    protocol_days: int | None = None,
) -> dict:
    row = {
        "kind": "cure",
        "disease_name": disease_name,
        "title": title,
        "detail": detail,
        "source_name": source_name,
        "source_url": source_url,
        "licence": licence,
    }
    if protocol_days is not None:
        row["protocol_days"] = protocol_days
    return row


ROWS: list[dict] = [
    # Grape leaf blight — 10-day protocol, 6 steps
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Clear infected and fallen leaves",
        "Remove fallen leaves and obviously infected foliage so the fungus has "
        "less material to overwinter in. Destroy debris away from the vines.",
        UKY,
        "https://fruitscout.mgcafe.uky.edu/leaf-spots-grapes",
        UKY_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Open the canopy for air flow",
        "Shoot positioning, thinning, and pruning that increase air circulation "
        "help leaves dry faster and slow Pseudocercospora / Isariopsis leaf blight.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Manage weeds under the vines",
        "Keep the under-vine strip clear so humidity stays lower around the "
        "canopy and leaves dry sooner after rain or dew.",
        UKY,
        "https://fruitscout.mgcafe.uky.edu/leaf-spots-grapes",
        UKY_LICENCE,
    ),
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Start a protective spray programme",
        "Begin or resume a standard early-season grape fungicide programme. "
        "Leaf blight is usually controlled when protectants are timed for wet weather.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Repeat protectant sprays in wet spells",
        "Reapply labeled grape fungicides according to the product interval when "
        "humid or rainy weather continues. Do not skip covers in a wet week.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Leaf blight (Isariopsis Leaf Spot)",
        "Scout weekly and remove new hotspots",
        "Walk the block weekly. Strip badly spotted leaves and note whether "
        "new lesions are slowing before you ease the spray interval.",
        UKY,
        "https://fruitscout.mgcafe.uky.edu/leaf-spots-grapes",
        UKY_LICENCE,
    ),
    # Grape black rot — 14 days, 5 steps
    cure(
        "Black rot",
        "Remove mummies and infected canes",
        "Pick off mummified berries and prune out infected canes so primary "
        "inoculum is reduced before the next wet period.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/grapes_diseases_3.html",
        TNAU_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Black rot",
        "Prune for faster drying",
        "Open the canopy so clusters and leaves dry quickly after rain. Poor "
        "airflow keeps black rot active for weeks.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Black rot",
        "Protect before and during bloom",
        "Apply protectant fungicides before bloom and through early fruit set "
        "when black rot infection risk is highest. Follow local label rates.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Black rot",
        "Keep fruit covered in wet weather",
        "Maintain the spray schedule through wet stretches while berries are "
        "susceptible. Missing covers after rain often restarts the outbreak.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Black rot",
        "Sanitation check mid-season",
        "Re-check for new mummies and infected tendrils mid-season and remove "
        "them so secondary spread slows.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/grapes_diseases_3.html",
        TNAU_LICENCE,
    ),
    # Esca
    cure(
        "Esca (Black Measles)",
        "Remove dead and declining wood",
        "Cut out severely affected wood and destroy it. Esca is a wood disease "
        "and will not reverse overnight.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
        protocol_days=21,
    ),
    cure(
        "Esca (Black Measles)",
        "Protect pruning wounds",
        "Avoid large unprotected cuts in wet weather. Paint or seal major wounds "
        "when local guidance recommends it.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Esca (Black Measles)",
        "Support vine vigor over weeks",
        "Maintain balanced irrigation and nutrition so the vine can wall off "
        "infection. Recovery, if any, is measured over weeks not days.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    cure(
        "Esca (Black Measles)",
        "Reassess before next dormant prune",
        "Mark weak vines and plan replacement or retraining if decline continues "
        "through the season.",
        NCSU,
        "https://content.ces.ncsu.edu/north-carolina-winegrape-growers-guide/chapter-8-pest-management",
        NCSU_LICENCE,
    ),
    # Apple scab — 14 days, 5 steps
    cure(
        "Apple scab",
        "Rake and destroy fallen leaves",
        "Clear infected leaves under the tree to cut primary spring inoculum of "
        "Venturia inaequalis.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Apple scab",
        "Spray from silver tip to green tip",
        "Apply captan, mancozeb, or captafol about 2 g/litre from silver tip to "
        "green tip as listed in the TNAU apple schedule.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    cure(
        "Apple scab",
        "Cover pink bud and petal fall",
        "Repeat protectants at pink bud, then carbendazim 0.5 g/litre at petal "
        "fall, and protectants again about 10 days later.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    cure(
        "Apple scab",
        "Keep covers on during wet spells",
        "Scab needs leaf wetness. Maintain the spray interval whenever rain "
        "returns during the primary season.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    cure(
        "Apple scab",
        "Scout fruit and shoots weekly",
        "Check for new leaf and fruit lesions weekly before you stretch intervals. "
        "Active scab means the programme is not finished.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    # Cedar apple rust
    cure(
        "Cedar apple rust",
        "Reduce nearby juniper inoculum",
        "Where practical, remove gall-bearing juniper or cedar hosts within "
        "range of the orchard to break the alternate-host cycle.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Cedar apple rust",
        "Protect apple foliage in the infection window",
        "Apply protectant sprays during the period when rust spores move from "
        "juniper to apple. One spray is rarely enough.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    cure(
        "Cedar apple rust",
        "Remove heavily spotted leaves",
        "Strip severely infected leaves to reduce stress while the spray "
        "programme continues.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    cure(
        "Cedar apple rust",
        "Monitor for new orange lesions",
        "Re-check upper leaf surfaces over the next two weeks. New bright "
        "lesions mean infection is still active.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/horti_fruits_apple.html",
        TNAU_LICENCE,
    ),
    # Powdery mildew
    cure(
        "Powdery mildew",
        "Improve air movement",
        "Thin crowded shoots and avoid excess nitrogen so soft growth is less "
        "attractive to mildew.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
        protocol_days=7,
    ),
    cure(
        "Powdery mildew",
        "Treat at first white patches",
        "Apply sulphur or another labeled mildew fungicide at the first sign of "
        "white patches. Early covers work better than late rescue sprays.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Powdery mildew",
        "Repeat sprays on a short interval",
        "Follow the product interval for 1–2 more covers while weather favours "
        "mildew. Stopping after one spray often lets it rebound.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Powdery mildew",
        "Remove the worst tips",
        "Pinch out the most infected shoot tips so remaining foliage is easier "
        "to cover.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    # Corn
    cure(
        "Cercospora leaf spot Gray leaf spot",
        "Plan rotation away from maize",
        "Rotate out of maize and manage infected residue so inoculum drops "
        "before the next season.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/GrayLeafSpot.aspx",
        USDA_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Cercospora leaf spot Gray leaf spot",
        "Choose a more tolerant hybrid next cycle",
        "If this hybrid is known to be susceptible, note it and plan a more "
        "tolerant hybrid for the following planting.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/GrayLeafSpot.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Cercospora leaf spot Gray leaf spot",
        "Consider a labeled foliar fungicide",
        "In a high-risk humid season, a labeled foliar fungicide may limit "
        "spread on a susceptible hybrid. Follow the label.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/GrayLeafSpot.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Common rust",
        "Scout upper leaves twice a week",
        "Watch pustule build-up on a susceptible hybrid. Early detection guides "
        "whether a fungicide is worth it.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalbasidio/pdlessons/Pages/CommonRustofCorn.aspx",
        USDA_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Common rust",
        "Apply a labeled foliar fungicide if needed",
        "If rust builds early on a susceptible hybrid, apply a labeled product "
        "and reassess after the spray interval.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalbasidio/pdlessons/Pages/CommonRustofCorn.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Common rust",
        "Prefer resistant hybrids next season",
        "Common rust is best managed long term with resistant hybrids rather "
        "than repeated rescue sprays.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalbasidio/pdlessons/Pages/CommonRustofCorn.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Northern Leaf Blight",
        "Rotate and bury residue",
        "Rotate crops and manage residue to reduce Exserohilum inoculum for "
        "the next crop.",
        CPN,
        "https://cropprotectionnetwork.org/encyclopedia/northern-corn-leaf-blight",
        CPN_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Northern Leaf Blight",
        "Use resistant hybrids when replanting",
        "Select hybrids with northern leaf blight resistance ratings suited to "
        "your region.",
        CPN,
        "https://cropprotectionnetwork.org/encyclopedia/northern-corn-leaf-blight",
        CPN_LICENCE,
    ),
    cure(
        "Northern Leaf Blight",
        "Fungicide if cool wet weather continues",
        "Labeled foliar fungicides can limit spread while weather stays cool "
        "and wet. One application rarely finishes the job.",
        CPN,
        "https://cropprotectionnetwork.org/encyclopedia/northern-corn-leaf-blight",
        CPN_LICENCE,
    ),
    # HLB
    cure(
        "Haunglongbing (Citrus greening)",
        "Control Asian citrus psyllid",
        "HLB has no field cure. Keep psyllid pressure down with local IPM "
        "guidance while you decide on tree removal.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
        protocol_days=30,
    ),
    cure(
        "Haunglongbing (Citrus greening)",
        "Remove severely infected trees if advised",
        "Follow local citrus health advice on removing trees that are strong "
        "inoculum sources.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
    ),
    cure(
        "Haunglongbing (Citrus greening)",
        "Plant only certified clean stock",
        "Replace only with certified disease-free planting material from an "
        "approved nursery.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
    ),
    # Bacterial spot
    cure(
        "Bacterial spot",
        "Start from clean seed or seedlings",
        "Use disease-free seed or transplants. Contaminated starts keep the "
        "outbreak going for the whole season.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Bacterial spot",
        "Avoid working plants when wet",
        "Do not prune, tie, or harvest while foliage is wet. Splash spreads "
        "Xanthomonas quickly.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Bacterial spot",
        "Begin copper or labeled antibiotic covers",
        "Copper programmes and, where labeled, streptocycline sprays reduce "
        "spread. Repeat on the labeled interval.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Bacterial spot",
        "Remove the worst fruit and leaves",
        "Pick off heavily spotted fruit and leaves so new growth is easier to "
        "protect.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Bacterial spot",
        "Rotate away from solanaceous crops next season",
        "Plan a non-host rotation so leftover debris is less likely to restart "
        "bacterial spot.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    # Early blight — 10 days, 5 steps
    cure(
        "Early blight",
        "Strip lower infected leaves",
        "Remove and destroy infected lower leaves and debris. Early blight "
        "builds from the bottom up over many days.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Early blight",
        "Rotate away from solanaceous crops",
        "Avoid repeating tomato or potato in the same bed. Crop rotation cuts "
        "Alternaria carry-over.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    cure(
        "Early blight",
        "Start protectant sprays at first lesions",
        "Begin chlorothalonil about 0.2% or mancozeb about 0.25% soon after "
        "first lesions, then repeat on a short interval.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Early blight",
        "Keep the spray interval in humid weather",
        "Warm humid spells favour early blight. Do not stretch the interval "
        "until new lesions clearly slow.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Early blight",
        "Mulch and avoid late-day overhead water",
        "Mulch to reduce splash and water earlier in the day so leaves dry "
        "before night.",
        TNAU,
        "https://agritech.tnau.ac.in/org_farm/orgfarm_hortidiseases.html",
        TNAU_LICENCE,
    ),
    # Late blight — 10 days, 5 steps
    cure(
        "Late blight",
        "Destroy infected foliage and fruit",
        "Collect and burn or bag infected leaves and fruit. Late blight can "
        "race through a planting in cool wet weather.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Late blight",
        "Stake or space plants for airflow",
        "Staking tomatoes and opening the canopy lowers leaf wetness that "
        "Phytophthora needs.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Late blight",
        "Preventive mancozeb covers in wet weather",
        "In cool wet weather spray mancozeb about 0.25% every 5–7 days before "
        "the outbreak explodes.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Late blight",
        "One timely metalaxyl + mancozeb cover",
        "A metalaxyl + mancozeb spray about 0.2% soon after infection starts "
        "helps, but do not overuse metalaxyl alone.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Late blight",
        "Keep scouting until dry weather returns",
        "Continue checks after each rain. Late blight can restart from a few "
        "missed lesions.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    # Strawberry leaf scorch
    cure(
        "Leaf scorch",
        "Remove old infected leaves after harvest",
        "Renovate by removing old infected leaves so Diplocarpon has less "
        "tissue to carry through.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/StrawberryLeafScorch.aspx",
        USDA_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Leaf scorch",
        "Open the rows for air flow",
        "Keep rows open and weeds down so foliage dries faster after dew and "
        "rain.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/StrawberryLeafScorch.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Leaf scorch",
        "Prefer resistant cultivars at replant",
        "When beds are renewed, choose cultivars with better leaf scorch "
        "ratings for your region.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/StrawberryLeafScorch.aspx",
        USDA_LICENCE,
    ),
    cure(
        "Leaf scorch",
        "Watch new leaves for purple spots",
        "Scout new foliage over the following weeks. Ongoing spotting means "
        "sanitation and spacing still need work.",
        USDA,
        "https://www.apsnet.org/edcenter/disandpath/fungalasco/pdlessons/Pages/StrawberryLeafScorch.aspx",
        USDA_LICENCE,
    ),
    # Tomato leaf mold, septoria, target spot, viruses, mites
    cure(
        "Leaf Mold",
        "Drop humidity with ventilation",
        "Leaf mold thrives in humid greenhouses. Increase ventilation and "
        "avoid long leaf wetness periods.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
        protocol_days=7,
    ),
    cure(
        "Leaf Mold",
        "Remove heavily infected leaves",
        "Strip the worst leaves so remaining canopy is easier to keep dry and "
        "to spray if needed.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Leaf Mold",
        "Apply a labeled fungicide if humidity stays high",
        "If ventilation alone is not enough, use a labeled product and repeat "
        "on the interval while humidity stays high.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Septoria leaf spot",
        "Mulch and strip lower leaves",
        "Mulch to cut splash and remove lower infected leaves first. Septoria "
        "moves up the plant over days.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Septoria leaf spot",
        "Protect with mancozeb or chlorothalonil",
        "Apply protectant fungicides when weather favours spread and keep the "
        "interval until new spotting slows.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Septoria leaf spot",
        "Rotate out of tomato next season",
        "Do not follow tomato with tomato in the same bed. Rotation reduces "
        "Septoria carry-over.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Spider mites Two-spotted spider mite",
        "Relieve drought stress",
        "Keep plants from drying out. Stressed plants explode with mites "
        "faster.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
        protocol_days=7,
    ),
    cure(
        "Spider mites Two-spotted spider mite",
        "Wash undersides of leaves",
        "A firm water spray on leaf undersides knocks mites back. Repeat over "
        "several days.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
    ),
    cure(
        "Spider mites Two-spotted spider mite",
        "Use soap or a labeled miticide if needed",
        "If washing is not enough, use insecticidal soap or a labeled miticide "
        "and follow up after the stated interval.",
        TNAU,
        "https://agritech.tnau.ac.in",
        TNAU_LICENCE,
    ),
    cure(
        "Target Spot",
        "Remove infected foliage",
        "Clear infected leaves and open the canopy so target spot has less "
        "humid tissue to colonise.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
        protocol_days=10,
    ),
    cure(
        "Target Spot",
        "Protect with mancozeb or chlorothalonil",
        "Use protectant sprays on a blight-style interval while weather stays "
        "favourable for foliar spots.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Target Spot",
        "Keep scouting after each wet night",
        "New target lesions after rain mean the programme needs another cover.",
        TNAU,
        "https://agritech.tnau.ac.in/horticulture/pdf/tech_bulletin/national/IPM-Schedule-for-vegetables.pdf",
        TNAU_LICENCE,
    ),
    cure(
        "Tomato Yellow Leaf Curl Virus",
        "Manage whiteflies immediately",
        "TYLCV is whitefly-borne. There is no spray that cures infected plants, "
        "so vector control is the priority.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
        protocol_days=14,
    ),
    cure(
        "Tomato Yellow Leaf Curl Virus",
        "Rogue infected plants",
        "Remove plants with clear yellow leaf curl symptoms so they stop "
        "feeding the whitefly cycle.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Tomato Yellow Leaf Curl Virus",
        "Replant with tolerant varieties and clean seedlings",
        "Use virus-free seedlings and tolerant varieties when you reset the "
        "bed.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Tomato mosaic virus",
        "Rogue infected plants promptly",
        "There is no spray cure. Remove infected plants so sap and tools spread "
        "less virus.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
        protocol_days=7,
    ),
    cure(
        "Tomato mosaic virus",
        "Disinfect hands and tools",
        "Wash hands and tools after handling plants. Mosaic viruses move easily "
        "on contact.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
    cure(
        "Tomato mosaic virus",
        "Replant with resistant cultivars",
        "Choose mosaic-resistant cultivars for the next planting cycle.",
        TNAU,
        "https://agritech.tnau.ac.in/crop_protection/crop_prot_crop%20diseases_veg_tomato.html",
        TNAU_LICENCE,
    ),
]


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("".join(json.dumps(row) + "\n" for row in ROWS))
    print(f"wrote {len(ROWS)} cure rows to {OUT}")


if __name__ == "__main__":
    main()
