import Foundation
import SwiftUI

enum ReadingStatus: Int16, CaseIterable, Identifiable {
    case wishlist = 0
    case reading = 1
    case completed = 2

    var id: Int16 { rawValue }

    var label: String {
        switch self {
        case .wishlist:  return "읽고 싶음"
        case .reading:   return "읽는 중"
        case .completed: return "완독"
        }
    }

    var icon: String {
        switch self {
        case .wishlist:  return "bookmark"
        case .reading:   return "book"
        case .completed: return "checkmark.seal.fill"
        }
    }

    var tint: Color {
        switch self {
        case .wishlist:  return .gray
        case .reading:   return AppColor.accent
        case .completed: return .green
        }
    }
}
