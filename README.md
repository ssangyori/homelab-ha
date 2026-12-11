# Homelab HA — 온프레미스 인프라 구축 및 운영

## 프로젝트 개요

3년간 LG서비스·IDC·PG 관제 업무를 수행하며 다양한 장애 사례를 경험했습니다. 관제 업무에서 접했던 장애를 직접 재현하고 서버 구축부터 원인 분석, 복구까지 경험하기 위해 개인 실습 환경을 구성합니다.

두 대의 물리 장비에 Linux 서버를 배치하여 웹 서비스 이중화, MySQL 복제, DNS 이중화, 모니터링 및 백업을 구축합니다. 장애 발생 시 서비스 영향과 복구 시간을 측정하고, 반복 설정은 Ansible로 자동화합니다.

## 구축 환경

| 항목 | 내용 |
|---|---|
| 집중 구축 및 포트폴리오 | 2026.12.12 ~ 2027.01.22 (6주) |
| 학습 시간 | 하루 8시간, 주 56시간 (계획) |
| 상태 | 설계 단계 |
| 미니PC | Proxmox VE / RAM 32GB / SSD 512GB |
| 데스크탑 | Windows 기반 가상화 / RAM 32GB |
| OS | Rocky Linux 9 |
| 실습망 | 192.168.35.0/24 (기존 공유기, DHCP 예약) |

기존 공유기를 유지하고 서버별 MAC 주소에 IP를 예약합니다. VIP는 DHCP 범위 밖의 .254를 사용하되, 첫날 예약 동작과 주소 사용 여부를 검증합니다. 추가 공유기 및 가상 라우터는 기본 범위에서 제외합니다.

## 기본 구성 (v2)

![기본 구성도](diagrams/v2-architecture.png)

- HAProxy 두 대가 웹 서버 두 대의 상태를 확인하고 요청을 분산합니다. Keepalived는 LB 상태에 따라 서비스 VIP를 이동합니다.
- MySQL GTID 비동기 복제를 구성하고, 장애 시 기존 Primary를 격리한 뒤 Replica를 수동 승격합니다. 웹앱은 내부 DB 접속 지점(VIP:3306)을 사용합니다.
- BIND Primary/Secondary에 내부 존을 구성하고 클라이언트에 두 DNS 주소를 등록합니다.
- Prometheus, Grafana, Alertmanager로 상태를 수집하고 데스크탑의 Uptime Kuma로 서비스와 중앙 감시 서버를 별도로 확인합니다.
- DB 및 설정 백업을 로컬과 S3에 보관하고 별도 환경에서 복원합니다.

## 문서

- [IP 및 VM 설계](docs/ip-plan.md)
- [6주 집중 구축 계획](docs/project-plan.md)
- [운영 및 복구 절차](docs/operations.md)
- [장애 테스트 계획](docs/failure-test-plan.md)
- [확장 계획](docs/extension-plan.md)

## 진행 상황

- [ ] 가상화 및 네트워크 구성
- [ ] Linux 공통 설정 및 Ansible
- [ ] 웹·LB·DB·DNS 구축
- [ ] 모니터링 및 백업
- [ ] 장애 테스트 및 복구 검증
- [ ] 포트폴리오 및 면접 준비

## 저장소 구성

`ansible/`: 서버 설정 자동화 / `app/`: 웹앱 / `monitoring/`: 감시 설정 / `scripts/`: 운영 스크립트 / `docs/`: 설계·구축·장애 기록 / `diagrams/`: 구성도 및 원본 / `k8s/`, `terraform/`, `jenkins/`: 선택 확장.

현재 실측 결과 및 구현 파일은 없습니다. 데스크탑 상시 가동과 실습망 연결이 이중화의 전제이며, 공유기·전원 장애는 별도 범위로 기록합니다.
