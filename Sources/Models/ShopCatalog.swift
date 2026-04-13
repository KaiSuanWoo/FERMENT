import SwiftUI

/// Static catalog of all purchasable shop items.
enum ShopCatalog {

    // MARK: - Themes

    static let themes: [PurchasableTheme] = [
        PurchasableTheme(
            id: "default", name: "Default",
            accent: Color(hex: "#F8C5C1"),
            background: Color(hex: "#FAF7F2"),
            connector: Color(hex: "#F5E6C8"),
            cost: 0, icon: "circle.fill"
        ),
        PurchasableTheme(
            id: "sunset", name: "Sunset",
            accent: Color(hex: "#F5A623"),
            background: Color(hex: "#FFF8F0"),
            connector: Color(hex: "#FFE4C4"),
            cost: 100, icon: "sunset.fill"
        ),
        PurchasableTheme(
            id: "ocean", name: "Ocean",
            accent: Color(hex: "#5BBFAD"),
            background: Color(hex: "#F0FAFA"),
            connector: Color(hex: "#C8E6E6"),
            cost: 100, icon: "water.waves"
        ),
        PurchasableTheme(
            id: "lavender", name: "Lavender",
            accent: Color(hex: "#C4A6E8"),
            background: Color(hex: "#FAF5FF"),
            connector: Color(hex: "#E8D8F5"),
            cost: 100, icon: "sparkle"
        ),
        PurchasableTheme(
            id: "matcha", name: "Matcha",
            accent: Color(hex: "#72C462"),
            background: Color(hex: "#F5FAF2"),
            connector: Color(hex: "#D4E8C8"),
            cost: 150, icon: "leaf.fill"
        ),
        PurchasableTheme(
            id: "midnight", name: "Midnight",
            accent: Color(hex: "#8B9DC3"),
            background: Color(hex: "#F2F4FA"),
            connector: Color(hex: "#D0D8E8"),
            cost: 200, icon: "moon.stars.fill"
        ),
    ]

    // MARK: - Companions

    static let companions: [Companion] = [
        Companion(
            id: "blobby", name: "Blobby", icon: "face.smiling.inverse",
            color: Color(hex: "#F8C5C1"), cost: 0,
            greetings: [
                "Let's do this!",
                "You got this today!",
                "One step at a time!",
                "Ready when you are!",
                "Hey there, let's go!",
            ],
            completionMessages: [
                "Nice one!",
                "Keep going!",
                "You're on fire!",
                "Wooo! Another one done!",
                "That's the way!",
            ],
            nudgeMessages: [
                "Ready for the next step?",
                "No rush, take your time.",
                "You're doing great!",
                "One more step?",
                "Still here with you!",
            ],
            overdueMessages: [
                "Deadlines are tough. One small thing?",
                "Hey, no pressure. Let's just try one step.",
                "We're past the clock, but we can still do this!",
                "It's okay. Progress > perfection.",
            ]
        ),
        Companion(
            id: "whiskers", name: "Whiskers", icon: "cat.fill",
            color: Color(hex: "#F5A623"), cost: 120,
            greetings: [
                "*purrs* Let's hunt some goals!",
                "Meow! Time to pounce on tasks!",
                "Whiskers reporting for duty!",
                "*stretches* Ready to go!",
            ],
            completionMessages: [
                "*purrs loudly* Well done!",
                "Purrfect work!",
                "That was a good catch!",
                "*happy tail flick*",
                "Meow-velous!",
            ],
            nudgeMessages: [
                "*nudges you gently*",
                "*taps your hand with paw*",
                "Meow? One more?",
                "*curls up next to you*",
            ],
            overdueMessages: [
                "*concerned meow* We can still do this.",
                "Even cats land on their feet. Let's try again.",
                "*nuzzles* One small step?",
            ]
        ),
        Companion(
            id: "spore", name: "Spore", icon: "leaf.circle.fill",
            color: Color(hex: "#5BBFAD"), cost: 150,
            greetings: [
                "Time to grow!",
                "Let's plant some seeds today!",
                "Every step is a new leaf!",
                "Sprouting up for you!",
            ],
            completionMessages: [
                "Another leaf unfurled!",
                "Growing stronger!",
                "That step really bloomed!",
                "Roots getting deeper!",
                "Photosynthesizing that energy!",
            ],
            nudgeMessages: [
                "Even small seeds need watering...",
                "Growth takes time. Ready?",
                "Shall we plant the next step?",
                "The soil is ready!",
            ],
            overdueMessages: [
                "Plants bend, they don't break. Neither will we.",
                "A late bloom is still a bloom.",
                "Let's water just one seed today.",
            ]
        ),
        Companion(
            id: "bolt", name: "Bolt", icon: "bolt.circle.fill",
            color: Color(hex: "#F5C843"), cost: 200,
            greetings: [
                "SYSTEMS ONLINE! Let's go!",
                "Charging up... Ready!",
                "Bolt at your service!",
                "Power level: maximum!",
            ],
            completionMessages: [
                "TASK COMPLETE! +1 power!",
                "Efficiency: 100%!",
                "Processing... NICE!",
                "Achievement unlocked!",
                "Power surge detected!",
            ],
            nudgeMessages: [
                "Standby mode... awaiting input.",
                "Battery at 80%. Ready to go?",
                "Idle cycle detected. Next task?",
                "Systems nominal. Your move!",
            ],
            overdueMessages: [
                "Timeline exceeded. Recalibrating...",
                "Error 408: Timeout. But we can retry!",
                "Overdue? I've computed a recovery plan: one step.",
            ]
        ),
    ]

    // MARK: - Celebration Flair

    static let flair: [CelebrationFlair] = [
        CelebrationFlair(
            id: "default", name: "Classic",
            description: "Standard confetti circles",
            icon: "circle.fill",
            particleColors: [
                Color(hex: "#F8C5C1"),
                Color(hex: "#72C462"),
                Color(hex: "#00A58D"),
                Color(hex: "#F5E6C8"),
                Color(hex: "#B66D65"),
            ],
            cost: 0
        ),
        CelebrationFlair(
            id: "golden_hour", name: "Golden Hour",
            description: "Gold & amber particle burst",
            icon: "sun.max.fill",
            particleColors: [
                Color(hex: "#F5C843"),
                Color(hex: "#F5A623"),
                Color(hex: "#FFD700"),
                Color(hex: "#FFA500"),
                Color(hex: "#FFE4B5"),
            ],
            cost: 80
        ),
        CelebrationFlair(
            id: "ocean_spray", name: "Ocean Spray",
            description: "Teal & blue particle burst",
            icon: "water.waves",
            particleColors: [
                Color(hex: "#5BBFAD"),
                Color(hex: "#00A58D"),
                Color(hex: "#87CEEB"),
                Color(hex: "#4FC3F7"),
                Color(hex: "#B2DFDB"),
            ],
            cost: 80
        ),
        CelebrationFlair(
            id: "cherry_blossom", name: "Cherry Blossom",
            description: "Pink & white falling petals",
            icon: "camera.macro",
            particleColors: [
                Color(hex: "#FFB7C5"),
                Color(hex: "#FF69B4"),
                Color(hex: "#FFC0CB"),
                Color(hex: "#FFFFFF"),
                Color(hex: "#F8C5C1"),
            ],
            cost: 100
        ),
        CelebrationFlair(
            id: "fireworks", name: "Fireworks",
            description: "Red & orange explosive burst",
            icon: "flame.fill",
            particleColors: [
                Color(hex: "#E85D5D"),
                Color(hex: "#F5A623"),
                Color(hex: "#FF4500"),
                Color(hex: "#FF6347"),
                Color(hex: "#F5C843"),
            ],
            cost: 120
        ),
    ]

    // MARK: - Boosts

    static let boosts: [Boost] = [
        Boost(
            id: "double_brew", name: "Double Brew",
            description: "2\u{00d7} points on step completion for 24 hours",
            icon: "cup.and.saucer.fill",
            color: Color(hex: "#F5C843"),
            cost: 80, durationHours: 24
        ),
        Boost(
            id: "streak_shield", name: "Streak Shield",
            description: "Block one overdue penalty",
            icon: "shield.fill",
            color: Color(hex: "#5BBFAD"),
            cost: 60, durationHours: nil
        ),
        Boost(
            id: "head_start", name: "Head Start",
            description: "Next new goal starts with +25 bonus points",
            icon: "hare.fill",
            color: Color(hex: "#F5A623"),
            cost: 100, durationHours: nil
        ),
    ]

    // MARK: - Lookup Helpers

    static func theme(id: String) -> PurchasableTheme? {
        themes.first { $0.id == id }
    }

    static func companion(id: String) -> Companion? {
        companions.first { $0.id == id }
    }

    static func flairItem(id: String) -> CelebrationFlair? {
        flair.first { $0.id == id }
    }

    static func boost(id: String) -> Boost? {
        boosts.first { $0.id == id }
    }
}
