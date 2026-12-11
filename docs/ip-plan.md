Homelab HA — IP 및 VM 설계표

1. 네트워크 설정
- 대역: 192.168.35.0/24 (255.255.255.0)
- 게이트웨이: 192.168.35.1
- 내부 DNS: 192.168.35.81 (dns-01), 192.168.35.82 (dns-02)
- 내부 도메인: homelab.home.arpa
- 공유기 DHCP 범위: 192.168.35.2~253 (변경 불가)
- IP 할당: 공유기 MAC 기반 DHCP 예약 우선. OS 고정 IP가 필요한 경우에도 해당 주소를 예약하고 충돌 여부 확인.
- VIP: 192.168.35.254 (DHCP 범위 밖, 사용 여부 검증 후 적용)
- VM별 고유 MAC 주소 사용. 예약 기능 및 최대 등록 개수 검증 필요.
- 별도 공유기 및 가상 라우터는 구축하지 않음.

2. 번호 규칙
.1       공유기
.10      미니PC
.21~.29  로드밸런서
.31~.39  웹 서버
.41~.49  DB
.51~.59  모니터링
.61~.69  k3s (선택 확장)
.71~.79  CI (선택 확장)
.81~.89  내부 DNS
.246     데스크탑
.254     서비스 VIP

3. 물리 장비
| 이름 | IP | 사양 | 역할 |
|---|---|---|---|
| minipc | 192.168.35.10 | RAM 32GB / SSD 512GB | Proxmox VE, 주 서버, 24시간 가동 |
| desktop | 192.168.35.246 | RAM 32GB | Windows, 보조 서버 및 작업용 PC, VM 브리지 모드 |

Proxmox 관리 화면: https://192.168.35.10:8006 (설치 후)
데스크탑이 꺼져 있으면 보조 VM을 이용한 장애 전환은 불가능하다.

4. VM 구성 (v2, 필수)
| 호스트 | VM | IP | vCPU | RAM | 디스크 | 구성 요소 |
|---|---|---|---|---|---|---|
| minipc | lb-01 | 192.168.35.21 | 1 | 1GB | 20GB | HAProxy, Keepalived (우선 MASTER) |
| minipc | web-01 | 192.168.35.31 | 2 | 2GB | 30GB | Nginx, 웹앱 (네이티브 설치 후 Docker 실습) |
| minipc | db-01 | 192.168.35.41 | 2 | 4GB | 40GB | MySQL Primary, S3 백업 스크립트 |
| minipc | mon-01 | 192.168.35.51 | 2 | 4GB | 50GB | Prometheus, Grafana, Alertmanager, rsyslog |
| minipc | dns-01 | 192.168.35.81 | 1 | 1GB | 10GB | BIND Primary |
| desktop | lb-02 | 192.168.35.22 | 1 | 1GB | 20GB | HAProxy, Keepalived (우선 BACKUP) |
| desktop | web-02 | 192.168.35.32 | 2 | 2GB | 30GB | Nginx, 웹앱 (네이티브 설치 후 Docker 실습) |
| desktop | db-02 | 192.168.35.42 | 2 | 4GB | 40GB | MySQL Replica |
| desktop | mon-02 | 192.168.35.52 | 1 | 2GB | 20GB | Uptime Kuma, 독립 서비스 감시 |
| desktop | dns-02 | 192.168.35.82 | 1 | 1GB | 10GB | BIND Secondary |
| - | VIP | 192.168.35.254 | - | - | - | Keepalived 관리 주소 |

- 미니PC: vCPU 8 / RAM 12GB / 디스크 150GB (+ Proxmox 메모리 약 2GB 예상)
- 데스크탑: vCPU 7 / RAM 10GB / 디스크 120GB (Windows 사용분 별도)
- Prometheus 보관 기간: 30일 목표 (실제 디스크 사용량에 따라 조정)
- 장애 알림: Telegram
- DB: GTID 기반 비동기 복제. Primary 장애 시 기존 Primary 격리, Replica 수동 승격 및 양쪽 HAProxy DB 백엔드 변경.
- DNS: Zone Transfer 및 NOTIFY, TSIG 인증 구성. 두 DNS에서 내부 및 외부 도메인 조회가 가능하도록 설정.
- 모니터링: mon-02에서 VIP와 mon-01 감시. 전체 모니터링 HA를 의미하지 않음.
- 백업: 로컬 및 AWS S3 저장 후 별도 환경에서 복원 검증.

5. VM 구성 (v3, 선택 확장)
기본 v2 완료 후 별도 Kubernetes 실습 환경으로 구성한다. 기존 웹 서버를 대체하지 않는다.
| 호스트 | VM | IP | vCPU | RAM | 디스크 | 역할 |
|---|---|---|---|---|---|---|
| minipc | k3s-1 | 192.168.35.61 | 2 | 4GB | 40GB | Control Plane (단일 서버) |
| minipc | k3s-2 | 192.168.35.62 | 2 | 4GB | 40GB | Worker |
| desktop | k3s-3 | 192.168.35.63 | 2 | 4GB | 40GB | Worker |
| desktop | ci-01 | 192.168.35.71 | 2 | 4GB | 40GB | Jenkins (선택, 필요 시 가동) |

- v2와 동시 가동 시 미니PC: RAM 20GB / 디스크 230GB (Proxmox 사용분 별도)
- 데스크탑: RAM 18GB / 디스크 200GB (Windows 사용분 별도, CI 포함)
- 실제 CPU 및 저장 공간 여유 확인 후 가동한다.
- 물리 장비 2대로 어느 한 장비 장애에도 유지되는 etcd HA를 보장할 수 없으므로 Kubernetes 기본 및 워크로드 장애 실습에 집중한다.

6. 공통 설정
- OS: Rocky Linux 9 Minimal
- 계정: 관리용 일반 계정 + sudo, SSH 키 인증 확인 후 root SSH 로그인 및 비밀번호 인증 제한
- 게이트웨이: 192.168.35.1
- DNS: 1차 192.168.35.81 / 2차 192.168.35.82
- DNS 구축 전에는 기존 DHCP 제공 DNS 사용. DNS 서버 자체의 초기 조회 설정은 순환 의존성이 없도록 구성.
- 호스트명: VM 이름과 동일 (예: hostnamectl set-hostname lb-01)
- 시간 동기화: chrony
- 보안: SELinux enforcing, firewalld, 필요한 서비스 포트만 허용
- 동일 가정망을 사용하므로 휴대폰 등 일반 기기와 완전히 격리되지는 않는다.

7. 일정 및 검증 상태
- 집중 구축: 2026.12.12 ~ 2027.01.22 (6주, 하루 8시간, 총 336시간)
- 취업 목표일: 2027.03.12
- 본 문서는 구축 전 설계안이며 DHCP 예약 동작, VIP 주소 사용 여부, 실제 자원 사용량 및 장애 전환 결과는 구축 후 검증한다.