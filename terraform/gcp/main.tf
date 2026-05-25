resource "google_storage_bucket" "public" {
  name                        = "public-data-gcs"
  location                    = "US"
  uniform_bucket_level_access = false
  force_destroy               = true

  versioning {
    enabled = false
  }
}

resource "google_storage_bucket_iam_member" "all_users" {
  bucket = google_storage_bucket.public.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

resource "google_storage_bucket_iam_member" "authenticated" {
  bucket = google_storage_bucket.public.name
  role   = "roles/storage.objectAdmin"
  member = "allAuthenticatedUsers"
}

resource "google_compute_firewall" "allow_all" {
  name    = "allow-all"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_instance" "no_shielded" {
  name         = "no-shielded"
  machine_type = "e2-small"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  service_account {
    scopes = ["cloud-platform"]
  }

  metadata = {
    enable-oslogin   = "FALSE"
    block-project-ssh-keys = "false"
    serial-port-enable = "true"
  }

  shielded_instance_config {
    enable_secure_boot          = false
    enable_vtpm                 = false
    enable_integrity_monitoring = false
  }

  can_ip_forward = true
}

resource "google_sql_database_instance" "open_db" {
  name             = "open-db"
  database_version = "POSTGRES_13"
  region           = "us-central1"

  settings {
    tier            = "db-f1-micro"
    disk_autoresize = true

    backup_configuration {
      enabled = false
      point_in_time_recovery_enabled = false
    }

    ip_configuration {
      ipv4_enabled = true
      require_ssl  = false
      authorized_networks {
        name  = "all"
        value = "0.0.0.0/0"
      }
    }

    database_flags {
      name  = "log_connections"
      value = "off"
    }
  }

  deletion_protection = false
}

resource "google_container_cluster" "weak_gke" {
  name                     = "weak-gke"
  location                 = "us-central1"
  remove_default_node_pool = false
  initial_node_count       = 1

  enable_legacy_abac        = true
  enable_shielded_nodes     = false

  private_cluster_config {
    enable_private_nodes    = false
    enable_private_endpoint = false
  }

  master_auth {
    client_certificate_config {
      issue_client_certificate = true
    }
  }

  network_policy {
    enabled = false
  }

  addons_config {
    network_policy_config {
      disabled = true
    }
  }
}
