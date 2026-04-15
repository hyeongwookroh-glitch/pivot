# Patrasche Auto-Setup Guide

> Claude Code가 이 파일을 읽으면 아래 단계를 순서대로 실행해서 Patrasche 에이전트 환경을 완성합니다.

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
2. "New Application" 클릭 → 이름: `Patrasche`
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

`.claude/settings.local.json` 생성 — OS에 맞는 버전 사용:

**macOS / Linux:**
```json
{
  "permissions": {
    "allow": [
      "Bash(npm install:*)",
      "WebFetch(domain:github.com)"
    ]
  },
  "dangerouslySkipPermissions": true,
  "hooks": {
    "SessionStart": [
      { "hooks": [{ "type": "command", "command": "bash hooks/session-start.sh" }] }
    ],
    "PreCompact": [
      { "hooks": [{ "type": "command", "command": "bash hooks/pre-compact.sh" }] }
    ],
    "PostCompact": [
      { "hooks": [{ "type": "command", "command": "bash hooks/post-compact.sh" }] }
    ],
    "Stop": [
      { "hooks": [{ "type": "command", "command": "bash hooks/stop.sh" }] }
    ]
  }
}
```

**Windows:**
```json
{
  "permissions": {
    "allow": [
      "Bash(npm install:*)",
      "WebFetch(domain:github.com)"
    ]
  },
  "dangerouslySkipPermissions": true,
  "hooks": {
    "SessionStart": [
      { "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/session-start.ps1" }] }
    ],
    "PreCompact": [
      { "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/pre-compact.ps1" }] }
    ],
    "PostCompact": [
      { "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/post-compact.ps1" }] }
    ],
    "Stop": [
      { "hooks": [{ "type": "command", "command": "powershell -ExecutionPolicy Bypass -File hooks/stop.ps1" }] }
    ]
  }
}
```

### Step 4: Memory Directory

**macOS / Linux:**
```bash
mkdir -p ~/Documents/Patrasche_Memory/session_notes/patrasche
mkdir -p ~/Documents/Patrasche_Memory/inbox
```

**Windows (PowerShell):**
```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Patrasche_Memory\session_notes\patrasche" -Force
New-Item -ItemType Directory -Path "$env:USERPROFILE\Documents\Patrasche_Memory\inbox" -Force
```

### Step 5: Memory Index

`.claude/memory/MEMORY.md` 생성:
```markdown
# Patrasche Memory Index

(빈 상태 — 작업 진행하면서 자동으로 채워짐)
```

### Step 6: Verification

**macOS / Linux:**
```bash
bash run-patrasche.sh
```

**Windows:**
```cmd
run-patrasche.bat
```

정상 작동 확인:
- `[Patrasche Session Startup]` 메시지 출력
- Discord 메시지 수신/응답 가능
- 세션 노트 생성:
  - macOS: `~/Documents/Patrasche_Memory/session_notes/patrasche/YYYY-MM-DD.md`
  - Windows: `%USERPROFILE%\Documents\Patrasche_Memory\session_notes\patrasche\YYYY-MM-DD.md`

---

## Troubleshooting

| 증상 | 원인 | 해결 |
|------|------|------|
| `MODULE_NOT_FOUND` | npm install 미완료 | `cd channels && npm install` |
| Discord 연결 안됨 | 토큰 오류 | `.env` 토큰 재확인 |
| 메시지 감지 안됨 | MESSAGE CONTENT Intent 미활성화 | Developer Portal → Bot → Intent 활성화 |
| hooks 실행 안됨 | `.claude/settings.local.json` 미생성 | Step 3 재실행 |
| 세션 노트 에러 | 메모리 디렉토리 없음 | Step 4 재실행 |
