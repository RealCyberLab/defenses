# Use-After-Rebirth (CVE-2026-143466)

The kit from the video **"You Updated Ubuntu. The Door Stayed Open."**

A normal user on a Linux machine can use an old IPv6 socket switch (`IPV6_ADDRFORM`) to reach a memory flaw in the kernel. On 27 December 2026 a fully updated Ubuntu Server 26.04 still accepted that switch.

| File | What it does |
|---|---|
| `door_check.py` | Asks your kernel one question: do you still accept the old switch? No attack code, no root needed. |
| `FIX.md` | The temporary fix, step by step, with what you should see. |
| `UNDO.md` | The way back. |
| `create_lab.ps1` | Builds the same disposable lab in VirtualBox on Windows. |

## Check your machine

```bash
python3 door_check.py
```

- `DOOR: OPEN` = the kernel still accepts the old switch.
- `DOOR: CLOSED` = the kernel refuses it, or IPv6 never started.

## What I measured (27 Dec 2026, Ubuntu Server 26.04, one lab machine)

| State | Kernel | Answer |
|---|---|---|
| Fresh install | 7.0.0-48 | OPEN |
| Fully updated | 7.0.0-56 | OPEN |
| `sysctl ... disable_ipv6=1` | 7.0.0-56 | OPEN |
| `ipv6.disable=1` at boot | 7.0.0-56 | CLOSED |
| Fix removed | 7.0.0-56 | OPEN |
| Ubuntu's own fix, still in testing | 7.0.0-61 | CLOSED |

## Limits

- The check tells you whether the old switch is reachable. It does not take over the machine, and the video does not show that.
- `ipv6.disable=1` does **not** close the related flaw CVE-2026-143204. The new kernel does.
- When your distribution releases the fixed kernel: update, restart, run the check again, then undo the temporary fix.

## Build the lab (Windows + VirtualBox)

Put `create_lab.ps1` and `door_check.py` in the same folder, open PowerShell there:

```powershell
powershell -ExecutionPolicy Bypass -File .\create_lab.ps1
```

The script downloads the official Ubuntu image, checks its fingerprint, and creates one VM reachable only from your PC:

```powershell
ssh -p 2227 zero@127.0.0.1
ssh -p 2227 visitor@127.0.0.1
```

`zero` is the administrator, `visitor` is the weakest account.

- The script leaves a file named `RCL-Lab-setup.iso` next to it. It contains your lab password: don't share it, delete it when the lab is ready.
- You rebuilt the lab and SSH says the host key changed? `ssh-keygen -R "[127.0.0.1]:2227"`
- You restored a snapshot and a restart ends on a network boot screen? Power the VM off completely, then start it again.

## Sources

- Discovery: Hyunwoo Kim, "Use-After-Rebirth", oss-security mailing list, 9 December 2026
- Red Hat (documents disabling IPv6 at boot): https://access.redhat.com/security/cve/CVE-2026-143466
- Ubuntu: https://ubuntu.com/security/CVE-2026-143466
- Related flaw: https://ubuntu.com/security/CVE-2026-143204

Only change systems you own or manage.
