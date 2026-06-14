import Foundation
import CoreData
import CryptoKit

/// 로컬 계정 인증/세션 관리자.
/// 서버 없이 CoreData(User 엔티티)에 계정을 저장하고,
/// 비밀번호는 SHA-256 해시로만 보관한다. (평문 저장 안 함)
/// 로그인 세션은 UserDefaults에 사용자 id만 기억해 앱 재실행 시 자동 로그인.
final class AuthManager: ObservableObject {
    @Published private(set) var currentUser: User?

    private let context: NSManagedObjectContext
    private let sessionKey = "loggedInUserID"

    init(context: NSManagedObjectContext) {
        self.context = context
        restoreSession()
    }

    enum AuthError: LocalizedError {
        case emptyFields
        case invalidEmail
        case shortPassword
        case emailTaken
        case userNotFound
        case wrongPassword

        var errorDescription: String? {
            switch self {
            case .emptyFields:   return "모든 칸을 입력해주세요."
            case .invalidEmail:  return "올바른 이메일 형식이 아니에요."
            case .shortPassword: return "비밀번호는 4자 이상이어야 해요."
            case .emailTaken:    return "이미 가입된 이메일이에요. 로그인해주세요."
            case .userNotFound:  return "가입되지 않은 이메일이에요."
            case .wrongPassword: return "비밀번호가 일치하지 않아요."
            }
        }
    }

    // MARK: - 회원가입

    func signUp(name: String, email: String, password: String) throws {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !trimmedName.isEmpty, !normalizedEmail.isEmpty, !password.isEmpty else {
            throw AuthError.emptyFields
        }
        guard isValidEmail(normalizedEmail) else { throw AuthError.invalidEmail }
        guard password.count >= 4 else { throw AuthError.shortPassword }
        guard findUser(email: normalizedEmail) == nil else { throw AuthError.emailTaken }

        let user = User(context: context)
        user.id = UUID()
        user.name = trimmedName
        user.email = normalizedEmail
        user.passwordHash = Self.hash(password)
        user.createdAt = Date()
        saveContext()
        setSession(user)
    }

    // MARK: - 로그인

    func logIn(email: String, password: String) throws {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedEmail.isEmpty, !password.isEmpty else { throw AuthError.emptyFields }
        guard let user = findUser(email: normalizedEmail) else { throw AuthError.userNotFound }
        guard user.passwordHash == Self.hash(password) else { throw AuthError.wrongPassword }
        setSession(user)
    }

    // MARK: - 로그아웃

    func logOut() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
        currentUser = nil
    }

    // MARK: - 내부 헬퍼

    private func findUser(email: String) -> User? {
        let request = NSFetchRequest<User>(entityName: "User")
        request.predicate = NSPredicate(format: "email ==[c] %@", email)
        request.fetchLimit = 1
        return (try? context.fetch(request))?.first
    }

    private func setSession(_ user: User) {
        if let id = user.id {
            UserDefaults.standard.set(id.uuidString, forKey: sessionKey)
        }
        currentUser = user
    }

    private func restoreSession() {
        guard let idString = UserDefaults.standard.string(forKey: sessionKey),
              let uuid = UUID(uuidString: idString) else { return }
        let request = NSFetchRequest<User>(entityName: "User")
        request.predicate = NSPredicate(format: "id == %@", uuid as CVarArg)
        request.fetchLimit = 1
        currentUser = (try? context.fetch(request))?.first
    }

    private func isValidEmail(_ email: String) -> Bool {
        guard let at = email.firstIndex(of: "@") else { return false }
        let domain = email[email.index(after: at)...]
        return !email[..<at].isEmpty && domain.contains(".")
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("AuthManager save error: \(error)")
            context.rollback()
        }
    }

    /// 비밀번호를 솔트와 함께 SHA-256으로 해시.
    static func hash(_ password: String) -> String {
        let salted = "BookNote::" + password
        let digest = SHA256.hash(data: Data(salted.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
