# TECHNICAL LOG & AUTOMATION ENGINEERING GUIDE

## Proxmox VE to PBS Linker "(This script is run on the Proxmox Server PVE)".
**Miguelangel Luna**
---

## CONTENT:

[Comunity Scripts](https://community-scripts.org/scripts/post-pbs-install?id=post-pbs-install&category=Proxmox%20&%20Virtualization=)

## 1. Introduction and Theoretical Framework

**Requirement: obtain the Fingerprint from the Proxmox Backup Server PBS**

![PBS Fingerprint](images/01PBSregister.png)

Script Description: Proxmox VE to PBS Linker, este script corre en PVE (Promox Server).

This script automates the process of connecting a Proxmox Virtual Environment (PVE) node to a Proxmox Backup Server (PBS). Instead of manually navigating the Web GUI, this script uses the pvesm (Proxmox External Storage Manager) command-line tool to establish a secure link between the two systems.

## Context and problem:



## **Variables (User Input):**

**PBS_IP:** Captures the IP of Proxmox Backup Server.

**STORE:**  Points PVE to the correct backup destination (Datastore).

**FINGERPRINT:** Provides the SHA-256 SSL certificate string. Ensures the connection is secure and encrypted.

**PBS_USER:** Identifies the service account being used (usually user@pbs).

**PASS:** Stores the account's password securely, Grants access to the Datastore for writing/reading backups.

**STORAGE_ID:** Hardcoded as "Servidor-PBS",Sets the Local Name that will appear in the Proxmox VE "Storage" list.

## **Key Functionalities:**

**Interactive Configuration:** Prompts the user for the PBS IP, Datastore name, and the unique SSL Fingerprint for a secure handshake.

**Credential Security:** Uses read -s to capture the password, ensuring it is not printed to the terminal screen during input.

**Automated Storage Registration:** Executes pvesm add pbs, which handles the backend configuration and creates the storage entry (ID: Servidor-PBS) in PVE.

**Status Verification:** Runs a post-execution check using pvesm status to confirm the new storage is online and reachable.

Why use this?

Linking a Backup Server is a critical step for **Disaster Recovery**. This script ensures that all required parameters (especially the long Fingerprint string) are entered correctly, reducing the risk of manual configuration errors.

## Use Case:

Use this script when you need to link a **PBS** instance to a **PVE cluster as a backup storage**. It automates pvesm add pbs using a specific datastore, a dedicated PBS user, and the server's TLS fingerprint—then verifies the storage is active.

## Logic & Flow:

![PBS Post-Install](images/autoregister.svg)

## 2. IMPLEMENTATION:

The script is designed for Proxmox Backup Server (PBS) and will give options to Disable the Enterprise Repo, Add/Correct PBS Sources, Enable the No-Subscription Repo, Add Test Repo, Disable Subscription Nag, Update Proxmox Backup Server and Reboot PBS:

**2.1)** Run the following command:

```text
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mlunadevops/Proxmox-Backup-Server-Tools/main/3.autoregister/autoregister.sh)"
```

## 3. USER OUTPUTS:

![PBS Fingerprint](images/01PBSautoregister.png)







