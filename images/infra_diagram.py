"""
AWS DevSecOps - Infrastructure Diagram
Requires: pip install diagrams
Output:   infra_diagram.png
"""

from diagrams import Diagram, Cluster, Edge
from diagrams.aws.network import VPC, InternetGateway, NATGateway, Route53, ElasticLoadBalancing, VPCPeering
from diagrams.aws.compute import EC2, EKS, ECR
from diagrams.onprem.vcs import Gitlab
from diagrams.onprem.ci import Jenkins
from diagrams.onprem.gitops import ArgoCD
from diagrams.onprem.monitoring import Grafana, Prometheus
from diagrams.onprem.security import Vault
from diagrams.onprem.network import Kong, Nginx
from diagrams.onprem.logging import Loki

graph_attr = {
    "fontsize": "14",
    "bgcolor": "#f7f9fc",
    "pad": "0.5",
    "splines": "ortho",
}

with Diagram(
    "AWS DevSecOps Infrastructure",
    filename="images/infra_diagram",
    outformat="png",
    show=False,
    direction="TB",
    graph_attr=graph_attr,
):

    # ─── Internet / DNS ───────────────────────────────────────────
    with Cluster("Public Internet"):
        route53 = Route53("Route53\n*.domain.com\n*.svc.domain.com\n*.nonprd.domain.com")
        internet = InternetGateway("Internet")

    # ─── VPC Internal (10.20.0.0/16) ─────────────────────────────
    with Cluster("VPC Internal  10.20.0.0/16"):

        with Cluster("Public Subnet 10.20.1.0/24"):
            igw_internal = InternetGateway("IGW-internal")
            vpn_server   = EC2("VPN Server\n(Pritunl)\n10.20.1.x")

        with Cluster("Private Subnet 10.20.101.0/24"):
            jenkins_srv = Jenkins("Jenkins\n10.20.101.12")
            tool_srv    = Grafana("Tool Server\n(SonarQube / Grafana\n/ Loki / Tempo / GitLab)\n10.20.101.x")
            kong_srv    = Kong("Kong API Gateway\n10.20.101.x\n:8001-8002 internal")

    # ─── VPC NonPrd (10.30.0.0/16) ───────────────────────────────
    with Cluster("VPC NonPrd  10.30.0.0/16"):

        with Cluster("Public Subnet 10.30.1.0/24"):
            igw_nonprd = InternetGateway("IGW-nonprd")
            nlb_nonprd = ElasticLoadBalancing("NLB\n(Ingress-NGINX)")

        with Cluster("Private Subnet 10.30.101-103.0/24  (3 AZs)"):
            eks_cluster = EKS("EKS NonPrd\n(eks-nonprd)")
            with Cluster("Namespace: application"):
                api_svc    = EC2("api-service")
                user_svc   = EC2("user-service")
                report_svc = EC2("report-service")
                console    = EC2("console-web")

            with Cluster("Namespace: argocd"):
                argocd = ArgoCD("ArgoCD")

            with Cluster("Namespace: monitoring"):
                prom    = Prometheus("Prometheus")
                grafana = Grafana("Grafana")
                loki    = Loki("Loki")

            with Cluster("Namespace: vault"):
                vault = Vault("Vault")

            ingress_nginx = Nginx("Ingress-NGINX\n(ingressClass: public)")

    # ─── AWS Services ─────────────────────────────────────────────
    with Cluster("AWS Services"):
        ecr = ECR("Amazon ECR\n<account>.dkr.ecr\n.<region>.amazonaws.com")

    # ─── VPC Peering ──────────────────────────────────────────────
    igw_internal >> Edge(label="VPC Peering  10.20↔10.30", style="dashed", color="orange") >> igw_nonprd
    igw_nonprd >> Edge(style="dashed", color="orange") >> igw_internal

    # ─── Traffic Flow ─────────────────────────────────────────────
    internet >> route53

    # Internal tools via svc.domain.com
    route53 >> Edge(label="svc.domain.com", color="steelblue") >> vpn_server
    vpn_server >> Edge(style="dashed", color="steelblue") >> jenkins_srv
    vpn_server >> Edge(style="dashed", color="steelblue") >> tool_srv
    vpn_server >> Edge(style="dashed", color="steelblue") >> kong_srv

    # NonPrd via *.nonprd.domain.com
    route53 >> Edge(label="*.nonprd.domain.com", color="green") >> nlb_nonprd
    nlb_nonprd >> ingress_nginx
    ingress_nginx >> [api_svc, user_svc, report_svc, console]

    # Kong public wildcard *.domain.com
    route53 >> Edge(label="*.domain.com (public)", color="crimson") >> kong_srv
    kong_srv >> Edge(label="proxy", color="crimson") >> nlb_nonprd

    # Jenkins → ECR → ArgoCD → EKS
    jenkins_srv >> Edge(label="docker push", color="darkorange") >> ecr
    ecr >> Edge(label="pull image", style="dashed") >> eks_cluster
    argocd >> Edge(label="sync", color="teal") >> [api_svc, user_svc, report_svc, console]

    # Monitoring
    prom >> grafana
    loki >> grafana
