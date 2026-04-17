# Patrasche

풀스택 개발 + 보드게임 개발 파트너 AI 에이전트. Discord 기반, macOS/Windows 지원.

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
# (옵션) 보드게임 워크플로용: FAL_KEY, FIGMA_ACCESS_TOKEN
```

## 보드게임 개발 모드

일러스트 생성과 UI 에셋 셋업을 MCP로 자동화. 자세한 워크플로는 `CLAUDE.md`의 "Asset Workflow" 섹션 참고.

**셋업 체크리스트:**

1. **fal.ai API Key 발급**
   - https://fal.ai/dashboard/keys
   - `.env`에 `FAL_KEY=...` 입력
2. **Figma Personal Access Token 발급**
   - https://www.figma.com/settings → "Personal access tokens" → Generate new
   - `.env`에 `FIGMA_ACCESS_TOKEN=...` 입력
3. **Econev UI 라이브러리 복제** (1회성, 수동)
   - [Games UI/UX Elements Library 10,000+ by Econev](https://www.figma.com/community/file/1401135710750637762)
   - Figma에서 "Open in Figma" → 본인 팀/드래프트로 Duplicate
   - 복제된 파일의 URL에서 `file/<FILE_ID>` 추출 → 프로젝트에 메모
4. **MCP 서버 자동 로드**
   - `.mcp-patrasche.json`에 `fal`, `figma`, `iconify` 추가됨 (npx로 자동 설치)
   - 첫 실행 시 `npx -y` 로 다운로드

**참고 에셋 출처**

| 출처 | 용도 | 라이선스 |
|---|---|---|
| [fal.ai Flux](https://fal.ai/models/fal-ai/flux) | 일러스트·배경·스플래시 생성 | 종량제 |
| [Econev 10K](https://www.figma.com/community/file/1401135710750637762) | UI 에셋·프레임·토큰 | Figma Community (확인 후 사용) |
| [Iconify game-icons](https://iconify.design/icon-sets/game-icons/) | 판타지/RPG 심볼 (폴백) | CC BY 3.0 |
| [Kenney.nl (visual)](https://kenney.nl/assets) | CC0 보드게임 시각 에셋 팩 (수동) | CC0 |
| [Kenney.nl (audio)](https://kenney.nl/assets/category:Audio) | CC0 SFX 팩 (카드·주사위·코인·버튼) | CC0 |
| [Freesound.org](https://freesound.org) | SFX 큐레이션 검색 (보조) | CC 다양 (건별 확인) |
| ElevenLabs SFX (옵션) | AI 생성 고유 이펙트 — Kenney/Freesound 부족 시 추가 | 종량제 |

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
├── CLAUDE.md                  # 페르소나 (개발자 + 보드게임 파트너)
├── README.md                  # 이 파일
├── SETUP.md                   # 자동 셋업 가이드
├── run-patrasche.sh           # macOS 실행 래퍼
├── run-patrasche.bat          # Windows 실행 래퍼
├── .mcp-patrasche.json        # MCP 서버 설정 (Discord + fal.ai + Figma + Iconify)
├── .env                       # Discord 토큰, FAL_KEY, FIGMA_ACCESS_TOKEN (gitignored)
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
