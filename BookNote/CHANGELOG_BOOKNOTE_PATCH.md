# BookNote 보완 변경 내역

## 변경 목적

기존 핵심 흐름인 `책 검색 → 서재 저장 → 독서 기록 → 통계 확인`은 유지하면서, 제출 전 완성도를 높이기 위해 오류 정정, 사용자 피드백, 수정 기능을 보강했습니다. 알라딘 API 사용 방향은 그대로 유지했습니다.

## 변경 파일

| 파일 | 변경 내용 |
|---|---|
| `BookNote/Secrets.swift` | 실제 알라딘 TTB 키 제거, 플레이스홀더 값으로 교체 |
| `BookNote/Secrets.swift.example` | 알라딘 TTB 키 입력 안내 정리 |
| `.gitignore` | 카카오 키 문구를 알라딘 TTB 키 문구로 수정 |
| `BookNote/DetailSheets.swift` | 페이지 기록 0p 방지, 인용구 페이지 검증, 인용구 수정 시트, 감상 빈 저장 방지, 책 정보 수정 시트 추가 |
| `BookNote/BookDetailView.swift` | 토스트 피드백, 최근 독서 기록 섹션, 기록 삭제, 인용구 수정, 책 정보 수정 진입 버튼 추가 |
| `BookNote/BookRepository.swift` | 0p 로그 저장 방지, 기록 삭제 후 상태 보정, 인용구 수정 함수, 빈 감상 저장 방지 추가 |
| `README.md` | 보완 기능과 실행 전 API 키 입력 안내 반영 |

## Xcode에서 바로 확인할 항목

1. `BookNote.xcodeproj`를 엽니다.
2. `BookNote/Secrets.swift`에서 `PASTE_YOUR_ALADIN_TTB_KEY`를 본인의 알라딘 TTB 키로 교체합니다.
3. iPhone 12 Pro Max 시뮬레이터에서 실행합니다.
4. 검색 탭에서 책을 검색하고 서재에 담습니다.
5. 책 상세 화면에서 다음 기능을 확인합니다.
   - 오늘 읽은 페이지 기록
   - 완독 후 추가 페이지 기록 버튼 비활성화
   - 최근 독서 기록 삭제
   - 인용구 추가·수정·삭제
   - 별점 또는 한줄 감상 미입력 시 저장 불가
   - 책 정보의 총 페이지·장르 수정
   - 각 저장·삭제 동작 후 하단 토스트 표시

## 장점

- 잘못된 독서 기록과 빈 감상 저장을 막아 데이터 신뢰도가 좋아졌습니다.
- 상세 화면에서 기록을 삭제하고 인용구를 수정할 수 있어 오류 정정 평가에 유리합니다.
- 토스트 피드백으로 사용자가 동작 결과를 즉시 확인할 수 있습니다.
- 알라딘 API의 장점인 페이지 수·장르 정보를 유지하면서, 자동 분류 오류를 사용자가 직접 수정할 수 있습니다.

## 주의점

- CoreData 모델 구조 자체는 바꾸지 않았습니다. 따라서 기존 앱 데이터와 충돌할 가능성은 낮지만, 시뮬레이터에 오래된 테스트 데이터가 많으면 앱 삭제 후 재설치해서 테스트하는 것이 가장 깔끔합니다.
- 실제 API 키는 포함하지 않았습니다. 검색 기능 테스트 전에 반드시 본인의 TTB 키를 입력해야 합니다.
- iOS 14.5/Xcode 12.5 기준으로 `AsyncImage`, `Swift Charts`, `.searchable` 같은 iOS 15+ 기능은 사용하지 않았습니다.

## 2026-06-14 빌드 오류 수정

- `ProgressBar.swift`: 진행률 막대 폭 계산에서 `Double * CGFloat` 연산을 `CGFloat` 기준으로 맞춤.
- `StatsView.swift`: 장르 분포 막대 폭 계산에서 `Double` 비율값을 `CGFloat`로 변환.
- 수정 이유: Xcode 12.5/Swift 5.4 환경에서 `Double`과 `CGFloat`의 암시적 변환이 허용되지 않아 컴파일 오류가 발생했기 때문.


## 2026-06-14 추가 빌드 수정 2

- `ProgressBar.swift`: Xcode 12.5에서 `Double`/`CGFloat` 혼합 계산이 다시 진단되는 문제를 피하기 위해 `max/min` 중첩 계산을 제거하고, `clampedValue` 및 `fillWidth(totalWidth:)` helper로 분리했습니다.
- `StatsView.swift`: `max(CGFloat(...), ...)` generic 추론 문제를 피하기 위해 `genreSegmentWidth(containerWidth:fraction:)` helper로 막대 폭 계산을 분리했습니다.

## BuildFix3
- `ProgressBar` 내부 저장값을 `CGFloat`로 통일했습니다.
- `StatsView`의 장르 비율 `fraction`도 `CGFloat`로 통일했습니다.
- Xcode 12.5에서 `Double`과 `CGFloat` 혼합 연산을 컴파일하지 못하는 문제를 피하기 위해 계산식의 양쪽 타입을 모두 `CGFloat`로 맞췄습니다.

## 2026-06-14 Simple Build Fix

### 변경 사항
- `ProgressBar.swift`
  - 커스텀 `GeometryReader` 기반 진행률 막대를 제거했습니다.
  - `ProgressView` 기반 단순 표시로 변경했습니다.
  - 기존 호출부 호환을 위해 `height` 인자는 남겨두되 내부에서는 사용하지 않습니다.
- `BarChart.swift`
  - 커스텀 막대 높이 계산을 제거했습니다.
  - 월별 통계를 `ProgressView` 목록형으로 단순화했습니다.
- `StatsView.swift`
  - 장르 분포의 커스텀 비율 막대 계산을 제거했습니다.
  - 장르별 권수 목록만 표시하도록 변경했습니다.

### 변경 이유
Xcode 12.5 환경에서 `Double`과 `CGFloat` 타입 변환 오류가 반복되어, 제출과 실행에 꼭 필요하지 않은 커스텀 시각화 코드를 제거하고 안정적인 기본 SwiftUI 컴포넌트 위주로 단순화했습니다.

### 장점
- 빌드 안정성이 높아집니다.
- 오류 원인이 되는 `Double`/`CGFloat` 혼합 계산이 줄어듭니다.
- 앱의 핵심 흐름인 검색, 저장, 기록, 통계 확인은 유지됩니다.

### 단점
- 기존 커스텀 진행률 막대와 장르 비율 막대의 시각적 완성도는 낮아집니다.
- 대신 과제 제출 전 실제 실행 가능성을 우선했습니다.

## MinimalRunnable 패치
- `ProgressBar.swift`: Xcode 12.5에서 반복된 Double/CGFloat 충돌을 제거하기 위해 진행률 막대를 임시 비표시 처리했습니다.
- `StatsView.swift`: 커스텀 차트와 frame 기반 시각화를 제거하고 List 기반 요약 화면으로 단순화했습니다.
- 목적: 예쁜 UI보다 우선 앱이 빌드되고 실행되는 상태를 만드는 것입니다.


## Build patch - API key check + back buttons
- `Secrets.isAladinConfigured`가 특정 예시 키 문자열을 차단하던 문제를 제거하고, 알라딘 TTB 키 형식(`ttb...`)을 기준으로 확인하도록 수정.
- `SettingsView` 좌측 상단에 `뒤로` 화살표 버튼 추가.
- 책 추가, 페이지 기록, 인용구 추가/수정, 감상, 책 정보 수정 시트의 좌측 상단 버튼을 `취소`에서 화살표형 `뒤로` 버튼으로 변경.
- 기존 핵심 기능과 최소 빌드 구조는 유지.
