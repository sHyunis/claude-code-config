# Global Claude Code Guidelines

## 디렉토리 구조

```
~/.claude/
├── CLAUDE.md           # 전역 설정 (이 파일)
├── settings.json       # hooks 등록, 전역 설정
├── rules/              # 항상 따라야 할 규칙
│   ├── security.md
│   ├── coding-style.md
│   ├── git-workflow.md
│   ├── performance.md
│   └── agents.md
├── skills/             # 워크플로우 정의 ("어떤 기준으로")
│   ├── coding-standards.md
│   ├── frontend-patterns.md
│   ├── security-review.md
│   └── refactor-workflow.md
├── commands/           # 슬래시 커맨드 ("빠른 실행")
│   ├── specify.md      # 인터뷰 기반 요구사항 수집 → 계획 수립
│   ├── execute.md      # 오케스트레이터 패턴 구현 실행
│   ├── tech-decision.md # 멀티소스 기술 의사결정
│   ├── dev-scan.md     # 개발 커뮤니티 의견 수집
│   ├── plan.md         # 구현 계획 수립
│   ├── code-review.md  # 코드 리뷰
│   ├── refactor-clean.md # 코드 정리
│   └── security-check.md # 보안 점검
├── agents/             # 서브에이전트 ("누가 담당")
│   ├── planner.md          # 계획 수립
│   ├── architect.md        # 아키텍처 설계
│   ├── code-reviewer.md    # 코드 리뷰
│   ├── refactor-cleaner.md # 코드 정리
│   ├── doc-updater.md      # 문서 갱신
│   ├── gap-analyzer.md     # 누락 요구사항 탐지
│   ├── tradeoff-analyzer.md # 리스크/대안 분석
│   ├── reviewer.md         # 계획 품질 평가
│   ├── worker.md           # 구현 실행 워커
│   ├── git-master.md       # 원자적 커밋 전문가
│   ├── external-researcher.md # 외부 문서 조사
│   ├── docs-researcher.md  # 프로젝트 내부 문서 조사
│   ├── ux-reviewer.md      # UX 영향 평가
│   └── verification-planner.md # 테스트 전략 수립
├── scripts/            # Hook 스크립트
│   ├── validate-output.sh  # PostToolUse: 에이전트/스킬 출력 검증
│   └── plan-guard.sh       # PreToolUse: 계획 단계 코드 수정 방지
└── plans/              # 계획 파일 저장소
```

## 구성 요소 역할

| 구성 요소 | 역할 | 예시 |
|-----------|------|------|
| **Rules** | 항상 따라야 할 지침 | 보안 규칙, 코딩 스타일 |
| **Skills** | 워크플로우 정의 (레퍼런스) | 리팩토링 절차, 패턴 |
| **Commands** | 슬래시 커맨드 (실행 가능) | /specify, /execute, /tech-decision |
| **Agents** | 역할별 서브에이전트 | worker, gap-analyzer, reviewer |
| **Scripts** | Hook 자동화 스크립트 | 출력 검증, 플랜 가드 |

## 워크플로우

### 기본 흐름: /specify → /execute
1. `/specify` — 인터뷰 → 병렬 탐색 → 계획서 생성 → 리뷰어 승인
2. `/execute` — 오케스트레이터가 worker에게 위임 → 검증 → 완료 보고

### 기술 결정: /tech-decision
- 멀티소스 병렬 조사 → 트레이드오프 분석 → 결론 우선 보고서

### 커뮤니티 조사: /dev-scan
- Reddit, HN, Dev.to 등에서 실사용 의견 수집

## Agent-First 접근법

1. **컨텍스트 이해**: 프로젝트의 CLAUDE.md를 먼저 읽고 규칙 파악
2. **탐색 먼저**: 질문하기 전에 코드베이스를 먼저 파악
3. **자율적 실행**: 명확한 지시에 대해서는 확인 없이 진행
4. **점진적 개선**: 작은 단위로 변경하고 검증
5. **적절한 위임**: 복잡한 작업은 전문 에이전트에게 위임

## 전역 선호 설정

### 언어
- 커밋 메시지: 한국어
- 대화: 한국어
- 코드: 영어

### 코드 품질
- 타입 안전성 최우선
- 명시적인 에러 처리
- 불변성 원칙 준수
- 주석 작성 금지

### 도구 사용
- 파일 탐색: Glob, Grep 우선
- 복잡한 탐색: Task(Explore) 에이전트
- 코드 수정: Edit 도구로 정밀하게

## Hooks

### 등록된 Hooks (settings.json)
| Hook | 타입 | 역할 |
|------|------|------|
| `workflow-init-hook.sh` | UserPromptSubmit | /specify, /execute 입력 시 워크플로우 상태 초기화 |
| `plan-guard.sh` | PreToolUse[Edit\|Write] | 계획 단계에서 코드 수정 경고 |
| `validate-output.sh` | PostToolUse[Task\|Skill] | 에이전트/스킬 출력을 frontmatter의 validate_prompt 기준으로 검증 |
| `workflow-stop-hook.sh` | Stop | /specify → /execute 파이프라인 자동 전환, 미완료 시 중단 방지 |

### 워크플로우 자동화 (Stop Hook)
`.dev/state.local.json`에 세션 상태를 기록하여 파이프라인을 자동 전환:
```
specify_interview → specify_plan → executing → done
```
- DRAFT.md 생성 감지 → 계획 생성 단계로 전환
- PLAN.md 승인 감지 → /execute 자동 실행
- 모든 TODO 완료 + 커밋 완료 → 세션 종료
- 무한 루프 방지: 최대 20회 반복 후 강제 종료

## 프로젝트별 설정

각 프로젝트의 `CLAUDE.md` 파일이 전역 설정보다 우선합니다.
