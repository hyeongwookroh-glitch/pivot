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

### Step 6: 보드게임 개발 MCP (옵션)

보드게임 프로젝트를 안 할 거면 이 단계는 건너뛰어도 됨. 스킵해도 Discord 기동은 정상.

필요한 것: **fal.ai API key**, **Figma Personal Access Token**, **Econev 팩 Figma 복제본**.

#### 6-1. fal.ai API key 발급
1. https://fal.ai/dashboard/keys 접속 (로그인)
2. "Create new key" → 이름 자유, 전체 권한
3. 생성된 키 복사 → `.env`의 `FAL_KEY=...` 입력

#### 6-2. Figma Personal Access Token 발급
1. https://www.figma.com/settings 접속
2. "Personal access tokens" 섹션 → "Generate new token"
3. 이름 자유, Scopes는 **File content: Read-only** 필수 (**Current user: Read-only**, **Library content: Read-only** 권장)
4. 생성된 토큰 복사 → `.env`의 `FIGMA_ACCESS_TOKEN=...` 입력

#### 6-3. Econev UI 라이브러리 복제 (1회성)
1. [Games UI/UX Elements Library 10,000+ by Econev](https://www.figma.com/community/file/1401135710750637762) 접속
2. "Open in Figma" → 본인 팀/드래프트로 **Duplicate**
3. 복제된 파일 URL에서 file ID 추출 (`figma.com/design/<FILE_ID>/...`)
4. 첫 세션에서 Patrasche에게 file ID 전달 → `assets/econev_index.json` 인덱싱 요청

#### 6-4. MCP 서버 설치 확인
`.mcp-patrasche.json`에 `fal`, `figma`, `iconify` 엔트리가 이미 포함되어 있음. 첫 실행 시 `npx -y`로 자동 다운로드.

미리 캐시하려면:
```bash
npx -y fal-ai-mcp-server --help
npx -y figma-developer-mcp --help
npx -y iconify-mcp --help
```

#### 6-5. Kenney SFX 팩 자동 다운로드
CC0 효과음 팩 6종 (UI Audio, Interface Sounds, Impact Sounds, Digital Audio, Casino Audio, RPG Audio) — `assets/sfx/kenney/` 에 자동 설치.

**macOS / Linux:**
```bash
bash scripts/install-boardgame-assets.sh
```

**Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-boardgame-assets.ps1
```

스크립트는 idempotent (이미 설치된 팩은 skip). 다운로드된 파일은 `.gitignore`로 제외 — 레포에는 들어가지 않음.

BGM·게임 고유 이펙트는 현재 수동. 필요해지면 ElevenLabs MCP 추가 셋업.

### Step 7: Verification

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
| hooks 실행 안됨 | `.claude/settings.json` 누락 (clone 확인) 또는 Windows에서 PowerShell 오버라이드 필요 | Step 3 참고 |
| 세션 노트 에러 | 메모리 디렉토리 없음 | Step 4 재실행 |
| `fal` MCP 401/403 | `FAL_KEY` 미설정 or 오기입 | `.env` 재확인, fal.ai 대시보드에서 키 재발급 |
| `figma` MCP 403 | `FIGMA_ACCESS_TOKEN` 권한 부족 | Scope에 File content: Read-only 포함 확인 |
| Figma 파일 접근 불가 | Econev 팩이 본인 Figma에 복제 안됨 | Step 6-3 재수행 (Community 파일 원본은 API 접근 제한) |
| `iconify` MCP 응답 느림 | Iconify API 네트워크 이슈 | iconify.design 상태 확인, 재시도 |
| `npx -y` 실패 | Node.js 버전 낮음 or npm 캐시 오염 | Node 18+ 확인, `npm cache clean --force` |
| Kenney 팩 다운로드 실패 | URL 변경 or 네트워크 | 스크립트가 출력한 수동 URL로 직접 받아서 `assets/sfx/kenney/<pack-name>/` 에 압축 풀기 |
