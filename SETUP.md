# Pivot Auto-Setup Guide

> Claude Code가 이 파일을 읽으면 아래 단계를 순서대로 실행해서 Pivot 에이전트 환경을 완성합니다.

## Prerequisites (사람이 미리 준비)

1. **Claude Code CLI** 설치 및 로그인 완료
2. **Node.js 18+** 설치
3. **Discord Bot 생성** 완료 — 아래 값 확보:
   - `DISCORD_BOT_TOKEN`
   - `DISCORD_HOME_CHANNEL` (봇이 멘션 없이도 듣는 채널 ID)

> **OS 참고:** 이 가이드는 macOS와 Windows 모두 지원합니다.

---

## Discord Bot 생성 가이드

### 1. Discord Developer Portal에서 Application 생성
1. https://discord.com/developers/applications 접속
2. "New Application" 클릭 → 이름: `Pivot`
3. 좌측 메뉴 "Bot" 클릭
4. "Reset Token" 클릭 → **토큰 복사** (이게 `DISCORD_BOT_TOKEN`)

### 2. Bot 권한 설정
Bot 페이지에서:
- **Privileged Gateway Intents** 3개 모두 활성화:
  - PRESENCE INTENT
  - SERVER MEMBERS INTENT
  - MESSAGE CONTENT INTENT

### 3. Bot을 서버에 초대
1. 좌측 "OAuth2" → "URL Generator"
2. Scopes: `bot`
3. Bot Permissions: `Send Messages`, `Read Message History`, `Add Reactions`, `Attach Files`, `Read Messages/View Channels`
4. 생성된 URL을 복사해서 브라우저에서 열기 → 서버 선택 → 초대

### 4. 채널 ID 확인
1. Discord 설정 → 고급 → "개발자 모드" 활성화
2. 원하는 채널 우클릭 → "채널 ID 복사" → 이게 `DISCORD_HOME_CHANNEL`

---

## Auto-Setup Steps

### Step 1: Dependencies

```bash
cd channels && npm install && cd ..
```

### Step 2: Environment Variables

`.env.example` → `.env` 복사 후 토큰 입력:

```bash
cp .env.example .env
```

`.env` 내용:
```
DISCORD_BOT_TOKEN=실제토큰
DISCORD_HOME_CHANNEL=실제채널ID
```

### Step 3: Claude Code Settings

`.claude/` 디렉토리는 gitignore 되어 있으므로 직접 생성:

**macOS / Linux:**
```bash
mkdir -p .claude/memory
```

**Windows (PowerShell):**
```powershell
New-Item -ItemType Directory -Path .claude\memory -Force
```

Hooks 설정은 `.claude/settings.json`에 이미 포함되어 있음 (clone 시 자동 적용).
권한 설정만 `.claude/settings.local.json`에 생성:

```json
{
  "dangerouslySkipPermissions": true
}
```

> **Windows 사용자:** hooks가 bash용으로 설정되어 있으므로 PowerShell 오버라이드 필요. `.claude/settings.local.json`을 아래 내용으로 생성:
> ```json
> {
>   "dangerouslySkipPermissions": true,
>   "hooks": {
>     "SessionStart": [{ "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/session-start.ps1" }] }],
>     "PreCompact": [{ "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/pre-compact.ps1" }] }],
>     "PostCompact": [{ "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/post-compact.ps1" }] }],
>     "Stop": [{ "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/stop.ps1" }] }],
>     "PostToolUseFailure": [{ "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/tool-error.ps1" }] }]
>   }
> }
> ```

### Step 4: Memory Directory

**macOS / Linux:**
```bash
mkdir -p ~/Documents/Pivot_Memory/session_notes/pivot
mkdir -p ~/Documents/Pivot_Memory/inbox
mkdir -p ~/Documents/Pivot_Memory/rules
mkdir -p ~/Documents/Pivot_Memory/datasets
```

**Windows (PowerShell):**
```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Pivot_Memory\session_notes\pivot" -Force
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Pivot_Memory\inbox" -Force
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Pivot_Memory\rules" -Force
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Pivot_Memory\datasets" -Force
```

### Step 5: Memory Index

`.claude/memory/MEMORY.md` 생성:
```markdown
# Pivot Memory Index

(빈 상태 — 작업 진행하면서 자동으로 채워짐)
```

### Step 6: Python 환경 (옵션, 권장)

Purpose 1 데이터 처리에 Python을 쓰면 편함. 시스템 Python 또는 가상환경 중 택일.

**가상환경 권장 (macOS/Linux):**
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install pandas polars pydantic scikit-learn openpyxl
```

**Windows:**
```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install pandas polars pydantic scikit-learn openpyxl
```

### Step 7: Verification

**macOS / Linux:**
```bash
bash run-pivot.sh
```

**Windows:**
```cmd
run-pivot.bat
```

정상 작동 확인:
- `[Pivot Session Startup]` 메시지 출력
- Discord 메시지 수신/응답 가능
- 세션 노트 생성:
  - macOS: `~/Documents/Pivot_Memory/session_notes/pivot/YYYY-MM-DD.md`
  - Windows: `%USERPROFILE%\Documents\Pivot_Memory\session_notes\pivot\YYYY-MM-DD.md`

---

## Troubleshooting

| 증상 | 원인 | 해결 |
|------|------|------|
| `MODULE_NOT_FOUND` | npm install 미완료 | `cd channels && npm install` |
| Discord 연결 안됨 | 토큰 오류 | `.env` 토큰 재확인 |
| 메시지 감지 안됨 | MESSAGE CONTENT Intent 미활성화 | Developer Portal → Bot → Intent 활성화 |
| hooks 실행 안됨 | `.claude/settings.json` 누락 (clone 확인) 또는 Windows에서 PowerShell 오버라이드 필요 | Step 3 참고 |
| 세션 노트 에러 | 메모리 디렉토리 없음 | Step 4 재실행 |
| `npx -y` 실패 | Node.js 버전 낮음 or npm 캐시 오염 | Node 18+ 확인, `npm cache clean --force` |
