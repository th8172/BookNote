import SwiftUI

struct BarItem: Identifiable {
    let id = UUID()
    let label: String
    let value: Int
}

/// 빌드 안정성을 최우선으로 한 월별 페이지 목록.
/// 그래프 계산 없이 텍스트만 표시한다.
struct BarChart: View {
    let items: [BarItem]
    var barColor: Color = AppColor.accent

    var body: some View {
        VStack(spacing: 8) {
            ForEach(items) { item in
                HStack(spacing: 8) {
                    Text(item.label)
                        .font(.system(size: 12))
                        .foregroundColor(AppColor.textSecondary)
                        .frame(width: 40, alignment: .leading)
                    Spacer()
                    Text("\(item.value)p")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                }
                .padding(.vertical, 4)
            }
        }
    }
}

struct BarChart_Previews: PreviewProvider {
    static var previews: some View {
        BarChart(items: [
            BarItem(label: "1월", value: 120),
            BarItem(label: "2월", value: 240),
            BarItem(label: "3월", value: 80),
            BarItem(label: "4월", value: 300)
        ])
        .padding()
    }
}
