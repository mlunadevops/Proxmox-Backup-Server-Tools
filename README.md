# Documentacion

## CONTENIDOS:

| Case | Title | Description |
| :--- | :--- | :--- |
| **01** | [Prepare Disks](./1.prepare disks/) | Crear arreglo de discos RAID . |
| **02** | [Packet Tracert & VS CODE](./case-02-PT-MCP-VS-Code/) | Conecta Packet Tracert con MCP |
| **03** | [Conectar Chatbox usando Openrouter](./case-03-Chatbox-Openrouter-MCP/) | Conecta Chatbox   |
| **04** | [GNS3 AI](./case04-GNS3-AI/) | Conexion GNS3 MCP. |
| **05** | [MCP Servers](./case05-MCP-Servers/) | MCP Servers Foundations |
| **06** | [Dockers](./case06-Dockers/) | Dockers Foundations |
| **07** | [Generar un Archivo Word desde Markdown usando Phyton](./case-03-Markdown-Word-Using-Phyton/) | Convierte un MD a Word usando Phyton |
| **08** | [Generar Docker Cisco Ansible IOS](./case-08-Docker-Cisco-Ansible-IOS/) | Convierte un MD a Word usando Phyton |





# Proxmox-Backup-Server-Tools

Script Overview: Automated ZFS Pool & PBS Datastore Creator
This script streamlines the post-installation storage setup for Proxmox Backup Server. It detects the system disk to prevent accidental wipes, configures ZFS (Single or Mirror), and integrates the new storage directly into the PBS management system.

Key Features
Intelligent OS Detection: Uses lsblk and findmnt to identify the physical disk hosting the root partition (even on LVM) to ensure it is never formatted by mistake.

Flexible Redundancy: Supports both Single Disk (no redundancy) and Mirror (RAID 1) configurations based on user input.

Proxmox Integration: Automatically updates the root user's email and registers the new ZFS pool as a PBS Datastore using the proxmox-backup-manager CLI.

ZFS Optimization: Applies best-practice settings, including lz4 compression and atime=off for improved performance.

Workflow Logic
System Identification: It finds the /dev/ path of the OS drive.

User Input: Prompts for notification email, disk identifiers (e.g., sdb, sdc), and the desired pool name.

Safety Validation: Blocks the script if the user selects the OS drive or tries to mirror a disk to itself.

Disk Preparation: Uses wipefs to clear existing signatures/partitions.

Creation & Tuning: Creates the ZFS pool with ashift=12 (standard for modern 4K sector drives).

Verification: Checks the health of the pool and confirms registration within the PBS environment.
