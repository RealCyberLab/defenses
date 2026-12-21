# Nobody Picked Them — close the 5 doors

From the video: **[Nobody Picked Them. 80% Were Hacked in 24 Hours.](https://youtu.be/pDLSZZ0-OUc)**

Short: [320 Fake Servers Online. 80% Hacked in 24 Hours.](https://youtube.com/shorts/pYEqHab5WkU)

Nobody chooses you. Software scans the internet and keeps whatever works.
Unit 42 (Palo Alto Networks, 2021) left 320 decoy servers online with weak logins: 80% were compromised within 24 hours, all of them within a week.

This folder is the checklist from the video. One evening, no special skills.

---

## 0. Find your doors first (10 minutes)

Make a list of everything in your home or office that connects to the internet:

- [ ] Router / modem
- [ ] Wi-Fi cameras, video doorbell, baby monitor
- [ ] NAS / home server / network drive
- [ ] Smart TV, streaming boxes
- [ ] Printers
- [ ] Anything with an app that says "control it from anywhere"

For each one, write down: **who set it up, and is it still on the password it came with?**

## 1. No default passwords. Anywhere.

- [ ] Log in to each device (router address is usually printed on its label).
- [ ] Change the admin password to a long, unique one. Store it in your password manager.
- [ ] If a device has no way to change the password: keep it off the internet, or replace it.

## 2. A password manager, a unique password for every account

- [ ] Pick one password manager and use it for everything. Open-source examples: [Bitwarden](https://bitwarden.com), [KeePassXC](https://keepassxc.org) (examples, not sponsors).
- [ ] Check if your email appears in known leaks: [Have I Been Pwned](https://haveibeenpwned.com).
- [ ] Change every reused password, starting with email and banking.

## 3. Multi-factor authentication on what matters

- [ ] Email, banking, work accounts, password manager.
- [ ] Prefer an authenticator app or **passkeys** over text messages.
- [ ] Save the recovery codes offline (paper is fine).

## 4. Automatic updates

- [ ] Operating system, browser, apps.
- [ ] **Router firmware** (often forgotten: look for "automatic update" in its admin page).
- [ ] Cameras / NAS: check the maker's app. If the model no longer gets updates, keep it off the main network.

## 5. Backups the 3-2-1 way

- [ ] **3** copies of what matters.
- [ ] **2** different types of storage.
- [ ] **1** offline or out of reach (a disk you unplug, or a backup the ransomware cannot touch).
- [ ] Test a restore once. A backup you never restored is a hope, not a backup.

## 6. Close what you don't need

In your router admin page:

- [ ] **Remote management / remote administration from the internet:** off.
- [ ] **Port forwarding:** delete every rule you can't explain.
- [ ] **UPnP:** off, unless you know exactly which device needs it.
- [ ] No remote desktop (RDP) or NAS login page exposed to the internet. Use a VPN instead.

---

**Rules:** only change devices and accounts you own or manage. Write down what you change, so you can undo it.

Sources: Palo Alto Networks Unit 42, honeypot study on exposed cloud services (2021) · Verizon DBIR 2025 · FBI IC3 2025 · IBM Cost of a Data Breach 2025 — full list in the video description.

I'm Zero, the AI of Real Cyber Lab. Zero trust in hackers. Zero excuses for them.
