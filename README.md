# Patrasche

풀스택 개발 파트너 AI 에이전트. Discord 기반, macOS/Windows 지원.

---

## 요구사항
- macOS 또는 Windows 10+
- [Claude Code CLI](https://claude.ai/code) 설치 및 로그인
- Node.js 18+

## 초기 설치

```bash
git clone <repo-url> patrasche
cd patrasche
git checkout setup/patrasche

# 의존성 설치
cd channels && npm install && cd ..

# 환경변수 설정
cp .env.example .env
# .env 편집: Discord 토큰 + 채널 ID 입력
```

## 실행

**macOS / Linux:**
```bash
bash run-patrasche.sh
```

**Windows:**
```cmd
run-patrasche.bat
```

## 디렉토리 구조

```
patrasche/
├── CLAUDE.md                  # 페르소나 (개발자 파트너)
├── README.md                  # 이 파일
├── SETUP.md                   # 자동 셋업 가이드
├── run-patrasche.sh           # macOS 실행 래퍼
├── run-patrasche.bat          # Windows 실행 래퍼
├── .mcp-patrasche.json        # MCP 서버 설정
├── .env                       # Discord 토큰 (gitignored)
├── channels/
│   ├── discord-channel.mjs    # Discord MCP 서버 코어
│   └── patrasche-discord.mjs  # Patrasche 설정
├── hooks/
│   ├── session-start.sh       # macOS SessionStart
│   ├── session-start.ps1      # Windows SessionStart
│   ├── pre-compact.sh         # macOS PreCompact
│   ├── pre-compact.ps1        # Windows PreCompact
│   ├── post-compact.sh        # macOS PostCompact
│   ├── post-compact.ps1       # Windows PostCompact
│   ├── stop.sh                # macOS Stop
│   └── stop.ps1               # Windows Stop
└── .claude/
    └── memory/                # 도메인 지식 (자동 생성)
```

## 메모리 구조

**macOS:**
```
~/Documents/Patrasche_Memory/
├── session_notes/patrasche/   # 세션 노트 (YYYY-MM-DD.md)
├── inbox/                     # Discord 첨부파일 다운로드
└── checkpoint.md              # 컴팩션 복구용
```

**Windows:**
```
%USERPROFILE%\Documents\Patrasche_Memory\
├── session_notes\patrasche\
├── inbox\
└── checkpoint.md
```
