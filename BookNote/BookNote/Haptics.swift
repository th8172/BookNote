import UIKit
import SwiftUI

/// 짧은 햅틱 피드백 헬퍼. 페이지 기록·담기 등 주요 동작에 사용.
enum Haptics {
    static func tap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
}

// MARK: - 키보드 내리기 헬퍼

extension UIApplication {
    /// 현재 first responder를 해제해 키보드를 내린다.
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension View {
    /// 빈 곳을 탭하면 키보드를 내린다.
    /// 일반 `onTapGesture`라 TextField·버튼 등은 자기 탭을 먼저 가져가고,
    /// 비어 있는 영역을 탭했을 때만 키보드가 내려간다. (입력 중 깜빡임 없음)
    func dismissKeyboardOnTap() -> some View {
        contentShape(Rectangle())
            .onTapGesture { UIApplication.shared.endEditing() }
    }
}
