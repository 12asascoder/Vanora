import Foundation

// MARK: - Compost recipes

extension FertiliserRecipe {
    static let kitchenCompost = FertiliserRecipe(
        id: "compost", category: .compost, typeLabel: "Compost", name: "Kitchen compost",
        art: .scene(asset: "art-pile"), readyIn: "6–8 weeks", effort: "Medium", gives: "All-round food",
        tint: 0xE7D3B5, spot: .bin,
        notes: [
            "Mix 2 parts brown (dry leaves, cardboard) to 1 part green (kitchen scraps).",
            "Never add meat, dairy, oil or cooked food. They smell and attract pests.",
            "Chennai heat speeds things up. Keep the bin in shade so it doesn’t dry out."
        ],
        needs: ["Bin or pot with holes", "Dry leaves or cardboard", "Vegetable and fruit scraps", "Water"],
        steps: [
            RecipeStep(
                shortTitle: "Spot", title: "Pick a spot and a bin", duration: "15 min", effect: .stir,
                dos: ["Choose a shady spot with good airflow", "Make 8–10 holes in the sides and base"],
                donts: ["Don’t put it in full sun", "Don’t use a bin with no holes"],
                why: "Compost needs air to break down without smelling."
            ),
            RecipeStep(
                shortTitle: "Browns", title: "Start with a brown layer", duration: "10 min", effect: .toss,
                dos: ["Add a 10 cm layer of dry leaves or torn cardboard"],
                donts: ["Don’t use glossy or printed paper"],
                why: "A dry base soaks up extra moisture."
            ),
            RecipeStep(
                shortTitle: "Greens", title: "Add greens, cover with browns", duration: "Every few days",
                effect: .toss,
                dos: ["Add chopped vegetable and fruit scraps", "Cover every layer with twice as much brown"],
                donts: ["Don’t add meat, dairy, oil or cooked food", "Don’t leave scraps uncovered"],
                why: "Covering scraps stops flies and smell."
            ),
            RecipeStep(
                shortTitle: "Moisten", title: "Keep it damp", duration: "2 min", effect: .feed,
                dos: ["Sprinkle water until it feels like a squeezed sponge"],
                donts: ["Don’t let water pool at the bottom"],
                why: "Microbes need moisture, but too much drowns them."
            ),
            RecipeStep(
                shortTitle: "Turn", title: "Turn it once a week", duration: "6 weeks", effect: .stir,
                wait: RecipeWait(remaining: "Turn 4 of 6 · today", progress: 0.5, cardNote: "Turn it today"),
                dos: ["Mix from the bottom to the top with a fork or stick", "Add browns if it smells"],
                donts: ["Don’t skip more than 2 weeks", "Don’t pack it down"],
                why: "Turning adds air, which keeps it warm and working."
            ),
            RecipeStep(
                shortTitle: "Harvest", title: "Check it’s ready and sieve", duration: "20 min", effect: .feed,
                dos: ["Look for dark, crumbly soil with an earthy smell", "Sieve out big pieces and return them"],
                donts: ["Don’t use it while it’s still warm or smelly"],
                why: "Unfinished compost can harm roots."
            )
        ],
        readyNote: "Store it covered · use within 6 months",
        usage: [
            RecipeUsage(symbol: "leaf", text: "Mix 1 part compost into 3 parts potting soil"),
            RecipeUsage(symbol: "square.stack.3d.up", text: "Spread a 2 cm layer on garden beds"),
            RecipeUsage(symbol: "calendar", text: "Top up pots every season")
        ]
    )

    static let leafCompost = FertiliserRecipe(
        id: "leaf", category: .compost, typeLabel: "Compost", name: "Dry leaf compost",
        art: .scene(asset: "art-leaves"), readyIn: "3–4 months", effort: "Easy", gives: "Soil structure",
        tint: 0xF3E3C9, spot: .bin,
        notes: [
            "Shred the leaves first, they break down twice as fast.",
            "Keep the pile as damp as a squeezed sponge.",
            "Leaf mould makes soil light and airy. It is low in nutrients, so pair it with compost."
        ],
        needs: ["Dry fallen leaves", "Bag or bin with holes", "Water", "Garden fork"],
        steps: [
            RecipeStep(
                shortTitle: "Shred", title: "Collect and shred leaves", duration: "20 min", effect: .toss,
                dos: ["Gather dry fallen leaves", "Tear or mow them into small pieces"],
                donts: ["Don’t use diseased leaves"],
                why: "Small pieces give microbes more surface to work on."
            ),
            RecipeStep(
                shortTitle: "Pack", title: "Pack and dampen", duration: "10 min", effect: .feed,
                dos: ["Fill the bag or bin loosely", "Sprinkle water as you go"],
                donts: ["Don’t press the leaves down hard"],
                why: "Air and moisture together start the breakdown."
            ),
            RecipeStep(
                shortTitle: "Turn", title: "Turn it once a month", duration: "3 months", effect: .stir,
                wait: RecipeWait(remaining: "Turn 1 of 3 · in 9 days", progress: 0.2),
                dos: ["Mix the pile with a fork", "Add water if it feels dry"],
                donts: ["Don’t let it dry out completely"],
                why: "Turning keeps the whole pile breaking down evenly."
            ),
            RecipeStep(
                shortTitle: "Harvest", title: "Use the leaf mould", duration: "15 min", effect: .feed,
                dos: ["Look for dark, crumbly flakes", "Mix it into potting soil"],
                donts: ["Don’t use it if leaves are still whole"],
                why: "Finished leaf mould holds water and air around roots."
            )
        ],
        readyNote: "Store it in a bag · keeps for a year",
        usage: [
            RecipeUsage(symbol: "leaf", text: "Mix 1 part into 3 parts potting soil"),
            RecipeUsage(symbol: "drop", text: "Helps pots hold water longer"),
            RecipeUsage(symbol: "calendar", text: "Use when repotting")
        ]
    )

    static let wormBinCompost = FertiliserRecipe(
        id: "vermi", category: .vermicompost, typeLabel: "Vermicompost", name: "Worm bin compost",
        art: .scene(asset: "art-worms"), readyIn: "6–8 weeks", effort: "Medium", gives: "Rich all-round food",
        tint: 0xDCEAF2, spot: .bin,
        notes: [
            "Use red wiggler worms (Eisenia fetida), not garden earthworms.",
            "Worms like 15–30 °C. In Chennai, keep the bin indoors or in deep shade.",
            "No citrus, onion, garlic, spicy food, meat, dairy or oil."
        ],
        needs: ["Plastic bin with lid", "Shredded newspaper", "250 g red wiggler worms", "Vegetable scraps"],
        steps: WormBinSteps.all,
        readyNote: "Store it covered · use within 6 months",
        usage: [
            RecipeUsage(symbol: "leaf", text: "Mix 1 handful into each pot"),
            RecipeUsage(symbol: "square.stack.3d.up", text: "Add a thin layer under seedlings"),
            RecipeUsage(symbol: "calendar", text: "Top up every 2 months")
        ]
    )

    static let vermiwash = FertiliserRecipe(
        id: "vermiwash", category: .vermicompost, typeLabel: "Vermicompost", name: "Vermiwash",
        art: .scene(asset: "art-wash"), readyIn: "1 week", effort: "Easy", gives: "Liquid boost",
        tint: 0xE3ECD9, spot: .bin,
        notes: [
            "You need a worm bin that has been running for at least a month.",
            "Always dilute it, 1 part vermiwash to 5 parts water.",
            "Collect it in a clean container and use it within a week."
        ],
        needs: ["Running worm bin", "Tray under the bin", "Water", "Bottle"],
        steps: [
            RecipeStep(
                shortTitle: "Moisten", title: "Water the worm bin", duration: "2 min", effect: .feed,
                dos: ["Pour 1 litre of water slowly over the bedding"],
                donts: ["Don’t flood the bin"],
                why: "Water picks up nutrients as it trickles through."
            ),
            RecipeStep(
                shortTitle: "Collect", title: "Collect the drainings", duration: "1 week", effect: .strain,
                wait: RecipeWait(remaining: "Collect for 5 more days", progress: 0.3),
                dos: ["Let the liquid drip into the tray", "Pour it into a bottle each day"],
                donts: ["Don’t leave it standing in the sun"],
                why: "A week of collecting gives you enough to share around."
            ),
            RecipeStep(
                shortTitle: "Dilute", title: "Dilute 1 to 5", duration: "2 min", effect: .stir,
                dos: ["Mix 1 cup of vermiwash with 5 cups of water"],
                donts: ["Don’t use it undiluted"],
                why: "Undiluted vermiwash is strong enough to burn roots."
            ),
            RecipeStep(
                shortTitle: "Feed", title: "Feed your plants", duration: "5 min", effect: .feed,
                dos: ["Pour at the base, or spray lightly on leaves in the evening"],
                donts: ["Don’t spray in hot midday sun"],
                why: "Evening feeding avoids scorching wet leaves."
            )
        ],
        readyNote: "Keep it covered · use within a week",
        usage: [
            RecipeUsage(symbol: "drop", text: "Mix 1 cup with 5 cups of water"),
            RecipeUsage(symbol: "leaf", text: "Pour at the base or spray in the evening"),
            RecipeUsage(symbol: "calendar", text: "Feed once a week")
        ]
    )

    /// Every tested recipe, in Explore order.
    static let all: [FertiliserRecipe] = [
        .bananaPeelTea, .eggshellPowder, .riceWater, .onionPeelTea,
        .kitchenCompost, .leafCompost, .wormBinCompost, .vermiwash
    ]
}

// MARK: - Worm bin steps

/// Kept apart so each recipe stays short and readable.
enum WormBinSteps {
    static let all = [
        RecipeStep(
            shortTitle: "Bin", title: "Prepare the bin", duration: "20 min", effect: .stir,
            dos: ["Make small holes in the lid and sides", "Place a tray under it to catch liquid"],
            donts: ["Don’t use a clear bin, worms need darkness"],
            why: "Air holes keep worms breathing, and the tray collects vermiwash."
        ),
        RecipeStep(
            shortTitle: "Bedding", title: "Add damp bedding", duration: "15 min", effect: .toss,
            dos: ["Fill half the bin with shredded paper", "Dampen it like a squeezed sponge"],
            donts: ["Don’t soak it"],
            why: "Bedding is the worms’ home and their first food."
        ),
        RecipeStep(
            shortTitle: "Worms", title: "Add the worms", duration: "5 min", effect: .feed,
            dos: ["Spread the worms on top and leave the lid off for an hour", "They burrow down on their own"],
            donts: ["Don’t feed them on the first day"],
            why: "Worms settle in better with a day to adjust."
        ),
        RecipeStep(
            shortTitle: "Feed", title: "Feed them weekly", duration: "Every week", effect: .toss,
            wait: RecipeWait(remaining: "Next feed in 2 days", progress: 0.4),
            dos: ["Bury a small handful of chopped scraps under the bedding", "Rotate the spot each time"],
            donts: ["Don’t add citrus, onion or spicy food", "Don’t overfeed, uneaten food rots"],
            why: "Burying food stops fruit flies."
        ),
        RecipeStep(
            shortTitle: "Moist", title: "Keep it moist and dark", duration: "6 weeks", effect: .feed,
            dos: ["Mist the bedding if it feels dry", "Keep the lid on"],
            donts: ["Don’t leave it in the sun"],
            why: "Worms breathe through their skin and dry out fast."
        ),
        RecipeStep(
            shortTitle: "Harvest", title: "Harvest the compost", duration: "2 weeks", effect: .feed,
            dos: ["Push finished compost to one side", "Add fresh bedding and food on the other side"],
            donts: ["Don’t tip the whole bin out, you’ll lose the worms"],
            why: "Worms move to the fresh food on their own."
        )
    ]
}
