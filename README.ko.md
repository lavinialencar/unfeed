<h1><img src="docs/hero.png" alt="Unfeed. 잡음 없는 YouTube. 광고 차단이 내장된 네이티브 Mac 앱. 무료 오픈 소스."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-ko-dark.png"><img src="docs/buttons/download-ko.png" height="40" alt="Mac용 다운로드"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-ko-dark.png"><img src="docs/buttons/website-ko.png" height="40" alt="웹사이트"></picture></a>&nbsp;
  <a href="#설치"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-ko-dark.png"><img src="docs/buttons/install-ko.png" height="40" alt="설치"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-ko-dark.png"><img src="docs/buttons/guide-ko.png" height="40" alt="가이드"></picture></a>&nbsp;
  <a href="#질문"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-ko-dark.png"><img src="docs/buttons/questions-ko.png" height="40" alt="질문"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed는 전용 Mac 윈도우에서 YouTube를 엽니다. **광고 차단 기능이 내장되어 있으며**, YouTube가 동영상 앞에 늘어놓는 요소를 대부분 없앱니다. 내 YouTube 계정을 그대로 사용하므로 구독, 재생목록, 기록이 모두 그대로 유지됩니다.

Swift로 작성되었으며 macOS에 기본 포함된 웹 엔진을 사용합니다. 다운로드 용량은 약 11MB이며, 대부분 광고 차단기 관련 파일입니다.

[![데모 영상 시청, 소리가 나오는 103초 분량. 동일한 동영상, 더 적은 YouTube: 복잡한 YouTube 페이지와 Unfeed의 동일한 동영상 비교](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[데모 영상 시청하기](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103초 분량입니다. YouTube 홈 페이지에서 시작하여 Unfeed에서 끝납니다. 자세한 내용은 [웹사이트](https://lavinialencar.com.br/en/lab/unfeed/)(영어)에서 볼 수 있습니다.

## 사라지지 않는 대기열

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="대기열이 동영상 위에 열리고, 동영상이 맨 위로 드래그되고, 앱이 종료된 후, 목요일에도 대기열이 그대로 남아 있는 모습"></picture>

아무 썸네일에서나 대기열 버튼을 클릭하면 동영상이 목록의 맨 끝으로 이동합니다. 드래그하여 순서를 변경하고, X를 클릭하여 제거합니다. 한 동영상이 끝나면 다음 동영상이 시작됩니다.

앱을 종료해도 대기열이 저장되므로, 다음에 앱을 열었을 때 그대로 남아 있습니다.

## 내장된 광고 차단

![내장된 광고 차단. 앱 설정에서 광고 차단 스위치가 켜져 있는 모습](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)가 앱 내에 포함되어 있으며 확장 프로그램을 설치할 필요 없이 앱을 처음 열 때 바로 켜집니다. 동영상 광고와 검색 결과 및 동영상 옆에 있는 스폰서 카드를 차단합니다. 설정의 스위치 하나로 끌 수 있습니다.

macOS 15.4 이상이 필요합니다. [YouTube 광고 차단에 대해 알아야 할 점](#질문).

## 전체 페이지 선택

![채널 페이지에서 4개의 동영상이 선택되어 있고 대기열 추가 또는 다운로드 바가 표시된 모습](docs/select.png)

아무 채널, 구독, 홈 또는 검색 화면에서 썸네일의 원형을 클릭하고 계속 클릭하여 선택합니다. 그런 다음 한 번에 모든 항목을 대기열에 보내거나 다운로드합니다.

## 다운로드

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="점 3개 메뉴를 열어 동영상 다운로드를 선택하고, 윈도우에서 동영상, 오디오, 스크립트를 전환하는 모습"></picture>

썸네일 위나 플레이어 아래에 있는 동영상의 점 3개 메뉴를 열고 **동영상 다운로드…**를 선택합니다. 화질, 파일 형식(MP4, MOV, MKV 또는 WebM) 및 폴더를 선택합니다. 오디오 전용의 경우 M4A, MP3, WAV, Opus를 사용할 수 있습니다. 다운로드 목록에서 진행 상황을 확인하고 파일을 찾을 수 있습니다. 같은 메뉴에서 썸네일과 스크립트를 일반 텍스트, 타임스탬프가 포함된 텍스트 또는 SRT 자막으로 저장할 수 있습니다.

다운로드에는 Unfeed에 포함되지 않은 두 가지 무료 프로그램인 [yt-dlp](https://github.com/yt-dlp/yt-dlp)와 [ffmpeg](https://ffmpeg.org)를 사용합니다. 누락된 경우 설치를 제안합니다. [다운로드 가능한 항목](#질문).

## 그룹으로 관리하는 채널

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Space라는 그룹에 채널을 추가해 그룹을 만들면 구독 화면에 그 그룹의 동영상만 표시되는 모습"></picture>

구독 또는 채널 페이지에서 시작합니다. 채널을 선택하고 그룹 이름을 지정하면 구독 페이지 상단에 필터가 생성됩니다. Space를 클릭하면 우주 관련 채널의 동영상만 볼 수 있습니다. 채널 페이지에서는 검색, 정렬, 구독 취소도 할 수 있습니다.

## 같은 윈도우에서 즐기는 YouTube Music

![Unfeed 내의 별도 탭에서 열린 YouTube Music](docs/music.png)

구독 옆에 음악 전용 탭이 있어 별도의 앱이나 브라우저 탭을 열 필요가 없습니다.

## 동영상에만 집중

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="댓글과 추천 스위치를 하나씩 끄면 해당 부분이 동영상 페이지에서 사라지는 모습"></picture>

**처음부터 제거된 항목**

- 광고
- Shorts
- Playables, 게시물, 투표 및 YouTube가 홈 중간에 배치하는 기타 항목
- 구독의 "관련 콘텐츠" 섹션, 날짜순으로 채널 콘텐츠 확인 가능
- 가입, Hype, Super Thanks 버튼

**개별 스위치로 직접 제어하는 항목**

- 댓글
- 플레이어 옆의 추천 동영상
- 시청한 동영상 및 회원 전용 동영상
- 제목에 지정한 단어가 포함된 모든 동영상

## 탐색 중에도 계속 시청

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="동영상 재생 중 Kurzgesagt 채널로 돌아가도 동영상이 아래쪽 구석에서 계속 재생되는 모습"></picture>

다른 페이지를 열면 동영상이 구석로 이동합니다. 다른 앱으로 창을 가리면 위에 떠 있습니다.

## 추가 기능

- **채널별 설정.** 한 채널은 1.5배속으로 시청하고 다른 채널은 자막과 함께 시청합니다. Unfeed가 이를 기억합니다.
- **차분한 제목.** 자동 번역, 전체 대문자, 이모지가 없습니다. 마우스를 올리면 원본을 볼 수 있습니다.
- **더빙 및 자막.** 원하는 언어로 설정할 수 있으며, 다른 언어의 동영상일 경우 자동으로 켜집니다.
- **스폰서 건너뛰기.** [SponsorBlock](https://sponsor.ajay.app/) 지원. 켤 때까지 꺼져 있습니다.
- **YouTube 링크 연동.** Mail, 메시지 및 기타 앱의 링크를 여기서 열 수 있습니다.
- **오른쪽 클릭 메뉴와 단축키.** 원하는 대로 바꿀 수 있습니다.
- **백업.** 설정, 그룹, 대기열을 파일로 내보내고 다른 Mac에서 가져올 수 있습니다.
- 지원 언어(10개): 영어, 독일어, 스페인어, 프랑스어, 이탈리아어, 포르투갈어, 일본어, 한국어, 간체 및 번체 중국어. 라이트 및 다크 테마 지원.

[가이드(영어)](docs/GUIDE.md)에서 모든 클릭, 단축키, 설정에 대한 자세한 내용을 확인할 수 있습니다.

## 설치

Unfeed는 macOS 13 이상을 지원하며 Apple Silicon 및 Intel Mac에서 실행됩니다.

**Homebrew 사용**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**수동 설치**

[최신 릴리스](https://github.com/lavinialencar/unfeed/releases/latest)에서 zip 파일을 다운로드한 후 압축을 풀고 Unfeed를 응용 프로그램 폴더로 이동합니다.

**처음 실행할 때**

Unfeed에 Apple의 유료 서명이 없기 때문에 macOS에서 Unfeed를 확인할 수 없다는 경고가 표시됩니다. **완료**를 클릭하고 시스템 설정으로 이동한 다음 개인정보 보호 및 보안을 선택하고 **그래도 열기**를 클릭합니다. 나타나는 창에서 확인합니다. 이 작업은 처음에 한 번만 수행합니다.

![세 단계: Unfeed를 열고 완료 클릭, 개인정보 보호 및 보안에서 그래도 열기 클릭, 확인을 위해 그래도 열기 다시 클릭](docs/first-open-en.png)

[설치 과정을 동영상으로 보기](https://youtu.be/2oCdQ8iv2Ys)(1분, 영어).

그런 다음 Unfeed가 보고 싶은 콘텐츠를 묻고 Google 계정으로 로그인하거나 계정 없이 사용할 수 있도록 허용합니다.

원하는 경우 명령어 하나로 [소스에서 빌드](CONTRIBUTING.md#build-it)할 수 있습니다.

## 질문

<details>
<summary><b>광고가 차단되나요?</b></summary>

예. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)가 앱에 내장되어 있으며 기본적으로 켜져 있습니다. macOS 15.4 이상이 필요합니다. 이전 버전에서는 다른 기능은 모두 작동하지만 광고가 재생됩니다.

끄려면 설정을 열고 **광고 차단** 스위치를 사용합니다.

YouTube는 차단기가 켜져 있는지 감지하고 재생 중단에 대한 공지를 표시하는데 Unfeed는 이를 숨깁니다. 어느 날 동영상이 멈추기 시작하면 스위치를 끄고 업데이트를 확인하세요. 필터는 앱과 함께 업데이트되기 때문입니다. 광고 차단은 YouTube 약관에 위배되며, 보지 않은 광고에 대해서는 크리에이터가 수익을 얻지 못합니다.

스폰서 건너뛰기는 다른 기능으로, 크리에이터가 동영상 내부에 녹화한 유료 구간을 건너뜁니다.
</details>

<details>
<summary><b>Google 계정으로 로그인해도 안전한가요?</b></summary>

Google의 자체 페이지에서 로그인하며 세션은 macOS에 의해 Mac에 저장됩니다. Unfeed는 이를 전송할 서버가 없습니다. 로그아웃 상태로 앱을 사용할 수도 있습니다. 코드를 확인하고 싶다면 여기에 모두 공개되어 있습니다.
</details>

<details>
<summary><b>Mac에서 외부로 전송되는 데이터가 있나요?</b></summary>

Unfeed에는 서버와 분석 기능이 없습니다. 그룹, 대기열, 숨겨진 채널, 시청한 동영상 목록은 Mac에 유지됩니다. YouTube 및 Google 외에 앱이 통신하는 서비스는 하나뿐입니다.

| 기능 | 요청 대상 | 전송 내용 | 기본값 |
|---|---|---|---|
| 낚시성 제목 줄이기 | sponsor.ajay.app | 동영상 ID 해시의 처음 4자리 문자 | 켜짐 |
| 스폰서 건너뛰기 | sponsor.ajay.app | 동영상 ID 해시의 처음 4자리 문자 | 꺼짐 |

원래 제목은 계정이나 쿠키 없이 YouTube에 요청하여 가져옵니다. 세 가지 모두 설정에 스위치가 있습니다.
</details>

<details>
<summary><b>아무 동영상이나 다운로드할 수 있나요?</b></summary>

자신의 동영상, Creative Commons와 같이 허용되는 라이선스가 있는 동영상, 또는 크리에이터가 다운로드를 허용하는 동영상만 다운로드하세요. YouTube 약관은 다른 동영상의 다운로드를 허용하지 않으며 저장한 동영상에 대한 책임은 사용자에게 있습니다.

Unfeed는 계정 없이 Mac에 설치된 yt-dlp를 호출합니다. 비공개 동영상, 회원 전용 동영상, 연령 제한 동영상은 다운로드되지 않습니다. 어느 날 다운로드가 작동하지 않으면 `brew upgrade yt-dlp`로 업데이트하세요.
</details>

<details>
<summary><b>문제가 있는 것 같습니다. 어떻게 해야 하나요?</b></summary>

YouTube는 수시로 사이트를 변경하며 일부 계정에 이 변경 사항이 먼저 적용됩니다. 스크린샷과 macOS 버전을 포함하여 [이슈를 생성](https://github.com/lavinialencar/unfeed/issues/new/choose)해 주세요.
</details>

## 개선 참여하기

Unfeed는 한 사람이 관리하므로 모든 제안, 버그 신고, 풀 리퀘스트가 큰 도움이 됩니다.

| 원하시는 작업 | 수행할 내용 |
|---|---|
| 크고 작은 제안하기 | [아이디어 보내기](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). 코드는 필요하지 않습니다 |
| 문제나 느려진 현상 신고하기 | 단계와 macOS 버전을 포함하여 [버그 신고하기](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) |
| 코드 수정하기 | 풀 리퀘스트를 생성합니다. 작은 수정은 이슈를 먼저 만들지 않아도 됩니다 |
| 언어 추가하기 | [`Strings-en.swift`](Sources/Strings-en.swift)를 복사하여 번역합니다. 앱의 모든 텍스트가 여기에 있습니다 |

속도 관련 신고는 특히 유용합니다. 어떤 페이지가 느렸고 탭을 몇 개나 열어두었는지 함께 알려주세요. [CONTRIBUTING.md](CONTRIBUTING.md)에서 앱을 빌드하는 방법, 코드의 각 부분이 위치한 곳, 가장 도움이 필요한 부분을 확인할 수 있습니다.

## 크레디트

Unfeed는 pinhoco의 [Brisa](https://github.com/pinhoco/Brisa)를 기반으로 시작되었으며(MIT 라이선스), 이 저장소에 그 내역이 유지됩니다. 스폰서 구간은 [SponsorBlock](https://sponsor.ajay.app/)에서, 커뮤니티 제목은 [DeArrow](https://dearrow.ajay.app/)에서 제공받으며 두 항목 모두 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 라이선스를 따릅니다.

광고는 Raymond Hill과 기여자들의 [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)를 통해 차단됩니다. 이는 별도의 프로그램으로 [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt)에 따라 수정 없이 포함되어 있으며 소스 코드는 [gorhill/uBlock](https://github.com/gorhill/uBlock)에 있습니다.

데모의 내레이션에는 합성 음성인 [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M)가 사용되었습니다. 배경음악은 Pixabay의 DELOSound가 제작한 [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/)입니다.

이미지와 데모에 등장하는 동영상은 [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt)과 [NASA Goddard](https://www.youtube.com/@NASAGoddard)의 제작물이며 본 프로젝트와는 관련이 없습니다. 동영상, 썸네일, 커버 및 채널 사진의 권리는 각 제작자에게 있습니다.

Unfeed는 비공식 앱입니다. YouTube나 Google과 제휴되어 있지 않으며, 이들의 보증이나 후원을 받지 않습니다. YouTube는 Google LLC의 상표입니다.

[MIT 라이선스](LICENSE). 단, 위에서 설명한 uBlock Origin Lite는 제외됩니다.
