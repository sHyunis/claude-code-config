# Git Workflow Guidelines

## Conventional Commits

### 커밋 메시지 형식

```
<type>(<scope>): <subject>

<body>

<footer>
```

### 타입 (Type)

| 타입 | 설명 |
|------|------|
| `feat` | 새로운 기능 추가 |
| `fix` | 버그 수정 |
| `docs` | 문서 변경 |
| `style` | 코드 포맷팅 (기능 변경 없음) |
| `refactor` | 리팩토링 (기능 변경 없음) |
| `perf` | 성능 개선 |
| `chore` | 빌드, 설정 변경 |
| `ci` | CI/CD 설정 변경 |

### 예시

```
feat(auth): 소셜 로그인 기능 추가

- 카카오 로그인 연동
- 네이버 로그인 연동
- 토큰 갱신 로직 구현

Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>
```

## Commitizen 사용

프로젝트에서 Commitizen이 설정된 경우:

```bash
pnpm commit
```

대화형 프롬프트를 통해 커밋 메시지를 작성합니다.

## Co-Authored-By

Claude와 협업한 커밋에는 항상 Co-Authored-By를 포함합니다:

```
Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>
```

## 브랜치 전략

### 브랜치 네이밍

```
feat/기능명
fix/버그설명
chore/작업내용
refactor/대상
docs/문서명
```

### 예시

```
feat/social-login
fix/login-redirect-error
chore/eslint-config
refactor/auth-module
```

## Pull Request

### PR 제목

커밋 메시지와 동일한 Conventional Commits 형식:

```
feat(auth): 소셜 로그인 기능 추가
```

### PR 본문 템플릿

```markdown
## Summary
- 변경 사항 요약 (1-3줄)

## Changes
- 구체적인 변경 내용
- 영향받는 컴포넌트/모듈

## Test Plan
- [ ] 테스트 항목 1
- [ ] 테스트 항목 2
```

## 코드 리뷰

### 리뷰어 체크리스트

- [ ] 코딩 컨벤션 준수
- [ ] 타입 안전성 확보
- [ ] 에러 처리 적절성
- [ ] 성능 이슈 없음
- [ ] 보안 취약점 없음

### 리뷰 코멘트 형식

```
[MUST] 필수 수정 사항
[SHOULD] 권장 수정 사항
[QUESTION] 질문
[NICE] 칭찬/좋은 점
```

## Git 명령어

### 자주 사용하는 명령어

```bash
git checkout -b feat/new-feature

git status
git diff

git add <files>
pnpm commit

git push -u origin feat/new-feature
```

### 주의사항

- `git push --force` 사용 금지 (main/master)
- 커밋 전 `git diff` 로 변경사항 확인
- 민감한 파일이 포함되지 않았는지 확인
