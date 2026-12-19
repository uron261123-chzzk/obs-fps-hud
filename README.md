# FPS HUD for OBS Studio (Free · 0ms · No Plugin)

<p align="center">
  <b>🌐 Language:</b>
  <a href="#english">English</a> ·
  <a href="#한국어-korean">한국어</a> ·
  <a href="#日本語-japanese">日本語</a>
</p>

<p align="center">
  <img src="assets/preview_banner.png" alt="OBS FPS HUD Preview (Overwatch 2 & Apex Legends)" width="760" />
</p>

> **Created by 우론🍁👔** — [X (@uron_vt)](https://x.com/uron_vt) · [CHZZK Stream](https://chzzk.naver.com/35bf78dd974a67eca52832f95d633fde) · [BOOTH (¥0 Free Mirror)](https://uronchzzk.booth.pm/items/9437061)  
> **Download**: Grab **`FPS_HUD_v1.0.0.zip`** from **[Latest Releases](https://github.com/uron261123-chzzk/obs-fps-hud/releases/latest)** — no login required!  
> *(If you find this helpful, a Star ⭐ or follow on [@uron_vt](https://x.com/uron_vt) is hugely appreciated! Game preset requests & feedback welcome 🦊)*

---

## English

**FPS HUD** is a lightweight, open-source **OBS Studio Custom Browser Dock** that solves a common problem for VTubers and webcam streamers: when your avatar sits in the bottom-right corner, it covers your **weapon, ammo, and skill cooldown UI**.

Instead of capturing your game twice (expensive) or manually recreating crop/mask filters for every game, FPS HUD uses **OBS nested scenes + GPU crop/mask filters** via OBS's built-in WebSocket 5 to cleanly duplicate and float only the bottom-right HUD above your bottom-left health bar — with **0ms capture delay** and **zero external plugins or Python**.

### Key Features
- **Zero External Dependencies**: Runs purely on **OBS Studio 28.0+** (built-in WebSocket 5.x + GPU nested scenes). No plugins, no Python, no background app.
- **0ms Latency & Negligible Performance Hit**: Duplicates your existing game capture source inside a nested scene rather than double-capturing the game.
- **1-Click Game Presets**:
  - **Overwatch 2**: Moves bottom-right skills & ammo above your hero HP bar *(includes a 4-skill hero expand toggle)*.
  - **Apex Legends (Weapon & Ammo)**: Moves weapon slots 1–2 & ammo above squad HP bars.
  - **Apex Legends (Full)**: Includes survival item (`LALT`) & ordnance (`G`) alongside weapons/ammo.
  - **Any Other FPS (CS2, Valorant, etc.)**: Built-in X/Y/Width/Height crop sliders let you fit any game in seconds. *(Dedicated CS2 & Valorant presets planned for v1.1!)*
- **Auto Canvas Scaling**: Automatically reads OBS canvas size (`720p` / `1080p` / `1440p` / `4K`) and scales preset coordinates.
- **Clean Visual Styling**:
  - **Rounded Card + 4 Frame Themes** (`Overwatch`, `Apex`, `Glass`, `Minimal`)
  - **Soft / Strong Feathering Masks** (edges blend smoothly into gameplay)
  - **Original**
- **Optional Keyboard Hotkeys (`fps_hud.lua`)**: Toggle HUD visibility, cycle styles, or switch game presets mid-stream via OBS global hotkeys (synced live with the dock).

### 1-Minute Setup (OBS Studio 28.0+)
> **Important**: Extract **`FPS_HUD_v1.0.0.zip`** to a permanent folder you won't move or delete (e.g., `C:\OBS\FPS_HUD`). Keep `fps_hud_dock.html`, `fps_hud.lua`, and `assets/` in the same folder.

1. **Enable OBS WebSocket (one-time)**:
   - Open OBS → **`Tools` → `WebSocket Server Settings`** → check **`Enable WebSocket Server`** → **OK**.
   - *(If authentication is enabled, click **Show Connect Info** to copy your password; if you only stream on your own PC, you can also disable authentication for convenience.)*
2. **Copy Your Local Dock URL**:
   - Open `fps_hud_dock.html` in Chrome/Edge and copy the `file:///...` URL from the address bar *(Windows users can also double-click `설치도우미_독주소복사.bat` — a plain 3-line clipboard helper you can inspect in Notepad — to auto-copy the URL)*.
3. **Add Custom Browser Dock in OBS (one-time)**:
   - Open OBS → **`Docks` → `Custom Browser Docks...`**
   - **Dock Name**: `FPS HUD` | **URL**: paste your `file:///...` URL → **Apply**.
   - Drag and dock the new **FPS HUD** panel wherever you like in OBS.
4. **Create the Widget**:
   - Confirm the top-right status badge in the dock shows **Connected (`연결됨`)**.
   - Select your **Game Capture source (`게임 소스`)** and click **Create Widget (`위젯 생성`)**.
   - Done! Place your VTuber model freely in the bottom-right corner.

### Optional: Keyboard Hotkeys (`fps_hud.lua`)
1. OBS → **`Tools` → `Scripts`** → click **`+`** → select **`fps_hud.lua`**.
2. OBS → **`Settings` → `Hotkeys`** → search **`[FPS HUD]`** to bind ON/OFF, style cycle, and preset switch keys.

---

## 한국어 (Korean)

버츄얼(VTuber) 캐릭터나 캠을 우측 하단에 배치하면 게임의 **스킬·무기·총알 UI**가 가려지는 문제를 해결해 주는 **OBS Studio 전용 무료 HUD 이동 도구**입니다.

원본 게임 캡처 화면에서 우측 하단 스킬·총알 영역만 중첩 장면(GPU 처리)으로 복제해 **좌측 하단 체력바(팀원 체력바) 위**에 올려주며, 버츄얼 캐릭터가 우측 하단을 완전히 가려도 복제된 HUD는 가려지지 않습니다.

### 주요 특징
- **OBS 전용 독(Dock) UI**: OBS 옆에 고정해 두고 원클릭으로 제어
- **별도 프로그램·외부 플러그인·Python 불필요**: OBS 28+ 내장 WebSocket + 중첩 장면 GPU 처리 (**지연시간 0ms**, 성능 부담 최소화)
- **해상도 자동 대응**: `720p` · `FHD (1080p)` · `QHD (1440p)` · `4K` 캔버스 비율에 맞춰 좌표 자동 스케일링
- **지원 게임 프리셋 (1클릭 전환)**:
  - **오버워치2**: 우측 하단 스킬·총알 → 좌측 영웅 체력바 위 *(4스킬 영웅 확장 버튼 포함)*
  - **에이펙스 레전드 (무기·총알 / 생존아이템·수류탄 포함 전체)**
  - **기타 FPS (발로란트·CS2 등)**: 슬라이더로 크롭 좌표 자유 조절 *(v1.1 전용 프리셋 추가 예정)*
- **스타일 자유 전환**: 둥근 카드 + **4종 프레임 테마**(`오버워치` · `에이펙스` · `글래스` · `미니멀`) + **페더링(약/강)**
- **키보드 단축키 연동 (선택)**: `fps_hud.lua` 등록 시 방송 중 단축키로 ON/OFF·스타일·프리셋 즉시 전환

### 설치 방법 (1분 세팅)
> **중요:** **[Releases](https://github.com/uron261123-chzzk/obs-fps-hud/releases/latest)**에서 **`FPS_HUD_v1.0.0.zip`**을 받아 **삭제하지 않을 안전한 폴더**(예: `C:\OBS\FPS_HUD`)에 압축을 푸세요.

1. **독(Dock) 주소 자동 복사**: 폴더 안의 **`설치도우미_독주소복사.bat`** 더블클릭 → `file:///.../fps_hud_dock.html` 주소가 클립보드에 자동 복사됩니다.
   - *🔒 **Windows 보안 경고 안내**: `.bat` 최초 실행 시 'Windows의 PC 보호' 창이 뜰 수 있습니다. 단순히 현재 폴더 경로를 클립보드에 복사하는 공개 스크립트이며, 메모장으로 직접 열어 확인하시거나 브라우저로 `fps_hud_dock.html`을 열어 주소창을 직접 복사하셔도 동일합니다.*
2. **OBS WebSocket 활성화 (최초 1회)**: OBS 상단 **`도구` → `WebSocket 서버 설정`** → **`WebSocket 서버 활성화`** 체크 → **`확인`**.
3. **OBS에 독 추가 (최초 1회)**: OBS 상단 **`독` → `사용자 지정 브라우저 독...`** → 독 이름 `FPS HUD`, URL에 `Ctrl + V` 붙여넣기 → **`적용`**.
4. **위젯 생성**: 독 우측 상단이 **`연결됨`**(초록)이 되면 **`게임 소스`** 선택 후 **`위젯 생성`** 클릭!

### 자주 묻는 질문 (FAQ)
- **Q. `[FPS HUD 내부] 게임크롭`, `[FPS HUD] 스킬·총알 위젯` 장면이 생겼어요.**  
  A. 원본 게임 캡처에 필터를 직접 걸지 않고 깔끔하게 복제·마스킹하기 위한 중첩 장면입니다. 삭제하지 말고 장면 목록 맨 아래로 내려두시면 됩니다.
- **Q. 위젯 위치를 마우스로 직접 옮겨도 되나요?**  
  A. 네! OBS 미리보기에서 자유롭게 드래그·크기 조절 후 독의 **`OBS 위치 불러오기`**를 누르면 동기화됩니다.
- **Q. 오버워치 4스킬 영웅에서 왼쪽 스킬이 살짝 잘려요.**  
  A. 독 아래 **`우측 하단 자르기 영역`** → **`오버워치 4스킬 확장`** 버튼을 누르시면 바로 넓어집니다.

---

## 日本語 (Japanese)

VTuberモデルやカメラを右下に配置したとき、隠れてしまうFPSゲームの **武器・弾薬・スキルHUD** を、左下の体力バーの上へ **プラグイン不要・遅延0ms (OBSネストシーンGPU処理)** で移動できる無料OBSドックツールです！

### 特徴
- **外部プラグイン・Python・別アプリ不要**（OBS Studio 28以降の標準WebSocket対応）
- **1クリックプリセット**: **Overwatch 2**（4スキル拡張対応）・**Apex Legends**（武器＆弾薬 / アイテム含む全体）＋ スライダー調整で **CS2 / VALORANT** など他FPSにも対応
- **4種類のフレームテーマ**（Overwatch / Apex / Glass / Minimal）＋ **フェザリング（弱・強）** ＋ Luaショートカット対応

### 1分セットアップ
1. **[Releases](https://github.com/uron261123-chzzk/obs-fps-hud/releases/latest)** から **`FPS_HUD_v1.0.0.zip`**（または [BOOTH 無料ページ](https://uronchzzk.booth.pm/items/9437061)）をダウンロードし、移動しないフォルダ（例: `C:\OBS\FPS_HUD`）に解凍します。
2. OBS上部 **`ツール` → `WebSocketサーバー設定`** → **WebSocketサーバーを有効にする** にチェック → OK。
3. `fps_hud_dock.html` をブラウザで開いてアドレスバーの `file:///...` をコピーします（同梱の `.bat` でも自動コピー可能）。
4. OBS上部 **`ドック` → `カスタムブラウザドック...`** → ドック名 `FPS HUD`、URLに貼り付けて適用。
5. ドック内でゲームキャプチャソースを選び、上部の **`위젯 생성` (Create Widget)** をクリックすれば完了！

---

## File Structure

```text
FPS_HUD/
├── fps_hud_dock.html            # OBS Custom Browser Dock (Main UI)
├── fps_hud.lua                  # Optional OBS Hotkey Lua Script
├── 설치도우미_독주소복사.bat     # Windows Dock URL Auto-Copy Helper
├── README.md                    # Multilingual Guide (EN / KO / JP)
├── LICENSE                      # MIT License
└── assets/                      # High-res PNG Masks, Frames & Preview
```

## License
**MIT License** — Free to use, share, and modify. Credit ([@uron_vt](https://x.com/uron_vt)) is optional but always appreciated! 🍁👔
