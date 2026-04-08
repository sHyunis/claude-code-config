# Refactor Workflow Skill

## 리팩토링 워크플로우

### 단계별 프로세스

#### 1. 분석 (Analyze)
- 현재 코드 구조 파악
- 문제점 식별 (복잡도, 중복, 결합도)
- 영향 범위 확인

#### 2. 계획 (Plan)
- 리팩토링 범위 정의
- 단계별 작업 목록 작성
- 롤백 전략 수립

#### 3. 실행 (Execute)
- 작은 단위로 변경
- 각 단계마다 동작 확인
- 커밋 단위 분리

#### 4. 검증 (Verify)
- 기존 기능 정상 동작 확인
- 성능 저하 없음 확인
- 코드 품질 지표 개선 확인

## 리팩토링 패턴

### Extract Function
```tsx
function processOrder(order: Order) {
  const discount = calculateDiscount(order);
  const tax = calculateTax(order, discount);
  return finalizeOrder(order, discount, tax);
}
```

### Extract Component
```tsx
function UserCard({ user }: { user: User }) {
  return (
    <Card>
      <UserAvatar user={user} />
      <UserInfo user={user} />
      <UserActions user={user} />
    </Card>
  );
}
```

### Replace Conditional with Polymorphism
```tsx
const handlers: Record<PaymentType, PaymentHandler> = {
  card: new CardPaymentHandler(),
  bank: new BankPaymentHandler(),
  crypto: new CryptoPaymentHandler(),
};

function processPayment(type: PaymentType, amount: number) {
  return handlers[type].process(amount);
}
```

### Introduce Parameter Object
```tsx
interface SearchParams {
  query: string;
  page: number;
  limit: number;
  filters: Filter[];
}

function search(params: SearchParams) { ... }
```

## 리팩토링 시 금지사항
- 기능 변경과 리팩토링 동시 진행
- 대규모 변경 한 번에 커밋
- 리팩토링 중 새 기능 추가
