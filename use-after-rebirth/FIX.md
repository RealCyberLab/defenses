# The fix (temporary, until the new kernel reaches you)

Tested on Ubuntu Server 26.04, kernel 7.0.0-56, with nginx.

**Stop here if** your server really needs IPv6, or if IPv6 is the only way you reach it. You would lock yourself out.

## 1. Write down how it works now

```bash
curl -I http://localhost
```

You should see `200 OK`.

## 2. Tell nginx to stop asking for IPv6

Only if you run nginx. Without this step it won't start after the restart.

```bash
grep -rn '\[::\]' /etc/nginx/sites-enabled/
sudo sed -i --follow-symlinks 's/^\(\s*listen \[::\]\)/#\1/' /etc/nginx/sites-enabled/default
sudo nginx -t
```

You should see `test is successful`. If `grep` showed other files, repeat the `sed` line on each of them. Other services that listen on IPv6 need the same care: `sudo ss -tlnp | grep '\['`

## 3. One sentence in the boot settings

```bash
echo 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT ipv6.disable=1"' | sudo tee /etc/default/grub.d/99-rcl-rebirth.cfg
sudo update-grub
```

## 4. Restart

```bash
sudo reboot
```

## 5. Check

```bash
grep -o ipv6.disable=1 /proc/cmdline
curl -I http://localhost
python3 door_check.py
```

You should see `ipv6.disable=1`, `200 OK` and `DOOR: CLOSED`.

## Why the famous line is not enough

`sysctl -w net.ipv6.conf.all.disable_ipv6=1` removes the addresses. The IPv6 code is still there, and the check still answers `OPEN`.
