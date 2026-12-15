import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: NianRiStore
    @State private var showAdd = false

    private var upcoming: Anniversary? {
        store.anniversaries
            .filter { $0.daysUntil >= 0 }
            .sorted { $0.daysUntil < $1.daysUntil }
            .first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(Date.now.formatted(.dateTime.year().month(.wide).day().weekday(.wide)))
                            .font(.subheadline).foregroundStyle(.secondary)
                        Text("把值得纪念的日子，\n和普通日子的心情，一起收好。")
                            .font(.title2.weight(.semibold))
                            .lineSpacing(5)
                    }

                    if let item = upcoming {
                        NRCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Label("下一段值得期待的日子", systemImage: "sparkles")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Text(item.title).font(.title.bold())
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text("\(item.daysUntil)")
                                        .font(.system(size: 62, weight: .light, design: .rounded))
                                        .contentTransition(.numericText())
                                    Text("天后").font(.title3).foregroundStyle(.secondary)
                                }
                                Text(item.date.nrLongDate).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "heart")
                                .font(.title2)
                                .foregroundStyle(Color.nrWarm.opacity(0.55))
                                .padding(20)
                        }
                    } else {
                        EmptyHint(symbol: "calendar.badge.plus", title: "收藏第一个重要日子",
                                  message: "添加纪念日，让未来有值得期待的时刻。")
                    }

                    HStack {
                        Text("最近的纪念日").font(.title3.bold())
                        Spacer()
                        NavigationLink("查看全部") { AnniversaryListView() }
                            .font(.subheadline)
                    }

                    if store.anniversaries.isEmpty {
                        EmptyHint(symbol: "heart", title: "这里还空空的", message: "你的纪念日会出现在这里。")
                    } else {
                        ForEach(store.anniversaries.sorted { $0.date < $1.date }.prefix(5)) { item in
                            NavigationLink {
                                AnniversaryDetailView(itemID: item.id)
                            } label: {
                                AnniversaryRow(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    NRCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("今天也值得被记录").font(.headline)
                            Text("写下一点心情，留住普通日子里的小小回声。")
                                .font(.subheadline).foregroundStyle(.secondary)
                            NavigationLink {
                                DiaryView()
                            } label: {
                                Label("记录今天", systemImage: "square.and.pencil")
                                    .font(.subheadline.weight(.semibold))
                            }.padding(.top, 4)
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.nrCanvas)
            .navigationTitle("念日")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("添加纪念日")
                }
            }
            .sheet(isPresented: $showAdd) { AddEditAnniversaryView() }
        }
    }
}

struct AnniversaryRow: View {
    let item: Anniversary
    var body: some View {
        HStack(spacing: 13) {
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.nrWarm.opacity(0.13))
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: "heart").foregroundStyle(Color.nrWarm)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.headline).foregroundStyle(.primary)
                Text("\(item.category.rawValue) · \(item.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(item.daysUntil >= 0 ? "\(item.daysUntil)" : "\(item.daysSince)")
                    .font(.headline.monospacedDigit()).foregroundStyle(.primary)
                Text(item.daysUntil >= 0 ? "天后" : "天前")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color.nrCard, in: RoundedRectangle(cornerRadius: 18))
    }
}
