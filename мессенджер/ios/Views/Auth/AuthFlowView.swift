import SwiftUI

struct AuthFlowView: View {
    @EnvironmentObject private var theme: AppTheme
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.colors.primary, theme.colors.primarySoft],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("VioletTalk")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text("Фиолетовый мессенджер как Telegram")
                        .font(.subheadline)
                        .foregroundColor(Color.white.opacity(0.8))
                }
                .padding(.top, 40)

                VStack(spacing: 16) {
                    TextField("Телефон или username", text: $authViewModel.phoneOrUsername)
                        .textContentType(.username)
                        .keyboardType(.phonePad)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                        .foregroundColor(.white)

                    SecureField("Пароль или код", text: $authViewModel.passwordOrCode)
                        .textContentType(.password)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 24)

                Button(action: {
                    authViewModel.login()
                }) {
                    HStack {
                        if authViewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Войти")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(20)
                    .foregroundColor(.white)
                }
                .padding(.horizontal, 24)
                .disabled(authViewModel.isLoading)

                if let error = authViewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Spacer()
            }
        }
    }
}

