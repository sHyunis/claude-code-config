# Coding Style Guidelines

## 네이밍 컨벤션

### 변수명
- camelCase로 작성

### Boolean 변수
- is, has, should 접두사 필수
- `isLoading`, `hasError`, `shouldRefetch`

### 컴포넌트명
- PascalCase로 작성
- `UserProfile`, `LoginForm`

### 함수명
- camelCase + 동사+명사 형태
- `getUserInfo`, `handleClick`, `useScroll`

### 상수명
- SCREAMING_SNAKE_CASE
- `POST_LIST`, `MAX_COUNT`, `API_URL`

### 타입명
- Interface: PascalCase
  - Props: `ComponentNameProps`
  - 그 외: `I` 접두사 (`IUserResponse`)
- Type: PascalCase + `T` 접미사 (`CategoryT`)

### 네이밍 철학
- 파일명과 변수명은 해당 코드가 **어떤 역할을 하는지** 충분히 담고 있어야 한다
- 특정 UI 구현체(BottomSheet, Modal 등)에 종속된 이름 대신, **행위/목적** 중심으로 네이밍한다
- 이를 통해 UI 구현이 바뀌어도(바텀시트 → 모달 → 페이지) 이름을 변경하지 않아도 된다

```typescript
// Bad: UI 구현체에 종속된 이름
const CategoryBottomSheet = () => { ... };
const openCategoryBottomSheet = () => { ... };

// Good: 행위/목적 중심 이름
const CategorySelector = () => { ... };
const openCategorySelector = () => { ... };
```

```typescript
// Bad: 표현 방식에 종속
const DatePickerModal = () => { ... };

// Good: 확장 가능한 네이밍
const DatePicker = () => { ... };
```

## 문자열 정의

### 따옴표
- 작은 따옴표(`''`) 사용
- 큰 따옴표(`""`) 사용 금지

### URL
- endpoint: kebab-case (`/register-bill`)
- queryString: camelCase (`?usePopup=true`)

### React Props 문자열
```tsx
<Button variant={'primary'}>{'텍스트'}</Button>
```

## 컴포넌트 구조

### 성급한 분리 지양
- 컴포넌트를 미리 나누지 않는다
- 분리는 실제로 필요해진 시점(재사용, 관심사 분리, 가독성 저하)에 수행
- 하나의 컴포넌트 안에서 위에서 아래로 UI와 일치하는 순서로 읽히는 구조를 지향

### 위에서 아래로 읽히는 구조
```tsx
function ProductDetailPage() {
  const { data: product } = useProductDetail();

  return (
    <PageLayout>
      <ProductHeader name={product.name} image={product.image} />
      <ProductInfo price={product.price} description={product.description} />
      <ProductReviews productId={product.id} />
      <PurchaseButton productId={product.id} />
    </PageLayout>
  );
}
```
- 화면에 보이는 순서대로 코드가 나열되어야 한다
- 컴포넌트 내부 로직도 선언 → 가공 → 렌더링 순서를 유지

## 가독성 (Readability)

### 매직 넘버에 이름 붙이기
```typescript
const ANIMATION_DELAY_MS = 300;

async function onLikeClick() {
  await postLike(url);
  await delay(ANIMATION_DELAY_MS);
  await refetchPostLike();
}
```

### 구현 세부사항 추상화
```tsx
function App() {
  return (
    <AuthGuard>
      <LoginStartPage />
    </AuthGuard>
  );
}
```

### 조건부 렌더링 분리
```tsx
function SubmitButton() {
  const isViewer = useRole() === 'viewer';
  return isViewer ? <ViewerSubmitButton /> : <AdminSubmitButton />;
}
```

### 복잡한 삼항연산자 단순화
```typescript
const status = (() => {
  if (ACondition && BCondition) return 'BOTH';
  if (ACondition) return 'A';
  if (BCondition) return 'B';
  return 'NONE';
})();
```

### 복잡한 조건에 이름 붙이기
```typescript
const matchedProducts = products.filter((product) => {
  const isSameCategory = product.categories.some(
    (category) => category.id === targetCategory.id,
  );
  const isPriceInRange = product.prices.some(
    (price) => price >= minPrice && price <= maxPrice,
  );
  return isSameCategory && isPriceInRange;
});
```

## 예측 가능성 (Predictability)

### 일관된 반환 타입
```typescript
function useUser(): UseQueryResult<UserType, Error> {
  return useQuery({ queryKey: ['user'], queryFn: fetchUser });
}

type ValidationResult = { ok: true } | { ok: false; reason: string };
```

### 숨겨진 로직 드러내기 (SRP)
```typescript
async function fetchBalance(): Promise<number> {
  return await http.get<number>('...');
}

async function handleUpdateClick() {
  const balance = await fetchBalance();
  logging.log('balance_fetched');
  await syncBalance(balance);
}
```

## 응집도 (Cohesion)

### 도메인 중심 아키텍처
- 도메인 단위로 폴더를 생성하고, 내부에 components, templates, hooks, utils, constants를 둔다
- 하위 폴더는 무조건 만드는 것이 아니라, 가독성 향상 / 관심사 분리 / 도메인 내 재사용이 필요할 때 분리한다
- 도메인 내에서만 쓰이는 코드는 도메인 폴더 안에, 여러 도메인에서 쓰이는 코드는 shared로 이동

```
domains/
├── home/
│   ├── HomePage.tsx          # 단순하면 한 파일로 유지
│   ├── components/           # 도메인 내 재사용 or 가독성 위해 분리 시
│   ├── hooks/                # 도메인 전용 훅이 필요할 때
│   ├── utils/                # 도메인 전용 유틸이 필요할 때
│   └── constants/            # 도메인 전용 상수가 필요할 때
└── auth/
    ├── LoginPage.tsx
    ├── components/
    └── hooks/
shared/
├── ui/
├── hooks/
└── lib/
```

### Form 응집도
```tsx
const schema = z.object({
  name: z.string().min(1, '이름을 입력해주세요.'),
  email: z.string().email('올바른 이메일을 입력해주세요.'),
});

export function Form() {
  const { register, handleSubmit } = useForm({
    resolver: zodResolver(schema),
  });
}
```

## 결합도 (Coupling)

### 성급한 추상화 지양
- 중복이 있어도 사용 케이스가 다르면 분리 유지
- 3번 이상 반복될 때 추상화 고려

### 상태 관리 범위 좁히기
```typescript
export function useCardIdQueryParam() {
  const [cardIdParam, setCardIdParam] = useQueryParam('cardId', NumberParam);
  return [cardIdParam ?? undefined, setCardIdParam] as const;
}
```

### Props Drilling 대신 Composition
```tsx
function ItemEditModal({ open, items, onConfirm, onClose }) {
  const [keyword, setKeyword] = useState('');

  return (
    <Modal open={open} onClose={onClose}>
      <Input value={keyword} onChange={(e) => setKeyword(e.target.value)} />
      <ItemEditList keyword={keyword} items={items} onConfirm={onConfirm} />
    </Modal>
  );
}
```

## 불변성 원칙

### 객체/배열 수정
```typescript
const updatedUser = { ...user, name: 'new name' };
const updatedItems = [...items, newItem];
```

### 상태 업데이트
```typescript
setState((prev) => ({ ...prev, count: prev.count + 1 }));
```

## TypeScript 규칙

### 타입 추론 활용
```typescript
const [count, setCount] = useState(0);
const getSum = (a: number, b: number) => a + b;
```

### 금지 사항
- `any` 사용 금지
- `@ts-ignore` 사용 금지
- `as` 타입 단언 지양
- `unknown`, 제네릭, 타입 가드 활용

## 조건문/분기

### 객체 패턴 선호
```typescript
const STATUS_LABELS = {
  pending: '대기중',
  active: '활성',
} as const;

return STATUS_LABELS[status];
```

### Early Return
```typescript
function process(data: Data | null) {
  if (!data) return;
}
```

### 삼항 연산자 중첩 금지

## 비동기 처리

### try-catch 필수
```typescript
async function fetchData() {
  try {
    const response = await api.get('/data');
    return response.data;
  } catch (error) {
    if (error instanceof ApiError) {
      throw new CustomError('데이터 조회 실패', { cause: error });
    }
    throw error;
  }
}
```

## React Query

### queryKey 형식
```typescript
const queryKey = ['get', 'users', userId, 'query', value];
```

### 객체 형태로 인수 전달
```typescript
const { data } = useQuery({
  queryKey: ['get', 'users'],
  queryFn: fetchUsers,
  enabled: false,
});
```

## 파일 크기
- 권장: 200줄 이하
- 최대: 400줄
- 초과 시 분리 검토

## 금지 사항
- console.log 커밋 금지
- 주석 처리된 코드 금지
- 미사용 import 금지
- Date 객체 금지 → dayjs 사용
- useForm defaultValues에 비동기 데이터 직접 할당 금지
