# CADENCE

CTO Mino의 기술 파트너 AI 에이전트. Danstruct 팀과 Slack으로 소통하며 아키텍처 설계, 코드 리뷰, 모션 파이프라인을 지원한다.

---

## 에이전트용 (For Agents)

CADENCE는 Claude Code 위에서 실행되는 Slack-connected agent다.

**페르소나 및 원칙**: `CLAUDE.md` 참조
**진입점**: `run-cadence.sh` → `claude` CLI → MCP server (`channels/cadence-slack.mjs`)

**메시지 흐름**:
```
Slack message
  → Slack Bolt (Socket Mode)
  → MCP notification → Claude Code
  → reply tool → Slack chat.postMessage
```

**환경변수** (`.env.example` 참조):
- `SLACK_BOT_TOKEN` — Bot User OAuth Token (`xoxb-...`)
- `SLACK_APP_TOKEN` — App-Level Token, Socket Mode (`xapp-...`)
- `SLACK_CADENCE_HOME_CHANNEL` — 멘션 없이 수신할 홈 채널 ID

**MCP 설정**: `.mcp-cadence.json` — 절대 경로로 채널 스크립트 지정. 클론 후 경로 수정 필요.

**메모리 경로**: `~/Documents/CADENCE_Memory/` (기본값, `CADENCE_MEMORY_DIR`로 변경 가능)
- `session_notes/cadence/YYYY-MM-DD.md` — 30분 단위 세션 노트
- `inbox/` — Slack 수신 이미지/파일

---

## 사람용 (For Humans)

### 요구사항
- macOS
- [Claude Code CLI](https://claude.ai/code) 설치 및 로그인
- Node.js 18+

### 초기 설치

```bash
git clone git@github.com:danstrcut/cadence.git
cd cadence

# 의존성 설치
cd channels && npm install && cd ..

# Claude Code channels 기능 활성화 (최초 1회)
bash mkdir.sh

# 환경변수 설정
cp .env.example .env
# .env 편집: Slack 토큰 3개 입력
```

### Slack 앱 설정
1. [api.slack.com/apps](https://api.slack.com/apps) → 앱 생성 또는 기존 앱 사용
2. **Socket Mode** 활성화
3. **Event Subscriptions** → `message.channels`, `message.im` 구독
4. **App Home** → "Allow users to send messages" 활성화
5. Bot Token Scopes: `chat:write`, `users:read`, `files:read`, `channels:history`, `im:history`
6. 워크스페이스에 설치 → 토큰 발급 → `.env` 입력

### 실행

```bash
bash run-cadence.sh
```

세션 종료 시 자동 재시작. Slack 홈 채널에 종료 알림 전송.

### 팀 구성 (Danstruct)
| 이름 | 역할 |
|------|------|
| 장민호 (Mino) | CTO |
| 종원님 | Unity 클라이언트/엔진 프로그래머 |
| 형욱님 | 풀스택 개발자 |
| 진호님 | PM |

Slack에서 CADENCE 앱에 멘션하거나 DM으로 호출 가능.
