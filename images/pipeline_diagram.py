"""
AWS DevSecOps - CI/CD Pipeline Diagram
Requires: pip install diagrams
Output:   pipeline_diagram.png

Pipeline flow (from backendPipeline.groovy + Jenkinsfile):
  Developer → GitLab → Jenkins Shared Library → Stages → ECR → ArgoCD → EKS
"""

from diagrams import Diagram, Cluster, Edge
from diagrams.aws.compute import ECR, EKS, EC2
from diagrams.aws.network import Route53
from diagrams.onprem.vcs import Gitlab
from diagrams.onprem.ci import Jenkins
from diagrams.onprem.gitops import ArgoCD
from diagrams.onprem.security import Vault
from diagrams.onprem.monitoring import Grafana
from diagrams.onprem.container import Docker
from diagrams.onprem.client import User
from diagrams.programming.language import Go

graph_attr = {
    "fontsize": "13",
    "bgcolor": "#f7f9fc",
    "pad": "0.6",
    "splines": "ortho",
    "ranksep": "0.9",
    "nodesep": "0.6",
}

with Diagram(
    "AWS DevSecOps — CI/CD Pipeline",
    filename="images/pipeline_diagram",
    outformat="png",
    show=False,
    direction="LR",
    graph_attr=graph_attr,
):

    # ─── Developer ────────────────────────────────────────────────
    dev = User("Developer\ngit push")

    # ─── GitLab ───────────────────────────────────────────────────
    with Cluster("GitLab (Self-hosted)\ngitlab.svc.domain.com"):
        gitlab_app  = Gitlab("App Repos\n(api/user/report\n/console-web)")
        gitlab_helm = Gitlab("Helm Repo\n(helm-application)")
        gitlab_lib  = Gitlab("Jenkins\nShared Library\n(jenkinslib)")

    # ─── Jenkins ──────────────────────────────────────────────────
    with Cluster("Jenkins CI/CD\njenkins.svc.domain.com"):

        jenkins = Jenkins("Jenkins Server")

        with Cluster("Pipeline Stages  (backendPipeline.groovy)"):

            s1 = Go("1. Check Branch\ndevelop / tag v-*")
            s2 = Go("2. Code Analysis\n(SonarQube\nSAST)")
            s3 = Go("3. Scan Source\n(Trivy FS\nHTML Report)")
            s4 = Go("4. Scan Secret\n(Gitleaks)")
            s5 = Docker("5. Build Image\ndocker build -t\n<ECR>/<service>:<tag>")
            s6 = Docker("6. Login ECR\naws ecr\nget-login-password")
            s7 = Docker("7. Scan Image\n(Trivy Image\nHTML Report)")
            s8 = Docker("8. Push Image\ndocker push → ECR")
            s9 = Docker("9. Remove Image\ndocker rmi")
            s10 = Go("10. OWASP ZAP\n(API Scan)\nHTML Report")

        s1 >> s2 >> s3 >> s4 >> s5 >> s6 >> s7 >> s8 >> s9 >> s10

    # ─── Security Tools ───────────────────────────────────────────
    with Cluster("Security & Quality Tools\ntool.svc.domain.com"):
        sonar   = Grafana("SonarQube\n:9000")
        vault   = Vault("Vault\n(Secrets)")

    # ─── AWS ECR ──────────────────────────────────────────────────
    ecr = ECR("Amazon ECR\n<account>.dkr.ecr\n.<region>.amazonaws.com\n/api-service:<tag>")

    # ─── ArgoCD ───────────────────────────────────────────────────
    with Cluster("ArgoCD  (GitOps)\nargocd.nonprd.svc.domain.com"):
        argocd = ArgoCD("ArgoCD\n(watches helm-application\n repo)")

    # ─── EKS ──────────────────────────────────────────────────────
    with Cluster("EKS NonPrd  (eks-nonprd)"):
        eks = EKS("EKS Cluster")
        with Cluster("Namespace: application"):
            app_pods = Go("Pods\napi / user / report\nconsole-web")

    # ─── Route53 ──────────────────────────────────────────────────
    route53 = Route53("Route53\n*.nonprd.domain.com")

    # ─── Connections ──────────────────────────────────────────────

    # Developer → GitLab
    dev >> Edge(label="git push\n(develop/tag)", color="steelblue") >> gitlab_app

    # GitLab → Jenkins (webhook trigger)
    gitlab_app >> Edge(label="Webhook\n(trigger build)", color="darkorange") >> jenkins
    gitlab_lib >> Edge(label="@Library('jenkinslib')", style="dashed", color="gray") >> jenkins

    # Jenkins stages
    jenkins >> s1

    # SonarQube integration
    s2 >> Edge(label="mvn sonar:sonar", style="dashed", color="teal") >> sonar

    # Vault secrets
    vault >> Edge(label="inject secrets", style="dashed", color="purple") >> app_pods

    # Push to ECR
    s8 >> Edge(label="docker push", color="crimson") >> ecr

    # ArgoCD watches helm repo
    gitlab_helm >> Edge(label="values/<env>.yaml\nimage tag update", style="dashed", color="green") >> argocd

    # ECR → EKS pull
    ecr >> Edge(label="imagePull", style="dashed") >> app_pods

    # ArgoCD → EKS deploy
    argocd >> Edge(label="helm sync\n(automated)", color="green") >> eks
    eks >> app_pods

    # Route53 → EKS
    route53 >> Edge(label="DNS → NLB", color="steelblue") >> eks
