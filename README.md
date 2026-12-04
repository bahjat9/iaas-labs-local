# iaas-labs-local — Bahjat Khouzam

EPITA Bachelor S5 — **L3 IaaS Deployment (Local)**. Cloud IaaS concepts rebuilt on a laptop
with free software (VirtualBox, Ubuntu Server 24.04, nftables, UFW, Nginx, PostgreSQL).

| Folder | Lab | Content |
|---|---|---|
| [`lab0-local-environment/`](lab0-local-environment/) | Lab 0 — base VM | `ubuntu-base` VM: NAT + host-only NICs, post-install, SSH keys only, snapshot `clean-install` |
| [`lab1-local-network/`](lab1-local-network/) | Lab 1 — multi-VM network | `gw` (router, NAT, firewall, bastion), `web` (Nginx, DMZ), `db` (PostgreSQL, backend) |

Lab 1 result: `verify.sh` — **9 passed, 0 failed, 0 warnings** (see
[`lab1-local-network/verify_output.txt`](lab1-local-network/verify_output.txt) and
[`lab1-local-network/RUN_NOTES.md`](lab1-local-network/RUN_NOTES.md)).

## Host used
Lenovo ThinkPad T14 Gen 3 — Windows 11, 16 GB RAM, VirtualBox 7.2.4. Scripts that run on the host
were executed from Git Bash.

## Secrets
No private keys, passwords, `.vdi` or `.vbox` files are committed (see `.gitignore`).
The PostgreSQL password is only typed at the `setup_db.sh` prompt.
