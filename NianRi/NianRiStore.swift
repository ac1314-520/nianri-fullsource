import Foundation
import SwiftUI

@MainActor
final class NianRiStore: ObservableObject {
    @Published var anniversaries: [Anniversary] = [] { didSet { persist() } }
    @Published var diaryEntries: [DiaryEntry] = [] { didSet { persist() } }

    let folder: URL
    private let anniversariesURL: URL
    private let diaryURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        folder = documents.appendingPathComponent("NianRi", isDirectory: true)
        anniversariesURL = folder.appendingPathComponent("anniversaries.json")
        diaryURL = folder.appendingPathComponent("diary.json")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        if let data = try? Data(contentsOf: anniversariesURL),
           let decoded = try? JSONDecoder().decode([Anniversary].self, from: data) {
            anniversaries = decoded
        }
        if let data = try? Data(contentsOf: diaryURL),
           let decoded = try? JSONDecoder().decode([DiaryEntry].self, from: data) {
            diaryEntries = decoded
        }
    }

    func persist() {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(anniversaries) {
            try? data.write(to: anniversariesURL, options: .atomic)
        }
        if let data = try? encoder.encode(diaryEntries) {
            try? data.write(to: diaryURL, options: .atomic)
        }
    }

    func addAnniversary(_ item: Anniversary) { anniversaries.insert(item, at: 0) }
    func updateAnniversary(_ item: Anniversary) {
        guard let index = anniversaries.firstIndex(where: { $0.id == item.id }) else { return }
        anniversaries[index] = item
    }
    func deleteAnniversary(_ item: Anniversary) {
        anniversaries.removeAll { $0.id == item.id }
        for name in item.photoNames { try? FileManager.default.removeItem(at: folder.appendingPathComponent(name)) }
        if let audio = item.audioName { try? FileManager.default.removeItem(at: folder.appendingPathComponent(audio)) }
    }
    func addDiary(_ entry: DiaryEntry) { diaryEntries.insert(entry, at: 0) }
    func deleteDiary(_ entry: DiaryEntry) { diaryEntries.removeAll { $0.id == entry.id } }

    func makeBackup() throws -> URL {
        let backup = BackupDocument(anniversaries: anniversaries, diaryEntries: diaryEntries)
        let data = try JSONEncoder().encode(backup)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("念日备份-\(Date.now.formatted(.iso8601.year().month().day())).nianri")
        try data.write(to: url, options: .atomic)
        return url
    }

    func restoreBackup(from url: URL) throws {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        let backup = try JSONDecoder().decode(BackupDocument.self, from: data)
        anniversaries = backup.anniversaries
        diaryEntries = backup.diaryEntries
        persist()
    }
}
