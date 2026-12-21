# Sticky

**Sticky** is a small native macOS menu bar timer for staying with one task. Its horizontal progress bar makes the remaining time visible without putting a countdown number in the menu bar.

## Features

- 5, 15, 25, 45, and 60 minute presets, plus a custom duration from 1 to 1,080 minutes
- One-minute tick marks and configurable major-label intervals from 5 to 60 minutes
- Optional time labels in the menu bar; the popover always shows the large countdown and labeled scale
- Five progress colors, pause/resume, reset, saved timer state, and finish sound/system notification

## Run and build

Open `Sticky.xcodeproj`, select the **Sticky** scheme and **My Mac**, then press **Run**. Sticky has no normal app window or Dock icon: it appears as a horizontal bar in the menu bar. Click the bar to open its popover.

To build from Terminal:

```sh
xcodebuild -project Sticky.xcodeproj \
  -scheme Sticky \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO build
```

The deployment target is macOS 13. The command above creates an unsigned local build; distribution requires signing and packaging separately.

## Development documentation

- [Development process and architecture (English)](docs/DEVELOPMENT_EN.md)
- [개발 과정 및 구조 (한국어)](docs/DEVELOPMENT_KO.md)

---

# Sticky (한국어)

**Sticky**는 한 가지 일에 집중하도록 돕는 macOS 메뉴바 타이머입니다. 메뉴바에는 남은 시간 숫자 대신 가로 진행 막대를 표시합니다.

## 주요 기능

- 5·15·25·45·60분 프리셋과 1분부터 1,080분까지 직접 입력
- 1분 간격 눈금과 5~60분 범위에서 조절하는 주요 라벨 간격
- 메뉴바 시간 라벨 표시 선택 기능. 팝오버에는 큰 카운트다운 숫자와 눈금이 항상 표시됩니다.
- 다섯 가지 색상, 일시정지·재개, 초기화, 타이머 상태 저장, 종료 소리와 macOS 알림

## 실행 및 빌드

`Sticky.xcodeproj`를 열고 **Sticky** 스킴과 **My Mac**을 선택한 뒤 **Run**을 누르세요. Sticky는 일반 창이나 Dock 아이콘이 없는 메뉴바 앱입니다. 메뉴바의 가로 막대를 눌러 팝오버를 여세요.

터미널에서 빌드하려면 위 영어 설명의 `xcodebuild` 명령을 실행하면 됩니다. 배포 대상은 macOS 13 이상입니다. 위 명령은 서명하지 않은 로컬 빌드를 만듭니다. 배포하려면 별도의 코드 서명과 패키징이 필요합니다.

## 개발 문서

- [개발 과정 및 구조 (한국어)](docs/DEVELOPMENT_KO.md)
- [Development process and architecture (English)](docs/DEVELOPMENT_EN.md)
