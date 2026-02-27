import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var theme: AppTheme
    let chatId: String
    let chatTitle: String

    @StateObject private var viewModel: ChatMessagesViewModel
    @State private var messageText: String = ""
    @State private var showPhotoPicker = false
    @State private var showStickerPicker = false
    @State private var voiceRecorder = VoiceRecorder()

    init(chatId: String, chatTitle: String) {
        self.chatId = chatId
        self.chatTitle = chatTitle
        _viewModel = StateObject(wrappedValue: ChatMessagesViewModel(chatId: chatId))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.messages) { message in
                        messageBubble(for: message)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }

            messageInputBar
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
        }
        .navigationTitle(chatTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPhotoPicker) {
            PhotoPicker { data in
                Task {
                    await viewModel.sendPhoto(data: data, mimeType: "image/jpeg")
                }
            }
        }
        .sheet(isPresented: $showStickerPicker) {
            StickerPickerView { sticker in
                Task {
                    await viewModel.sendSticker(sticker)
                }
            }
        }
        .task {
            await viewModel.loadHistory()
            viewModel.connectWebSocket()
        }
    }

    private var messageInputBar: some View {
        HStack(spacing: 8) {
            Button {
                if voiceRecorder.isRecording {
                    if let result = voiceRecorder.stopRecording(),
                       let data = try? Data(contentsOf: result.url) {
                        Task {
                            await viewModel.sendVoice(data: data, duration: result.duration)
                        }
                    }
                } else {
                    try? voiceRecorder.startRecording()
                }
            } label: {
                Image(systemName: voiceRecorder.isRecording ? "stop.circle.fill" : "mic.fill")
                    .foregroundColor(theme.colors.primarySoft)
            }

            TextField("Сообщение", text: $messageText, axis: .vertical)
                .textFieldStyle(.roundedBorder)

            Button {
                showStickerPicker = true
            } label: {
                Image(systemName: "face.smiling")
                    .foregroundColor(theme.colors.primarySoft)
            }

            Button {
                showPhotoPicker = true
            } label: {
                Image(systemName: "paperclip")
                    .foregroundColor(theme.colors.primarySoft)
            }

            Button {
                let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return }
                Task {
                    await viewModel.sendText(text)
                }
                messageText = ""
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(theme.colors.primarySoft)
            }
            .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private func messageBubble(for message: ChatMessageDTO) -> some View {
        let isMine = message.sender_id == TokenStorage.shared.currentUserId
        let text: String
        switch message.type {
        case "text":
            text = message.content
        case "photo":
            text = "[фото]"
        case "voice":
            text = "[голосовое]"
        case "sticker":
            text = "💜 стикер"
        default:
            text = "[\(message.type)]"
        }

        return Group {
            if isMine {
                outgoingBubble(text: text)
            } else {
                incomingBubble(text: text)
            }
        }
    }

    private func incomingBubble(text: String) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(text)
                    .padding(10)
                    .background(theme.colors.incomingBubble)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            Spacer()
        }
    }

    private func outgoingBubble(text: String) -> some View {
        HStack {
            Spacer()
            VStack(alignment: .trailing) {
                Text(text)
                    .padding(10)
                    .background(theme.colors.outgoingBubble)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }
}

