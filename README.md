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

[추적 버전](upstream-version.txt)은 호환성을 보증하지 않습니다. [GitHub Actions](https://github.com/0dot77/omarchy-steamdeck/actions/workflows/upstream.yml)에서 매일 한국 시간 오전 9시 27분에 [공식 최신 릴리스](https://github.com/omacom/omarchy/releases/latest)를 조회하도록 예약했습니다. 새 버전이면 버전 파일을 갱신하는 PR을 제안합니다. 자동 병합과 기기 업데이트는 하지 않습니다.

## 기여

로컬에서 `bash tests/check.sh`로 모의 장치 테스트를 실행할 수 있습니다. 실기기 보고에는 LCD/OLED 구분, Omarchy 및 커널 버전, 독 연결 여부, 재현 순서와 결과를 포함해 주세요.

다음 개발 대상은 화면·터치 좌표 보정, 내장 입력 매핑, 절전 복귀 검증, 조이스틱·자이로 OSC 출력입니다.
