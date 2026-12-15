import SwiftUI
import PhotosUI
import AVFoundation
import UniformTypeIdentifiers
import UIKit

struct AnniversaryListView: View {
    @EnvironmentObject private var store: NianRiStore
    @State private var showAdd = false
    @State private var query = ""

    private var filtered: [Anniversary] {
        let values = store.anniversaries.filter {
            query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || $0.note.localizedCaseInsensitiveContains(query)
        }
        return values.sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationStack {
            List {
                if filtered.isEmpty {
                    EmptyHint(symbol: "calendar", title: "没有找到纪念日", message: "添加新的纪念日，或尝试其他关键词。")
                        .listRowBackground(Color.clear)
                }
                ForEach(filtered) { item in
                    NavigationLink {
                        AnniversaryDetailView(itemID: item.id)
                    } label: {
                        AnniversaryRow(item: item).listRowInsets(EdgeInsets())
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .swipeActions {
                        Button(role: .destructive) { store.deleteAnniversary(item) } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.nrCanvas)
            .searchable(text: $query, prompt: "搜索纪念日")
            .navigationTitle("纪念日")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) { AddEditAnniversaryView() }
        }
    }
}

struct AddEditAnniversaryView: View {
    @EnvironmentObject private var store: NianRiStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var date = Date()
    @State private var category: MemoryCategory = .love
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("例如：我们相识的日子", text: $title)
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    Picker("分类", selection: $category) {
                        ForEach(MemoryCategory.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                }
                Section("写下这一天") {
                    TextEditor(text: $note).frame(minHeight: 130)
                }
            }
            .navigationTitle("新建纪念日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        store.addAnniversary(Anniversary(title: clean, date: date, category: category, note: note))
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct AnniversaryDetailView: View {
    let itemID: UUID
    @EnvironmentObject private var store: NianRiStore
    @State private var showEdit = false
    @State private var photoSelection: [PhotosPickerItem] = []
    @State private var showAudioImporter = false
    @State private var player: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var selectedPhoto: String?

    private var item: Anniversary? { store.anniversaries.first { $0.id == itemID } }

    var body: some View {
        Group {
            if let item {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        NRCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(item.category.rawValue.uppercased())
                                    .font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(.secondary)
                                Text(item.title).font(.largeTitle.bold())
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text("\(item.daysUntil >= 0 ? item.daysUntil : item.daysSince)")
                                        .font(.system(size: 56, weight: .light, design: .rounded))
                                    Text(item.daysUntil >= 0 ? "天后" : "天前").foregroundStyle(.secondary)
                                }
                                Text(item.date.nrLongDate).font(.footnote).foregroundStyle(.secondary)
                            }
                        }

                        if !item.note.isEmpty {
                            VStack(alignment: .leading, spacing: 9) {
                                Text("最初的记录").font(.title3.bold())
                                Text(item.note).lineSpacing(6)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("照片与回忆").font(.title3.bold())
                                Spacer()
                                PhotosPicker(selection: $photoSelection, maxSelectionCount: 30, matching: .images) {
                                    Label("添加", systemImage: "plus").font(.subheadline)
                                }
                            }
                            if item.photoNames.isEmpty {
                                ContentUnavailableView("还没有照片", systemImage: "photo", description: Text("把这一天的照片收藏在这里。"))
                                    .frame(height: 160)
                            } else {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                    ForEach(item.photoNames, id: \.self) { name in
                                        if let image = loadImage(named: name) {
                                            Image(uiImage: image)
                                                .resizable().scaledToFill()
                                                .frame(height: 105).frame(maxWidth: .infinity)
                                                .clipped().clipShape(RoundedRectangle(cornerRadius: 12))
                                                .onTapGesture { selectedPhoto = name }
                                                .contextMenu {
                                                    Button(role: .destructive) {
                                                        removePhoto(name, from: item)
                                                    } label: { Label("删除照片", systemImage: "trash") }
                                                }
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("专属音乐").font(.title3.bold())
                            Button { showAudioImporter = true } label: {
                                Label(item.audioName ?? "导入本地音乐", systemImage: "music.note")
                                    .frame(maxWidth: .infinity).padding()
                                    .background(Color.nrCard, in: RoundedRectangle(cornerRadius: 16))
                            }
                            if item.audioName != nil {
                                Button {
                                    togglePlayback(item)
                                } label: {
                                    Label(isPlaying ? "暂停播放" : "播放音乐",
                                          systemImage: isPlaying ? "pause.fill" : "play.fill")
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                .background(Color.nrCanvas)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("编辑") { showEdit = true }
                    }
                }
                .sheet(isPresented: $showEdit) { EditAnniversaryView(item: item) }
                .fileImporter(isPresented: $showAudioImporter, allowedContentTypes: [.audio, .mp3, .mpeg4Audio]) { result in
                    importAudio(result, for: item)
                }
                .sheet(item: Binding(
                    get: { selectedPhoto.map(PhotoSelection.init(name:)) },
                    set: { selectedPhoto = $0?.name }
                )) { selection in
                    if let image = loadImage(named: selection.name) {
                        ZStack {
                            Color.black.ignoresSafeArea()
                            Image(uiImage: image).resizable().scaledToFit()
                        }
                    }
                }
                .onChange(of: photoSelection) { _, values in
                    Task { await importPhotos(values, for: itemID) }
                }
            } else {
                ContentUnavailableView("找不到这条纪念日", systemImage: "calendar.badge.exclamationmark")
            }
        }
    }

    private func localFolder() -> URL { store.folder }

    private func loadImage(named name: String) -> UIImage? {
        guard let data = try? Data(contentsOf: localFolder().appendingPathComponent(name)) else { return nil }
        return UIImage(data: data)
    }

    @MainActor
    private func importPhotos(_ values: [PhotosPickerItem], for id: UUID) async {
        guard let index = store.anniversaries.firstIndex(where: { $0.id == id }) else { return }
        for value in values {
            guard let data = try? await value.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let jpeg = image.jpegData(compressionQuality: 0.88) else { continue }
            let name = UUID().uuidString + ".jpg"
            do {
                try jpeg.write(to: localFolder().appendingPathComponent(name), options: .atomic)
                store.anniversaries[index].photoNames.append(name)
            } catch { }
        }
        photoSelection = []
    }

    private func removePhoto(_ name: String, from item: Anniversary) {
        var updated = item
        updated.photoNames.removeAll { $0 == name }
        store.updateAnniversary(updated)
        try? FileManager.default.removeItem(at: localFolder().appendingPathComponent(name))
    }

    private func importAudio(_ result: Result<URL, Error>, for item: Anniversary) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let name = UUID().uuidString + "-" + url.lastPathComponent
        do {
            try FileManager.default.copyItem(at: url, to: localFolder().appendingPathComponent(name))
            var updated = item
            if let old = updated.audioName {
                try? FileManager.default.removeItem(at: localFolder().appendingPathComponent(old))
            }
            updated.audioName = name
            store.updateAnniversary(updated)
        } catch { }
    }

    private func togglePlayback(_ item: Anniversary) {
        guard let name = item.audioName else { return }
        if isPlaying {
            player?.pause()
            isPlaying = false
        } else {
            do {
                player = try AVAudioPlayer(contentsOf: localFolder().appendingPathComponent(name))
                player?.prepareToPlay()
                isPlaying = player?.play() ?? false
            } catch { isPlaying = false }
        }
    }
}

struct PhotoSelection: Identifiable {
    let name: String
    var id: String { name }
}

struct EditAnniversaryView: View {
    let item: Anniversary
    @EnvironmentObject private var store: NianRiStore
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var date: Date
    @State private var category: MemoryCategory
    @State private var note: String

    init(item: Anniversary) {
        self.item = item
        _title = State(initialValue: item.title)
        _date = State(initialValue: item.date)
        _category = State(initialValue: item.category)
        _note = State(initialValue: item.note)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("纪念日名称", text: $title)
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                    Picker("分类", selection: $category) {
                        ForEach(MemoryCategory.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                Section("文字记录") {
                    TextEditor(text: $note).frame(minHeight: 130)
                }
            }
            .navigationTitle("编辑纪念日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        var updated = item
                        updated.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        updated.date = date
                        updated.category = category
                        updated.note = note
                        store.updateAnniversary(updated)
                        dismiss()
                    }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
