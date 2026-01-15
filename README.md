# Self-Hosted Sentry Deployment on Azure VM

Provisioned a VM on Azure with Terraform, and deployed a self-hosted Sentry application with Ansible.

These folders include all the infrastructure and automation needed for the setup:

- Provision a virtual machine using Terraform
- Deploy a self-hosted Sentry instance using Ansible
- Automated log rotation and archival for application logs

## Prerequisites

Before you start, make sure you have the following installed:

- **Terraform**
- **Azure CLI**
- **Azure Virtual Machine**
- **Ansible**

## Terraform

### Terraform File Structure

```
self-hosted-sentry/
└── terraform/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── terraform.tfvars
```

### Apply the files

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

## Ansible – Configuration Management

Ansible is used to automate and deploy the self-hosted Sentry application on Azure VM. The playbook performs system setup, installs dependencies, and starts Sentry docker containers.

### Sentry

These are the minimum requirements to run the self-hosted Sentry deployment:

- **CPU:** 4 cores
- **RAM:** 32 GB
- **Disk Space:** 20 GB Free Disk Space

### Ansible File Structure

```
self-hosted-sentry/
└── ansible-automation/
    ├── vars.yml
    ├── secrets.yml
    ├── inventory.ini
    ├── playbook.yml
    └── templates/
        ├── sentry_config_block.j2
        └── sentry_url_block.j2
```

### Generate an encrypted file using Ansible Vault

```bash
cd ansible-automation

ansible-vault create secrets.yml
```

You will be prompted to enter a Vault password.

### Add the Sentry admin credentials inside:

```yaml
sentry_admin_user: "admin"
sentry_admin_password: "StrongPassword123!"
sentry_admin_email: "admin@example.com"
```

Save and exit the editor.

### Run the playbook with:

```bash
ansible-playbook -i inventory.ini playbook.yml --ask-vault-pass
```

- You'll be prompted for the Vault password.
- The playbook will run all tasks, including deploying Sentry in Docker containers on the VM.
- Once completed, the Sentry admin user will be created securely on the VM.

Open a browser at `http://<vm-public-ip>:9000`, you should see the Sentry dashboard.

## Log Rotation Script

The script `app-log-rotation.sh` manages logs written continuously to `/var/log/application.log`

### Script File Structure

```
self-hosted-sentry/
└── script/
    └── app-log-rotation.sh
```

### How the Script Works

- The script monitors the log file located at `/var/log/application.log`.
- It creates an archive directory `/var/log/application/` if it does not exist.
- It copies the current log file to an archive file named with the current date (`application-DD-MM-YYYY.log`).
- After copying, the active log file is **truncated** so the application can continue writing to it without interruption.
- The archived log is then **compressed** using `gzip`.
- Older archived logs beyond the retention period are automatically deleted.

### Log Retention and Archival Logic

- **Retention period:** 5 days (added via `RETENTION_DAYS` variable)
- **Archival:** Each day's log is saved as `application-DD-MM-YYYY.log.gz` in the archive directory.
- **Cleanup:** Logs older than 5 days are automatically removed using the `find` command.

### Configure the Cron Job

The script is scheduled to run daily at 12AM via cron.

#### Making the Script Executable

```bash
sudo chmod 755 /usr/local/bin/app-log-rotation.sh
chmod +x app-log-rotation.sh
```

#### Edit root crontab

Run `sudo crontab -e` to edit the root crontab.

Add this line at the bottom:

```cron
0 0 * * * /usr/local/bin/app-log-rotation.sh
```

- `0 0 * * *` → Runs at 12:00 AM every day
- `/usr/local/bin/app-log-rotation.sh` → Full path to the script

Save and exit the editor. Cron will now run the script daily.

### Manual Testing of Log Rotation Script

**Run the script manually:**

```bash
sudo /usr/local/bin/app-log-rotation.sh
```

**Verify that:**

- A new archive file is created in `/var/log/application/` with today's date
- The original `/var/log/application.log` is **truncated** (0 bytes)
- Logs older than 5 days are removed

**Check compressed logs:**

```bash
ls -lh /var/log/application/
```

The script can be run again without affecting logs that were already archived (idempotent behavior).
