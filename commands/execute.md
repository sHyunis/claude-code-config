# /execute

오케스트레이터 패턴으로 구현을 실행하는 워크플로우입니다.

## 핵심 원칙

1. **DELEGATE**: 모든 코드 작성은 worker 에이전트에게 위임
2. **VERIFY**: 각 작업 완료 후 독립적으로 검증
3. **PARALLELIZE**: 의존성 없는 작업은 동시 실행

## 실행 절차

### 1단계: 계획 파싱
- 구현 계획서 읽기 (Plan Mode 결과 또는 /specify 결과)
- TODO 목록 추출
- 의존성 그래프 구성
- TaskCreate로 모든 작업 등록

### 2단계: 작업 루프

각 TODO에 대해 순환:

```
1. TaskUpdate(status: "in_progress")
2. Task(worker) — 구현 위임
3. 검증 (수용 기준 확인)
   - Functional: 기능 동작 확인
   - Static: 타입/린트 에러 없음
   - Runtime: 빌드/테스트 통과
4. TaskUpdate(status: "completed")
5. 다음 작업으로
```

### 3단계: 검증 실패 시
- worker에게 수정 재위임
- 최대 2회 재시도
- 그래도 실패 시 사용자에게 보고

### 4단계: 완료 보고

```markdown
## 구현 완료 보고

### 완료된 작업
- [x] TODO 1: 설명
- [x] TODO 2: 설명

### 변경된 파일
- `src/auth/LoginPage.tsx` - 새 파일
- `src/auth/hooks/useLogin.ts` - 새 파일
- `src/routes.tsx` - 라우트 추가

### 검증 결과
- 타입 체크: PASS
- 린트: PASS
- 빌드: PASS
- 테스트: PASS (3/3)

### 이슈 / 결정사항
- [결정] React Query의 staleTime을 5분으로 설정
- [이슈] 없음
```

## 오케스트레이터 규칙

### 해야 할 것
- worker에게 명확한 작업 설명 전달
- 각 작업의 수용 기준 명시
- 검증을 독립적으로 수행 (worker 결과를 신뢰하지 않고 직접 확인)
- 병렬 실행 가능한 작업은 동시 위임

### 하지 말아야 할 것
- 직접 코드 작성 (Edit/Write 직접 사용)
- worker의 검증 결과만으로 완료 판정
- 계획에 없는 추가 작업 실행
- 하나의 worker에 여러 작업 위임
