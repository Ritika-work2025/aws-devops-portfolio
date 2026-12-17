# DevOps Portfolio App: Automated AWS Deployment

A web app that is **tested, built and deployed to AWS automatically** every time code is pushed to GitHub.

**Live demo:** the server is turned off when not in use to save cost. Screenshots of the working deployment are below.

## What this project shows

| Skill | How it's used |
|---|---|
| **Terraform (IaC)** | Creates the EC2 server, firewall, SSH key and fixed IP with one command |
| **AWS** | EC2 (Ubuntu 24.04), Security Groups, Elastic IP, encrypted EBS |
| **Docker** | App runs in a small, non-root container with a health check |
| **CI/CD** | GitHub Actions runs tests, builds the image and deploys on every push to `main` |
| **Nginx** | Reverse proxy in front of the app |
| **HTTPS** | Free Let's Encrypt SSL certificate with auto-renewal |
| **Zero manual deploys** | `git push` → live in about 2 minutes, with a health check after every deploy |

## Architecture

```mermaid
flowchart LR
    Dev[Developer] -- git push --> GH[GitHub]
    GH --> GA[GitHub Actions<br/>test + build]
    GA -- SSH deploy --> EC2
    User[Visitor] -- HTTPS --> Nginx
    subgraph AWS
      subgraph EC2[EC2 server]
        Nginx --> App[Docker container<br/>Flask + Gunicorn]
      end
    end
    TF[Terraform] -. creates .-> AWS
```
## Screenshots

**1. Terraform plan:** preview of the 4 AWS resources to create

<img width="1301" alt="Terraform plan" src="https://github.com/user-attachments/assets/ce9be280-539d-4b61-bb1c-6a9603c4589e" />

**2. EC2 instance running** in AWS Mumbai (ap-south-1)

<img width="1347" height="620" alt="ec2-instance" src="https://github.com/user-attachments/assets/33e244d8-bc82-47f9-81c0-0eaa64ecf4cb" />

PUT-EC2-PICTURE-HERE

**3. GitHub Actions pipeline:** Test and Deploy jobs both passed

<img width="1346" alt="GitHub Actions success" src="https://github.com/user-attachments/assets/76c74cfa-3db9-4a31-8459-27e5a17434f8" />

**4. App live on AWS**, deployed automatically after a push

<img width="1104" alt="App running live" src="https://github.com/user-attachments/assets/961de30d-0488-45bc-b7d0-45e49da4d230" />

**5. Terraform destroy:** everything deleted after the demo, so nothing keeps costing money

<img width="972" alt="Terraform destroy" src="https://github.com/user-attachments/assets/d8560829-4c33-4974-a21d-a39193b44d2b" />

## Project structure

```
app/                  Flask app and tests
Dockerfile            Container image
docker-compose.yml    Runs the container on the server
nginx/app.conf        Reverse proxy config
terraform/            AWS infrastructure (EC2, security group, IP)
scripts/              Server setup and HTTPS scripts
.github/workflows/    CI/CD pipeline
```

---

## Step-by-step setup guide

### What you need
- An AWS account (Free Tier is enough)
- A GitHub account
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) and [Terraform](https://developer.hashicorp.com/terraform/install) installed
- Optional: a domain name for HTTPS (a cheap one, or a free subdomain from DuckDNS)

### 1. Run it locally (optional)
```bash
cd app
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
pytest -v
python app.py        # open http://localhost:8000
```
With Docker: `docker compose up --build`, then open http://localhost:8000

### 2. Create an SSH key for deployments
```bash
ssh-keygen -t ed25519 -f ~/.ssh/portfolio-deploy -N ""
```

### 3. Create the AWS server with Terraform
```bash
aws configure                 # enter your AWS access key, use region ap-south-1
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply               # type "yes"
```
Note the `public_ip` it prints. Wait about 3 minutes for the server to finish installing Docker and Nginx.

### 4. Connect GitHub Actions to your server
In your GitHub repo, go to **Settings → Secrets and variables → Actions** and add:

| Secret | Value |
|---|---|
| `EC2_HOST` | the `public_ip` from Terraform |
| `EC2_SSH_KEY` | contents of `~/.ssh/portfolio-deploy` (the private key, run `cat ~/.ssh/portfolio-deploy`) |

### 5. Deploy
```bash
git push origin main
```
Watch the **Actions** tab. When it's green, open `http://<public_ip>` and you'll see the app.

### 6. Add a domain and HTTPS
1. In your domain's DNS settings, add an **A record** pointing to `public_ip`.
2. SSH into the server and run the HTTPS script:
```bash
ssh -i ~/.ssh/portfolio-deploy ubuntu@<public_ip>
sudo /opt/app/scripts/enable-https.sh app.yourdomain.com you@example.com
```
Open `https://app.yourdomain.com`. 🎉

### 7. Clean up (avoid AWS charges)
```bash
cd terraform && terraform destroy
```

---

## Security notes
- The app container runs as a **non-root user** and only listens on `127.0.0.1`, so the only way in is through Nginx.
- The EBS disk is **encrypted**.
- SSH is open to all IPs by default because GitHub Actions runners use changing IPs. To tighten this, set `ssh_allowed_cidrs` to your IP and deploy with a self-hosted runner or AWS SSM instead.
- Terraform state and `.tfvars` are in `.gitignore`. Never commit secrets.

## Ideas for next steps
- Push images to **Amazon ECR** instead of building on the server
- Add **CloudWatch** monitoring and alarms
- Store Terraform state in **S3 + DynamoDB** for team use
- Move to **ECS Fargate** or **EKS**
