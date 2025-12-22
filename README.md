![groobean-icon.png](attachment:97e77d9f-d2c3-4ee2-af5f-bfc05e911c48:groobean-icon.png)

## Groobean

> App Store: https://apps.apple.com/kr/app/groobean/id6755280798

## 소개

**Groobean**은 그룹 멤버들이 함께 활동을 계획하고 관리할 수 있는 iOS 앱입니다. 출석 체크, 게시판, 목표 설정, 일정 조율 등의 기능을 통해 그룹 활동을 효율적으로 운영할 수 있습니다.

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| **출석** | 월간 캘린더, 멤버별 출석 순위표로 출석 현황 확인 |
| **게시판** | 게시글 작성/수정/삭제, 댓글, 이미지 첨부, 신고 기능 |
| **목표 설정** | 그룹 목표 생성 (마크업 형식 지원), 멤버별 달성률 추적 |
| **일정 조율** | 투표 기반 일정 조율, 직접 일정 등록, 일정 확정 |
| **프로필** | 알림 설정, 그룹별 별명 관리, 계정 관리 |
| **그룹 관리** | 그룹 생성/관리, 멤버 초대/관리, 그룹 전환 |

## 스크린샷

![Groobean-1.png](attachment:d8f388bf-fa87-45b0-ba0f-4c68bf3fc712:Groobean-1.png)

![Groobean-2.png](attachment:d584a218-3494-4e4d-a7c0-795770ad4f26:Groobean-2.png)

![Groobean-3.png](attachment:9e48dc44-49d5-4228-a127-cfb0dd94c3d2:Groobean-3.png)

![Groobean-4.png](attachment:8bb6618e-3245-4d9e-8f06-a669542342da:Groobean-4.png)

![Groobean-5.png](attachment:ee27eb2d-e105-4adb-bdb7-7f7682f8c742:Groobean-5.png)

![Groobean-6.png](attachment:1a2f657c-5315-4991-b9d2-278498f85923:Groobean-6.png)

## 인원 - 담당 기능

| 팀원 | 식별코드 | 담당 기능 |
| --- | --- | --- |
| **JuseongMoon(David)** | D | 게시판, 푸시 알림(FCM), 비속어 필터, 신고 기능, 플로팅 탭바, 빌드 설정 |
| **eunnim1472(Song)** | S | 일정(투표, 확정 일정), Repository 패턴 설계 |
| **PSL0313(Parkthro)** | P | 목표 설정, 프로필/설정, 회원 탈퇴 |
| **Kevin(Kevin)** | K | 출석, 그룹 관리, 로그인/회원 가입 |

## 기술스택

### iOS

- **Swift 5** + **SwiftUI**
- **iOS 17.0+**
- `@Observable` 매크로 기반 상태 관리

### Firebase

- **Authentication** - 이메일/비밀번호 인증
- **Firestore** - 실시간 데이터베이스
- **Cloud Storage** - 이미지 저장
- **Cloud Messaging** - 푸시 알림 (FCM)
- **Cloud Functions** - Node.js 22 + TypeScript

### 라이브러리

- **Kingfisher** - 이미지 다운로드 및 캐싱

## 아키텍처

![그루빈아키텍쳐.001.jpeg](attachment:bdb27ad8-4deb-4238-a014-082f559eaa87:그루빈아키텍쳐.001.jpeg)

## 디자인패턴

- **Manager 패턴** (싱글톤): `AuthManager`, `GroupManager`, `BoardManager` 등
- **Repository 패턴**: `ConfirmedScheduleRepository`, `PendingScheduleRepository`
- **Facade 패턴**: `ScheduleFacade` (복수 Repository 통합)

## 프로젝트 구조

```
Groobean/
├── Groobean/
│   ├── GroobeanApp.swift       # 앱 진입점
│   ├── ContentView.swift       # 로그인 상태 분기
│   ├── MainTabView.swift       # 메인 탭 네비게이션
│   │
│   ├── Attendance/             # 출석 관리
│   ├── Boards/                 # 게시판
│   ├── Goal/                   # 목표 설정
│   ├── Schedule/               # 일정 조율
│   ├── Group/                  # 그룹 관리
│   ├── Login/                  # 로그인/회원가입
│   ├── ProfileSetting/         # 프로필 및 설정
│   │
│   ├── Manager/                # 싱글톤 매니저
│   ├── Model/                  # 공용 데이터 모델
│   ├── Components/             # 재사용 UI 컴포넌트
│   ├── Helpers/                # 유틸리티, Extension
│   ├── Notification/           # 푸시 알림
│   └── WebView/                # 웹뷰
│
└── functions/                  # Firebase Cloud Functions
    └── src/
        └── index.ts            # 푸시 알림 함수

```

## 브랜치 전략

| 브랜치 | 용도 |
| --- | --- |
| `main` | 안정적으로 동작하는 코드 보관 |
| `develop` | 각자 개발한 기능 취합 |
| `본인 이름` | 자신이 맡은 기능 개발 (예: `david`, `song`) |

## 커밋 메세지 규칙

```
[식별코드] [작업종류]: 작업 내용

예시:
D062 Fix: 버그픽스
S088 Add: 투표 기능 추가
K003 Refactor: 코드 리팩토링
```

## 라이선스

이 프로젝트는 MIT 라이선스를 따릅니다. 자세한 내용은 [LICENSE](https://www.notion.so/LICENSE) 파일을 참조하세요.

---

Made with ❤️ by Team Groobean
