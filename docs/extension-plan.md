# 선택 확장 계획 (v3)

![확장 구성도](../diagrams/v3-architecture.png)

v2는 유지하고 별도 실습으로 Docker 전환과 k3s를 진행합니다. k3s는 server 1대와 agent 2대로 구성하며 control plane HA를 목표로 하지 않습니다. 미니PC에 server 및 agent-01, 데스크탑에 agent-02를 배치합니다. 물리 장비 두 대만으로 어느 한 호스트의 장애에도 etcd 과반수를 유지하는 구성을 보장할 수 없습니다.

| VM | IP | RAM | 호스트 |
|---|---|---:|---|
| k3s-server | 192.168.35.61 | 4GB | MiniPC |
| k3s-agent-01 | 192.168.35.62 | 2GB | MiniPC |
| k3s-agent-02 | 192.168.35.63 | 2GB | Desktop |

Deployment, Service, Ingress, ConfigMap, Secret, PV/PVC, 롤링 업데이트 및 Pod 재생성을 검증합니다. Git 기반 배포 및 Argo CD는 후속 실습으로 진행합니다. Terraform/AWS EC2·VPC·IAM 복구 실습은 별도 비용 확인 후 수행하며 Jenkins와 Loki는 선택 사항입니다. v2와 동시 가동 전 RAM·SSD 여유를 확인합니다. 6주 필수 구축 범위에 포함하지 않습니다. 2027년 1월 23일 이후 취업 지원 및 면접 준비를 우선하며 여유 시간에 진행합니다.

확장 VM도 동일한 DHCP 예약 및 MAC 관리 절차를 적용합니다.
