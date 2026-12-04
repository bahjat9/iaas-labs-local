# Lab 1 — run notes (Bahjat Khouzam, 4 December 2026)

## IP plan
| Network | Range | Used by |
|---|---|---|
| NAT (VirtualBox) | 10.0.2.0/24 | gw `enp0s3` 10.0.2.15 (DHCP) — only default route of gw |
| Host-only | 192.168.56.0/24 | host `.1`, gw `enp0s8` `.10` (bastion SSH, DNAT :80) |
| lab-dmz (internal) | 10.10.1.0/24 | gw `enp0s9` `.1`, web `.10` |
| lab-back (internal) | 10.10.2.0/24 | gw `enp0s10` `.1`, db `.10` |

The lab ranges do not overlap with my real networks (home 192.168.1.0/24, school 10.14.x.x).

## How the lab was run
1. Snapshot `lab1-base` of `ubuntu-base`, then linked clones `gw`, `web`, `db` created in the VirtualBox GUI
   (same adapters as `create_lab_vms.sh`, new MAC addresses, 1024 MB RAM, inherited 2222 port forward removed from gw).
2. One VM at a time: files copied with `scp` through the temporary host-only NIC, then
   `sudo bash ~/netplan/install_netplan.sh <role>` from the VM console, then reboot.
3. `gw/setup_gw.sh` (forwarding + nftables), `web/setup_web.sh` (Nginx + UFW), `db/setup_db.sh` (PostgreSQL + UFW).
4. `10.10.2.10 db.iaas.test` added to `/etc/hosts` on web; `psql` from web to `labdb` works.
5. Part d: UFW rule `TEMPORARY` deleted on web and db, host-only NIC removed from web and db,
   `ssh_config.example` appended to `~/.ssh/config`, `verify.sh` → 9 passed.

## Changes to the provided files
- `db/setup_db.sh`, `web/setup_web.sh`: the address check `ip -4 addr show | grep -q … || exit`
  failed randomly under `set -o pipefail` (`grep -q` exits at the first match, `ip` receives SIGPIPE,
  the pipeline returns an error). It failed on db and not on web. Fixed by using `grep … >/dev/null`.

## Break and fix
| Break | Symptom | Diagnosis | Fix |
|---|---|---|---|
| `nft flush chain inet filter forward` on gw | web → db:5432 timed out | forward chain empty, policy drop | `nft -f /etc/nftables.conf` |
| default via 10.10.1.254 on web | `curl`: resolving timed out | `ip route` shows the wrong gateway | `ip route replace default via 10.10.1.1` |
| UFW 5432 from 10.10.1.99 on db | web → db:5432 timed out | `ufw status` shows the wrong source | rule back to 10.10.1.10 |

After the three repairs `verify.sh` → 9 passed, 0 failed (`verify_output.txt`).

## Other problems met
- gw: `netplan try` timed out and reverted (no IPv4 on enp0s3) → `sudo netplan apply`.
- `lab-*` SSH aliases only exist on the host: run `verify.sh` and `ssh lab-…` from Git Bash on the host, not inside a VM.
