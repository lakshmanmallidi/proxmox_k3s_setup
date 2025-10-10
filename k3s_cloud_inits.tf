resource "proxmox_virtual_environment_file" "k3s_master_cloud_init" {
  node_name    = var.proxmox_node
  datastore_id = var.proxmox_dir_storage
  content_type = "snippets"
  source_raw {
    data = <<-EOF
#cloud-config
hostname: ${var.k3s_node_1_name}
timezone: Asia/Kolkata
users:
  - name: ${var.k3s_cloud_init_user}
    sudo: ALL=(ALL) NOPASSWD:ALL
    ssh_authorized_keys:
      - ${trimspace(tls_private_key.k3s_nodes_ssh_key.public_key_openssh)}

runcmd:
  #- ["curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC=\"--write-kubeconfig-mode=644 --disable traefik\" K3S_TOKEN=${random_password.k3s_node_token.result} sh -s - server --cluster-init" ]
  - echo "Hai welcome!!!!!!!!!!!!"
EOF

    file_name = "k3s-master-cloud-init.yaml"
  }
}

resource "proxmox_virtual_environment_file" "k3s_worker_1_cloud_init" {
  node_name    = var.proxmox_node
  datastore_id = var.proxmox_dir_storage
  content_type = "snippets"
  source_raw {
    data = <<-EOF
    hostname: ${var.k3s_node_2_name}
    timezone: Asia/Kolkata
    users:
      - name: ${var.k3s_cloud_init_user}
        sudo: ALL=(ALL) NOPASSWD:ALL
        ssh_authorized_keys:
          - ${trimspace(tls_private_key.k3s_nodes_ssh_key.public_key_openssh)}
      runcmd:
        - ["curl -sfL https://get.k3s.io | K3S_URL=https://${element(split("/", var.k3s_node_1_ip_addr), 0)}:6443 K3S_TOKEN=${random_password.k3s_node_token.result} sh -"]
    EOF

    file_name = "k3s-worker-1-cloud-init.yaml"
  }
}

resource "proxmox_virtual_environment_file" "k3s_worker_2_cloud_init" {
  node_name    = var.proxmox_node
  datastore_id = var.proxmox_dir_storage
  content_type = "snippets"
  source_raw {
    data = <<-EOF
    hostname: ${var.k3s_node_3_name}
    timezone: Asia/Kolkata
    users:
      - name: ${var.k3s_cloud_init_user}
        sudo: ALL=(ALL) NOPASSWD:ALL
        ssh_authorized_keys:
          - ${trimspace(tls_private_key.k3s_nodes_ssh_key.public_key_openssh)}
      runcmd:
        - ["curl -sfL https://get.k3s.io | K3S_URL=https://${element(split("/", var.k3s_node_1_ip_addr), 0)}:6443 K3S_TOKEN=${random_password.k3s_node_token.result} sh -"]
    EOF

    file_name = "k3s-worker-2-cloud-init.yaml"
  }
}
