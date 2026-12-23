# Steam Deck LCD 사이버덱 · 설치와 복구

Steam Deck LCD (Jupiter)에서 SteamOS를 백업하고 Omarchy 단독 설치를 준비하는 절차다. Mac은 USB 준비용이다. 실기기 검증 전이며, 개인 점검 결과는 공개 저장소에 커밋하지 않는다.

## 근거와 한계

- [공식 하드웨어 안내](https://omarchy.org/manual/omarchy-on/)는 Deck을 커뮤니티 프로젝트로 소개한다. 연결된 [Deckarchy](https://github.com/aorumbayev/deckarchy)는 OLED에서만 시험한 실험적 커널 설치 도구라 이번 기본 경로에서 제외한다.
- [Jupiter 512GB 사용자 기록과 후속 로그](https://github.com/omacom/omarchy/issues/21748)에서 Omarchy 4.6.0-1은 독 없이 부팅되고 로그인 후 독 연결 시 외부 화면·USB·HDMI 오디오가 동작했다. 독을 꽂고 시작하면 모니터 없이도 멎었다. 부팅 이미지에서 splash 훅을 뺀 뒤 성공했다는 후속 보고가 있으나 원인 및 4.6.2 해결 여부는 미확인이다. 설치 대상의 용량은 별도로 확인해야 한다.
- [ArchWiki의 일반 Arch 테스트](https://wiki.archlinux.org/title/Steam_Deck)는 LCD Wi-Fi 10ec:c822, 터치 2808:1015, 컨트롤러 28de:1205, 커널 6.1 이후 LCD 내장 오디오를 지원한다고 기록한다. OLED용 DSP 조치나 절전 이슈를 LCD에 그대로 적용하지 않는다. Omarchy 절전 복귀는 미확인이다.

## 1. 충전 후 SteamOS에서 확인

- [ ] 전원 어댑터로 충전하고 SteamOS 정상 부팅 확인. Steam → 전원 → 데스크톱 모드. USB-C 직결만으로 Mac에 셸이 열리지는 않는다.
- [ ] 덱에서 저장소 루트의 preflight.sh를 다운로드 폴더에 복사한 뒤 Konsole에서 아래 실행. 기존 SSH가 열려 있고 호스트 키를 확인한 경우에만 Mac에서 두 번째 방식으로 대신 실행할 수 있다.

```bash
# 덱
bash "$HOME/Downloads/preflight.sh"
# Mac에서 기존 SSH 사용 시에만, 프로젝트 폴더에서 DECK_IP를 실제 주소로 교체
ssh -o StrictHostKeyChecking=yes -o BatchMode=yes deck@DECK_IP 'bash -s' < preflight.sh
```

- [ ] 일반 사용자로 실행한다. 파일 저장, 설정 변경, 네트워크 스캔은 하지 않는다. 종료값 0은 조회 완료, 1은 일부 실패, 2는 OS 아키텍처 또는 LCD 식별 실패다. sshd의 active와 enabled는 현재 실행과 자동 시작을 각각 나타낸다. 실제 로그인 가능 여부는 별도다. 공유 전 USB 장치명 등 검토.
- [ ] 기록할 항목은 Jupiter 여부 ___ / SteamOS·BIOS ___ / 내장 모델·바이트 수 ___ / 루트와 홈 ___ / 연결 USB ___ / SSH ___ . eMMC와 NVMe 모두 가능하다. 장치 이름이나 RM 값만으로 내장을 결정하지 않는다.
- [ ] 세이브와 Steam Cloud 동기화 상태, 비 Steam 게임, Steam userdata·compatdata, 문서·사진·설정·인증키를 확인한다. 별도 저장소에 백업하고 표본 파일을 다른 위치에 복원해 열어본다. 백업 위치 ___ / 복원 확인일 ___ . 암호·키 원문은 기록하지 않는다.

## 2. Mac에서 준비할 매체

**USB 기록도 기존 내용을 지운다. 매체마다 모델·용량·기존 데이터 백업 여부를 대조하고 해당 작업에 대한 사용자 명시 승인을 받은 뒤에만 기록한다.** 내부 디스크 설치와 복구는 각각 별도 승인이다.

- [ ] 전원, 유선 키보드, 간단한 USB 허브, 가능하면 각각 16GB 이상인 별도 USB 두 개를 준비한다. Mac의 diskutil list external physical로 하나씩 연결 전후를 비교한다. 다른 외장 저장장치는 분리한다.
- [ ] A 복구용. [Valve 설치·복구 안내](https://help.steampowered.com/en/faqs/view/65B4-2AA3-5F37-4227)에서 Steam Deck용 SteamOS 복구 이미지를 받는다. 승인 후 Mac의 balenaEtcher로 A에 기록하고 검증 완료를 확인한다.
- [ ] 덱 완전 종료 → A 연결 → 볼륨 올림을 누른 채 전원 한 번 → 소리가 나면 볼륨 놓기 → Boot Manager → EFI USB Device. 복구 화면까지만 확인하고 아무 복구 작업도 선택하지 않은 채 종료한다. A를 분리·보관한다.
- [ ] B 설치용. [공식 다운로드](https://omarchy.org/)에서 덱용 x86 ISO를 받는다. 조사 시점 [4.6.2](https://github.com/omacom/omarchy/releases/tag/v4.6.2). Mac에서 `shasum -a 256 ~/Downloads/omarchy-4.6.2-x86.iso` 결과를 같은 버전의 공식 SHA-256과 대조한다. 불일치 시 중단. B 승인 후 Etcher로 기록·검증한다.

## 3. 덱 라이브 시험과 설치 판단

- [ ] [현행 공식 설치 안내](https://omarchy.org/manual/getting-started/)에 따라 USB 부팅 시 Secure Boot가 켜져 있다면 설정을 기록하고 변경 필요성을 먼저 확인한다. TPM은 유지한다. 외부 화면과 다기능 독을 빼고 B와 키보드만 최소 허브에 연결한다. 볼륨 내림을 누른 채 전원을 눌러 USB 선택. 실패 시 위 Boot Manager 경로 사용.
- [ ] 환영 화면에서 **Space**로 라이브 데스크톱 진입. 해당 안내가 없으면 설치 화면을 진행하지 않는다. 내부 디스크를 마운트하거나 수정하지 않는다. 아래 표를 라이브와 설치 후 각각 기록한다. 기준은 이 프로젝트의 권장 시험 횟수다.

| 시험 | 통과 기준 | 라이브 | 설치 후 |
|---|---|---|---|
| 부팅 | 최소 구성으로 3회 성공. 독 연결 부팅과 로그인 후 연결을 구분 | □ | □ |
| 화면 | hyprctl monitors로 내장 출력 식별, 1280×800 가로 방향, 분리 후 복귀 | □ | □ |
| 터치 | hyprctl devices로 확인, 네 모서리·중앙·드래그가 실제 위치와 일치 | □ | □ |
| 입력 | 양쪽 패드, 클릭, 스크롤, 버튼, 양 스틱을 포인터와 게임패드 모드에서 구분 기록 | □ | □ |
| Wi-Fi | 실제 AP 접속·이름 해석·재접속, 필요 시 Mac SSH 세션 확인 | □ | □ |
| 오디오 | wpctl status 확인, 낮은 음량으로 좌우 스피커·이어폰 전환 및 복귀 | □ | □ |
| 절전 | 메뉴로 절전 후 전원으로 3회 복귀, 화면·잠금·터치·패드·무선·소리 재시험 | □ | □ |
| 디스크 암호 | 유선 키보드로 완전 종료 후 잠금 해제 3회 | 해당 없음 | □ |

화면이 세로라면 [Hyprland 설정](https://wiki.hypr.land/configuring/core/config-options/)에서 실제 내장 출력의 회전과 터치스크린 output·transform을 따로 확인한다. 이미 자동 보정된 축은 그대로 둔다. 부팅 암호 화면은 Hyprland 시작 전이라 별도 확인한다. 기본 lizard 모드는 패드를 마우스로, 일부 버튼을 키로 쓴다. ≡ 길게 눌러 모드 전환을 시험한다. 자이로와 전체 버튼 매핑은 별도 과제다.

- [ ] **중단 기준**은 복구 USB 부팅 실패, 백업 미검증, 대상 불명, 필수 기능 실패 또는 암호 입력 수단 부재다. Bluetooth 키보드는 초기 디스크 암호 입력에 사용할 수 없다. 내장 가상 키보드도 기대하지 않는다. 라이브 성공만으로 암호 해제는 검증되지 않는다.
- [ ] 승인 기록에 내장 모델·용량 ___ / 백업 복원 확인 ___ / 전체 삭제와 Omarchy 단독 설치 명시 승인 ___ 을 남긴다. 승인 전 삭제·포맷·파티션 변경·설치 금지.
- [ ] 승인 후에만 microSD와 백업·복구 매체를 분리하고 B로 다시 부팅한다. 일반 설치에서 키보드 배열 확인 → 암호 안전 보관 → Full disk → 내장 모델과 용량 재대조 → 최종 확인. 대상이 다르거나 불명확하면 취소한다. 완료 안내에 따라 B를 빼고 유선 키보드로 첫 부팅 후 표를 반복한다.

## 4. SteamOS 복귀

- [ ] 부팅 실패 시 먼저 독을 빼고 유선 키보드만 연결해 재시도한다. 복귀가 필요하면 Omarchy에서 새로 생긴 파일까지 외부 백업·복원 확인한다. 접근 불가로 백업이 안 되면 중단한다.
- [ ] A로 복구 화면 진입. [Valve 복구 안내](https://help.steampowered.com/en/faqs/view/1b71-edf2-eb6d-2bb3)에 따라 타 OS에서 돌아갈 때는 Re-image Device가 전체 초기화 경로다. Repair SteamOS는 기존 SteamOS 데이터 보존을 시도하는 기능이다. 이전 버전 롤백은 지워진 SteamOS를 복원하지 못한다.
- [ ] 내장 대상과 백업 확인 후 **SteamOS 재이미징 별도 승인**을 받아야 Re-image Device를 실행한다. 완료 후 USB 분리, 초기 설정·업데이트, 계정·세이브·무선·소리·입력·절전을 확인하고 개인 파일을 복원한다.
