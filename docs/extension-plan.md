# 선택 확장 계획 (v3)

![확장 구성도](../diagrams/v3-architecture.png)

## 1. 구축 목적

v2 인프라를 유지하면서 Docker 및 Kubernetes 기반의 서비스 운영 환경을 별도로 구성한다. 컨테이너 배포, 서비스 관리, 장애 복구 및 배포 자동화를 실습한다.

## 2. VM 구성

| VM | IP | vCPU | RAM | 디스크 | 호스트 |
|---|---|---:|---:|---:|---|
| k3s-server | 192.168.35.61 | 2 | 4GB | 40GB | MiniPC |
| k3s-agent-01 | 192.168.35.62 | 2 | 2GB | 40GB | MiniPC |
| k3s-agent-02 | 192.168.35.63 | 2 | 2GB | 40GB | Desktop |

- OS: Rocky Linux 9 Minimal
- 네트워크: 192.168.35.0/24
- 게이트웨이: 192.168.35.1
- DNS: 192.168.35.81 / 192.168.35.82
- IP 할당: MAC 기반 DHCP 예약

## 3. 구축 범위

### Docker

- 기존 웹 애플리케이션 컨테이너 전환
- Dockerfile 작성
- 이미지 빌드 및 컨테이너 실행
- Docker Compose 구성
- 컨테이너 네트워크 및 볼륨 관리

### Kubernetes (k3s)

- Server 1대, Agent 2대 구성
- Deployment, Service, Ingress
- ConfigMap, Secret
- PV/PVC 구성
- 롤링 업데이트 및 롤백
- Pod 장애 및 재생성 검증

### 배포 자동화

- Git 기반 배포 환경 구성
- Argo CD 연동
- Jenkins는 선택적으로 진행

### AWS 및 Terraform

- VPC, Subnet, Route Table, IGW
- EC2 및 Security Group
- IAM 권한 관리
- Terraform 기반 인프라 구축
- 온프레미스 백업 데이터 복원 실습

### 로그 관리

- Loki 및 Grafana 연동 (선택)

## 4. 장비 자원 배분

| 항목 | MiniPC | Desktop |
|---|---:|---:|
| v2 VM RAM | 12GB | 10GB |
| v3 추가 RAM | 6GB | 2GB |
| 전체 VM RAM | 18GB | 12GB |
| 전체 VM 디스크 | 230GB | 160GB |
| 물리 RAM | 32GB | 32GB |

호스트 OS 사용량과 실제 SSD 여유 공간을 확인한 후 동시 가동 여부를 결정한다.

## 5. 설계 기준

- 기존 v2 인프라 유지
- Kubernetes Control Plane 이중화는 구축 범위에서 제외
- 워크로드 배포 및 장애 복구 중심으로 실습
- AWS 리소스 생성 전 비용 확인
- 기존 DHCP 예약 및 MAC 주소 관리 방식 유지

## 6. 진행 일정

- v2 구축 완료 목표: 2027년 1월 22일
- v3 실습 시작: 2027년 1월 23일 이후
- 취업 지원 및 면접 준비와 병행

v3는 6주 필수 구축 범위에 포함하지 않는다.