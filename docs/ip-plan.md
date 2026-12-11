# IP 및 VM 설계

## 네트워크

기존 통신사 공유기와 192.168.35.0/24 대역을 유지합니다. DHCP 범위는 .2~.253이며 변경하지 않습니다. 공유기의 고정 IP 할당 기능으로 각 호스트 및 VM의 MAC 주소에 IP를 예약합니다. VIP .254는 DHCP 범위 밖이며 Keepalived에서 관리합니다. 실제 예약 동작과 .254의 사용 가능 여부는 구축 전 검증합니다. 추가 공유기 및 가상 라우터는 사용하지 않습니다.

| 항목 | 설계값 |
|---|---|
| 네트워크 | 192.168.35.0/24 |
| 게이트웨이 | 192.168.35.1 |
| DHCP 범위 | .2~.253 (유지) |
| Proxmox 관리 | .10 (예약) |
| Windows 호스트 | .246 (현재 DHCP 주소 예약) |
| 서비스 VIP | .254 (사용 가능 여부 확인 후 적용) |
| DNS | .81, .82 |
| 내부 존 | homelab.home.arpa |

첫날 확인 절차는 [네트워크 준비](setup/network.md)를 참고합니다. 두 물리 호스트의 VM은 브리지 또는 외부 가상 스위치를 통해 같은 L2 네트워크에 연결합니다.

## VM 배치

모든 VM은 Rocky Linux 9 Minimal 기준입니다. IP 앞부분은 192.168.35입니다.

| 호스트 | VM | IP 끝자리 | vCPU | RAM(GB) | 디스크(GB) | 역할 |
|---|---|---:|---:|---:|---:|---|
| MiniPC | lb-01 | 21 | 1 | 1 | 20 | HAProxy / Keepalived |
| MiniPC | web-01 | 31 | 2 | 2 | 30 | Nginx / Flask |
| MiniPC | db-01 | 41 | 2 | 4 | 40 | MySQL Primary |
| MiniPC | mon-01 | 51 | 2 | 4 | 50 | Prometheus / Grafana / Alertmanager / rsyslog |
| MiniPC | dns-01 | 81 | 1 | 1 | 10 | BIND Primary |
| Desktop | lb-02 | 22 | 1 | 1 | 20 | HAProxy / Keepalived |
| Desktop | web-02 | 32 | 2 | 2 | 30 | Nginx / Flask |
| Desktop | db-02 | 42 | 2 | 4 | 40 | MySQL Replica |
| Desktop | mon-02 | 52 | 1 | 2 | 20 | Uptime Kuma |
| Desktop | dns-02 | 82 | 1 | 1 | 10 | BIND Secondary |

미니PC: VM RAM 12GB, 디스크 150GB / 데스크탑: VM RAM 10GB, 디스크 120GB. 호스트 OS, 백업 및 스냅샷 공간은 별도로 확보합니다. CPU 모델 및 데스크탑 가용 SSD 확인 후 조정합니다.

## 공통 설정

관리용 일반 계정과 sudo, SSH 키, chrony, SELinux enforcing, firewalld를 사용합니다. DNS 두 주소 모두 내부 존과 외부 조회를 제공하도록 설정합니다. 재귀 질의는 지정한 실습 VM과 관리 클라이언트에만 허용합니다. 가정용 기기와 같은 LAN을 공유하므로 네트워크 격리를 전제로 하지 않습니다. DB 3306은 웹/LB 및 복제에 필요한 주소만 허용하고, VIP 3306은 웹 VM만 접근하도록 제한합니다. 관리 포트는 관리 클라이언트에 한정하며 인터넷 포트 포워딩을 사용하지 않습니다.
