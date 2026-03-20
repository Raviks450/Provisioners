resource "google_compute_instance" "vm" {
  project      = "qwiklabs-gcp-03-b98f7f393db9"
  name         = "my-vm"
  machine_type = "e2-medium"
  zone         = "us-central1-b"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }
  network_interface {
    network = "default"
    access_config {}
  }


  # Provisioner block
  provisioner "local-exec" {
environment = {
      VM_NAME = self.name
      VM_IP   = self.network_interface[0].access_config[0].nat_ip
    }
    command = "echo VM %VM_NAME% created with IP %VM_IP% >> ./Build.log"
  }
}



