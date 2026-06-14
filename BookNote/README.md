# 📖 BookNote

> 나의 독서를 기록하는 가장 단순한 방법 — 1인용 독서 기록 iOS 앱

검색 → 담기 → 기록 → 통계. 외부 서버 없이 디바이스 내 **CoreData**로 동작하며,
책 검색만 **알라딘 책 API**를 사용합니다.

- **플랫폼**: iOS 14.5 · Swift · SwiftUI 2.0
- **개발 환경**: Xcode 12.5 · iPhone 12 Pro Max 시뮬레이터
- **아키텍처**: MVVM (View · ViewModel · Repository · CoreData)

## 🚀 실행 방법

1. macOS에서 `BookNote.xcodeproj` 열기
2. **`Secrets.swift` 만들기** (아래 "API 키 설정" 참고)
3. 시뮬레이터 iPhone 12 Pro Max 선택 → `Cmd + R`

자세한 단계는 [`열어서_실행하기.md`](열어서_실행하기.md) 참고.

## 🔑 API 키 설정 (중요)

보안을 위해 실제 키가 든 `Secrets.swift`는 git에 올리지 않습니다(`.gitignore` 처리).
저장소를 처음 클론했다면 아래처럼 직접 만들어야 빌드됩니다.

```bash
# 프로젝트 루트에서
cp BookNote/Secrets.swift.example BookNote/Secrets.swift
```

그런 다음 `BookNote/Secrets.swift`를 열어 `aladinTTBKey`에
[알라딘 OpenAPI](https://blog.aladin.co.kr/openapi)에서 발급한 **TTB 키**를 넣습니다.

> 키가 없어도 앱은 실행됩니다 — 검색 탭만 "API 키 설정 필요" 안내가 표시됩니다.

## ✨ 주요 기능

| 기능 | 설명 |
|---|---|
| 🔍 책 검색 | 알라딘 책 API(URLSession + Combine, 디바운스), 표지/제목/저자 + 장르·페이지 수 자동 |
| 📚 내 서재 | 읽는중 / 완독 / 읽고싶음 상태별 그리드 |
| 📖 독서 기록 | 오늘 읽은 페이지 누적, 진행률 자동 계산, 자동 완독, 최근 기록 삭제 |
| 📝 인용구 · 감상 | 책별 인용구 추가·수정·삭제, 별점 + 한줄 감상 |
| 📊 통계 | 6개월 페이지 막대그래프, 장르 분포, 연속 독서일 — SwiftUI 자체 구현 |
| 🔔 일일 알림 | 매일 지정 시간 로컬 리마인더(UserNotifications) |


## 🔧 이번 보완 버전에서 바뀐 점

- 실제 API 키를 제거하고 `Secrets.swift`를 플레이스홀더 값으로 교체했습니다.
- 완독 도서에서 0p 독서 기록이 저장될 수 있는 흐름을 막았습니다.
- 별점과 감상이 모두 비어 있는 상태에서는 감상 저장이 되지 않도록 했습니다.
- 페이지 기록, 인용구 저장·수정·삭제, 감상 저장, 상태 변경 시 토스트 피드백을 추가했습니다.
- 책 상세 화면에 최근 독서 기록 섹션과 기록 삭제 기능을 추가했습니다.
- 인용구 수정 기능과 책 정보(총 페이지·장르) 수정 기능을 추가했습니다.

## 📌 데이터 모델 (CoreData)

- **Book** — 책 1권 (제목/저자/표지/총페이지/장르/상태/별점/감상)
- **ReadingLog** — 날짜별 읽은 페이지 (통계·streak 기반)
- **Quote** — 책에서 발췌한 인용구

---

안태환 · 2291127 · iOS 프로그래밍 기말 미니프로젝트
