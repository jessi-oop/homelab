# Linux Home Lab: KVM / Libvirt Server Environment

A local virtualization lab running on an Ubuntu host using **KVM/QEMU** and **libvirt**, built to practice Linux system administration across both **RHEL-based (Rocky Linux)** and **Debian-based (Ubuntu Server)** environments.

---

## 1. Host Architecture & Resource Allocation

* **Host OS:** Ubuntu Desktop
* **Hypervisor:** KVM / QEMU (`libvirt`)
* **Management Tools:** `virsh`, `virt-install`, `virt-manager`
* **Host RAM:** 16 GB total (8 GB budgeted for concurrent VMs)
* **CPU**: i5-1235U, 10 cores
* **Disks**: 1TB NVMe
* **VM Disks**: `/var/lib/libvirt/images`
* **Virtual Network:** `default` NAT (`192.168.122.0/24`)

### Virtual Machine Inventory

| VM Name | Operating System | vCPUs | RAM | Disk (`qcow2`) | IP Address | Baseline Snapshot |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `srv1` | Ubuntu Server (LTS) | 2 | 2048 MB | 20 GB | `192.168.122.*/24` | `fresh-install` |
| `srv2` | Rocky Minimal | 2 | 2048 MB | 20 GB | `192.168.122.*/24` | `fresh-install` |

---

## 2. Lab Provisioning Summary

### Host Prerequisites
Configured user permissions and enabled the default libvirt NAT network:
```bash
sudo usermod -aG libvirt,kvm $USER
sudo virsh net-start default
sudo virsh net-autostart default
```

### VM Setup & Baseline Configuration
1. Provisioned `srv1` (Server ISO) and `srv2` (Rocky Minimal ISO) with **2 vCPUs**, **2 GB RAM**, and **20 GB** thin-provisioned `qcow2` disks.
2. Set hostnames(srv1, srv2), enabled networking on boot (networking uses DHCP on the default NAT network), created non-root `sudo` admin accounts, and enabled **OpenSSH Server** for remote CLI management.
3. Updated all system packages (`dnf update` / `apt upgrade`) and captured clean fresh install snapshots (`fresh-install`) while powered off to allow rapid rollback during lab exercises.

---

## 3. Operations & Management Runbook

### Lifecycle Management (`virsh`)
```bash
# List all VMs and current states
virsh list --all

# Start a VM
virsh start srv1
virsh start srv2

# Graceful shutdown
virsh shutdown srv1
virsh shutdown srv2

# Force power off (emergency only)
virsh destroy srv1
```

### Networking & Remote Access
```bash
# Retrieve assigned DHCP IP addresses
virsh domifaddr srv1
virsh domifaddr srv2

# Connect via SSH from host
ssh <username>@192.168.122.x

# Connect via serial console (exit with Ctrl + ])
# Serial console enabled via kernel args: grubby on Rocky, and /etc/default/grub + update-grub on Ubuntu
virsh console srv1
```

### Snapshot & Rollback Workflow
```bash
# List existing snapshots
virsh snapshot-list srv1

# Create a new checkpoint
virsh snapshot-create-as srv1 <snapshot-name>

# Run before reverting 
virsh destroy srv1
 
# Revert to clean baseline
virsh snapshot-revert srv1 fresh-install
```

## 4. Problems Encountered

* Grew the ubuntu partition and deleted windows for the host laptop (from approximately 220GB to 930GB) using GParted (backups first, verify via md5, and rclone check)
* `virsh` could not see the VM's until LIBVIRT_DEFAULT_URI=qemu:///system was set
* Install choices: plain ext4 and LVM off for srv1, default Rocky LVM with XFS for srv2, kdump off to save ram, virtio NIC, and BIOS firmware so internal snapshots work
* Mistake in naming hostname for Ubuntu server. Ubuntu server was named ubuntu-1 but Rocky server was name srv2. Fixed by re-setting the hostname for Ubuntu server to srv1 to keep consistency between servers and documentation.
* srv2 booted 90s slower compared to srv1: serial-getty was enabled as ttySO (letter O) instead of ttyS0 (zero), so systemd waited for a device that does not exist. Found by using journalctl and critical-chain; fixed by disabling the non-existent device.
* Handed console setup for both servers to kernel args (console=ttyS0,115200)