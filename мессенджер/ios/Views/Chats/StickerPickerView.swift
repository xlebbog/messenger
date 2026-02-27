import SwiftUI

struct StickerPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = StickersViewModel()
    let onSelect: (StickerDTO) -> Void

    @State private var selectedPackId: String?

    var body: some View {
        NavigationStack {
            VStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.packs) { pack in
                            Button {
                                selectedPackId = pack.id
                                Task {
                                    await viewModel.loadStickers(for: pack.id)
                                }
                            } label: {
                                Text(pack.title)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedPackId == pack.id ? Color.accentColor.opacity(0.2) : Color(.secondarySystemBackground))
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                ScrollView {
                    LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 12), count: 5), spacing: 12) {
                        ForEach(viewModel.stickers) { sticker in
                            Button {
                                onSelect(sticker)
                                dismiss()
                            } label: {
                                Text(sticker.emoji ?? "🩵")
                                    .font(.system(size: 32))
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Стикеры")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .task {
                await viewModel.loadPacks()
                if let first = viewModel.packs.first {
                    selectedPackId = first.id
                    await viewModel.loadStickers(for: first.id)
                }
            }
        }
    }
}

