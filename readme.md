# 🏗️ AWS + DevSecOps Full Jenkins
---

## 📖 หัวข้อการเรียนรู้

### 1. ทำความรู้จัก Infrastructure และองค์ประกอบหลัก
- 💻 **Compute** – เครื่องเซิร์ฟเวอร์หรือ VM ที่ใช้ประมวลผล  


> 🔎 เราจะใช้ **Amazon Web Services (AWS)** เป็นหลัก และมีภาพ Diagram ประกอบทั้งหมดอยู่ในโฟลเดอร์ `images/`

### 🗺️ Infrastructure Diagram
![Infrastructure Diagram](images/infra_diagram.png)

### 🔄 CI/CD Pipeline Diagram
![Pipeline Diagram](images/pipeline_diagram.png)


### 2. ติดตั้ง Software
VPN
```
sudo tee /etc/apt/sources.list.d/mongodb-org.list << EOF
deb [ signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse
EOF

sudo tee /etc/apt/sources.list.d/openvpn.list << EOF
deb [ signed-by=/usr/share/keyrings/openvpn-repo.gpg ] https://build.openvpn.net/debian/openvpn/stable noble main
EOF

sudo tee /etc/apt/sources.list.d/pritunl.list << EOF
deb [ signed-by=/usr/share/keyrings/pritunl.gpg ] https://repo.pritunl.com/stable/apt noble main
EOF

sudo apt --assume-yes install gnupg
curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc | sudo gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg --dearmor --yes

curl -fsSL https://swupdate.openvpn.net/repos/repo-public.gpg | sudo gpg -o /usr/share/keyrings/openvpn-repo.gpg --dearmor --yes

curl -fsSL https://raw.githubusercontent.com/pritunl/pgp/master/pritunl_repo_pub.asc | sudo gpg -o /usr/share/keyrings/pritunl.gpg --dearmor --yes

sudo apt update
sudo apt --assume-yes install pritunl openvpn mongodb-org wireguard wireguard-tools

sudo ufw disable
sudo systemctl start pritunl mongod
sudo systemctl enable pritunl mongod

```

Jenkins (CI/CD Server)

```
sudo apt update
sudo apt install fontconfig openjdk-21-jre
java -version

sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update
sudo apt-get install -y jenkins maven
sudo apt update

sudo systemctl enable jenkins
sudo systemctl start jenkins

# Plugin & Tools เสริม

# install docker
sudo apt update
sudo apt install docker.io
sudo usermod -aG docker ${USER}
sudo chmod 777 /var/run/docker.sock

# install maven
sudo apt install maven
mvn -v

# install trivy (Security Scan)
sudo apt-get install wget apt-transport-https gnupg lsb-release
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy

```


install docker, docker compose
```

sudo apt-get update
sudo apt-get install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update

sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

🚀 ArgoCD (GitOps Deployment)
```
kubectl create namespace argocd

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Get Admin Password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo

# Forward Port เพื่อเข้า UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Namespace สำหรับ Application
kubectl create namespace application

```

📊 SonarQube (Code Quality – Docker Compose)
```
cd day-1/tool/sonaqube
docker network create sonarqube
sudo nano /etc/sysctl.conf
vm.max_map_count=262144
sudo sysctl -p
docker compose up -d
```

downloads
```
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/sonaqube/docker-compose.yml -o docker-compose.yml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/observability/docker-compose.yml -o docker-compose.yml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/observability/tempo.yaml -o tempo.yaml
curl https://gitlab.com/wenwen6046/devops-bootcamp/-/raw/main/day-1/tool/authentik/docker-compose.yml -o docker-compose.yml
```

install Vault On Kubernetes
```
helm upgrade --install --wait vault-operator oci://ghcr.io/bank-vaults/helm-charts/vault-operator
kubectl kustomize https://github.com/bank-vaults/vault-operator/deploy/rbac | kubectl apply -f -
kubectl apply -f https://raw.githubusercontent.com/bank-vaults/vault-operator/v1.21.0/deploy/examples/cr-raft.yaml
kubectl get pods
```

```
kubectl port-forward vault-0 8200 &

export VAULT_ADDR=https://127.0.0.1:8200

kubectl get secret vault-tls -o jsonpath="{.data.ca\.crt}" | base64 --decode > $PWD/vault-ca.crt

export VAULT_CACERT=$PWD/vault-ca.crt

vault status

export VAULT_TOKEN=$(kubectl get secrets vault-unseal-keys -o jsonpath={.data.vault-root} | base64 --decode)

##
สำหรับ microk8s

microk8s kubectl port-forward vault-0 8200:8200 &

export VAULT_ADDR=https://0.0.0.0:8200

microk8s kubectl get secret vault-tls -o jsonpath="{.data.ca\.crt}" | base64 --decode > $PWD/vault-ca.crt

export VAULT_CACERT=$PWD/vault-ca.crt

export VAULT_TOKEN=$(microk8s kubectl get secrets vault-unseal-keys -o jsonpath={.data.vault-root} | base64 --decode)

echo $VAULT_TOKEN


```

Deploy Webhook Vault
```
kubectl create namespace vault-infra
kubectl label namespace vault-infra name=vault-infra

helm upgrade --install --wait vault-secrets-webhook oci://ghcr.io/bank-vaults/helm-charts/vault-secrets-webhook --namespace vault-infra

kubectl get pods --namespace vault-infra

```

Install Prometheus and Grafana on eks
```
kubectl create namespace monitoring
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install prometheus-operator prometheus-community/kube-prometheus-stack -n monitoring
```
base64 to string
```
echo VEEtN243eU...... | base64 --decode
```

username password สำหรับ grafana
```
user : admin
pass : prom-operator
```

อ้างอิง https://prometheus-community.github.io/helm-charts/

install grafana loki for logging view
```
helm repo add grafana https://grafana.github.io/helm-charts
helm install loki grafana/loki-stack -n monitoring
```
อ้างอิง https://grafana.com/docs/loki/latest/setup/install/helm/install-monolithic/

Host สำหรับใช้เชื่อมต่อ
```
http://loki.monitoring.svc.cluster.local:3100
```

```
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
```

```
helm install nginx-ingress-public ingress-nginx/ingress-nginx \
  --namespace kube-system \
  --set controller.service.type=LoadBalancer \
  --set controller.ingressClass=nginx \
  --set controller.metrics.serviceMonitor.enabled=true \
  --set controller.metrics.serviceMonitor.additionalLabels.release="prometheus-operator" \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-type"="external"

```
Create secret (AWS ECR)
```
kubectl create secret docker-registry ecr-registry-key \
  --docker-server=https://<account-id>.dkr.ecr.<region>.amazonaws.com \
  --docker-username=AWS \
  --docker-password="$(aws ecr get-login-password --region <region>)" \
  --docker-email=<your-email> -n application
```

---

## 🗺️ ขั้นตอนการ Deploy ทั้งระบบ (End-to-End)

```
[Developer] → GitLab (private) → Jenkins (CI/CD) → ECR (Image) → ArgoCD → EKS
                                                                              ↑
[Route53] → VPN / Internal Tools (svc.domain.com)                            |
[Route53] → nonprd.domain.com → Ingress-NGINX (EKS nonprd)                   |
[Route53] → *.domain.com → Kong API Gateway → EKS                            |
```

---

## 📐 Step 1: สร้าง Infrastructure ด้วย Terraform

> โครงสร้าง VPC: `internal (10.20.0.0/16)` ↔ VPC Peering ↔ `nonprd (10.30.0.0/16)`

### 1.1 สร้าง Network (Internal VPC)
```bash
cd infra/network/internal
terraform init
terraform plan
terraform apply
```

### 1.2 สร้าง Network (NonPrd VPC)
```bash
cd infra/network/nonprd
terraform init
terraform plan
terraform apply
```

### 1.3 สร้าง VPC Peering (Internal ↔ NonPrd)
```bash
cd infra/network/peering
terraform init
terraform plan
terraform apply
```

### 1.4 สร้าง Servers (Internal VPC)
```bash
# VPN Server (Pritunl) — Public IP, port 1194/UDP, 80, 443
cd infra/server/internal/vpn
terraform init && terraform apply

# Jenkins CI/CD Server — port 8080, 80, 443
cd infra/server/internal/jenkins
terraform init && terraform apply

# Tool Server (SonarQube, Monitoring) — port 80, 443, 3000, 4318
cd infra/server/internal/tool
terraform init && terraform apply

# Kong API Gateway Server — port 80, 443 (admin: 8001-8002 internal only)
cd infra/server/internal/gateway
terraform init && terraform apply
```

### 1.5 สร้าง EKS Cluster (NonPrd)
```bash
cd infra/server/nonprd/eks-nonprd
terraform init
terraform plan
terraform apply
```

### 1.6 สร้าง Bastion / Shell Server (NonPrd)
```bash
cd infra/server/nonprd/shell
terraform init && terraform apply
```

---

## 🔧 Step 2: ติดตั้ง Software บน Servers

### 2.1 VPN (Pritunl) — บน VPN Server
ดูขั้นตอนติดตั้งที่ **หัวข้อ 2 → VPN** ด้านบน

### 2.2 Jenkins + Docker + Trivy — บน Jenkins Server
ดูขั้นตอนติดตั้งที่ **หัวข้อ 2 → Jenkins** ด้านบน

เพิ่มเติม: ติดตั้ง AWS CLI
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

ติดตั้ง kubectl
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client
```

### 2.3 SonarQube + Monitoring (Grafana/Loki/Tempo) — บน Tool Server
```bash
# SonarQube
cd tool/sonaqube
docker network create sonarqube
sudo sysctl -w vm.max_map_count=262144
docker compose up -d

# Observability Stack (Grafana + Loki + Tempo + Prometheus)
cd tool/observability
docker compose up -d
```

### 2.4 Kong API Gateway — บน Gateway Server
ดูขั้นตอนติดตั้งที่ `tool/api-gateway/Readme.md`

### 2.5 GitLab (Self-hosted) — บน Tool Server หรือ Server แยก
```bash
docker run --detach \
  --hostname gitlab.svc.domain.com \
  --publish 443:443 --publish 80:80 --publish 2222:22 \
  --name gitlab \
  --restart always \
  --volume /srv/gitlab/config:/etc/gitlab \
  --volume /srv/gitlab/logs:/var/log/gitlab \
  --volume /srv/gitlab/data:/var/opt/gitlab \
  gitlab/gitlab-ee:latest
```

---

## 🌐 Step 3: ตั้งค่า Route53

> Pattern ของ domain:
> - `svc.domain.com` → Internal tools (VPN server public IP)
> - `nonprd.domain.com` → EKS NonPrd (Load Balancer)
> - `prd.domain.com` → EKS Prd (Load Balancer)
> - `*.domain.com` → Kong API Gateway (public)

### 3.1 Hosted Zone
```
สร้าง Hosted Zone ใน Route53: domain.com
```

### 3.2 A / CNAME Records สำหรับ Internal Tools (ชี้ไป VPN Server Public IP)
```
argocd.nonprd.svc.domain.com   → A → <VPN/Tool Server Public IP>
sonar.svc.domain.com           → A → <Tool Server Public IP>
grafana.svc.domain.com         → A → <Tool Server Public IP>
gitlab.svc.domain.com          → A → <Tool Server Public IP>
jenkins.svc.domain.com         → A → <Jenkins Server Public IP>
vault.svc.domain.com           → A → <Tool Server Public IP>
tracing.svc.domain.com         → A → <Tool Server Public IP>
```

### 3.3 CNAME Records สำหรับ EKS (ชี้ไป NLB ของ Ingress-NGINX)
```bash
# หลังจาก deploy ingress-nginx แล้ว ดึง External DNS ของ NLB
kubectl get svc -n kube-system nginx-ingress-public-ingress-nginx-controller

# สร้าง record ใน Route53
*.nonprd.domain.com   → CNAME → <NLB DNS ของ EKS nonprd>
```

### 3.4 CNAME Records สำหรับ Kong API Gateway
```
*.domain.com   → A → <Kong Gateway Server Public IP>
```

---

## 🦊 Step 4: นำ Code ขึ้น GitLab และเขียน Pipeline

### 4.1 Push Code ขึ้น GitLab (Private Repo)
```bash
git remote add origin https://gitlab.svc.domain.com/<group>/<repo>.git
git push -u origin develop
```

### 4.2 ตั้งค่า Jenkins Shared Library
ใน Jenkins → Manage Jenkins → Configure System → Global Pipeline Libraries
```
Name:     jenkinslib
URL:      https://gitlab.svc.domain.com/<group>/jenkins-shared-library.git
Branch:   main
```

### 4.3 สร้าง Jenkins Credentials ที่จำเป็น

| Credential ID | Type | ค่า |
|---|---|---|
| `AWS_CREDENTIALS_ID` | AWS Credentials | Access Key / Secret Key |
| `AWS_REGION` | Secret Text | `ap-southeast-7` |
| `AWS_ACCOUNT_ID` | Secret Text | `<aws-account-id>` |
| `SONAR_TOKEN` | Secret Text | Token จาก SonarQube |

### 4.4 ตั้งค่า Jenkins Global Environment Variables
ใน Jenkins → Manage Jenkins → Configure System → Global properties → Environment variables
```
SONAR_HOST_URL  = https://sonar.svc.domain.com
NAME_REGISTRY   = <account-id>.dkr.ecr.<region>.amazonaws.com/<project>
DOMAIN_NONPRD   = https://api.nonprd.domain.com/openapi.json
```

### 4.5 สร้าง ECR Repository ใน AWS
```bash
aws ecr create-repository --repository-name <project>/api-service --region <region>
aws ecr create-repository --repository-name <project>/user-service --region <region>
aws ecr create-repository --repository-name <project>/report-service --region <region>
aws ecr create-repository --repository-name <project>/console-web --region <region>
```

### 4.6 สร้าง Jenkins Pipeline Job
```
Jenkins → New Item → Pipeline
Pipeline Definition: Pipeline script from SCM
SCM: Git → URL: https://gitlab.svc.domain.com/<group>/<repo>.git
Credentials: gitlab-credentials
Script Path: application/<service>/Jenkinsfile
```

---

## 🚀 Step 5: Deploy ขึ้น EKS ด้วย ArgoCD

### 5.1 Connect kubectl กับ EKS
```bash
aws eks update-kubeconfig --region <region> --name eks-nonprd
kubectl get nodes
```

### 5.2 ติดตั้ง ArgoCD บน EKS
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# ดึง Admin Password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

### 5.3 Apply Ingress สำหรับ Tools
```bash
# ArgoCD
kubectl apply -f ingrees/nonprd/argocd/ingress.yml

# Monitoring
kubectl apply -f ingrees/nonprd/monitor/prometheus.yml
kubectl apply -f ingrees/nonprd/monitor/loki.yml

# Vault
kubectl apply -f ingrees/nonprd/vault/ingress.yml
```

### 5.4 สร้าง ECR Pull Secret บน EKS
```bash
kubectl create namespace application

kubectl create secret docker-registry aws-registry \
  --docker-server=<account-id>.dkr.ecr.<region>.amazonaws.com \
  --docker-username=AWS \
  --docker-password="$(aws ecr get-login-password --region <region>)" \
  -n application
```

> ⚠️ ECR Token หมดอายุทุก **12 ชั่วโมง** — ต้อง auto-refresh ด้วย CronJob (ดู Step 5.4.1)

#### 5.4.1 Deploy ECR Token Refresher (Auto-refresh ทุก 6 ชั่วโมง)

Helm chart อยู่ที่ `helm-application/ecr-token-refresher/`

```
ecr-token-refresher/
├── Chart.yaml
├── templates/
│   ├── serviceaccount.yaml   — ServiceAccount สำหรับ CronJob
│   ├── rbac.yaml             — Role + RoleBinding (สิทธิ์จัดการ Secret)
│   └── cronjob.yaml          — CronJob รัน aws ecr get-login-password ทุก 6 ชั่วโมง
└── values/
    └── dev.yaml              — region, accountId, namespace, secretName
```

แก้ไข `values/dev.yaml` ก่อน deploy:
```yaml
namespace: application
secretName: aws-registry
schedule: "0 */6 * * *"

aws:
  region: <region>
  accountId: "<account-id>"
```

Deploy:
```bash
helm install ecr-token-refresher helm-application/ecr-token-refresher \
  -f helm-application/ecr-token-refresher/values/dev.yaml

# รัน Job ครั้งแรกทันที ไม่ต้องรอ schedule
kubectl create job --from=cronjob/ecr-token-refresher ecr-refresh-now -n application

# ตรวจสอบ
kubectl get cronjob -n application
kubectl get jobs -n application
kubectl logs job/ecr-refresh-now -n application
```

### 5.5 Connect GitLab Repo ใน ArgoCD
```
ArgoCD UI → Settings → Repositories → Connect Repo
URL: https://gitlab.svc.domain.com/<group>/helm-application.git
Type: HTTPS
Username/Password: gitlab credentials
```

### 5.6 สร้าง ArgoCD Application (ตัวอย่าง api-service)
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: api-service-nonprd
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://gitlab.svc.domain.com/<group>/helm-application.git
    targetRevision: main
    path: api-service
    helm:
      valueFiles:
        - values/dev.yaml
  destination:
    server: https://kubernetes.default.svc
    namespace: application
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

### 5.7 Sync Application
```bash
argocd app sync api-service-nonprd
kubectl get pods -n application
```

---

## ✅ Step 6: ทดสอบผ่าน Route53

### 6.1 ตรวจสอบ DNS
```bash
# ทดสอบ domain resolve ถูกต้อง
nslookup api.nonprd.domain.com
dig api.nonprd.domain.com

# ทดสอบ HTTP response
curl -I https://api.nonprd.domain.com/health
curl -I https://console.nonprd.domain.com
```

### 6.2 ตรวจสอบ Ingress บน EKS
```bash
kubectl get ingress -n application
kubectl describe ingress -n application

# ดู NLB External IP
kubectl get svc -n kube-system | grep nginx
```

### 6.3 ตรวจสอบ Logs
```bash
kubectl logs -n application deployment/api-service --tail=50
kubectl logs -n application deployment/console-web --tail=50
```

---

## 🌍 Step 7: เปิด Public ผ่าน Kong API Gateway

### 7.1 ตั้งค่า Kong Service (ชี้ไป EKS NonPrd)
```bash
# สร้าง Service ใน Kong (ชี้ไป internal NLB ของ EKS)
curl -i -X POST http://kong.svc.domain.com:8001/services \
  --data name=api-service \
  --data url=http://api.nonprd.domain.com

# สร้าง Route
curl -i -X POST http://kong.svc.domain.com:8001/services/api-service/routes \
  --data "hosts[]=api.domain.com" \
  --data "paths[]=/api"
```

### 7.2 เปิด Plugin Security บน Kong
```bash
# Rate Limiting
curl -i -X POST http://kong.svc.domain.com:8001/services/api-service/plugins \
  --data name=rate-limiting \
  --data config.minute=100 \
  --data config.policy=local

# JWT Authentication
curl -i -X POST http://kong.svc.domain.com:8001/services/api-service/plugins \
  --data name=jwt

# CORS
curl -i -X POST http://kong.svc.domain.com:8001/services/api-service/plugins \
  --data name=cors \
  --data config.origins=https://*.domain.com
```

### 7.3 ทดสอบ Public Domain
```bash
# ทดสอบเข้าผ่าน Kong API Gateway
curl -I https://api.domain.com/api/health

# ทดสอบ console web
curl -I https://console.domain.com
```

### 7.4 Route53 Records สุดท้าย (สรุป)
```
Wildcard Public:
  *.domain.com         → A → <Kong Gateway Public IP>

NonPrd:
  *.nonprd.domain.com  → CNAME → <EKS NonPrd NLB DNS>

Internal Tools:
  *.svc.domain.com     → A → <Tool/VPN Server Public IP>
  jenkins.svc.domain.com → A → <Jenkins Server Public IP>
```