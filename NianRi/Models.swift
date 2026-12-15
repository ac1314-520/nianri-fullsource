import Foundation

enum MemoryCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case love = "恋爱", birthday = "生日", family = "家人", friendship = "友情"
    case graduation = "毕业", travel = "旅行", custom = "其他"
    var id: String { rawValue }
}

struct Anniversary: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var date: Date
    var category: MemoryCategory
    var note: String
    var photoNames: [String] = []
    var audioName: String?
    var createdAt = Date()

    var daysUntil: Int {
        Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0
    }

    var daysSince: Int {
        Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: date),
            to: Calendar.current.startOfDay(for: Date())
        ).day ?? 0
    }
}

struct DiaryEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var date = Date()
    var mood = "平静"
    var title = ""
    var text = ""
}

struct BackupDocument: Codable {
    var version = 1
    var exportedAt = Date()
    var anniversaries: [Anniversary]
    var diaryEntries: [DiaryEntry]
}
