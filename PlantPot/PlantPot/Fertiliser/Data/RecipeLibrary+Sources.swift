import Foundation

// MARK: - Sources

extension RecipeLibrary {
    /// Every publication the recipes cite. Each one was opened and read while the dataset was built.
    static let sources: [RecipeSource] = [
        RecipeSource(
            id: "tnauVermicompost",
            organisation: "Tamil Nadu Agricultural University (TNAU Agritech Portal)",
            title: "Organic Farming :: Compost — Vermicompost",
            url: "https://agritech.tnau.ac.in/org_farm/orgfarm_vermicompost.html",
            locator: "Sections on species, bedding, predigestion, moisture, harvest, storage, nutrient table"
        ),
        RecipeSource(
            id: "tnauRecycling",
            organisation: "Tamil Nadu Agricultural University (TNAU Agritech Portal)",
            title: "Organic Farming :: Organic Inputs and Techniques — Vermicompost (recycling of farm waste)",
            url: "https://agritech.tnau.ac.in/org_farm/orgfarm_recycling%20of%20farm%20waste.html",
            locator: "Feed ingredients, Process, Conversion, Harvest"
        ),
        RecipeSource(
            id: "tnauFarmKitchen",
            organisation: "Tamil Nadu Agricultural University (TNAU Agritech Portal)",
            title: "Jaivic Chhabutra (On-farm Kitchen) — Plant Care / Crop Nourishment",
            url: "https://agritech.tnau.ac.in/org_farm/orgfarm_ofk_pltcare.html",
            locator: "Vermi-wash procedure; Vermiwash as growth promoter; Pot manure procedure"
        ),
        RecipeSource(
            id: "tnauInputs",
            organisation: "Tamil Nadu Agricultural University (TNAU Agritech Portal)",
            title: "Organic Farming — preparation of Panchagavya and Jivamirtham",
            url: "https://agritech.tnau.ac.in/org_farm/orgfarm_farming_practices_treatment_preperation.html",
            locator: "Panchagavya; Jivamirtham"
        ),
        RecipeSource(
            id: "tnauPanchagavya",
            organisation: "Tamil Nadu Agricultural University (TNAU Agritech Portal)",
            title: "Organic Farming :: Panchagavya (after Selvaraj et al. 2007, Organic Horticulture)",
            url: "https://agritech.tnau.ac.in/org_farm/orgfarm_panchakavya.html",
            locator: "Recommended dosage (3% spray); periodicity; physico-chemical table"
        ),
        RecipeSource(
            id: "icarCiari",
            organisation: "ICAR-Central Island Agricultural Research Institute (KVK Nicobar)",
            title: "Natural Farming",
            url: "https://ciari.icar.gov.in/assets/pdf/NF-KVKnicobar.pdf",
            locator: "Jeevamrut: ingredients, preparation, fermentation, shelf life"
        ),
        RecipeSource(
            id: "mohuaGuide",
            organisation: "Ministry of Housing and Urban Affairs (MoHUA) and GIZ, Government of India",
            title: "Biodegradable Waste Management at Home: A Guidebook (2022)",
            url: "https://sbmurban.org/storage/app/media/pdf/sbm_knowledge_center/OWM_at_Home_A_Guidebook_English.pdf",
            locator: """
                pp. 6–8 basics and accelerator; pp. 11–15 pot; 17–22 drum; 23–29 pipe; 30–33 vermicomposting; 38–43 \
                leaf composting; 44–46 FAQ
                """
        ),
        RecipeSource(
            id: "faoComposting",
            organisation: "Food and Agriculture Organization of the United Nations (FAO)",
            title: "On-farm composting methods — 2. Small-scale composting",
            url: "https://www.fao.org/3/y5104e/y5104e06.htm",
            locator: "Coimbatore method; Indian Bangalore method; Berkley rapid method"
        ),
        RecipeSource(
            id: "osuSystems",
            organisation: "Oregon State University Extension Service",
            title: "Do the rot thing — choosing and using a composting system (2017)",
            url: """
                https://extension.oregonstate.edu/sites/default/files/2018-07/choosing_a_composting_system_final_rev.pdf
                """,
            locator: "In-place, trench, sheet mulch, low-fuss, add-as-you-go and hot composting"
        ),
        RecipeSource(
            id: "osuWorms",
            organisation: "Oregon State University Extension Service",
            title: "Composting with worms, EM 9034 (Angima, Noack and Noack, 2011; reviewed 2024)",
            url: "https://extension.oregonstate.edu/es/catalog/em-9034-composting-worms",
            locator: "Bin size, bedding, moisture, feeding, temperature, harvesting, troubleshooting"
        ),
        RecipeSource(
            id: "osuCoffee",
            organisation: "Oregon State University Extension Service",
            title: "Coffee grounds boost soil health — and help control slugs",
            url: "https://extension.oregonstate.edu/gardening/soil-compost/coffee-grounds-composting",
            locator: "Compost ratio and 20% limit; soil amendment rate; pH; cautions"
        ),
        RecipeSource(
            id: "osuAsh",
            organisation: "Oregon State University Extension Service",
            title: "Use fireplace ash sparingly to boost garden soil",
            url: "https://extension.oregonstate.edu/news/sweep-wood-ash-fireplace-garden-0",
            locator: "Rate (10 lb per 100 sq ft per year), where not to use, safety"
        ),
        RecipeSource(
            id: "okstateAsh",
            organisation: "Oklahoma State University Extension",
            title: "Fireplace Ashes for Lawn and Garden Use (Hailin Zhang)",
            url: "https://extension.okstate.edu/fact-sheets/fireplace-ashes-for-lawn-and-garden-use.html",
            locator: "Composition (about 6% K2O, ECCE 20%, pH 11.6); rates; cautions"
        ),
        RecipeSource(
            id: "sdsuBasics",
            organisation: "South Dakota State University Extension",
            title: "Composting Basics (Robin Buterbaugh)",
            url: "https://extension.sdstate.edu/composting-basics",
            locator: "Brown:green ratio; hot composting at 140°F for 3 days; what not to compost"
        ),
        RecipeSource(
            id: "uconnSafety",
            organisation: "University of Connecticut Extension",
            title: "Compost, compost tea, and manure: Food Safety Implications in the Vegetable Garden",
            url: "https://soiltesting.cahnr.uconn.edu/compost_compost_tea_and_manure/",
            locator: "Compost tea types and pathogen risk; manure; compost temperature and curing"
        ),
        RecipeSource(
            id: "wsuBokashi",
            organisation: "Washington State University Extension (Kitsap County)",
            title: "Bokashi Composting",
            url: "https://extension.wsu.edu/kitsap/bokashi-composting/",
            locator: "Steps, fermentation time, burial depth and soil ratio, waiting time, cautions"
        ),
        RecipeSource(
            id: "unlTrench",
            organisation: "University of Nebraska–Lincoln Extension (Lancaster County)",
            title: "Trench Composting – A Simple Method of Reusing Kitchen Waste (Sarah Browning, 2021)",
            url: "https://lancaster.unl.edu/trench-composting-simple-method-reusing-kitchen-waste/",
            locator: "Trench size, soil cover, what to add and avoid, decomposition time"
        ),
        RecipeSource(
            id: "rhsLeafmould",
            organisation: "Royal Horticultural Society (RHS)",
            title: "Leafmould",
            url: "https://www.rhs.org.uk/soil-composts-mulches/leaf-mould",
            locator: "Bags and cages, which leaves, time to ready, uses"
        ),
        RecipeSource(
            id: "clemsonWorms",
            organisation: "Clemson Cooperative Extension, Home & Garden Information Center",
            title: "Worm Composting, HGIC 1607 (Amy Dabbs)",
            url: "https://hgic.clemson.edu/?p=1411",
            locator: "Containers, bedding, feeding, harvesting, using castings (1/4–1/3 of potting mix)"
        ),
        RecipeSource(
            id: "ugaEggshells",
            organisation: "University of Georgia Cooperative Extension (Fulton County)",
            title: "Getting the Most from Eggshells in Your Tomato Garden (2024)",
            url: "https://site.extension.uga.edu/fultonag/?p=1031",
            locator: "Drying and grinding; calcium availability; soil test advice"
        ),
        RecipeSource(
            id: "isuEggshells",
            organisation: "Iowa State University (Holmes, Sawyer, Kassel and Ruiz Diaz)",
            title: "Using Ground Eggshells as a Liming Material in Corn and Soybean Production (Crop Management, 2011)",
            url: "https://www.agronext.iastate.edu/soilfertility/info/eggshell.pdf",
            locator: "Calcium carbonate content; particle size; pH effect"
        ),
        RecipeSource(
            id: "askExtBanana",
            organisation: "Ask Extension (University of Maryland Home & Garden Information Center expert)",
            title: "Banana Peel Tea #722597",
            url: "https://ask.extension.org/kb/faq.php?id=722597",
            locator: "Expert answer: no known studies; compost the peels; test soil"
        ),
        RecipeSource(
            id: "nabayiRice",
            organisation: "Nabayi, Teh, Tan and Tan — Universiti Putra Malaysia",
            title: """
                Fermentation of Washed Rice Water Increases Beneficial Plant Bacterial Population and Nutrient \
                Concentrations (Sustainability 13(23): 13437, 2021)
                """,
            url: "https://www.mdpi.com/2071-1050/13/23/13437",
            locator: "Methods (3:1 water:rice, 0–9 days fermentation); results; conclusion (3 days)"
        )
    ]
}
