# Frontend Patterns Skill

## React/Next.js 패턴

### 데이터 페칭 패턴
```tsx
function useUserData(userId: string) {
  return useQuery({
    queryKey: ['get', 'users', userId],
    queryFn: () => api.get(`/users/${userId}`),
    enabled: !!userId,
    staleTime: 5 * 60 * 1000,
  });
}
```

### 폼 패턴 (React Hook Form + Zod)
```tsx
const schema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});

function LoginForm() {
  const form = useForm({
    resolver: zodResolver(schema),
  });

  const onSubmit = form.handleSubmit(async (data) => {
    await login(data);
  });

  return <form onSubmit={onSubmit}>...</form>;
}
```

### 상태 관리 패턴 (Zustand)
```tsx
interface AuthStore {
  user: User | null;
  setUser: (user: User) => void;
  logout: () => void;
}

const useAuthStore = create<AuthStore>((set) => ({
  user: null,
  setUser: (user) => set({ user }),
  logout: () => set({ user: null }),
}));
```

### 에러 바운더리 패턴
```tsx
<QueryErrorBoundary fallback={<ErrorFallback />}>
  <Suspense fallback={<Loading />}>
    <DataComponent />
  </Suspense>
</QueryErrorBoundary>
```

### 조건부 렌더링 패턴
```tsx
function StatusBadge({ status }: { status: Status }) {
  const config = {
    pending: { color: 'yellow', label: '대기' },
    active: { color: 'green', label: '활성' },
    inactive: { color: 'gray', label: '비활성' },
  } as const;

  const { color, label } = config[status];
  return <Badge color={color}>{label}</Badge>;
}
```

### 컴포지션 패턴
```tsx
function Modal({ children }: PropsWithChildren) {
  return createPortal(
    <div className="modal-overlay">
      <div className="modal-content">{children}</div>
    </div>,
    document.body
  );
}

Modal.Header = function Header({ children }) { ... };
Modal.Body = function Body({ children }) { ... };
Modal.Footer = function Footer({ children }) { ... };
```
