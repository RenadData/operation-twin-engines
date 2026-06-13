# ⚙️ Operation Twin Engines — GCP Networking & Terraform

A full frontend-backend architecture on Google Cloud Platform, built across two VPCs connected via VPC Peering, with the entire infrastructure managed as code using Terraform.

---

## 🗂️ Project Overview

This project demonstrates cloud networking fundamentals by deploying two isolated VPCs that communicate through private VPC peering — meaning traffic between the frontend and backend never touches the public internet.

---

## 🏗️ Architecture

```
                    [ Browser ]
                         │
                    External IP
                         │
              ┌──────────────────────┐
              │   vm-frontend        │
              │   vpc-frontend       │
              │   Subnet: 10.0.1.0/24│
              └──────────┬───────────┘
                         │
                  VPC Peering
              (private internal IPs)
                         │
              ┌──────────────────────┐
              │   vm-backend         │
              │   vpc-backend        │
              │   Subnet: 10.0.2.0/24│
              │   Flask API :5000    │
              └──────────────────────┘
```

---

## 🛠️ Tech Stack

| Layer | Tool |
|-------|------|
| Cloud Provider | Google Cloud Platform (GCP) |
| Infrastructure as Code | Terraform |
| Networking | VPC, Subnets, VPC Peering, Firewall Rules |
| Compute | GCP Compute Engine (e2-micro) |
| Backend | Python / Flask |
| Frontend | HTML / CSS / JavaScript |

---

## 📁 Project Structure

```
operation-twin-engines/
├── terraform/
│   ├── main.tf          # VPCs, subnets, peering, firewall rules, VMs
│   ├── variables.tf     # Project ID, region, zone
│   └── outputs.tf       # External and internal IPs
├── backend/
│   └── app.py           # Flask API server (runs on backend VM)
├── frontend/
│   └── index.html       # Web page (runs on frontend VM, calls backend)
└── README.md
```

---

## 🚀 Deployment Guide

### Prerequisites
- GCP account with a project created
- Terraform installed (`terraform -v`)
- `gcloud` CLI installed and authenticated

### Step 1 — Configure Terraform

```bash
cd terraform
```

Create a `terraform.tfvars` file:
```hcl
project_id = "your-gcp-project-id"
region     = "us-central1"
zone       = "us-central1-a"
```

### Step 2 — Deploy Infrastructure

```bash
terraform init
terraform plan
terraform apply
```

Note the output IPs:
```
frontend_external_ip = "X.X.X.X"
backend_external_ip  = "X.X.X.X"
backend_internal_ip  = "10.0.2.X"
```

### Step 3 — Deploy Backend

SSH into the backend VM:
```bash
gcloud compute ssh vm-backend --zone=us-central1-a
```

Then run:
```bash
git clone https://github.com/RenadData/operation-twin-engines.git
cd operation-twin-engines/backend
pip3 install flask flask-cors
python3 app.py
```

### Step 4 — Deploy Frontend

SSH into the frontend VM:
```bash
gcloud compute ssh vm-frontend --zone=us-central1-a
```

Then run:
```bash
git clone https://github.com/RenadData/operation-twin-engines.git
cd operation-twin-engines/frontend

# Replace BACKEND_INTERNAL_IP with the actual backend internal IP from terraform output
sed -i 's/BACKEND_INTERNAL_IP/10.0.2.X/g' index.html

# Serve the frontend
python3 -m http.server 80
```

### Step 5 — Test

- Open `http://FRONTEND_EXTERNAL_IP` in your browser
- Click **Fetch Data from Backend API**
- You should see a successful response from the backend — routed through VPC peering

### Step 6 — Verify & Teardown

```bash
# Confirm no drift
terraform plan  # should show: No changes

# Destroy all resources when done
terraform destroy
```

---

## 🔑 Key Concepts Demonstrated

- **VPC Peering** — private connectivity between two isolated networks without public internet exposure
- **Infrastructure as Code** — entire environment reproducible with a single `terraform apply`
- **Firewall rules** — controlled access between VPCs using CIDR ranges
- **Frontend ↔ Backend communication** — via internal IPs over peered VPCs

---

## 👩‍💻 Author

**Renad Alamri**
[LinkedIn](https://www.linkedin.com/in/renad-alamri-) · [GitHub](https://github.com/RenadData)
