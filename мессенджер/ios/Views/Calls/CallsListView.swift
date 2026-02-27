import SwiftUI

struct CallsListView: View {
    var body: some View {
        NavigationStack {
            List {
                // TODO: заменить на реальные звонки
                ForEach(0..<5, id: \.self) { index in
                    HStack {
                        Image(systemName: index.isMultiple(of: 2) ? "phone.fill.arrow.up.right" : "phone.fill.arrow.down.left")
                            .foregroundColor(index.isMultiple(of: 2) ? .green : .red)
                        VStack(alignment: .leading) {
                            Text("Контакт \(index + 1)")
                                .font(.body)
                            Text("Вчера • 18:3\(index)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Звонки")
        }
    }
}

