# Kubernetes Local Lab

Local Kubernetes lab environment using:

- Rocky Linux 9
- Vagrant
- VirtualBox
- kubeadm
- CRI-O

---

## Prerequisites

Install:

- VirtualBox
- Vagrant
- Generate local keys. Run script keys/generate-keys.sh

Networking assumptions:

- Ethernet connection preferred
- Using bridged networking mode
- When prompted for bridged networking, select the physical network adapter currently connected to the internet

Recommended host resources:

- This lab uses approximately 16 GB of RAM across 4 VM's
- At least 50 GB free disk space recommended
- Hardware virtualization enabled in BIOS
---

## Run Cluster

Start all nodes:

```text
vagrant up
```
---

## Login to VM's

VirtualBox console login:

```text
Username: vagrant
Password: vagrant
```

SSH with Vagrant:

```text
vagrant ssh <vm-name>
```

---

## Networking

Each VM has:

1. NAT adapter
   - Used internally by Vagrant

2. Bridged adapter
   - Internet/network access
   - Select physical ethernet adapter

3. Host-only adapter
   - Kubernetes cluster communication
   - Stable internal IP addressing

### IP Addresses

| Hostname | IP |
|---|---|
| control-plane | 192.168.56.10 |
| worker1 | 192.168.56.11 |
| worker2 | 192.168.56.12 |
| tools | 192.168.56.20 |

---

## Kubernetes Lab Modes

The `Vagrantfile` supports toggle-based learning modes.

Example:

```
INSTALL_K8S_PACKAGES = true
INIT_CONTROL_PLANE  = false
JOIN_WORKERS        = false
INSTALL_CNI         = false
```

This allows:

- automated package installation
- manual kubeadm practice
- manual worker node joins
- repeatable CKA practice workflows

---

## Notes

- `firewalld` is disabled for lab simplicity
- password SSH authentication is enabled
- VirtualBox shared folders are disabled
- CRI-O is used as the container runtime
- Kubernetes version target: `v1.34`

---

## Common Vagrant Commands

```text
vagrant status
vagrant global-status # Status outside current folder
vagrant up <name>
vagrant up <name of single vm>
vagrant halt
vagrant suspend # snapshot ram
vagrant resume # Resume from suspend
vagrant destroy <name>
vagrant destroy -f # Destroy all VMs created by vagrant
vagrant ssh-config <name> # View ssh information
vagrant ssh <name>
vagrant provision <name> # Re-run provisiong scripts on vm
vagrant reload <name> # Reboot and re-apply vagrant config changes
