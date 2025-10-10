proxmox_api_url = "https://192.168.0.15:8006/api2/json"
proxmox_user = "root@pam"
proxmox_node = "pve"

# lvm thin storage for storing vm disk images
proxmox_lvm_storage = "local-lvm"
# local storage of type directory with snippets & import enabled
proxmox_dir_storage = "local"

# cloud template vars
cloud_image_url = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
vm_template_name = "ubuntu-cloud-template"
vm_template_vmid = 9000
proxmox_bridge = "vmbr0"
disk_size_gb = 30
vm_cores = 1
vm_memory_mb = 1024
k3s_cloud_init_user = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGODSUcP/J64SvQxegxE1E+CbC72YesNMsBQDkkolqtI lakshman@dell-laptop"

# k3s all nodes
network_gateway = "192.168.0.1"
 
# k3s node 1
k3s_node_1_name = "k3s-node-1"
k3s_node_1_vmid = 9001
k3s_node_1_ip_addr = "192.168.0.16/24"

# k3s node 2
k3s_node_2_name = "k3s-node-2"
k3s_node_2_vmid = 9002
k3s_node_2_ip_addr = "192.168.0.17/24"

# k3s node 3
k3s_node_3_name = "k3s-node-3"
k3s_node_3_vmid = 9003
k3s_node_3_ip_addr = "192.168.0.18/24"
