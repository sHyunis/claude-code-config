# /security-check

보안 취약점을 점검합니다.

## 실행 절차

1. **시크릿 스캔**
   - 하드코딩된 API 키 탐지
   - 하드코딩된 비밀번호 탐지
   - 환경변수 미사용 확인

2. **의존성 취약점**
   ```bash
   pnpm audit
   ```

3. **코드 취약점**
   - XSS 가능성 (dangerouslySetInnerHTML)
   - SQL Injection 가능성
   - Path Traversal 가능성
   - SSRF 가능성

4. **인증/인가**
   - 인증 우회 가능성
   - 권한 상승 가능성
   - 세션 관리 취약점

5. **데이터 노출**
   - 민감정보 로깅
   - API 응답 과다 노출
   - 소스맵 노출

## 스캔 패턴

```
# 위험 패턴
api[_-]?key\s*[=:]\s*['"][^'"]+
password\s*[=:]\s*['"][^'"]+
secret\s*[=:]\s*['"][^'"]+
token\s*[=:]\s*['"][^'"]+
dangerouslySetInnerHTML
eval\(
new Function\(
```

## 출력 형식

```markdown
## 보안 점검 결과

### 요약
- 심각: 개
- 높음: 개
- 중간: 개
- 낮음: 개

### 발견된 취약점

#### [심각] 하드코딩된 API 키
- 파일: `src/api/client.ts:15`
- 설명: API 키가 코드에 직접 작성됨
- 해결: 환경변수로 이동

### 권장 조치
1.
2.
```
