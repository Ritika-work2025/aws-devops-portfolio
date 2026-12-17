# DevOps Portfolio App: Automated AWS Deployment

A web app that is **tested, built and deployed to AWS automatically** every time code is pushed to GitHub.

**Live demo:** https://YOUR-DOMAIN-HERE  ← replace once deployed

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
<img width="1347" height="915" alt="Screenshot 2026-12-17 at 11 14 49 AM" src="https://github.com/user-attachments/assets/ab80ecf3-632d-4715-81f9-6b142151e2b4" />
<img width="1301" height="836" alt="Screenshot 2026-12-17 at 11 14 33 AM" src="https://github.com/user-attachments/assets/ce9be280-539d-4b61-bb1c-6a9603c4589e" />
<img width="1235" height="770" alt="Screenshot 2026-12-17 at 11 14 17 AM" src="https://github.com/user-attachments/assets/2c35e482-8cc0-4a1b-a569-3541e92544ec" />
<img width="1347" height="915" alt="Screenshot 2026-12-17 at 11 14 53 AM" src="https://github.com/user-attachments/assets/b94741fe-ca9a-4b79-aad3-d2e4589c0bc4" />
<img width="1346" height="915" alt="Screenshot 2026-12-17 at 11 28 21 AM" src="https://github.com/user-attachments/assets/76c74cfa-3db9-4a31-8459-27e5a17434f8" />
<img width="1104" height="915" alt="Screenshot 2026-12-17 at 11 27 12 AM" src="https://github.com/user-attachments/assets/961de30d-0488-45bc-b7d0-45e49da4d230" />
<img width="972" height="611" alt="Screenshot 2026-12-17 at 11 39 03 AM" src="https://github.com/user-attachments/assets/d8560829-4c33-4974-a21d-a39193b44d2b" />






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
