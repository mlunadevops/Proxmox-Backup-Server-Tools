# TECHNICAL LOG & AUTOMATION ENGINEERING GUIDE

## Configuring PBS From Scratch (This script must be run on Proxmox Backup Server.)
## Automated ZFS Pool & PBS Datastore Creator
**Miguelangel Luna**
---

## CONTENT:

| Case | Title | Description |
| :--- | :--- | :--- |
| **01** | [Claude & n8n AI Agents](./case-01-Google-Auth/) | Agentes Claude . |

[Comunity Scripts](https://community-scripts.org/scripts/post-pbs-install?id=post-pbs-install&category=Proxmox%20&%20Virtualization=)

## 1. Introduction and Theoretical Framework:

**This scripts (prepare.sh)**: create a datastore and prepare the physical disk in **RAID 1** or alone if you want.

This script streamlines the post-installation storage setup for Proxmox Backup Server. It detects the system disk to prevent accidental wipes, configures ZFS (Single or Mirror), and integrates the new storage directly into the PBS management system.

## Context and problem:

On a newly installed PBS server, backup storage must be configured manually:

**1)** Identify the system disk so as not to delete it by mistake.

**2)** Format the data disks.

**3)** Create a ZFS pool (single or mirror).

**4)** Apply optimizations for backup workloads.

**5)** Register the datastore in PBS.

**6)** Configure the notification email for root@pam.

This process is repetitive, prone to human error (especially the risk of deleting the OS disk), and not standardized across installations. The script automates the entire flow with prior security validations.

## Variables (User Input):

Variable	Origen	Descripción	Ejemplo / Valores:

**EMAIL:**	Notification email assigned to root@pam  admin@dominio.com.

**DISK_A_RAW:**	First physical disk for the ZFS pool.  

**DISK_B_RAW:** "Enter SECOND disk for Mirror:"	Segundo disco para MIRROR. Vacío → SINGLE	sdc, vacío.

**POOL_NAME:**	Nombre del pool ZFS y del datastore PBS	ZFSgalacpool.

## Key Funcionalities:

**Intelligent OS Detection:** Uses **lsblk** and **findmnt** to identify the physical disk hosting the root partition (even on LVM) to ensure it is never formatted by mistake.

**Flexible Redundancy:** Supports both Single Disk (no redundancy) and Mirror (RAID 1) configurations based on user input.

**Proxmox Integration:** Automatically updates the root user's email and registers the new ZFS pool as a PBS Datastore using the proxmox-backup-manager CLI.

**ZFS Optimization:** Applies best-practice settings, including lz4 compression and atime=off for improved performance.

## Use Case:

Use this script when you need to connect a Proxmox VE (PVE) node to your Backup Server. Instead of sharing the master password, you create a unique user for that specific node and its designated storage.

## Logic & Flow:

**System Identification:** It finds the /dev/ path of the OS drive (obtiene los discos fisicos disponibles en el PBS).

**User Input:** Prompts for notification email, disk identifiers (e.g., sdb, sdc), and the desired pool name.

**Safety Validation:** Blocks the script if the user selects the OS drive or tries to mirror a disk to itself.

**Disk Preparation:** Uses wipefs to clear existing signatures/partitions.

**Creation & Tuning:** Creates the ZFS pool with ashift=12 (standard for modern 4K sector drives).

**Verification:** Checks the health of the pool and confirms registration within the PBS environment.

Script detects and displays the available physical disks in PBS, allows you to create a **RAID 1** in software with the disks you specify, and will create a **ZFS datastore** (the place where backups will be stored). The variables that the user must add are:

Script Overview (prepare.sh): Automated ZFS Pool & PBS Datastore Creator:

![Prepare Disk](images/preparedisk.svg)


## 2. IMPLEMENTATION:

The script is designed for Proxmox Backup Server (PBS) and will give options to Disable the Enterprise Repo, Add/Correct PBS Sources, Enable the No-Subscription Repo, Add Test Repo, Disable Subscription Nag, Update Proxmox Backup Server and Reboot PBS:

**2.1)** Run the following command:

```text
bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/post-pbs-install.sh)"
```

![PBS Post-Install](images/01PBS.png)

**2.2) This scripts (prepare.sh), create a datastore and prepare the physical disk in RAID 1 or alone if you want.**

```text
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mlunadevops/Proxmox-Backup-Server-Tools/main/1.prepare%20disks/prepare.sh)"
```
![Implementar Datastores](images/02curl.png)

## 3. USER OUTPUTS:

Pantallas:
3.1) Displays the available physical disks.

 <img width="576" height="240" alt="image" src="https://github.com/user-attachments/assets/3f83d1ed-9d16-4df8-a5fe-bc8860eea372" />

 3.2) Requests the variables:

EMAIL: The email address where Proxmox Backup Server (PBS) will send alerts.

DISK_A_RAW: The identifier of the first physical disk you want to use.

DISK_B_RAW The identifier of the second disk (only if creating a Mirror).

POOL_NAME: A custom name for your new ZFS storage pool and PBS datastore.

<img width="649" height="333" alt="image" src="https://github.com/user-attachments/assets/99cede99-7303-443e-9109-e6b02d58f254" />


Nota: Al escoger un solo disco por ejemplo sda



