import Foundation

// MARK: - Fertiliser recipes

extension FertiliserRecipe {
    static let bananaPeelTea = FertiliserRecipe(
        id: "banana", category: .fertiliser, typeLabel: "Liquid fertiliser", name: "Banana peel tea",
        art: .jar(asset: "jar-banana", label: "Banana tea", ingredient: "ingredient-banana", pairs: true),
        readyIn: "2 days", effort: "Easy", gives: "Potassium", tint: 0xF7E9BF, spot: .bucket,
        notes: [
            "Best for plants that flower or fruit: tomatoes, chillies, roses, hibiscus.",
            "It adds potassium only. Keep using compost for everything else.",
            "Keep the tea in the fridge and use it within 7 days."
        ],
        needs: ["3 banana peels", "1 litre glass jar with lid", "Water", "Strainer", "Empty bottle"],
        steps: [
            RecipeStep(
                shortTitle: "Collect", title: "Collect and chop the peels", duration: "5 min", effect: .toss,
                dos: ["Use 3 ripe banana peels", "Rinse them if they’re not organic", "Chop into 2–3 cm pieces"],
                donts: ["Don’t use peels with mould on them", "Don’t add the banana itself"],
                why: "Small pieces release potassium into the water faster."
            ),
            RecipeStep(
                shortTitle: "Soak", title: "Soak in water", duration: "2 min", effect: .stir,
                dos: [
                    "Put the pieces in the jar",
                    "Fill with 1 litre of room-temperature water",
                    "Close the lid loosely"
                ],
                donts: ["Don’t use hot water", "Don’t seal it airtight, gas needs to escape"],
                why: "Cool water and a loose lid keep the tea fresh while it steeps."
            ),
            RecipeStep(
                shortTitle: "Steep", title: "Let it steep for 2 days", duration: "48 hours", effect: .wait,
                wait: RecipeWait(remaining: "1 d 14 h", progress: 0.21),
                dos: ["Keep the jar in a shady spot", "Swirl it gently once a day"],
                donts: ["Don’t leave it in direct sun", "Don’t steep longer than 3 days, it starts to smell"],
                why: "Over two days the peels slowly release their nutrients."
            ),
            RecipeStep(
                shortTitle: "Strain", title: "Strain the tea", duration: "5 min", effect: .strain,
                dos: ["Pour through a strainer into a clean bottle", "Put the soaked peels in your compost"],
                donts: ["Don’t throw the peels away, they still feed compost"],
                why: "Leftover peel would rot in the bottle."
            ),
            RecipeStep(
                shortTitle: "Feed", title: "Dilute and feed", duration: "5 min", effect: .feed,
                dos: ["Mix 1 cup of tea with 5 cups of water", "Pour at the base of the plant, on moist soil"],
                donts: ["Don’t pour it on dry soil", "Don’t spray it on leaves"],
                why: "Diluted tea on damp soil is absorbed without burning the roots."
            )
        ],
        readyNote: "Keep it in the fridge · use within 7 days",
        usage: [
            RecipeUsage(symbol: "drop", text: "Mix 1 cup with 5 cups of water"),
            RecipeUsage(symbol: "leaf", text: "Pour at the base, on moist soil"),
            RecipeUsage(symbol: "calendar", text: "Feed once every 2 weeks")
        ]
    )

    static let eggshellPowder = FertiliserRecipe(
        id: "eggshell", category: .fertiliser, typeLabel: "Soil fertiliser", name: "Eggshell calcium powder",
        art: .jar(asset: "jar-eggshell", label: "Eggshell", ingredient: "ingredient-eggshell", pairs: true),
        readyIn: "5 days", effort: "Easy", gives: "Calcium", tint: 0xF3E3C9, spot: .bucket,
        notes: [
            "Calcium stops blossom-end rot on tomatoes, capsicum and brinjal.",
            "It releases slowly, so mix it into the soil rather than expecting quick results.",
            "Wash the shells well so they don’t smell or attract ants."
        ],
        needs: ["10–12 eggshells", "Baking tray", "Mortar or mixer", "Airtight jar"],
        steps: [
            RecipeStep(
                shortTitle: "Collect", title: "Collect and rinse the shells", duration: "Each day", effect: .toss,
                dos: ["Rinse each shell under the tap", "Peel off the thin inner skin if it lifts easily"],
                donts: ["Don’t leave egg white inside", "Don’t mix in other food scraps"],
                why: "Clean shells dry fast and don’t attract pests."
            ),
            RecipeStep(
                shortTitle: "Dry", title: "Dry them for 3 days", duration: "3 days", effect: .wait,
                wait: RecipeWait(remaining: "2 d 6 h", progress: 0.25),
                dos: ["Spread the shells on a tray in the sun", "Turn them once a day"],
                donts: ["Don’t pile them up, air needs to reach every shell"],
                why: "Bone-dry shells crush into a fine powder."
            ),
            RecipeStep(
                shortTitle: "Grind", title: "Grind into powder", duration: "10 min", effect: .stir,
                dos: ["Crush in a mortar or pulse in a dry mixer", "Aim for a powder like flour"],
                donts: ["Don’t leave big pieces, they take years to break down"],
                why: "The finer the powder, the faster roots can use the calcium."
            ),
            RecipeStep(
                shortTitle: "Feed", title: "Mix into the soil", duration: "5 min", effect: .feed,
                dos: ["Use 1 teaspoon per pot", "Scratch it into the top few centimetres of soil"],
                donts: ["Don’t sprinkle it on leaves", "Don’t use more than once a month"],
                why: "Mixed into soil, the calcium reaches the roots as you water."
            )
        ],
        readyNote: "Store in an airtight jar · keeps for months",
        usage: [
            RecipeUsage(symbol: "leaf", text: "1 teaspoon per pot, mixed into the topsoil"),
            RecipeUsage(symbol: "drop", text: "Water well afterwards"),
            RecipeUsage(symbol: "calendar", text: "Once a month while plants fruit")
        ]
    )

    static let riceWater = FertiliserRecipe(
        id: "rice", category: .fertiliser, typeLabel: "Liquid fertiliser", name: "Rice water feed",
        art: .jar(asset: "jar-rice", label: "Rice water", ingredient: "ingredient-rice", pairs: false),
        readyIn: "1 day", effort: "Very easy", gives: "Gentle boost", tint: 0xE3ECD9, spot: .bucket,
        notes: [
            "Use the water from rinsing uncooked rice, never salty cooking water.",
            "It’s gentle, so it suits houseplants like money plant, tulsi and ferns.",
            "Use it within 2 days, before it ferments."
        ],
        needs: ["1 cup uncooked rice", "2 cups water", "Bowl", "Strainer", "Bottle"],
        steps: [
            RecipeStep(
                shortTitle: "Rinse", title: "Rinse the rice", duration: "2 min", effect: .toss,
                dos: ["Cover the rice with 2 cups of water", "Swirl it with your hand for a minute"],
                donts: ["Don’t add salt or oil"],
                why: "Swirling releases the starch and minerals into the water."
            ),
            RecipeStep(
                shortTitle: "Strain", title: "Strain the cloudy water", duration: "2 min", effect: .strain,
                dos: ["Pour the water through a strainer into a bottle", "Cook the rice as usual"],
                donts: ["Don’t use water from cooked rice"],
                why: "Cooking water is too starchy and often salty."
            ),
            RecipeStep(
                shortTitle: "Rest", title: "Let it rest for a day", duration: "24 hours", effect: .wait,
                wait: RecipeWait(remaining: "18 h", progress: 0.25),
                dos: ["Keep the bottle at room temperature, lid loose"],
                donts: ["Don’t leave it longer than 2 days"],
                why: "A short rest lets helpful microbes start working."
            ),
            RecipeStep(
                shortTitle: "Feed", title: "Water your plants with it", duration: "5 min", effect: .feed,
                dos: ["Pour it at the base like normal water", "Use it once a week"],
                donts: ["Don’t use it if it smells sour or rotten"],
                why: "Once a week is enough for a gentle, steady boost."
            )
        ],
        readyNote: "Use within 2 days",
        usage: [
            RecipeUsage(symbol: "drop", text: "Use it undiluted, like normal water"),
            RecipeUsage(symbol: "leaf", text: "Pour at the base of houseplants"),
            RecipeUsage(symbol: "calendar", text: "Once a week")
        ]
    )

    static let onionPeelTea = FertiliserRecipe(
        id: "onion", category: .fertiliser, typeLabel: "Liquid fertiliser", name: "Onion peel tea",
        art: .jar(asset: "jar-onion", label: "Onion tea", ingredient: "ingredient-onion", pairs: true),
        readyIn: "1 day", effort: "Easy", gives: "Potassium", tint: 0xFBE3D3, spot: .bucket,
        notes: [
            "Use only the dry, papery outer skins.",
            "It’s a mild mineral feed for leafy greens and herbs.",
            "Strain it within a day, before it starts to smell."
        ],
        needs: ["Skins of 4–5 onions", "1 litre jar", "Water", "Strainer"],
        steps: [
            RecipeStep(
                shortTitle: "Collect", title: "Collect the dry skins", duration: "2 min", effect: .toss,
                dos: ["Save the outer skins from 4–5 onions"],
                donts: ["Don’t add fleshy onion pieces"],
                why: "The dry skins hold the minerals without rotting."
            ),
            RecipeStep(
                shortTitle: "Soak", title: "Soak overnight", duration: "12 hours", effect: .wait,
                wait: RecipeWait(remaining: "9 h", progress: 0.25),
                dos: ["Cover the skins with 1 litre of water", "Leave it somewhere shady"],
                donts: ["Don’t close the lid tightly"],
                why: "A night is enough to draw out the minerals."
            ),
            RecipeStep(
                shortTitle: "Strain", title: "Strain the tea", duration: "2 min", effect: .strain,
                dos: ["Strain into a bottle", "Add the used skins to compost"],
                donts: ["Don’t keep it longer than 3 days"],
                why: "Strained tea stays fresh for a few days."
            ),
            RecipeStep(
                shortTitle: "Feed", title: "Dilute and feed", duration: "5 min", effect: .feed,
                dos: ["Mix 1 cup of tea with 2 cups of water", "Pour at the base of the plant"],
                donts: ["Don’t use it on seedlings"],
                why: "Diluted, it feeds without stressing young roots."
            )
        ],
        readyNote: "Keep it in the fridge · use within 3 days",
        usage: [
            RecipeUsage(symbol: "drop", text: "Mix 1 cup with 2 cups of water"),
            RecipeUsage(symbol: "leaf", text: "Best for leafy greens and herbs"),
            RecipeUsage(symbol: "calendar", text: "Feed once every 2 weeks")
        ]
    )
}
