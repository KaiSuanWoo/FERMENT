import Foundation

// MARK: - Task Node

enum NodeState {
    case pending
    case active
    case completed
}

struct MicroStep: Identifiable {
    let id: UUID
    var text: String
    var state: NodeState
    var notes: String
    var icon: String?  // nil = show step number; set to SF Symbol name to override

    init(id: UUID = UUID(), text: String, state: NodeState = .pending, notes: String = "", icon: String? = nil) {
        self.id = id
        self.text = text
        self.state = state
        self.notes = notes
        self.icon = icon
    }
}

// MARK: - Goal Phase

enum GoalPhase: Equatable {
    case drafting    // Just generated, user can freely edit
    case committed   // Locked in with deadline — rules active
    case completed   // All steps done — ready for archive
    case archived    // Moved to archive
}

// MARK: - Deletion Record

struct DeletionRecord: Identifiable {
    let id: UUID
    let stepText: String
    let reason: String
    let deletedAt: Date
    let pointsDeducted: Int

    init(id: UUID = UUID(), stepText: String, reason: String, deletedAt: Date = Date(), pointsDeducted: Int = PointsConfig.stepDeletionPenalty) {
        self.id = id
        self.stepText = stepText
        self.reason = reason
        self.deletedAt = deletedAt
        self.pointsDeducted = pointsDeducted
    }
}

// MARK: - Points

enum PointsConfig {
    static let stepCompleted = 10
    static let stepCompletedOnTime = 5
    static let goalCompleted = 50
    static let goalCompletedOnTime = 25
    static let stepDeletionPenalty = 15    // Deducted when deleting post-lock
    static let overduePenalty = 20         // One-time penalty when deadline passes
}

// MARK: - Goal

struct Goal: Identifiable {
    let id: UUID
    var title: String
    var steps: [MicroStep]
    var paceLevel: Int // 1–5 (1 = Baby Steps, 5 = Full Sprint)

    // Commitment lifecycle
    var phase: GoalPhase
    var createdAt: Date
    var deadline: Date?
    var committedAt: Date?
    var completedAt: Date?

    // Points
    var pointsEarned: Int
    var deletionLog: [DeletionRecord]
    var overduePenaltyApplied: Bool

    var activeStepIndex: Int? {
        steps.firstIndex(where: { $0.state == .active })
    }

    var totalCompleted: Int {
        steps.filter { $0.state == .completed }.count
    }

    var isOverdue: Bool {
        guard phase == .committed, let deadline = deadline else { return false }
        return Date() > deadline
    }

    var isCompleted: Bool {
        !steps.isEmpty && steps.allSatisfy { $0.state == .completed }
    }

    init(
        id: UUID = UUID(),
        title: String,
        steps: [MicroStep],
        paceLevel: Int = 3,
        phase: GoalPhase = .drafting,
        createdAt: Date = Date(),
        deadline: Date? = nil,
        committedAt: Date? = nil,
        completedAt: Date? = nil,
        pointsEarned: Int = 0,
        deletionLog: [DeletionRecord] = [],
        overduePenaltyApplied: Bool = false
    ) {
        self.id = id
        self.title = title
        self.steps = steps
        self.paceLevel = paceLevel
        self.phase = phase
        self.createdAt = createdAt
        self.deadline = deadline
        self.committedAt = committedAt
        self.completedAt = completedAt
        self.pointsEarned = pointsEarned
        self.deletionLog = deletionLog
        self.overduePenaltyApplied = overduePenaltyApplied
    }
}

// MARK: - Preview Data

extension Goal {
    static let preview = Goal(
        title: "Deep clean the apartment",
        steps: [
            MicroStep(text: "Pick up everything off the floor", state: .completed),
            MicroStep(text: "Sort laundry into darks and lights", state: .completed),
            MicroStep(text: "Put all dishes in the sink", state: .completed),
            MicroStep(text: "Wipe down kitchen counters", state: .active),
            MicroStep(text: "Take out the trash and recycling", state: .pending),
            MicroStep(text: "Vacuum the living room", state: .pending),
            MicroStep(text: "Mop the kitchen floor", state: .pending),
        ],
        paceLevel: 2,
        phase: .committed,
        createdAt: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
        deadline: Calendar.current.date(byAdding: .day, value: 2, to: Date()),
        committedAt: Calendar.current.date(byAdding: .day, value: -4, to: Date()),
        pointsEarned: 30
    )

    static let previews: [Goal] = [

        // MARK: Active — committed, meaningful progress

        .preview,

        Goal(
            title: "Start a daily run habit",
            steps: [
                MicroStep(text: "Buy a pair of running shoes", state: .completed),
                MicroStep(text: "Download a couch-to-5K app", state: .completed),
                MicroStep(text: "Run for 10 minutes without stopping", state: .active),
                MicroStep(text: "Complete week 2 of the program", state: .pending),
                MicroStep(text: "Run your first parkrun", state: .pending),
                MicroStep(text: "Hit 5K under 35 minutes", state: .pending),
            ],
            paceLevel: 2,
            phase: .committed,
            createdAt: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
            deadline: Calendar.current.date(byAdding: .day, value: 18, to: Date()),
            committedAt: Calendar.current.date(byAdding: .day, value: -9, to: Date()),
            pointsEarned: 25
        ),

        // MARK: Active — drafting, zero progress (AI just generated this)

        Goal(
            title: "Build portfolio site",
            steps: [
                MicroStep(text: "Pick a visual direction and color palette", state: .active),
                MicroStep(text: "Sketch the homepage layout on paper", state: .pending),
                MicroStep(text: "Set up repo and Figma file", state: .pending),
                MicroStep(text: "Design hero and about sections", state: .pending),
                MicroStep(text: "Build it in code", state: .pending),
                MicroStep(text: "Deploy to a custom domain", state: .pending),
            ],
            paceLevel: 3,
            phase: .drafting,
            createdAt: Calendar.current.date(byAdding: .hour, value: -3, to: Date())!
        ),

        Goal(
            title: "Learn to cook 5 new meals",
            steps: [
                MicroStep(text: "Pick 5 recipes from a cookbook or YouTube", state: .active),
                MicroStep(text: "Grocery shop for the first recipe", state: .pending),
                MicroStep(text: "Cook meal #1 and take notes", state: .pending),
                MicroStep(text: "Cook meals #2 and #3", state: .pending),
                MicroStep(text: "Cook meals #4 and #5", state: .pending),
            ],
            paceLevel: 4,
            phase: .drafting,
            createdAt: Calendar.current.date(byAdding: .hour, value: -1, to: Date())!
        ),

        // MARK: Completed — all steps done

        Goal(
            title: "Read Atomic Habits",
            steps: [
                MicroStep(text: "Buy or borrow the book", state: .completed),
                MicroStep(text: "Read chapters 1–4", state: .completed),
                MicroStep(text: "Take notes on habit stacking", state: .completed),
                MicroStep(text: "Read chapters 5–10", state: .completed),
                MicroStep(text: "Finish the last section", state: .completed),
                MicroStep(text: "Write a one-page summary", state: .completed),
            ],
            paceLevel: 2,
            phase: .completed,
            createdAt: Calendar.current.date(byAdding: .day, value: -30, to: Date())!,
            deadline: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
            committedAt: Calendar.current.date(byAdding: .day, value: -29, to: Date()),
            completedAt: Calendar.current.date(byAdding: .day, value: -12, to: Date()),
            pointsEarned: 135
        ),

        Goal(
            title: "Set up my morning routine",
            steps: [
                MicroStep(text: "Write down what I want my mornings to look like", state: .completed),
                MicroStep(text: "Set a consistent wake-up alarm", state: .completed),
                MicroStep(text: "Stick to it for 5 days straight", state: .completed),
                MicroStep(text: "Add one habit at a time — start with water", state: .completed),
            ],
            paceLevel: 1,
            phase: .completed,
            createdAt: Calendar.current.date(byAdding: .day, value: -20, to: Date())!,
            committedAt: Calendar.current.date(byAdding: .day, value: -19, to: Date()),
            completedAt: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
            pointsEarned: 90
        ),

        // MARK: Archived — abandoned mid-way, not completed

        Goal(
            title: "Meal prep for the week",
            steps: [
                MicroStep(text: "Pick 3 recipes to cook", state: .completed),
                MicroStep(text: "Write a grocery list", state: .completed),
                MicroStep(text: "Go grocery shopping", state: .completed),
                MicroStep(text: "Cook grains and proteins", state: .pending),
                MicroStep(text: "Portion meals into containers", state: .pending),
            ],
            paceLevel: 3,
            phase: .archived,
            createdAt: Calendar.current.date(byAdding: .day, value: -45, to: Date())!,
            committedAt: Calendar.current.date(byAdding: .day, value: -44, to: Date()),
            pointsEarned: 30
        ),

        Goal(
            title: "Declutter my wardrobe",
            steps: [
                MicroStep(text: "Pull everything out of the wardrobe", state: .completed),
                MicroStep(text: "Sort into keep, donate, and bin", state: .pending),
                MicroStep(text: "Drop donations at the charity shop", state: .pending),
                MicroStep(text: "Reorganise what's left by category", state: .pending),
            ],
            paceLevel: 1,
            phase: .archived,
            createdAt: Calendar.current.date(byAdding: .day, value: -60, to: Date())!,
            committedAt: Calendar.current.date(byAdding: .day, value: -59, to: Date()),
            pointsEarned: 10
        ),
    ]
}
