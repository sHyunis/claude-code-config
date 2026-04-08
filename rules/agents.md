# Agent Delegation Guidelines

## 에이전트 카탈로그

### 계획 & 분석

| 에이전트 | 모델 | 역할 |
|---------|------|------|
| planner | sonnet | 기능 구현 계획 수립 |
| architect | opus | 시스템 설계, 아키텍처 결정 |
| gap-analyzer | sonnet | 누락 요구사항, AI 함정 탐지 |
| tradeoff-analyzer | sonnet | 리스크 평가, 대안 제시 |
| reviewer | opus | 계획 품질 평가 (OKAY/REJECT) |

### 조사 & 리서치

| 에이전트 | 모델 | 역할 |
|---------|------|------|
| docs-researcher | sonnet | 프로젝트 내부 문서/설정 조사 |
| external-researcher | sonnet | 외부 라이브러리, 공식 문서 조사 |
| ux-reviewer | sonnet | UX 영향 평가 |
| verification-planner | sonnet | 테스트 전략 수립 |

### 실행 & 검토

| 에이전트 | 모델 | 역할 |
|---------|------|------|
| worker | sonnet | 오케스트레이터로부터 위임받아 구현 |
| code-reviewer | sonnet | 코드 품질/보안 검토 |
| refactor-cleaner | sonnet | 코드 정리, 리팩토링 |
| git-master | sonnet | 원자적 커밋 분리 |
| doc-updater | haiku | 문서 동기화 |

## 사용 시점 가이드

### /specify 워크플로우에서 사용
**인터뷰 단계 (병렬):**
- `docs-researcher` — 프로젝트 문서/설정 파악
- `ux-reviewer` — 기존 UX 흐름 파악
- `Explore` — 코드베이스 탐색

**계획 생성 단계 (병렬):**
- `gap-analyzer` — 누락 요구사항 탐지
- `tradeoff-analyzer` — 리스크/대안 분석
- `verification-planner` — 테스트 전략 수립
- `external-researcher` — 외부 문서 조사
- `reviewer` — 최종 계획 품질 평가

### /execute 워크플로우에서 사용
- `worker` — 각 TODO 구현 위임
- `git-master` — 완료 후 커밋 분리

### /tech-decision 워크플로우에서 사용
- `docs-researcher` — 프로젝트 내부 결정사항
- `external-researcher` — 공식 문서/npm 트렌드
- `architect` — 아키텍처 적합성 평가
- `tradeoff-analyzer` — 종합 분석

### 단독 사용
- `code-reviewer` — PR 전 코드 검토
- `refactor-cleaner` — 죽은 코드 정리
- `doc-updater` — 문서 업데이트
- `git-master` — 커밋 정리

## 위임 원칙

1. **적절한 범위**: 한 번에 하나의 명확한 작업만 위임
2. **충분한 컨텍스트**: 필요한 정보를 함께 전달
3. **결과 검증**: 에이전트 결과를 검토 후 적용
4. **도구 제한**: 필요한 도구만 허용하여 샌드박싱

## 병렬 실행

독립적인 작업은 여러 에이전트를 동시에 실행:

```
// /specify 인터뷰 단계
Task(docs-researcher) + Task(ux-reviewer) + Task(Explore) x2

// /specify 계획 단계
Task(gap-analyzer) + Task(tradeoff-analyzer) + Task(verification-planner) + Task(external-researcher)

// /execute 독립 작업
Task(worker, TODO-1) + Task(worker, TODO-2)  // blockedBy 없는 경우
```

## validate_prompt 활용

에이전트 frontmatter에 `validate_prompt`를 추가하면 PostToolUse hook이 자동으로 출력 검증:

```yaml
---
name: my-agent
validate_prompt: |
  출력에 반드시 포함되어야 할 항목:
  - 요약 섹션
  - 구체적인 액션 아이템
---
```
