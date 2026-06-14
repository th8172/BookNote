import Foundation
import SwiftUI

enum Genre: String, CaseIterable, Identifiable {
    case novel = "소설"
    case essay = "에세이"
    case science = "과학"
    case humanities = "인문"
    case selfHelp = "자기계발"
    case economy = "경제"
    case history = "역사"
    case etc = "기타"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .novel:      return Color(red: 0.95, green: 0.42, blue: 0.42)
        case .essay:      return Color(red: 0.93, green: 0.55, blue: 0.21)
        case .science:    return AppColor.accent
        case .humanities: return Color(red: 0.62, green: 0.48, blue: 0.91)
        case .selfHelp:   return Color(red: 0.28, green: 0.73, blue: 0.47)
        case .economy:    return Color(red: 0.18, green: 0.61, blue: 0.66)
        case .history:    return Color(red: 0.68, green: 0.42, blue: 0.27)
        case .etc:        return Color.gray
        }
    }

    /// 알라딘 categoryName(예: "국내도서>소설/시/희곡>한국소설")을 앱의 장르로 매핑.
    /// 더 구체적인 키워드를 먼저 검사한다.
    static func from(categoryName: String?) -> Genre {
        guard let name = categoryName, !name.isEmpty else { return .etc }
        if name.contains("자기계발") { return .selfHelp }
        if name.contains("경제") || name.contains("경영") { return .economy }
        if name.contains("역사") { return .history }
        if name.contains("과학") { return .science }
        if name.contains("소설") || name.contains("시/희곡") || name.contains("희곡") { return .novel }
        if name.contains("에세이") { return .essay }
        if name.contains("인문") { return .humanities }
        return .etc
    }
}
