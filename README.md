# omarchy-steamdeck

Unofficial Steam Deck LCD (Jupiter) hardware checks and installation notes for Omarchy. No installer or driver is included. Hardware validation is pending.

Steam Deck LCD를 휴대용 개발 환경으로 쓰기 위한 커뮤니티 프로젝트입니다. 현재는 SteamOS에서 동작하는 읽기 전용 점검 스크립트와 [설치·복구 체크리스트](docs/install-ko.md)를 제공합니다. 실제 기기 검증은 아직 진행 중입니다.

## SteamOS에서 시작하기

데스크톱 모드의 Konsole에서 저장소 폴더를 열고 실행하세요.

```bash
bash preflight.sh
```

관리자 권한 없이 결과를 화면에만 출력합니다. 종료 코드 0은 조회 완료, 1은 일부 조회 실패, 2는 실행 환경이나 LCD 모델 불일치를 뜻합니다. 결과를 공유하기 전에 개인 정보와 장치 식별 정보를 가려 주세요.

## Omarchy 릴리스 추적

[GitHub Actions](https://github.com/0dot77/omarchy-steamdeck/actions/workflows/upstream.yml)는 매일 09:27 KST에 [안정 릴리스](https://github.com/omacom/omarchy/releases/latest)를 조회하고 PR마다 모의 테스트를 실행합니다. 쓰기 권한은 사용하지 않습니다.

관리자의 T3 Code 예약 작업은 매일 09:45 KST에 독립적으로 최신 버전을 확인합니다. 실행 환경과 GitHub 인증이 필요하며, 저장소를 복제해도 예약 작업은 복제되지 않습니다.

1. `bash .github/check-release.sh`가 [추적 버전](upstream-version.txt)과 최신 버전을 비교합니다. 이미 같은 브랜치로 열린 PR이나 닫힌 PR이 있으면 건너뜁니다.
2. 새 버전이면 `bash .github/compare-release.sh OLD_TAG NEW_TAG NEW_BARE_DIR`로 두 태그의 파일 목록을 비교합니다. AI가 관련 코드와 릴리스 노트를 검토하고 필요한 호환성 수정과 회귀 테스트를 작성합니다.
3. 검증을 통과하면 버전별 검토 기록과 함께 초안 PR을 올립니다. 수정 근거가 없으면 검토 기록과 버전만 제안합니다. 테스트 실패나 접근 오류는 자동 병합 없이 보고합니다.

추적 버전은 실기기 호환 인증이 아닙니다. 자동화는 Steam Deck에 접속하거나 설치하지 않습니다.

## 기여

로컬에서 `bash tests/check.sh`로 모의 장치 테스트를 실행할 수 있습니다. 실기기 보고에는 LCD/OLED 구분, Omarchy 및 커널 버전, 독 연결 여부, 재현 순서와 결과를 포함해 주세요.

다음 개발 대상은 화면·터치 좌표 보정, 내장 입력 매핑, 절전 복귀 검증, 조이스틱·자이로 OSC 출력입니다.
