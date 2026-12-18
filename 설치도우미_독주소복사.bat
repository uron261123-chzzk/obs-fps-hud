@echo off
chcp 65001 >nul
title FPS HUD - OBS 독 주소 자동 복사

set "TARGET=%~dp0fps_hud_dock.html"
if not exist "%TARGET%" (
    echo [오류] 같은 폴더에 fps_hud_dock.html 파일이 없습니다.
    echo 압축을 완전히 푼 뒤 다시 실행해 주세요.
    echo.
    pause
    exit /b 1
)

for /f "usebackq delims=" %%U in (`powershell -NoProfile -Command "[System.Uri]::new($env:TARGET).AbsoluteUri"`) do set "DOCK_URL=%%U"
powershell -NoProfile -Command "Set-Clipboard -Value $env:DOCK_URL"

echo ============================================================
echo   FPS HUD - OBS 독(Dock) 주소가 클립보드에 복사되었습니다!
echo ============================================================
echo.
echo [복사된 URL]
echo %DOCK_URL%
echo.
echo [OBS 적용 방법 - 1분 세팅]
echo   1. OBS 상단 [도구] -^> [WebSocket 서버 설정]
echo      -^> 'WebSocket 서버 활성화' 체크 후 확인
echo.
echo   2. OBS 상단 [독] -^> [사용자 지정 브라우저 독...]
echo      -^> 독 이름 : FPS HUD
echo      -^> URL     : Ctrl+V (붙여넣기) 후 적용!
echo.
echo   3. 새로 뜬 [FPS HUD] 독을 OBS 원하는 위치에 고정하세요.
echo      -^> 게임 소스 선택 -^> [위젯 생성] 클릭하면 완료!
echo.
echo ============================================================
pause
