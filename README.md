# CloudScale on Azure Kubernetes Service

Final Project, Cloud Computing & DevOps Engineering, Libyan International University

| Author | Student ID | GitHub |
|---|---|---|
| Muad Aladl | 3719 | [@muad03](https://github.com/muad03) |

## Description

A Node.js web app that is built, tested and deployed to Azure automatically:

- **Docker** packages the app into an image.
- **Azure Container Registry (ACR)** stores the image.
- **Terraform** creates the Azure infrastructure.
- **Azure Kubernetes Service (AKS)** runs 3 copies of the app, divided between 2 nodes.
- **GitHub Actions** runs the pipeline and waits for a manual approval before it deploys.

## Architecture

![Architecture](docs/architecture.svg)

## Files

| Path | Purpose |
|---|---|
| `app/` | Web app, tests and Dockerfile |
| `terraform/` | Resource group, ACR, AKS, roles, and the identity used by GitHub |
| `k8s/deployment.yaml` | 3 replicas, readiness and liveness probes |
| `k8s/service.yaml` | Public load balancer |
| `.github/workflows/ci-cd.yml` | CI/CD pipeline |
| `scripts/create-state-storage.sh` | Creates the storage for the Terraform state (run once) |

## Setup

### 1. Docker (local test)

```bash
docker build -t cloudscale-app:local app
docker run --rm cloudscale-app:local npm test
docker run --rm -p 3000:3000 cloudscale-app:local
```

Open http://localhost:3000 and http://localhost:3000/health.

### 2. Terraform

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
bash scripts/create-state-storage.sh

# How GitHub identifies this repository to Azure
export TF_VAR_github_subject_prefix=$(gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix)

cd terraform
terraform init
terraform plan
terraform apply
```

The default region is Denmark East, because `Standard_B2s` was available to this student subscription only there. To change it, set `location` in `terraform/variables.tf`.

### 3. GitHub

1. Create an environment called `production` and add a required reviewer.
2. Add 3 repository secrets:

| Secret | Value |
|---|---|
| `AZURE_CLIENT_ID` | `terraform output -raw github_client_id` |
| `AZURE_TENANT_ID` | `az account show --query tenantId -o tsv` |
| `AZURE_SUBSCRIPTION_ID` | `az account show --query id -o tsv` |

### 4. Kubernetes

The pipeline deploys the manifests. To look at the result:

```bash
az aks get-credentials --resource-group muad-aladl-final-rg --name muad-aladl-aks
kubectl get nodes
kubectl get pods,service
```

## CI/CD pipeline

| Job | Runs on | What it does |
|---|---|---|
| Build and test | every push | Builds the image, runs the tests inside it, checks `/health` |
| Check Terraform | every push | `fmt`, `init`, `validate` |
| Push image to ACR | push to `main` | Pushes the image, tagged with the commit id |
| Deploy to AKS | push to `main`, after approval | Applies the manifests, waits for the rolling update, rolls back if it fails |

There is no Azure password in GitHub. The jobs log in with OpenID Connect (OIDC): GitHub gives the job a short-lived token, and Azure accepts it only from this repository's `main` branch or `production` environment.

## Clean up

```bash
cd terraform
terraform destroy
az group delete --name muad-aladl-tfstate-rg
```
