
# main.tf

provider "google" {
  project = var.project_id
  region  = "asia-south1"   # Bengaluru region
  credentials = file("service-account-key.json")
}

# Reserve a static public IP
resource "google_compute_address" "vm_ip" {
  name   = "web-vm-ip"
  region = "asia-south1"
}

# Firewall – allow SSH (22) and HTTP (80)
resource "google_compute_firewall" "allow_ssh_http" {
  name    = "allow-ssh-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22", "80"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# GCE VM with remote-exec
resource "google_compute_instance" "web_vm" {
  name         = "web-server"
  machine_type = "e2-medium"
  zone         = "asia-south1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = "default"
    access_config {
      nat_ip = google_compute_address.vm_ip.address
    }
  }

  # Inject SSH public key into the VM
  metadata = {
    ssh-keys = "your-email:${file("gcp-key.pub")}"
  }

  # Connection block – how Terraform SSHes into the VM
  connection {
    type        = "ssh"
    user        = "your-email"
    private_key = file("gcp-key")
    host        = self.network_interface[0].access_config[0].nat_ip
    timeout     = "5m"
  }

  # remote-exec – inline commands
  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx",
      "echo 'NGINX installed successfully!' > /tmp/status.txt"
    ]
  }
}
