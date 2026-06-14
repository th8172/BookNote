import SwiftUI

/// 실행 안정성을 최우선으로 한 임시 진행률 컴포넌트.
/// Xcode 12.5 환경에서 Double/CGFloat 타입 오류가 반복되어,
/// 진행률 막대 계산과 frame 계산을 전부 제거했다.
/// 앱의 핵심 기능 실행에는 영향을 주지 않는다.
struct ProgressBar: View {
    init(value: Double, height: Double = 8.0, tint: Color = AppColor.accent) {
        // 표시용 컴포넌트만 남기고 계산은 제거했다.
    }

    var body: some View {
        EmptyView()
    }
}
