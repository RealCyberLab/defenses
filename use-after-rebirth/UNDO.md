# The way back

```bash
sudo rm /etc/default/grub.d/99-rcl-rebirth.cfg
sudo sed -i --follow-symlinks 's/^#\(\s*listen \[::\]\)/\1/' /etc/nginx/sites-enabled/default
sudo nginx -t
sudo update-grub
sudo reboot
```

Skip the two nginx lines if you don't run nginx.

Do this **after** your distribution gives you the fixed kernel. Then check:

```bash
uname -r
python3 door_check.py
```

`DOOR: CLOSED` with IPv6 on means the new kernel is doing the job.
