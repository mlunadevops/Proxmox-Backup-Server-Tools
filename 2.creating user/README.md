
# TECHNICAL LOG & AUTOMATION ENGINEERING GUIDE

## PBS Service Account Creator (This script must be run on Proxmox Backup Server.)
**CCNP Miguelangel Luna**

---

## CONTENT:



## 1. Introduction and Theoretical Framework

**Service Account or API Token in (PBS):** being associated with a datastore is mainly needed to enable secure authentication and automation of external systems (such as Proxmox VE, Terraform scripts, monitoring tools, or CI/CD pipelines) without having to use the credentials of a human user (such as root@pam).

This script automates the creation of a Service Account within Proxmox Backup Server (PBS). It is designed to follow the principle of **"least privilege,"** creating a dedicated user with access only to a specific datastore rather than using the administrative root account. 

This script creates a service account inside PBS, creating a dedicated user with specific access to the datastore created in [step 1 1.prepare disks](https://github.com/mlunadevops/Proxmox-Backup-Server-Tools/tree/main/1.prepare%20disks) .



**Script Description:** PBS Service Account Creator.

**Variables:**

**NEW_USER:** Defines the user, appends **@pbs** to this to place the user.

**DATASTORE:** Specifies which storage folder the user is allowed to access.

**NEW_PASS:** Password. The **-s flag** ensures the password doesn't leak in the terminal history.

Key Functionalities

**Identity Management:** Creates a new user within the internal **PBS realm (@pbs)**.

**Secure Input:** Uses the -s flag for the password prompt, ensuring the password is not visible on the screen while the user types it.

**ACL (Access Control List):** Automatically assigns the **DatastoreBackup role** to the new user.

**Path Mapping:** Correctly maps the permission to the internal PBS path format: /datastore/DATASTORE_NAME.

Use Case:

Use this script when you need to connect a Proxmox VE (PVE) node to your Backup Server. Instead of sharing the master password, you create a unique user for that specific node and its designated storage.

https://github.com/mlunadevops/Proxmox-Backup-Server-Tools/tree/main/1.prepare%20disks

## Logic & Flow:

The script uses these variables to perform two main actions:

**User Creation:** Uses **$NEW_USER** and **$NEW_PASS** to register the account.

**Permission Assignment:** Uses **$DATASTORE** and **$NEW_USER** to link the account to a specific storage area with the DatastoreBackup role.

![PBS script](images/createuser.svg)

## 2. IMPLEMENTATION:

**2.1) Create the working folder and enter it::**

```text
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mlunadevops/Proxmox-Backup-Server-Tools/main/2.creating%20user/user.sh)"
```

![Create User](images/01Createuser.png)

A user provisioned in the **dtdevops** datastore:

![Usuario Creado](images/Userprovisioning.png)

User permissions on the datastore

![Permisos de Usuario](images/Userpermissions.png)

----------------------------------------------------------------------------------------------------------------------------------------------
