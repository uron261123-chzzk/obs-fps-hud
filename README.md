# FPS HUD (OBS Studio 전용)

> **제작**: 우론🍁👔 · **X (트위터)**: [@uron_vt](https://x.com/uron_vt) · **치지직**: [우론 채널](https://chzzk.naver.com/35bf78dd974a67eca52832f95d633fde)  
> **다운로드**: 우측 **[Releases]** 페이지에서 **`FPS_HUD_배포용.zip`** 을 받아 압축을 풀어 사용해 주세요.  
> *(사용 후기·버그 제보·추가 희망 FPS 게임 요청은 X `@uron_vt`로 편하게 남겨주세요! 🦊)*  
> *[English / 日本語 Quick Start is available at the bottom of this page ↓](#-english--日本語-quick-start)*

버츄얼(VTuber) 캐릭터나 캠을 우측 하단에 배치하면 게임의 **스킬·무기·총알 UI**가 가려지는 문제를 해결해 주는 **OBS Studio 전용 HUD 이동 도구**입니다.

원본 게임 캡처 화면에서 우측 하단 스킬·총알 영역만 복제해 **좌측 하단 체력바(팀원 체력바) 위**에 올려주며, 버츄얼 캐릭터가 우측 하단을 완전히 가려도 복제된 HUD는 가려지지 않습니다.

---

## 주요 특징

- **OBS 전용 독(Dock) UI**: 아이콘 없이 깔끔한 고대비 레이아웃으로 OBS 옆에 고정해 두고 원클릭 제어
- **별도 프로그램 실행 불필요**: OBS 내장 WebSocket + 중첩 장면 GPU 처리 (**지연시간 0ms**, CPU 부담 거의 없음)
- **해상도 자동 대응**: `1920×1080 (FHD)` · `2560×1440 (QHD)` · `3840×2160 (4K)` · `1280×720 (HD)` 캔버스 비율에 맞춰 프리셋 좌표 자동 스케일링
- **지원 게임 프리셋 (1클릭 전환)**:
  - **오버워치2**: 우측 하단 스킬·총알 → 좌측 영웅 체력바 위 *(4스킬 영웅 확장 버튼 포함)*
  - **에이펙스 레전드 (무기·총알)**: 우측 하단 무기 1·2·잔탄 → 좌측 팀원 체력바 위
  - **에이펙스 레전드 (전체)**: 생존아이템(`LALT`)·수류탄(`G`) + 무기·잔탄 → 좌측 팀원 체력바 위
- **스타일 자유 전환**:
  - **둥근 카드 / 프레임** (4종 테마: `오버워치` · `에이펙스` · `글래스` · `미니멀`)
  - **가장자리 페더링** (`페더링 약` / `페더링 강` — 경계선이 배경에 자연스럽게 녹아듦)
  - **원본**
- **키보드 단축키 연동 (선택)**: `fps_hud.lua` 스크립트를 함께 등록하면 글로벌 단축키와 독이 실시간으로 동기화됩니다.

---

## 요구 사항

- **OBS Studio 28.0 이상** (OBS WebSocket 5.x 내장 버전)
- 외부 플러그인, Python, 별도 설치 프로그램 **필요 없음**

---

## 설치 방법 (1분 세팅)

> **중요:** 압축을 푼 뒤 **삭제하지 않을 안전한 폴더**(예: `C:\OBS\FPS_HUD`)에 보관하세요. `fps_hud_dock.html`, `fps_hud.lua`, `assets` 폴더는 항상 **같은 폴더** 안에 있어야 합니다.

### 1단계. 독(Dock) 주소 자동 복사
1. 폴더 안의 **`설치도우미_독주소복사.bat`** 를 더블클릭합니다.
2. 내 PC 경로에 맞는 OBS 독 주소(`file:///.../fps_hud_dock.html`)가 자동으로 클립보드에 복사됩니다.
   - *🔒 **Windows 보안 경고 안내**: `.bat` 파일 특성상 최초 실행 시 'Windows의 PC 보호' 창이 뜰 수 있습니다. 이 파일은 단순히 현재 폴더의 `fps_hud_dock.html` 경로를 클립보드에 복사하는 공개 스크립트이며, 메모장으로 직접 열어 내용을 확인하시거나 브라우저로 `fps_hud_dock.html`을 열어 주소창의 `file:///...` 주소를 직접 복사하셔도 동일하게 작동합니다.*

### 2단계. OBS WebSocket 활성화 (최초 1회)
1. OBS 상단 메뉴 **`도구` > `WebSocket 서버 설정`** 클릭
2. **`WebSocket 서버 활성화`** 체크 후 **`확인`**
   - *인증(비밀번호)이 켜져 있다면 **`연결 정보 보기`** 에서 비밀번호를 복사해 두세요. (본인 PC에서만 사용한다면 인증 체크를 해제해도 편합니다.)*

### 3단계. OBS에 독 추가 (최초 1회)
1. OBS 상단 메뉴 **`독` > `사용자 지정 브라우저 독...`** 클릭
2. 빈 줄에 아래처럼 입력 후 **`적용`** 클릭:
   - **독 이름:** `FPS HUD`
   - **URL:** **`Ctrl + V`** (1단계에서 복사한 주소 붙여넣기)
3. 새로 뜬 **FPS HUD** 독 창을 OBS 좌/우 사이드바 원하는 곳에 드래그해 고정합니다.

### 4단계. 연결 및 위젯 생성
1. 독 우측 상단이 **`연결됨`**(초록 표시)으로 바뀌면 완료!
   - *(비밀번호 인증을 켜둔 경우, 독의 비밀번호 칸에 1회만 입력 후 `연결하기`를 누르면 이후 자동 연결됩니다.)*
2. **`게임 소스`** 에서 오버워치/에이펙스 **게임 캡처 소스**를 선택합니다.
3. 상단 **`위젯 생성`** 버튼을 누르면 현재 방송 장면에 **`[FPS HUD] 스킬·총알 위젯`** 이 즉시 생성됩니다.
4. 이제 버츄얼 캐릭터를 우측 하단으로 편하게 내리셔도 됩니다.

---

## (선택) 키보드 단축키까지 쓰고 싶다면

방송 중 OBS 창을 클릭하지 않고 키보드로 바로 켜고 끄거나 게임을 전환하고 싶다면 Lua 스크립트도 함께 등록하세요. (독과 실시간 연동됩니다.)

1. OBS 상단 **`도구` > `스크립트`** > 왼쪽 아래 **`+`** > **`fps_hud.lua`** 선택
2. OBS **`설정` > `단축키`** 검색창에 **`[FPS HUD]`** 입력 후 원하는 키 지정:
   - **`[FPS HUD] 스킬·총알 표시 ON/OFF`**: 로비·다른 게임에서 빠르게 숨기기/보이기
   - **`[FPS HUD] 스타일 전환 (둥근 카드 ↔ 페더링)`**: 방송 중 스타일 순환
   - **`[FPS HUD] 게임 프리셋 전환 (오버워치2 ↔ 에이펙스)`**: 게임 바꿀 때 1초 전환

---

## 사용 팁 및 자주 묻는 질문 (FAQ)

**Q. OBS 장면 목록에 `[FPS HUD 내부] 게임크롭`, `[FPS HUD] 스킬·총알 위젯` 장면이 생겼어요.**  
A. 원본 게임 캡처에 필터를 걸지 않고 깔끔하게 복제·마스킹하기 위한 **중첩 장면**입니다. 삭제하지 마시고 그대로 두세요. (장면 목록 맨 아래로 내려두시면 깔끔합니다.)

**Q. 오버워치에서 스킬이 4개인 영웅을 할 때 왼쪽 스킬이 살짝 잘려요.**  
A. 독 아래쪽 **`우측 하단 자르기 영역`** 을 펼치고 **`오버워치 4스킬 확장`** 버튼을 누르시면 바로 넓어집니다.

**Q. 위젯 위치를 마우스로 직접 옮겨도 되나요?**  
A. 네! OBS 미리보기 화면에서 **`[FPS HUD] 스킬·총알 위젯`** 을 마우스로 자유롭게 드래그·크기 조절하실 수 있으며, 독의 **`OBS 위치 불러오기`** 버튼을 누르면 슬라이더 값도 현재 위치로 동기화됩니다.

**Q. 다른 게임(발로란트 등)에도 쓸 수 있나요?**  
A. 네! **`우측 하단 자르기 영역`** 슬라이더로 원하는 HUD 좌표를 조절하면 어떤 FPS 게임에도 바로 적용할 수 있습니다.

**Q. 폴더를 다른 위치로 옮겼더니 독이나 프레임 이미지가 안 떠요.**  
A. 폴더를 옮기신 뒤 **`설치도우미_독주소복사.bat`** 를 다시 실행해 OBS `사용자 지정 브라우저 독`의 URL만 새로 붙여넣어 주시고, 독에서 **`위젯 생성`** 을 한 번 눌러주시면 이미지 경로가 즉시 갱신됩니다.

---

## 파일 구성

```
FPS_HUD/
├── fps_hud_dock.html            # OBS 사용자 지정 브라우저 독 (메인 UI)
├── fps_hud.lua                  # OBS 키보드 단축키용 Lua 스크립트 (선택)
├── 설치도우미_독주소복사.bat     # 내 PC 경로용 독 URL 자동 복사 도우미
├── README.md                    # 설치 및 사용 설명서
├── LICENSE                      # MIT 라이선스
└── assets/                      # 고해상도 PNG 마스크 & 프레임 에셋 (7종)
    ├── mask_rounded.png
    ├── mask_feather_soft.png
    ├── mask_feather_strong.png
    ├── frame_overwatch.png
    ├── frame_apex.png
    ├── frame_glass.png
    └── frame_minimal.png
```

---

## 🌐 English / 日本語 Quick Start

### English (1-Minute Setup — OBS Studio 28+)
Move your FPS weapon/ammo/skill HUD from the bottom-right (behind your VTuber model) to the bottom-left above your health bar with **0ms GPU nested-scene cropping** — no external plugins or Python required!

1. Download **`FPS_HUD_배포용.zip`** from **Releases** and extract it to a permanent folder (e.g. `C:\OBS\FPS_HUD`).
2. In OBS: **`Tools` → `WebSocket Server Settings`** → check **Enable WebSocket Server** → OK.
3. Get the local URL of `fps_hud_dock.html` (double-click `설치도우미_독주소복사.bat`, or open `fps_hud_dock.html` in Chrome/Edge and copy its `file:///...` URL).
4. In OBS: **`Docks` → `Custom Browser Docks...`** → Name: `FPS HUD`, URL: paste the `file:///...` URL → Apply.
5. Select your game capture source in the `FPS HUD` dock and click **Create Widget (`위젯 생성`)**!
   - Presets included: **Overwatch 2** (with 4-skill hero toggle) & **Apex Legends** (Weapon/Ammo or Full), plus sliders to fit any other FPS game.
   - Feedback / game requests: [@uron_vt on X](https://x.com/uron_vt) 🦊

### 日本語 (1分セットアップ — OBS Studio 28以上)
VTuberモデルの後ろに隠れがちな右下の **武器・弾薬・スキルHUD** を、左下の体力バーの上へ **プラグイン不要・遅延0ms (OBSネストシーンGPU処理)** で移動できる無料OBSドックツールです！

1. **Releases** から **`FPS_HUD_배포용.zip`** をダウンロードし、移動しないフォルダ（例: `C:\OBS\FPS_HUD`）に解凍します。
2. OBS上部メニュー **`ツール` → `WebSocketサーバー設定`** → **WebSocketサーバーを有効にする** にチェック → OK。
3. `fps_hud_dock.html` をブラウザで開いてアドレスバーの `file:///...` をコピーします（`설치도우미_독주소복사.bat` のダブルクリックでも自動コピー可能）。
4. OBS上部メニュー **`ドック` → `カスタムブラウザドック...`** → ドック名 `FPS HUD`、URLに貼り付けて適用。
5. ドック内でゲームキャプチャソースを選び、上部の **`위젯 생성` (ウィジェット生成)** をクリックすれば完了！
   - プリセット対応: **Overwatch 2** / **Apex Legends**（スライダー調整で他FPSにも対応可能）
   - 感想・対応ゲームのリクエストは X [@uron_vt](https://x.com/uron_vt) まで 🦊

---

## 라이선스 / License
MIT License — 자유롭게 사용·공유·수정하실 수 있습니다. 제작자 표기(`@uron_vt`)는 선택이지만 남겨주시면 큰 힘이 됩니다! 🍁👔
