# Vérifier si PowerShell est exécuté en tant qu'administrateur
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator"))
{
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    Exit
}

# Télécharger NSSM
$nssmUrl = "https://nssm.cc/release/nssm-2.24.zip"
$nssmZip = "$env:TEMP\nssm.zip"
Invoke-WebRequest -Uri $nssmUrl -OutFile $nssmZip

# Extraire NSSM et copier le binaire
Expand-Archive -Path $nssmZip -DestinationPath "$env:TEMP\nssm" -Force
Copy-Item "$env:TEMP\nssm\nssm-2.24\win64\nssm.exe" "C:\Windows\System32\" -Force

# Créer le service n8n
$n8nPath = "$env:APPDATA\npm\n8n.cmd"
nssm install n8n $n8nPath
nssm set n8n AppDirectory $env:USERPROFILE

# Créer script auto-démarrage
$batPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\start_n8n.bat"
Set-Content -Path $batPath -Value "nssm start n8n"

Write-Host "Installation terminée. n8n sera lancé automatiquement au prochain démarrage."
