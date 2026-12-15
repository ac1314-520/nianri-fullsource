import SwiftUI

struct DiaryView: View {
    @EnvironmentObject private var store: NianRiStore
    @State private var title = ""
    @State private var text = ""
    @State private var mood = "平静"
    @State private var date = Date()
    private let moods = ["开心", "平静", "感动", "疲惫", "难过", "期待"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    Text(Date.now.formatted(date: .complete, time: .omitted))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text("今天的心情如何？").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 85))], spacing: 8) {
                        ForEach(moods, id: \.self) { value in
                            Button { mood = value } label: {
                                Text(value).font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity).padding(.vertical, 11)
                                    .background(mood == value ? Color.nrWarm.opacity(0.2) : Color.nrCard,
                                                in: Capsule())
                                    .overlay(Capsule().stroke(mood == value ? Color.nrWarm : .clear))
                            }.buttonStyle(.plain)
                        }
                    }
                    TextField("给今天起个标题（选填）", text: $title)
                        .textFieldStyle(.roundedBorder)
                    TextEditor(text: $text)
                        .frame(minHeight: 170)
                        .padding(8)
                        .background(Color.nrCard, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("写下今天的小事、心情或想记住的话……")
                                    .foregroundStyle(.tertiary).padding(.top, 16).padding(.leading, 13)
                                    .allowsHitTesting(false)
                            }
                        }
                    Button {
                        store.addDiary(DiaryEntry(date: date, mood: mood, title: title, text: text))
                        title = ""; text = ""; mood = "平静"
                    } label: {
                        Text("保存今日记录")
                            .font(.headline).frame(maxWidth: .infinity).padding()
                            .background(Color.primary, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(Color(uiColor: .systemBackground))
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.isEmpty)

                    Text("过往记录").font(.title3.bold()).padding(.top, 6)
                    if store.diaryEntries.isEmpty {
                        EmptyHint(symbol: "book.closed", title: "还没有日记", message: "今天写下的内容会保存在这里。")
                    } else {
                        ForEach(store.diaryEntries) { entry in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(entry.title.isEmpty ? entry.date.nrLongDate : entry.title)
                                        .font(.headline)
                                    Spacer()
                                    Text(entry.mood).font(.caption).foregroundStyle(.secondary)
                                }
                                Text(entry.text).font(.subheadline).foregroundStyle(.secondary).lineLimit(5)
                                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2).foregroundStyle(.tertiary)
                            }
                            .padding(15).background(Color.nrCard, in: RoundedRectangle(cornerRadius: 16))
                            .contextMenu {
                                Button(role: .destructive) { store.deleteDiary(entry) } label: {
                                    Label("删除记录", systemImage: "trash")
                                }
                            }
                        }
                    }
                }.padding(20)
            }
            .background(Color.nrCanvas)
            .navigationTitle("手帐")
        }
    }
}

struct MemoriesView: View {
    @EnvironmentObject private var store: NianRiStore
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.anniversaries) { item in
                    NavigationLink {
                        AnniversaryDetailView(itemID: item.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.title).font(.headline)
                            Text(item.note.isEmpty ? "还没有写下故事" : item.note)
                                .font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                            HStack(spacing: 12) {
                                Label("\(item.photoNames.count)", systemImage: "photo")
                                if item.audioName != nil { Label("音乐", systemImage: "music.note") }
                                Text(item.date.nrLongDate)
                            }
                            .font(.caption).foregroundStyle(.tertiary)
                        }.padding(.vertical, 5)
                    }
                }
            }
            .navigationTitle("回忆")
            .overlay {
                if store.anniversaries.isEmpty {
                    EmptyHint(symbol: "photo.on.rectangle.angled", title: "回忆会在这里汇集",
                              message: "添加纪念日、照片和文字，建立自己的时光档案。")
                }
            }
        }
    }
}
