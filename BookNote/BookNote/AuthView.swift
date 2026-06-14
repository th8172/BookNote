import SwiftUI

/// 로그인 / 회원가입 화면. 로그인 전(currentUser == nil)에 루트로 표시된다.
struct AuthView: View {
    @EnvironmentObject private var auth: AuthManager

    @State private var mode: Mode = .login
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    enum Mode {
        case login, signUp
        var cta: String { self == .login ? "로그인" : "가입하고 시작하기" }
        var switchPrompt: String {
            self == .login ? "계정이 없으신가요? 회원가입" : "이미 계정이 있으신가요? 로그인"
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header
                form
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                primaryButton
                switchModeButton
            }
            .padding(24)
        }
        .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
        .dismissKeyboardOnTap()
    }

    // MARK: - 구성요소

    private var header: some View {
        VStack(spacing: 8) {
            Text("📖").font(.system(size: 56))
            Text("BookNote")
                .font(.system(size: 34, weight: .heavy))
                .foregroundColor(AppColor.primary)
            Text("나의 독서를 기록하는 가장 단순한 방법")
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
        }
        .padding(.top, 50)
        .padding(.bottom, 8)
    }

    private var form: some View {
        VStack(spacing: 12) {
            if mode == .signUp {
                inputField(icon: "person", placeholder: "이름", text: $name)
            }
            inputField(icon: "envelope", placeholder: "이메일", text: $email,
                       keyboard: .emailAddress)
            secureInputField(icon: "lock", placeholder: "비밀번호 (4자 이상)", text: $password)
        }
    }

    private var primaryButton: some View {
        Button(action: submit) {
            Text(mode.cta)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColor.accent)
                .cornerRadius(12)
        }
    }

    private var switchModeButton: some View {
        Button {
            withAnimation {
                mode = (mode == .login) ? .signUp : .login
                errorMessage = nil
            }
        } label: {
            Text(mode.switchPrompt)
                .font(.subheadline)
                .foregroundColor(AppColor.accent)
        }
    }

    // MARK: - 입력 필드

    private func inputField(icon: String, placeholder: String,
                            text: Binding<String>,
                            keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(AppColor.textSecondary)
                .frame(width: 20)
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
        .padding(14)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }

    private func secureInputField(icon: String, placeholder: String,
                                  text: Binding<String>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(AppColor.textSecondary)
                .frame(width: 20)
            SecureField(placeholder, text: text)
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
        .padding(14)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }

    // MARK: - 동작

    private func submit() {
        UIApplication.shared.endEditing()
        do {
            switch mode {
            case .login:
                try auth.logIn(email: email, password: password)
            case .signUp:
                try auth.signUp(name: name, email: email, password: password)
            }
            errorMessage = nil
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }
}
