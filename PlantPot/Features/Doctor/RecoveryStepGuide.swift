import Foundation

/// Exact steps (Do) and the precise cautions (Don't) for every recovery care task in
/// `disease_recovery_solutions.json` plus the fallback protocol.
enum RecoveryStepGuide {
    struct Guide {
        let dos: [String]
        let donts: [String]
    }

    static func guide(for title: String) -> Guide? {
        let key = title.lowercased()
        if let exact = byTitle[key] ?? extras[key] {
            return exact
        }
        return aliases.first { key.contains($0.keyword) }.flatMap { byTitle[$0.title] }
    }

    /// Guides from the `RecoveryGuides+…` files, keyed by lowercase title.
    private static let extras: [String: Guide] = {
        let entries = fungalEntries + pestEntries + careEntries
        return Dictionary(entries.map { ($0.title, Guide(dos: $0.dos, donts: $0.donts)) }) { first, _ in first }
    }()

    /// Fallback-protocol titles that mean the same task as a seeded one.
    private static let aliases: [(keyword: String, title: String)] = [
        ("damaged tissue", "remove damaged tissue"), ("air flow", "improve air flow"),
        ("soil, not the leaves", "water at the base"), ("clean tools", "clean tools"),
        ("photo", "photo check-in"), ("spread", "scout for spread"), ("ongoing care", "steady light and feed")
    ]

    private static let byTitle: [String: Guide] = [
        "remove damaged tissue": Guide(
            dos: [
                "Wipe your scissors with alcohol before the first cut",
                "Cut each spotted or dead leaf at its base, just above healthy growth",
                "Bag the cut leaves straight away and bin them"
            ],
            donts: [
                "Don’t remove more than a third of the leaves in one day",
                "Don’t compost diseased leaves"
            ]
        ),
        "remove fallen debris": Guide(
            dos: [
                "Pick up every fallen leaf and petal from the soil surface",
                "Clear the saucer and the area around the pot",
                "Bag the debris and bin it, away from other plants"
            ],
            donts: [
                "Don’t leave wet leaves lying on the soil overnight",
                "Don’t put the debris in your compost"
            ]
        ),
        "water at the base": Guide(
            dos: [
                "Water in the morning so the plant dries out by evening",
                "Pour slowly onto the soil around the stem until it drains from the pot",
                "Empty the saucer after 10 minutes"
            ],
            donts: [
                "Don’t splash water on the leaves",
                "Don’t water again if the top 2 cm of soil is still damp"
            ]
        ),
        "reduce leaf wetness": Guide(
            dos: [
                "Move the plant out of rain or away from sprinklers",
                "Pat wet leaves dry gently with a soft cloth",
                "Give it a spot with moving air so leaves dry within a few hours"
            ],
            donts: [
                "Don’t mist the leaves while spots are active",
                "Don’t water late in the evening"
            ]
        ),
        "isolate the plant": Guide(
            dos: [
                "Move the plant at least 1 metre away from other plants",
                "Use a separate watering can or water it last",
                "Wash your hands after touching it"
            ],
            donts: [
                "Don’t let its leaves touch neighbouring plants",
                "Don’t move it back until no new spots appear for a week"
            ]
        ),
        "check roots": Guide(
            dos: [
                "Water lightly first, then tip the plant gently out of its pot",
                "Look for firm, white or light-tan roots",
                "Snip off any brown, mushy or bad-smelling roots with clean scissors"
            ],
            donts: [
                "Don’t pull the plant out by its stem",
                "Don’t leave the roots exposed in direct sun"
            ]
        ),
        "shade midday sun": Guide(
            dos: [
                "Move the plant out of direct sun from about 11 am to 3 pm",
                "Or cover it with a light cloth or shade net during those hours",
                "Give it back gentle morning light"
            ],
            donts: [
                "Don’t move it into full darkness",
                "Don’t water it in the midday heat"
            ]
        ),
        "support weak stems": Guide(
            dos: [
                "Push a thin stake into the soil about 5 cm from the stem",
                "Tie the stem to the stake loosely with soft twine in a figure-eight",
                "Check the tie in a few days and loosen it if it presses into the stem"
            ],
            donts: [
                "Don’t tie the stem tightly",
                "Don’t push the stake through the root ball"
            ]
        ),
        "start protectant spray": Guide(
            dos: [
                "Mix the spray as the label says, or 1 tsp neem oil + a drop of soap in 1 litre of water",
                "Test it on one leaf and wait 24 hours",
                "Spray both sides of every leaf in the evening or on a cloudy morning"
            ],
            donts: [
                "Don’t spray in direct midday sun",
                "Don’t mix two different treatments together"
            ]
        ),
        "repeat cover spray": Guide(
            dos: [
                "Re-mix a fresh batch of the same spray",
                "Cover both sides of every leaf, including new growth",
                "Note today’s date so the next spray is 7 days later"
            ],
            donts: [
                "Don’t spray more often than the label allows",
                "Don’t spray a stressed plant in the heat of the day"
            ]
        ),
        "scout for spread": Guide(
            dos: [
                "Check the top and underside of every leaf on this plant",
                "Look over nearby plants for the same spots or pests",
                "Move any plant with new signs away from the others"
            ],
            donts: [
                "Don’t touch healthy plants straight after this one without washing your hands",
                "Don’t ignore one new spot — remove it today"
            ]
        ),
        "improve air flow": Guide(
            dos: [
                "Space pots so their leaves don’t touch",
                "Thin out crowded inner stems with clean scissors",
                "Open a window or place it where air moves freely"
            ],
            donts: [
                "Don’t put it right in front of a strong fan or AC vent",
                "Don’t crowd it back in with other plants"
            ]
        ),
        "clean tools": Guide(
            dos: [
                "Wipe blades with 70% alcohol or soapy water",
                "Let the tools dry completely",
                "Store them away from the sick plant"
            ],
            donts: [
                "Don’t use the same tools on a healthy plant before cleaning them",
                "Don’t put tools away wet"
            ]
        ),
        "photo check-in": Guide(
            dos: [
                "Photograph the same leaves as last time",
                "Use similar daylight and the same angle",
                "Compare it with the previous photo for new spots or new growth"
            ],
            donts: [
                "Don’t use the flash",
                "Don’t move or clean the leaves just for the photo"
            ]
        ),
        "mulch bare soil": Guide(
            dos: [
                "Spread a 2–3 cm layer of dry leaves, bark or coco husk over the soil",
                "Keep it 2 cm away from the stem",
                "Top it up when the soil shows through"
            ],
            donts: [
                "Don’t pile mulch against the stem",
                "Don’t use mulch from diseased plants"
            ]
        ),
        "steady light and feed": Guide(
            dos: [
                "Keep the plant in the same bright, indirect spot each day",
                "Feed with half-strength liquid fertiliser once this week",
                "Water only when the top of the soil is dry"
            ],
            donts: [
                "Don’t give extra fertiliser to speed it up",
                "Don’t move it to a new spot while it recovers"
            ]
        ),
        "rinse undersides": Guide(
            dos: [
                "Support each leaf with your hand",
                "Rinse the undersides with a gentle stream of lukewarm water",
                "Let the plant drain and dry in a shaded, airy place"
            ],
            donts: [
                "Don’t use a hard jet of water",
                "Don’t rinse in the evening — leaves must dry before night"
            ]
        ),
        "adjust watering": Guide(
            dos: [
                "Push a finger 2 cm into the soil before watering",
                "Water only when it feels dry at that depth",
                "Water until it drains, then empty the saucer"
            ],
            donts: [
                "Don’t water on a fixed schedule regardless of the soil",
                "Don’t let the pot sit in standing water"
            ]
        ),
        "replace top soil": Guide(
            dos: [
                "Scoop out the top 2–3 cm of old soil",
                "Replace it with fresh potting mix",
                "Water lightly to settle the new soil"
            ],
            donts: [
                "Don’t dig into or damage the roots",
                "Don’t reuse the old soil for other plants"
            ]
        ),
        "end-of-week review": Guide(
            dos: [
                "Compare this week’s photos from the first day to today",
                "Count new healthy leaves against new spots",
                "Update the plant’s condition in the app"
            ],
            donts: [
                "Don’t stop the plan early if spots are still appearing",
                "Don’t judge recovery by one leaf"
            ]
        )
    ]
}
