# S01 — Server access on Yandex Cloud

Create the course VM in Compute Cloud and verify key-based SSH access from the Mac. Start after [S00](ROADMAP.md#s00-hosting-selection) is complete. Work through one step at a time and check the expected result before moving on.

## VM configuration

| Setting | Value |
| --- | --- |
| Name | `learn-devops` |
| Region and availability zone | Russia, `ru-central1-d` |
| Image | Ubuntu 24.04 LTS |
| Platform | Intel Ice Lake (`standard-v3`), x86-64 |
| Compute | 2 vCPUs at a 50% baseline, 4 GB RAM |
| Boot disk | 30 GB network HDD |
| Preemptible | Off |
| Public IPv4 | Automatically assigned |
| Linux user | `devops` |

The console estimate is approximately RUB 2,300 for a month of continuous operation, including the HDD and public IPv4. To save on compute between sessions, use **Stop** in the Compute Cloud console and wait for `STOPPED`. The disk remains attached and billable. On the next start, check the new public IPv4 before connecting over SSH. Make it static before pointing project DNS at it in S03. A static address stays assigned across stops and is billed at the inactive rate while the VM is stopped. [Stop and start a VM](https://yandex.cloud/ru/docs/compute/operations/vm-control/vm-stop-and-start) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip) · [Static IP procedure](https://yandex.cloud/ru/docs/compute/operations/vm-control/vm-set-static-ip)

## 1. Prepare the SSH public key on the Mac

Use the existing Ed25519 key pair. This command copies the public key to the clipboard for use in the VM form.

```sh
pbcopy < ~/.ssh/id_ed25519.pub
```

The public key should start with `ssh-ed25519`. Keep the private key at `~/.ssh/id_ed25519` on the Mac. The server uses the public key to verify that the client holds the matching private key. [SSH keys and connection](https://yandex.cloud/en/docs/compute/operations/vm-connect/ssh)

## 2. Configure the network and create the VM in the console

1. In the project folder, use a VPC subnet in `ru-central1-d`. If there is no suitable subnet, create one in that zone before configuring the VM.
2. In the same VPC, create a security group named `learn-devops-ssh`. Allow inbound TCP port `22` from the Mac's current public IPv4 with a `/32` mask. This mask matches one address. Allow outbound traffic to `0.0.0.0/0` so the VM can reach package repositories.
3. In **Compute Cloud → Virtual machines → Create virtual machine**, enter the configuration above. Select the subnet and attach the new security group as the VM's only group. In **Access**, select **SSH key**, enter `devops`, and supply the public key. Review the estimate, then create the VM.

Success means the console shows the VM as `RUNNING` and its network interface has a public IPv4 address. Locate that address on the VM page. [Create a Linux VM](https://yandex.cloud/ru/docs/compute/operations/vm-create/create-linux-vm) · [Create a security group](https://yandex.cloud/ru/docs/vpc/operations/security-group-create)

## 3. Verify SSH access and inspect the server

From the Mac terminal, replace `PUBLIC_IP` with the public address shown in the console. `-i` selects the private key file, and `IdentitiesOnly=yes` limits which identities the SSH client offers.

```sh
ssh -o IdentitiesOnly=yes -i ~/.ssh/id_ed25519 devops@PUBLIC_IP
```

On the first connection, compare the SSH host key fingerprint in the terminal with the matching fingerprint in the VM's serial port output before accepting it. This verifies the server's identity. If the connection times out, check the VM state, its public address, and the security group's source address. If SSH reports `Permission denied (publickey)`, check the login and the key selected on each side. [Verify the host key](https://yandex.cloud/en/docs/compute/operations/vm-connect/ssh)

In the remote shell, run the following commands yourself. `whoami` should show `devops`, and `/etc/os-release` should identify Ubuntu 24.04 LTS. The last command lists listening TCP sockets and their processes.

```sh
whoami
cat /etc/os-release
sudo ss -lntp
```

## Completion

Record the successful SSH login, Ubuntu release, and listening services in [PROGRESS.md](PROGRESS.md). Record the VM's public IPv4 and the intended project domain or subdomain, or record that a domain is still needed. Mark S01 complete in [ROADMAP.md](ROADMAP.md#s01-server-access), then set the checkpoint to S02 with status `Pending`.
