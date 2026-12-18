# Dirty Wrap (CVE-2026-145930) — close it in 2 lines

**Video:** [Ubuntu Hasn't Fixed This Yet. I Did. 2 Lines.](https://youtu.be/HqrHZIBY8ME)  
**Tested on:** Ubuntu 24.04 LTS, official cloud image, kernel `6.8.0-155-generic` — our own lab machine, 18 Dec 2026.

## What it is
A bug in the Linux kernel TLS module (`tls`, also called kTLS), present since kernel 4.20 (2018).
Anyone who gets inside the machine with a normal account can become **root** (the owner of the machine).
Attack code is public.

## Fix status (checked 18 Dec 2026)
| Distro | Status |
|---|---|
| Debian | **Fixed** in security updates — just update and reboot |
| Ubuntu | **No fix yet** — use the mitigation below |
| Red Hat (RHEL 8/9/10) | **No fix yet** — the mitigation below is Red Hat's own |

Check the current status before you start: links in [Sources](#sources).

## Who needs this
You run Linux yourself: a rented server / VPS, a Raspberry Pi, a home server, a Linux PC.
NAS or router? You don't get a command line there: install the firmware update as soon as it comes out.

---

## Step 1 — Get to the command line
- Linux PC: press `Ctrl` + `Alt` + `T`
- Rented server: open PowerShell (Windows) or Terminal (Mac) and connect:
```
ssh user@your-server-address
```
Your password is invisible while you type. That's normal.

## Step 2 — Which kernel are you running?
```
uname -r
```
Write the number down. When the real fix arrives, this number changes.

## Step 3 — Is the door open?
```
lsmod | grep -w tls
```
- You see `tls` → the vulnerable module is loaded right now.
- You see nothing → it is not loaded now, but Linux can load it on request. Do step 4 anyway.

## Step 4 — The two lines
```
echo "install tls /bin/true" | sudo tee /etc/modprobe.d/tls-blacklist.conf
```
```
echo "blacklist tls" | sudo tee -a /etc/modprobe.d/tls-blacklist.conf
```
- `echo` writes a sentence; `sudo tee` saves it into a system settings file as administrator (that's why it asks your password).
- `install tls /bin/true` = whenever anything asks to load `tls`, run `/bin/true` instead — a program that does nothing.
- `-a` = add to the file, don't overwrite it. `blacklist tls` = never load it automatically.

Check the file:
```
cat /etc/modprobe.d/tls-blacklist.conf
```
You must see exactly these two lines:
```
install tls /bin/true
blacklist tls
```

## Step 5 — Restart
```
sudo reboot
```
The module is already in memory: the file works from the next start. On a server, pick a quiet moment (about one minute offline). Then log in again (step 1).

## Step 6 — Check
```
lsmod | grep -w tls || echo "tls: NOT LOADED"
```
Expected result: `tls: NOT LOADED`. The door is closed.

## Force test (optional)
```
sudo modprobe tls; lsmod | grep -w tls || echo "tls: STILL NOT LOADED"
```
Expected result: `tls: STILL NOT LOADED` — not even the administrator can load it.

## What it costs
Kernel TLS acceleration (a speed feature) stays off. Normal HTTPS keeps working: in our test the website answered before and after.

---

## When your distro releases the fix
```
sudo apt update
sudo apt upgrade
sudo reboot
uname -r
```
If the number changed, the new kernel is in. Want kernel TLS acceleration back? Remove the file and reboot:
```
sudo rm /etc/modprobe.d/tls-blacklist.conf
sudo reboot
```
(Red Hat: use `sudo dnf update` instead of the two `apt` lines.)

## Sources
- Ubuntu CVE tracker: https://ubuntu.com/security/CVE-2026-145930
- Red Hat (status and mitigation): https://access.redhat.com/security/cve/CVE-2026-145930
- Debian security tracker: https://security-tracker.debian.org/tracker/CVE-2026-145930

Defensive education. Only change systems you own or manage.
