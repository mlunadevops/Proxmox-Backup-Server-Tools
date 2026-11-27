
# TECHNICAL LOG & AUTOMATION ENGINEERING GUIDE

## PBS Service Account Creator
**CCNP Miguelangel Luna**

---

## CONTENIDOS:

| Case | Title | Description |
| :--- | :--- | :--- |
| **01** | [Claude & n8n AI Agents](./case-01-Google-Auth/) | Agentes Claude . |

[Google](https://www.google.com)

## 1. Introduction and Theoretical Framework

This script automates the creation of a Service Account within Proxmox Backup Server (PBS). It is designed to follow the principle of **"least privilege,"** creating a dedicated user with access only to a specific datastore rather than using the administrative root account.

Este script crea una cuenta de servicio dentro de PBS, creando un usuario dedicado con acceso especifico al datastore creado en el paso 1.



## 2. Topology and BGP Neighbor Establishment

![BGP WEIGTH](images/01Topologia.jpg)

## 3. IMPLEMENTATION:

**Parts 1 and 2:** Create a Python virtual environment (venv).
We are going to create an "isolated space" to install pyATS without affecting the VM's base system.

**1.1) Create the working folder and enter it::**

```text
python3 -m venv csr1kv
```

**1.2) Enter the virtual environment:**

```text
cd csr1kv
```

**Part 3:** Use the pyATS Testing Library

**3.1) Install pyATS**

Inside the virtual environment (make sure you see (csr1kv) in your terminal), run:

```text
pip3 install pyats[full]
```


**3.2) Verify the installation**

Verify that it was installed correctly by running:

```text
pyats --help
```










----------------------------------------------------------------------------------------------------------------------------------------------


Script Description: PBS Service Account Creator (este script corre en PBS)


Variables:

NEW_USER: Defines the name of the identity. The script appends @pbs to this to place the user in the internal authentication realm.
DATASTORE Specifies which storage folder the user is allowed to access.
NEW_PASS: Captures the secret string used for authentication. The -s flag ensures the password doesn't leak in the terminal history

Key Functionalities

Identity Management: Creates a new user within the internal PBS realm (@pbs).

Secure Input: Uses the -s flag for the password prompt, ensuring the password is not visible on the screen while the user types it.

ACL (Access Control List) Configuration: Automatically assigns the DatastoreBackup role to the new user.

Path Mapping: Correctly maps the permission to the internal PBS path format: /datastore/DATASTORE_NAME.

Use Case
Use this script when you need to connect a Proxmox VE (PVE) node to your Backup Server. Instead of sharing the master password, you create a unique user for that specific node and its designated storage.

Logic & Flow
The script uses these variables to perform two main actions:

User Creation: Uses $NEW_USER and $NEW_PASS to register the account.

Permission Assignment: Uses $DATASTORE and $NEW_USER to link the account to a specific storage area with the DatastoreBackup role.
