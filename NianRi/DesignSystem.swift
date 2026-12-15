import SwiftUI

extension Color {
    static let nrAccent = Color(uiColor: .label)
    static let nrCanvas = Color(uiColor: .systemGroupedBackground)
    static let nrCard = Color(uiColor: .secondarySystemGroupedBackground)
    static let nrWarm = Color(red: 0.60, green: 0.50, blue: 0.39)
}

struct NRCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct EmptyHint: View {
    let symbol: String
    let title: String
    let message: String
    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text(message))
            .padding(.vertical, 12)
    }
}

extension Date {
    var nrLongDate: String { formatted(date: .long, time: .omitted) }
}
