# Pivot

데이터 정합화·학습 AI 에이전트. Discord 기반, macOS/Windows 지원.

> **Purpose 1 (임시):** 비정합 데이터 목록 → 정합 데이터 변환 + 변환 규칙 학습 → 결과 데이터만으로 원본 예측 정확도 향상.
> Purpose 1 종료 후 새 페르소나로 교체 예정 (메모리 리셋 후).

---

## 요구사항
- macOS 또는 Windows 10+
- [Claude Code CLI](https://claude.ai/code) 설치 및 로그인
- Node.js 18+
- (권장) Python 3.11+ — 데이터 처리용

## 초기 설치

```bash
git clone <repo-url> pivot
cd pivot

# 의존성 설치
cd channels && npm install && cd ..

# 환경변수 설정
cp .env.example .env
# .env 편집: Discord 토큰 + 채널 ID 입력
```

자세한 셋업은 `SETUP.md` 참고.

## 실행

**macOS / Linux:**
```bash
bash run-pivot.sh
```

**Windows:**
```cmd
run-pivot.bat
```

## 디렉토리 구조

```
pivot/
├── CLAUDE.md                  # 페르소나 (Purpose 1: 데이터 정합화 에이전트)
├── README.md                  # 이 파일
├── SETUP.md                   # 자동 셋업 가이드
├── run-pivot.sh               # macOS 실행 래퍼
├── run-pivot.bat              # Windows 실행 래퍼
├── .mcp-pivot.json            # MCP 서버 설정 (Discord)
├── .env                       # Discord 토큰 (gitignored)
├── channels/
│   ├── discord-channel.mjs    # Discord MCP 서버 코어
│   └── pivot-discord.mjs      # Pivot 설정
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
~/Documents/Pivot_Memory/
├── session_notes/pivot/   # 세션 노트 (YYYY-MM-DD.md)
├── inbox/                 # Discord 첨부파일 다운로드 (raw 데이터 입력)
├── rules/                 # 확정된 변환 규칙 세트
├── datasets/              # 승인된 정합 데이터 스냅샷
└── checkpoint.md          # 컴팩션 복구용
```

**Windows:**
```
%USERPROFILE%\Documents\Pivot_Memory\
├── session_notes\pivot\
├── inbox\
├── rules\
├── datasets\
└── checkpoint.md
```

## Purpose 1 사용 흐름

1. 비정합 raw 데이터(CSV/XLSX/JSON 등)를 Discord에 첨부 → `inbox/` 에 저장됨
2. Pivot이 스키마 추론 → 변환 결과 + 변환 규칙을 Discord로 보고
3. 교정/승인 — 승인된 규칙은 `rules/` 에, 정합 데이터는 `datasets/` 에 저장
4. 결과 데이터(label만)를 주면 Pivot이 축적된 규칙으로 원본 패턴 역추론

## Purpose 2 전환

새 페르소나 주입 시 `CLAUDE.md`의 **Reset Protocol** 섹션 참고. `.claude/memory/` 와 `~/Documents/Pivot_Memory/` 를 비우고 새 페르소나로 교체.
