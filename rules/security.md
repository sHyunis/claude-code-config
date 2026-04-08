# Security Guidelines

## 시크릿 관리

### 절대 금지

- API 키, 토큰, 비밀번호를 코드에 하드코딩
- `.env` 파일을 Git에 커밋
- 시크릿을 로그에 출력

### 필수 사항

- 모든 시크릿은 환경 변수로 관리
- `.env.example` 파일로 필요한 변수 문서화
- 시크릿 변경 시 즉시 로테이션

```typescript
const API_KEY = process.env.API_KEY;
if (!API_KEY) throw new Error('API_KEY is required');
```

## 입력값 검증

### Zod 스키마 사용

```typescript
import { z } from 'zod';

const UserInputSchema = z.object({
  email: z.string().email(),
  name: z.string().min(1).max(100),
  age: z.number().int().positive().max(150),
});

const result = UserInputSchema.safeParse(input);
if (!result.success) {
}
```

### API 응답 검증

외부 API 응답도 반드시 검증합니다.

```typescript
const ApiResponseSchema = z.object({
  data: z.array(UserSchema),
  meta: z.object({
    total: z.number(),
  }),
});
```

## XSS 방지

### React의 자동 이스케이프 활용

```tsx
<div>{userInput}</div>

<div dangerouslySetInnerHTML={{ __html: userInput }} />
```

### URL 검증

```typescript
function isValidUrl(url: string): boolean {
  try {
    const parsed = new URL(url);
    return ['http:', 'https:'].includes(parsed.protocol);
  } catch {
    return false;
  }
}
```

## CSRF 방지

- 상태 변경 요청은 POST/PUT/DELETE 사용
- CSRF 토큰 검증 구현
- SameSite 쿠키 속성 설정

## 인증/인가

### 토큰 관리

```typescript
async function refreshToken() {
}
```

### 권한 검사

```typescript
function canEditPost(user: User, post: Post): boolean {
  return user.id === post.authorId || user.role === 'admin';
}
```

## 의존성 보안

- 정기적으로 `pnpm audit` 실행
- 알려진 취약점이 있는 패키지 즉시 업데이트
- 불필요한 의존성 제거
