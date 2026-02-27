import SwiftUI

struct ChatsListView: View {
    @EnvironmentObject private var theme: AppTheme
    @StateObject private var viewModel = ChatsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.chats.isEmpty && viewModel.isLoading {
                    ProgressView()
                } else if viewModel.chats.isEmpty {
                    Text("У вас пока нет чатов")
                        .foregroundColor(.secondary)
                } else {
                    List {
                        ForEach(viewModel.chats) { chat in
                            NavigationLink(destination: ChatView(chatId: chat.id, chatTitle: "Чат")) {
                                ChatRowView(chat: chat)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Чаты")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // TODO: новый чат / контакты
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .task {
                await viewModel.loadChats()
            }
        }
        .tint(theme.colors.primarySoft)
    }
}

struct ChatRowView: View {
    @EnvironmentObject private var theme: AppTheme
    let chat: ChatSummary

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(LinearGradient(
                    colors: [theme.colors.primary, theme.colors.primarySoft],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Диалог")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.primary)

                    Spacer()

                    Text("")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text(chat.last_message ?? "Нет сообщений")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)
    }
}

