terraform {
  required_version = ">= 1.0.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

resource "null_resource" "vm_db" {
  triggers = {
    name = "mywebapp-db-vm"
    ip   = "192.168.88.241" # Вкажи IP, який виділяє твоя мережа
  }
}

resource "null_resource" "vm_worker" {
  triggers = {
    name = "mywebapp-worker-vm"
    ip   = "192.168.88.242"
  }
}

resource "local_file" "ansible_inventory" {
  filename = "../ansible/inventory.ini"
  content  = <<EOT
[db_nodes]
db_server ansible_host=${null_resource.vm_db.triggers.ip} ansible_user=deploy

[worker_nodes]
worker_server ansible_host=${null_resource.vm_worker.triggers.ip} ansible_user=deploy

[all:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
EOT
}

output "db_vm_ip" {
  value = null_resource.vm_db.triggers.ip
}

output "worker_vm_ip" {
  value = null_resource.vm_worker.triggers.ip
}