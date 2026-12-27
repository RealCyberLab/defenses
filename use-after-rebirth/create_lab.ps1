# Real Cyber Lab - creates a disposable Ubuntu Server 26.04 lab in VirtualBox
# Read it before you run it. It downloads one official file and creates one VM.
param(
  [string]$Name = "RCL-Lab",
  [int]$Port = 2227,
  [string]$Keyboard = "us"
)
$ErrorActionPreference = "Stop"
$vb   = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$base = "https://cloud-images.ubuntu.com/releases/resolute/release-20261212"
$file = "ubuntu-26.04-server-cloudimg-amd64.ova"
$ova  = Join-Path $PSScriptRoot $file
$iso  = Join-Path $PSScriptRoot "$Name-setup.iso"
function VB { & $vb @args; if ($LASTEXITCODE -ne 0) { throw "VirtualBox error: $args" } }

if (-not (Test-Path $vb)) { throw "VirtualBox is not installed." }
if ((& $vb list vms) -match "`"$([regex]::Escape($Name))`"") { throw "A VM named $Name already exists. Nothing changed." }

# 1. One password for both lab users: zero (admin) and visitor (no privileges)
do {
  $sec  = Read-Host "Choose a lab password (8 characters or more)" -AsSecureString
  $pass = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
  $ok   = $pass -cmatch '^[\x21-\x7E]{8,}$'
  if (-not $ok) { Write-Host "Not valid: at least 8 characters, no spaces, no accented letters. Try again." }
} until ($ok)
$pass = $pass.Replace("'", "''")

# 2. Download the official Ubuntu image and check its fingerprint
Write-Host "1/4 Downloading Ubuntu 26.04 (official image)..."
if (-not (Test-Path $ova)) {
  curl.exe -L --fail -o $ova "$base/$file"
  if ($LASTEXITCODE -ne 0) { throw "Download failed" }
}
$line = curl.exe -sL --fail "$base/SHA256SUMS" | Where-Object { $_ -match ([regex]::Escape($file) + '$') } | Select-Object -First 1
if (-not $line) { throw "Official fingerprint not found" }
if ((Get-FileHash $ova -Algorithm SHA256).Hash -ne ($line -split '\s+')[0]) { throw "The file is NOT the original. Delete it and try again." }
Write-Host "2/4 Fingerprint OK: original file"

# 3. First-boot settings: two users, a test web site, no automatic updates
$check = ""
$py = Join-Path $PSScriptRoot "door_check.py"
if (Test-Path $py) {
  $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($py))
  $check = "  - path: /usr/local/bin/door_check`n    permissions: '0755'`n    encoding: b64`n    content: $b64"
}
$user = @"
#cloud-config
hostname: rcl-lab
keyboard:
  layout: $Keyboard
users:
  - name: zero
    groups: [sudo]
    shell: /bin/bash
    lock_passwd: false
    plain_text_passwd: '$pass'
    sudo: "ALL=(ALL) ALL"
  - name: visitor
    shell: /bin/bash
    lock_passwd: false
    plain_text_passwd: '$pass'
ssh_pwauth: true
package_update: true
packages: [nginx]
write_files:
  - path: /etc/apt/apt.conf.d/99-lab-no-auto
    content: |
      APT::Periodic::Update-Package-Lists "0";
      APT::Periodic::Unattended-Upgrade "0";
$check
runcmd:
  - systemctl disable --now unattended-upgrades apt-daily.timer apt-daily-upgrade.timer
"@
$tmp = Join-Path $env:TEMP ("rcl_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory $tmp | Out-Null
try {
  [IO.File]::WriteAllText("$tmp\user-data", ($user -replace "`r`n", "`n"))
  [IO.File]::WriteAllText("$tmp\meta-data", "instance-id: $Name`nlocal-hostname: rcl-lab`n")
  if (-not ("RclIso" -as [type])) {
    Add-Type -TypeDefinition @"
using System; using System.IO; using System.Runtime.InteropServices.ComTypes;
public static class RclIso {
  public static void Save(object source, string path, int block, int count) {
    IStream s = (IStream)source; byte[] b = new byte[block];
    using (FileStream o = File.Create(path)) { for (int i = 0; i < count; i++) { s.Read(b, block, IntPtr.Zero); o.Write(b, 0, block); } }
  }
}
"@
  }
  $img = New-Object -ComObject IMAPI2FS.MsftFileSystemImage
  $img.FileSystemsToCreate = 3
  $img.VolumeName = "cidata"
  $img.Root.AddTree($tmp, $false)
  $res = $img.CreateResultImage()
  [RclIso]::Save($res.ImageStream, $iso, $res.BlockSize, $res.TotalBlocks)
} finally { Remove-Item $tmp -Recurse -Force }

# 4. Create the VM: reachable only from this PC
Write-Host "3/4 Creating the virtual machine..."
VB import $ova --vsys 0 --vmname $Name
VB modifyvm $Name --memory 2048 --cpus 2 --nic1 nat
VB modifyvm $Name --natpf1 "ssh,tcp,127.0.0.1,$Port,,22"
VB storagectl $Name --name "Setup" --add sata --portcount 1
VB storageattach $Name --storagectl "Setup" --port 0 --device 0 --type dvddrive --medium $iso

Write-Host "4/4 Starting..."
VB startvm $Name
Write-Host ""
Write-Host "Done. Wait 3 minutes, then open two windows:"
Write-Host "  ssh -p $Port zero@127.0.0.1"
Write-Host "  ssh -p $Port visitor@127.0.0.1"
