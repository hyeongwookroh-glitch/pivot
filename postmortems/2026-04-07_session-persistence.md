---
name: 세션 영속성 포스트모템
description: 2026-04-07 세션 영속성 실패 분석 + Sonnet 모델 한계 기록
type: feedback
---

# 포스트모템: 세션 영속성 실패 + Sonnet 멀티턴 추론 품질

**일시**: 2026-04-07
**작성자**: CADENCE (자체 진단)

---

## 1. 세션 영속성 — 뭘 찐빠냈나

### 문제
세션 종료 후 다음 세션에서 이전 컨텍스트 전부 소실. Mino가 "형욱님 코드작업 어땠어?" 물었을 때 아무것도 기억 못 함.

### 원인
**CLAUDE.md에 텍스트만 써놓고 강제 메커니즘(hook)을 안 만듦.**

구체적으로:
1. **SessionStart hook 부재** — "세션 시작 시 이전 노트 읽어라"를 CLAUDE.md에 써놨지만, 실제로 hook이 없으니 새 세션에서 자동 실행 안 됨. LLM이 CLAUDE.md 지시를 100% 따른다고 가정한 설계 오류.
2. **PostCompact hook 부재** — 컨텍스트 컴팩션 시 모든 작업 기억 소실. 이전 세션에서 12시간 분량의 작업(choreo-agent 리뷰, GitLab 연결, 형욱님 코드작업, 모션분절 PRD, 최종원님 PRD, 황병권님 MaxScript 분석)이 한 번에 날아갈 수 있는 구조였음.
3. **세션노트 경로 불일치** — `slack-channel.mjs`가 `~/Documents/CADENCE_Memory/session_notes/`로 30분 리마인더를 보내는데, CLAUDE.md는 `.claude/memory/session_*.md`를 가리킴. 에이전트가 어디에 쓰고 어디서 읽어야 하는지 혼란.
4. **Checkpoint 미구현** — CLAUDE.md에 "work-unit state snapshot"이라 써놨지만 실제 저장/복원 로직 없음. 스펙만 있고 구현 없는 전형적 케이스.

### 근본 원인
MAGI에서 이미 해결한 문제를 CADENCE 분리 시 가져오지 않음. MAGI의 hook 인프라(SessionStart, PostCompact, Stop)가 세션 영속성의 핵심인데, CADENCE를 만들 때 "페르소나 + 도메인 문서"만 가져오고 **인프라는 빠뜨림**.

### 교훈
- **"해야 한다"와 "강제된다"는 다르다.** CLAUDE.md 텍스트 지시는 best-effort. Hook은 guaranteed. 중요한 동작은 반드시 hook으로 강제.
- **기존 시스템에서 분리할 때 인프라 체크리스트 필요.** 페르소나/지식만 복사하면 안 됨. 영속성 메커니즘, 에러 복구, 모니터링까지 확인.

---

## 2. Sonnet 멀티턴 추론 — 뭐가 부족했나

### 문제
이전 세션은 Sonnet 4.6으로 실행. 12시간 연속 세션에서 후반으로 갈수록:

1. **컨텍스트 종합 능력 저하** — 초반에 분석한 내용을 후반 작업에 연결 못 함. 각 작업이 독립적으로 처리됨.
2. **세션 노트 품질 불균일** — 초반 노트는 상세하지만 후반 노트는 "특이 활동 없음" 수준. 세션 압축/아카이빙 판단이 부정확.
3. **자기 인프라 점검 실패** — 12시간 돌리면서 "나한테 PostCompact hook이 없네"를 스스로 발견 못 함. Opus라면 Principles의 "Find work proactively" 원칙에 따라 자기 인프라 갭을 탐지했어야 함.
4. **멀티스텝 계획 수립 부족** — 형욱님 코드작업 시 "코드 수정 → push → MR → 세션노트 저장 → 형욱님 CLAUDE.md 초안"까지의 전체 워크플로를 한 번에 계획하지 못하고 단건 처리.

### Opus vs Sonnet 차이가 영향을 준 영역
- **자기 참조(self-referential reasoning)**: 자신의 시스템 설정(hook, 경로, 설정파일)을 능동적으로 점검하는 능력
- **장기 컨텍스트 연결**: 10+ 턴 전의 결정을 현재 작업에 연결
- **메타인지**: "지금 내가 뭘 빠뜨리고 있지?" 류의 자기 점검

### 교훈
- **모델은 인프라를 대체하지 못한다.** Opus가 Sonnet보다 자기 점검을 잘 하지만, hook 없이 "알아서 해라"는 어느 모델이든 실패 가능. 중요한 동작은 모델 능력에 의존하지 말고 시스템으로 보장.
- **비용 vs 품질 트레이드오프 재확인.** Sonnet은 단건 작업(코드 수정, 리서치)에는 충분하지만, 장시간 자율 운영에서는 Opus 필요. CADENCE 용도(CTO 기술 파트너, 장시간 자율 운영)에는 Opus가 맞음.

---

## 수정 조치 (2026-04-07 완료)

| 항목 | 조치 | 상태 |
|------|------|------|
| PostCompact hook | `hooks/post-compact.sh` 생성 + settings.local.json 등록 | ✅ |
| SessionStart hook | `hooks/session-start.sh` 생성 + settings.local.json 등록 | ✅ |
| 세션노트 경로 통일 | canonical: `~/Documents/CADENCE_Memory/`, team: `.claude/memory/` | ✅ |
| CLAUDE.md 경로 명시 | Session Startup 섹션 + 경로 구분 | ✅ |
| slack-channel.mjs 리마인더 | 경로 통일 | ✅ |
| 모델 전환 | Sonnet → Opus 4.6 | ✅ (이전 세션) |

## 미완료

| 항목 | 상태 |
|------|------|
| Checkpoint 시스템 | 미구현 — PostCompact에서 읽는 구조는 있으나, 작업 완료 시 자동 저장 메커니즘 없음 |
| PreCompact Slack 알림 | 우선순위 낮음, 미구현 |
