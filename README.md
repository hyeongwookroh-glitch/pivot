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

현재 연결된 MCP 서버:
| 서버 | 타입 | 용도 |
|------|------|------|
| `cadence` | stdio (Node.js) | Slack Bot 메시지 송수신 |
| `atlassian` | HTTP remote | Jira/Confluence 읽기쓰기 |
| `slack` | HTTP remote | Slack 공식 (검색, 채널 읽기) |

### Hooks

Claude Code lifecycle hook 시스템. `.claude/settings.local.json`에 등록.

| Hook | 스크립트 | 역할 |
|------|----------|------|
| `SessionStart` | `hooks/session-start.sh` | 이전 세션 컨텍스트 로드, LogCompact 실행 |
| `PreCompact` | `hooks/pre-compact.sh` | 컴팩션 전 checkpoint 작성 강제 |
| `PostCompact` | `hooks/post-compact.sh` | Persona + Checkpoint + Session Notes 재주입 |
| `Stop` | `hooks/stop.sh` | 세션 종료 마커 기록 |

### 메모리 구조

```
~/Documents/CADENCE_Memory/          # 메인 (CADENCE_MEMORY_DIR로 변경 가능)
├── session_notes/cadence/           # 30분 단위 세션 노트 (YYYY-MM-DD.md)
├── journals/                        # 월별 아카이브 (YYYY-MM.md)
├── checkpoint.md                    # 컴팩션 복구용 워킹 스테이트
└── inbox/                           # Slack 수신 이미지/파일

.claude/memory/                      # 팀원별 세션 노트 + 도메인 지식
├── session_*.md                     # 팀원별 작업 히스토리
├── architecture.md                  # 에이전트 시스템 설계
├── motion-pipeline.md               # 모션 파이프라인 지식
├── magi-system-history.md           # MAGI 계보
└── MEMORY.md                        # 자동 메모리 인덱스
```

### 원격 트리거 (Cron)

| 트리거 | 스케줄 | 용도 |
|--------|--------|------|
| `daily-tech-newsletter` | 23:00 UTC (08:00 KST) | 데일리 테크 브리핑 → C0AR5BRM170 |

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
| 최종원 | Unity 클라이언트/엔진 |
| 노형욱 | 풀스택 |
| 서진호 | PM |
| 오세기 | 공동대표 |
| 황병권 | 애니메이터 |

Slack에서 CADENCE 앱에 멘션하거나 DM으로 호출 가능.

### 디렉토리 구조

```
cadence/
├── CLAUDE.md                # 핵심 페르소나 + 원칙
├── README.md                # 이 파일
├── run-cadence.sh           # 자동 재시작 래퍼
├── .mcp-cadence.json        # MCP 서버 설정
├── .claude/
│   ├── settings.local.json  # 훅 등록 + 권한
│   └── memory/              # 도메인 지식 + 팀 세션 노트
├── channels/
│   └── cadence-slack.mjs    # Slack MCP 서버
├── hooks/
│   ├── session-start.sh     # SessionStart
│   ├── pre-compact.sh       # PreCompact
│   ├── post-compact.sh      # PostCompact
│   ├── stop.sh              # Stop
│   └── log-compact.sh       # 세션 노트 아카이브 유틸
├── postmortems/             # 사후 분석 문서
└── private/                 # 토큰, 드래프트 (gitignored)
```
