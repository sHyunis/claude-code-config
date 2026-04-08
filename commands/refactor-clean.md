# /refactor-clean

죽은 코드와 불필요한 파일을 정리합니다.

## 실행 절차

1. **미사용 export 탐지**
   - 사용되지 않는 함수/컴포넌트 식별
   - 사용되지 않는 타입/인터페이스 식별

2. **미사용 의존성 탐지**
   - package.json의 미사용 패키지 식별
   - 불필요한 devDependencies 식별

3. **데드 코드 제거**
   - 주석 처리된 코드 블록 제거
   - 도달 불가능한 코드 제거
   - console.log 제거

4. **파일 정리**
   - 빈 파일 제거
   - 미사용 import 제거
   - 중복 파일 식별

## 사용할 도구

```bash
# 미사용 export 찾기
npx ts-prune

# 미사용 의존성 찾기
npx depcheck

# 미사용 파일 찾기
npx unimported
```

## 완료 기준

- [ ] 미사용 코드 0개
- [ ] console.log 0개
- [ ] 주석 처리된 코드 블록 0개
- [ ] 빌드 성공
- [ ] 기존 기능 정상 동작
