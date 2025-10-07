proxmox_api_url = "https://192.168.0.15:8006/api2/json"
proxmox_user = "root@pam"
proxmox_node = "pve"
proxmox_storage = "local-lvm"
cloud_image_url = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
proxmox_ssh_host = "192.168.0.15"
tmp_dir = "/tmp/proxmox-import"
tmp_filename = "jammy-server-cloudimg-amd64.img"
vm_name = "ubuntu-cloud-template"
vmid = 9000
proxmox_bridge = "vmbr0"

# adjust disk size as needed
disk_size_gb = 8
vm_cores = 2
vm_memory_mb = 2048
k3s_cloud_init_user = "ubuntu"