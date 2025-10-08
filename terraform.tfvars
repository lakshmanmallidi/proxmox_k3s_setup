proxmox_api_url = "https://192.168.0.15:8006/api2/json"
proxmox_user = "root@pam"
proxmox_node = "pve"
proxmox_storage = "local-lvm"

# cloud template vars
cloud_image_url = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
vm_template_name = "ubuntu-cloud-template"
vm_template_vmid = 9000
proxmox_bridge = "vmbr0"
disk_size_gb = 8
vm_cores = 1
vm_memory_mb = 1024
k3s_cloud_init_user = "ubuntu"

# k3s all nodes
network_gateway = "192.168.0.1"
 
# k3s node 1
k3s_node_1_name = "k3s-node-1"
k3s_node_1_vmid = 9001
k3s_node_1_ip_addr = "192.168.0.16/24"

# k3s node 2
k3s_node_2_name = "k3s-node-2"
k3s_node_2_vmid = 9001
k3s_node_2_ip_addr = "192.168.0.17/24"

# k3s node 3
k3s_node_3_name = "k3s-node-3"
k3s_node_3_vmid = 9001
k3s_node_3_ip_addr = "192.168.0.18/24"
