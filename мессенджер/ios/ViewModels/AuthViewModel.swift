import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthorized: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    @Published var phoneOrUsername: String = ""
    @Published var passwordOrCode: String = ""

    init() {
        if TokenStorage.shared.tokens != nil {
            isAuthorized = true
        }
    }

    func login() {
        guard !phoneOrUsername.isEmpty, !passwordOrCode.isEmpty else { return }
        isLoading = true
        errorMessage = nil

        Task {
            do {
                _ = try await APIClient.shared.login(
                    username: phoneOrUsername,
                    password: passwordOrCode
                )
                self.isAuthorized = true
            } catch let APIError.server(message) {
                self.errorMessage = "Ошибка сервера: \(message)"
            } catch {
                self.errorMessage = "Не удалось войти. Проверьте подключение."
            }
            self.isLoading = false
        }
    }

    func logout() {
        TokenStorage.shared.tokens = nil
        isAuthorized = false
        phoneOrUsername = ""
        passwordOrCode = ""
    }
}

