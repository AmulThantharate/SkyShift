# SkyShift 🚀

> **A production-grade, fully automated CI/CD platform on AWS** — containerised Python app delivered across Dev → QA → Production via blue/green ECS Fargate deployments, with a built-in security gate, observability through Grafana, and everything provisioned with Terraform.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containerised-2496ED?logo=docker&logoColor=white)
![ECS Fargate](https://img.shields.io/badge/ECS-Fargate-FF9900?logo=amazonaws&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Table of Contents

- [Architecture Diagram](#architecture-diagram)
- [Project Structure](#project-structure)
- [Pipeline Stages](#pipeline-stages)
- [Pre-requisites](#pre-requisites)
- [Quick Start](#quick-start)
- [Terraform Resources](#terraform-resources)
- [Security](#security)
- [Observability](#observability)

---

## Architecture Diagram

![SkyShift AWS CI/CD Architecture](./docs/architecture_diagram.png)

> 📐 For the fully interactive, editable version open [`skyshift-architecture.drawio`](./skyshift-architecture.drawio) in [draw.io / diagrams.net](https://app.diagrams.net).

**Flow summary:**

- **Developer → CodeCommit → CodePipeline** (7 stages)
- **CodeBuild** — SAST (bandit), dependency scan (safety), Docker build, ECR push
- **Lambda Security Gate** — blocks pipeline on CRITICAL ECR scan findings
- **Three environments** (Dev / QA / Production) — each with VPC, ALB, ECS Fargate Blue/Green via CodeDeploy
- **CloudWatch** alarms → **Grafana** dashboard for observability
- **Manual approval gate** between QA → Production

---

## Project Structure

```
SkyShift/
├── app/                        # Application source
│   ├── app.py                  # Python web app
│   ├── requirements.txt
│   └── Dockerfile
│
├── lambda/
│   └── security_gate.py        # ECR scan result checker (Lambda)
│
├── terraform/                  # All infrastructure as code
│   ├── main.tf                 # Provider, ECR, ECS cluster, task definition, env modules
│   ├── iam.tf                  # All IAM roles & policies
│   ├── pipeline.tf             # CodeCommit, CodeBuild, CodePipeline, S3
│   ├── security_gate.tf        # Lambda security gate + IAM
│   ├── grafana.tf              # Grafana EC2 instance + security group
│   ├── variables.tf            # Input variables
│   └── modules/
│       └── env/                # Reusable per-environment module
│           ├── main.tf         # VPC, subnets, ALB, ECS service, CodeDeploy, CloudWatch
│           └── variables.tf
│
├── buildspec.yml               # CodeBuild build specification
├── appspec.yaml                # CodeDeploy blue/green appspec
├── taskdef.json                # ECS task definition template
├── .gitignore
└── README.md
```

---

## Pipeline Stages

| Stage             | Service        | What Happens                                                                                 |
| ----------------- | -------------- | -------------------------------------------------------------------------------------------- |
| **Source**        | AWS CodeCommit | Triggers on push to `main` branch                                                            |
| **Build**         | AWS CodeBuild  | SAST (bandit) + dependency scan (safety) → Docker build → push to ECR → patch `taskdef.json` |
| **SecurityCheck** | AWS Lambda     | Reads ECR image scan findings; fails pipeline on `CRITICAL` severity                         |
| **Dev**           | AWS CodeDeploy | Blue/green ECS Fargate deploy to Dev environment                                             |
| **QA**            | AWS CodeDeploy | Blue/green ECS Fargate deploy to QA environment                                              |
| **Approval**      | Manual gate    | Human reviews QA metrics in Grafana before releasing                                         |
| **Production**    | AWS CodeDeploy | Blue/green ECS Fargate deploy to Production environment                                      |

---

## Pre-requisites

- AWS CLI configured (`aws configure`)
- Terraform ≥ 1.5
- Docker

---

## Quick Start

### 1. Create the Terraform state bucket

```bash
aws s3 mb s3://skyshift-cicd-tfstate --region us-east-1
```

### 2. Initialise and deploy infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. Push your first build

Clone the CodeCommit repo that Terraform created and push code — the pipeline triggers automatically.

```bash
git remote add codecommit <CodeCommit clone URL>
git push codecommit main
```

---

## Terraform Resources

| File               | Resources                                                                                     |
| ------------------ | --------------------------------------------------------------------------------------------- |
| `main.tf`          | AWS provider, ECR repository, ECS cluster & initial task definition, env modules              |
| `iam.tf`           | Roles & policies for CodePipeline, CodeBuild, CodeDeploy, ECS execution                       |
| `pipeline.tf`      | CodeCommit repo, S3 artifacts bucket, CodeBuild project, CodePipeline                         |
| `security_gate.tf` | Lambda function + IAM for ECR scan gate                                                       |
| `grafana.tf`       | EC2 instance (Grafana), security group, instance profile                                      |
| `modules/env/`     | VPC, subnets, IGW, NAT, ALB, ECS service, CodeDeploy app + deployment group, CloudWatch alarm |

---

## Security

- **SAST**: `bandit` runs against `app/` on every build
- **Dependency scanning**: `safety` checks `requirements.txt` against CVE database
- **Container scanning**: ECR image scanning on push; a Lambda gate inspects findings before any deployment proceeds
- **Automatic rollback**: CloudWatch alarm (`HTTPCode_Target_5XX_Count > 5`) triggers CodeDeploy rollback in all environments
- **Least-privilege IAM**: Separate roles for CodePipeline, CodeBuild, CodeDeploy, Lambda, ECS, and Grafana

---

## Observability

A Grafana instance (`t3.micro` EC2) is provisioned with `CloudWatchReadOnlyAccess`, giving a unified dashboard over:

- ECS service metrics (CPU, memory)
- ALB metrics (request count, 5XX errors, latency)
- Custom CloudWatch alarms used as rollback triggers

Access Grafana on port `3000` of the EC2 public IP after `terraform apply`.

---

## Author

**Amul Thantharate** — Cloud Engineer

- 📧 [amulthantharate@gmail.com](mailto:amulthantharate@gmail.com)
- 💼 [linkedin.com/in/amul-thantharate](https://www.linkedin.com/in/amul-thantharate/)
- 🦊 [gitlab.com/Amul-Thantharate](https://gitlab.com/Amul-Thantharate)
