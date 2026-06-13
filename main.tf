terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# ── VPCs ──────────────────────────────────────────────

resource "google_compute_network" "vpc_frontend" {
  name                    = "vpc-frontend"
  auto_create_subnetworks = false
}

resource "google_compute_network" "vpc_backend" {
  name                    = "vpc-backend"
  auto_create_subnetworks = false
}

# ── SUBNETS ───────────────────────────────────────────

resource "google_compute_subnetwork" "subnet_frontend" {
  name          = "subnet-frontend"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc_frontend.id
}

resource "google_compute_subnetwork" "subnet_backend" {
  name          = "subnet-backend"
  ip_cidr_range = "10.0.2.0/24"
  region        = var.region
  network       = google_compute_network.vpc_backend.id
}

# ── VPC PEERING ───────────────────────────────────────

resource "google_compute_network_peering" "frontend_to_backend" {
  name         = "frontend-to-backend"
  network      = google_compute_network.vpc_frontend.self_link
  peer_network = google_compute_network.vpc_backend.self_link
}

resource "google_compute_network_peering" "backend_to_frontend" {
  name         = "backend-to-frontend"
  network      = google_compute_network.vpc_backend.self_link
  peer_network = google_compute_network.vpc_frontend.self_link
}

# ── FIREWALL RULES ────────────────────────────────────

# Allow ICMP + HTTP on frontend VPC
resource "google_compute_firewall" "frontend_allow" {
  name    = "frontend-allow-icmp-http"
  network = google_compute_network.vpc_frontend.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["80", "8080"]
  }

  source_ranges = ["10.0.1.0/24", "10.0.2.0/24"]
}

# Allow ICMP + API port on backend VPC
resource "google_compute_firewall" "backend_allow" {
  name    = "backend-allow-icmp-api"
  network = google_compute_network.vpc_backend.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["5000", "8080"]
  }

  source_ranges = ["10.0.1.0/24", "10.0.2.0/24"]
}

# Allow SSH on both VPCs
resource "google_compute_firewall" "frontend_ssh" {
  name    = "frontend-allow-ssh"
  network = google_compute_network.vpc_frontend.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_firewall" "backend_ssh" {
  name    = "backend-allow-ssh"
  network = google_compute_network.vpc_backend.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# ── COMPUTE INSTANCES ─────────────────────────────────

resource "google_compute_instance" "frontend_vm" {
  name         = "vm-frontend"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet_frontend.id
    access_config {}  # gives the VM an external IP
  }

  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y python3 python3-pip
    pip3 install flask flask-cors
  EOF

  tags = ["frontend"]
}

resource "google_compute_instance" "backend_vm" {
  name         = "vm-backend"
  machine_type = "e2-micro"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet_backend.id
    access_config {}  # gives the VM an external IP
  }

  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y python3 python3-pip
    pip3 install flask flask-cors
  EOF

  tags = ["backend"]
}
