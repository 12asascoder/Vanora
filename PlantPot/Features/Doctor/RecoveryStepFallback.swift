import Foundation

/// Do and Don't lists for recovery steps that have no hand-written guide in `RecoveryStepGuide`.
/// The step title picks the nearest kind of task, so every step gets advice that fits what it asks for.
enum RecoveryStepFallback {
    private struct Kind {
        let keywords: [String]
        let guide: RecoveryStepGuide.Guide
    }

    static func guide(for title: String) -> RecoveryStepGuide.Guide {
        let key = title.lowercased()
        return kinds.first { kind in kind.keywords.contains { key.contains($0) } }?.guide ?? general
    }

    private static func make(_ dos: [String], _ donts: [String]) -> RecoveryStepGuide.Guide {
        RecoveryStepGuide.Guide(dos: dos, donts: donts)
    }

    private static let general = make(
        [
            "Read the step note above, then do it calmly and in good light",
            "Look at the plant afterwards and note anything that changed",
            "Take a quick photo so you can compare tomorrow"
        ],
        [
            "Don’t rush this step if the plant looks stressed",
            "Don’t change several things at once"
        ]
    )

    // Order matters: the first kind whose keyword appears in the title wins.
    private static let kinds: [Kind] = [
        Kind(keywords: ["don't prune", "don’t prune", "leave damaged", "keep the usual"], guide: make(
            [
                "Leave the plant as it is for now and keep its usual routine",
                "Check it again in a few days for new growth",
                "Only trim parts that are fully dead and dry"
            ],
            ["Don’t cut green or partly green leaves", "Don’t change light, water and feeding all at once"]
        )),
        Kind(keywords: ["spray", "fungicide", "neem", "copper", "sulfur", "spinosad"], guide: make(
            [
                "Mix the spray exactly as the label or the step note says",
                "Test on one leaf and wait a day before treating the whole plant",
                "Coat both sides of the leaves, especially the undersides, in the evening or on a cloudy morning"
            ],
            ["Don’t spray in direct midday sun", "Don’t mix two different treatments together"]
        )),
        Kind(keywords: ["repeat"], guide: make(
            [
                "Do the same treatment again, in the same way as last time",
                "Cover the undersides of the leaves again",
                "Write down the date so you can count the rounds"
            ],
            ["Don’t skip a round because the plant looks better", "Don’t increase the strength"]
        )),
        Kind(keywords: ["isolate", "quarantine"], guide: make(
            [
                "Move the pot well away from every other plant, ideally to another room",
                "Wash your hands and tools after touching it",
                "Keep it apart until the new growth stays clean"
            ],
            ["Don’t put it back beside healthy plants too early", "Don’t share its saucer, tools or water"]
        )),
        Kind(keywords: [
            "remove the plant", "remove the infected plant", "decide on the plant", "plan to replace", "report it"
        ], guide: make(
            [
                "Check how much of the plant is still healthy before you decide",
                "If it can’t be saved, lift it with its roots and seal it in a bag",
                "Wash the pot, tools and your hands afterwards"
            ],
            ["Don’t compost it", "Don’t replant in the same soil"]
        )),
        Kind(keywords: [
            "repot", "unpot", "top-dress", "cover the soil", "mulch", "roots", "reuse the soil", "renew the bed",
            "bigger pot"
        ], guide: make(
            [
                "Work gently so you don’t tear healthy roots",
                "Use a clean pot with drainage holes and fresh, free-draining mix",
                "Water lightly afterwards, then let the top layer dry"
            ],
            ["Don’t reuse the old soil on the plant", "Don’t bury the stem deeper than before"]
        )),
        Kind(keywords: [
            "water", "soak", "flush", "misting", "humidity", "dry", "drainage"
        ], guide: make(
            [
                "Check the soil with a finger first: wait until the top 2–3 cm are dry",
                "Pour slowly at the base, in the morning, until water drains out",
                "Empty the saucer after 10 minutes"
            ],
            ["Don’t wet the leaves", "Don’t water again while the soil is still damp"]
        )),
        Kind(keywords: ["disinfect", "tools", "wash your hands"], guide: make(
            [
                "Wipe the blades with 70% alcohol or a 10% bleach solution",
                "Clean again between plants, not just at the start",
                "Let the tools air dry before you use them"
            ],
            ["Don’t reuse uncleaned tools on healthy plants", "Don’t rinse in the same bucket you water from"]
        )),
        Kind(keywords: ["trap", "net the", "psyllid", "beetle", "aphid", "whitefl", "mite", "thrips", "larva",
                        "insect", "hand-pick", "squash", "dab them", "bt if"], guide: make(
            [
                "Look under the leaves and along the stems to find every pest",
                "Remove or treat what you find, working from the top down",
                "Check the plants nearby as well"
            ],
            ["Don’t skip the leaf undersides", "Don’t treat only the plant you can see pests on"]
        )),
        Kind(keywords: ["wipe", "rinse", "shower", "blast", "vacuum", "scrape", "clean the leaves"], guide: make(
            [
                "Use a soft damp cloth or a gentle stream of lukewarm water",
                "Clean the tops and undersides, working from the base up",
                "Let the leaves dry before you move the plant back into the sun"
            ],
            ["Don’t scrub hard or tear the leaf surface", "Don’t use strong soap or leaf-shine products"]
        )),
        Kind(keywords: [
            "remove", "cut", "strip", "trim", "prune", "pick off", "thin", "clear", "rake", "clean up", "pinch",
            "sealed", "seal big"
        ], guide: make(
            [
                "Wipe your scissors with alcohol before the first cut",
                "Cut each affected part at its base, just above healthy growth",
                "Bag what you cut straight away and bin it"
            ],
            ["Don’t remove more than a third of the plant in one day", "Don’t compost diseased material"]
        )),
        Kind(keywords: ["light", "sun", "shade", "warm", "ventilat", "air", "space", "fan"], guide: make(
            [
                "Move the plant to bright, indirect light with fresh air moving past it",
                "Keep it away from cold windows, vents and radiators",
                "Make changes gradually, a little more each day"
            ],
            ["Don’t move it straight into harsh midday sun", "Don’t crowd it against other plants"]
        )),
        Kind(keywords: ["feed", "nitrogen", "fertil"], guide: make(
            [
                "Use a balanced feed at half the label strength",
                "Water the soil lightly first so the roots aren’t dry",
                "Note the date and wait before feeding again"
            ],
            ["Don’t feed a stressed, dry plant", "Don’t add extra because it looks weak"]
        )),
        Kind(keywords: [
            "check", "scan", "watch", "compare", "look", "tap test", "inspect", "find", "mark", "test", "review"
        ], guide: make(
            [
                "Look at both sides of several leaves and at the stems",
                "Compare with your last photo or note",
                "Take a clear photo in similar light so you can track change"
            ],
            ["Don’t change the angle or light every time", "Don’t judge from one leaf alone"]
        )),
        Kind(keywords: ["resistant", "next time", "next season", "rotate", "choose", "protect new"], guide: make(
            [
                "Write the reminder down now so you don’t forget by next season",
                "Pick healthy, certified plants or seed when you replant",
                "Use fresh soil or a different bed"
            ],
            ["Don’t keep seed or cuttings from this plant", "Don’t plant the same crop in the same spot"]
        ))
    ]
}
