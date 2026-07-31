# PhoneDesk.ps1 - Main UI
# Reimplementacao do PhoneDesk em PowerShell + scrcpy + sndcpy support

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $ScriptRoot "PhoneDesk.Common.psm1")
. (Join-Path $ScriptRoot "Start-Scrcpy.ps1")

# UI vars
$form = New-Object System.Windows.Forms.Form
$form.Text = "PhoneDesk - Scrcpy (Windows)"
$form.Size = New-Object System.Drawing.Size(980,700)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(24,24,27)
$form.ForeColor = [System.Drawing.Color]::White

# Left menu
$panelMenu = New-Object System.Windows.Forms.Panel
$panelMenu.Size = New-Object System.Drawing.Size(240,700)
$panelMenu.BackColor = [System.Drawing.Color]::FromArgb(31,31,35)
$form.Controls.Add($panelMenu)

$labelTitle = New-Object System.Windows.Forms.Label
$labelTitle.Text = "PhoneDesk"
$labelTitle.Font = New-Object System.Drawing.Font("Segoe UI",16,[System.Drawing.FontStyle]::Bold)
$labelTitle.Location = New-Object System.Drawing.Point(20,20)
$labelTitle.AutoSize = $true
$panelMenu.Controls.Add($labelTitle)

# Content panel
$panelContent = New-Object System.Windows.Forms.Panel
$panelContent.Location = New-Object System.Drawing.Point(260,20)
$panelContent.Size = New-Object System.Drawing.Size(700,600)
$panelContent.BackColor = [System.Drawing.Color]::FromArgb(24,24,27)
$form.Controls.Add($panelContent)

# Status label
$status = New-Object System.Windows.Forms.Label
$status.Location = New-Object System.Drawing.Point(260,630)
$status.Size = New-Object System.Drawing.Size(700,24)
$status.Font = New-Object System.Drawing.Font("Segoe UI",9)
$status.ForeColor = [System.Drawing.Color]::LightGray
$status.Text = "Ready"
$form.Controls.Add($status)

# Buttons in menu
function Add-MenuButton($text,$top,[scriptblock]$action) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Location = New-Object System.Drawing.Point(10,$top)
    $btn.Size = New-Object System.Drawing.Size(220,40)
    $btn.FlatStyle = "Flat"
    $btn.BackColor = [System.Drawing.Color]::FromArgb(31,31,35)
    $btn.ForeColor = [System.Drawing.Color]::LightGray
    $btn.Font = New-Object System.Drawing.Font("Segoe UI",10)
    $btn.Add_Click($action)
    $panelMenu.Controls.Add($btn)
    return $btn
}

# Actions
$StartAction = {
    $status.Text = "Iniciando scrcpy..."
    Write-Log "UI: Start scrcpy (1080p)"
    $r = Start-Scrcpy -Resolution "1080p" -DeX:$false
    if ($r.Success) { $status.Text = "scrcpy iniciado (PID $($r.PID))"; Write-Log "UI: scrcpy started PID $($r.PID)" } else { $status.Text = "Erro iniciando scrcpy"; Write-Log "UI: scrcpy start failed: $($r.Message)" }
}

$StartDeXAction = {
    $status.Text = "Iniciando DeX (virtual display)..."
    Write-Log "UI: Start scrcpy DeX (virtual)"
    $r = Start-Scrcpy -Resolution "Compacto" -DeX:$true -ScreenOff
    if ($r.Success) { $status.Text = "DeX iniciado (PID $($r.PID))" } else { $status.Text = "Erro iniciando DeX" }
}

$StopAction = {
    $status.Text = "Parando scrcpy..."
    Write-Log "UI: Stop scrcpy requested"
    $r = Stop-Scrcpy
    if ($r.Success) { $status.Text = "scrcpy parado" } else { $status.Text = "Erro ao parar scrcpy" }
}

$AudioAction = {
    $status.Text = "Iniciando audio (sndcpy/scrcpy)..."
    Write-Log "UI: Start audio requested"
    $r = Start-AudioForward -UseSndcpy
    if ($r.Success) { $status.Text = "Audio iniciado (" + $r.Method + ")" } else { $status.Text = "Audio não iniciado: " + $r.Error }
}

$InstallAction = {
    $status.Text = "Instalando ferramentas (pode demorar)..."
    Write-Log "UI: Install tools requested"
    $installer = Join-Path $ScriptRoot "Install-Tools.ps1"
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$installer`"" -Verb RunAs -Wait
    $status.Text = "Instalação concluída. Verifique logs."
}

$OpenLog = {
    $log = Join-Path $ScriptRoot "..\phone_desk.log"
    if (-not (Test-Path $log)) { New-Item -Path $log -ItemType File | Out-Null }
    Start-Process -FilePath "notepad.exe" -ArgumentList $log
}

# Add buttons
Add-MenuButton "Iniciar Espelhamento (1080p)" 80 $StartAction | Out-Null
Add-MenuButton "Iniciar DeX (Compacto)" 130 $StartDeXAction | Out-Null
Add-MenuButton "Parar" 180 $StopAction | Out-Null
Add-MenuButton "Iniciar Audio (sndcpy fallback)" 230 $AudioAction | Out-Null
Add-MenuButton "Instalar Ferramentas (scrcpy/adb/sndcpy)" 280 $InstallAction | Out-Null
Add-MenuButton "Abrir Log" 330 $OpenLog | Out-Null

# Populate content panel with info
$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Location = New-Object System.Drawing.Point(10,10)
$lblInfo.Size = New-Object System.Drawing.Size(680,560)
$lblInfo.Font = New-Object System.Drawing.Font("Segoe UI",10)
$lblInfo.ForeColor = [System.Drawing.Color]::LightGray
$lblInfo.Text = "PhoneDesk (reimplementado) - Instrucoes:`n`n1) Clique 'Instalar Ferramentas' para baixar scrcpy e platform-tools.`n2) Conecte seu celular via USB e autorize a depuracao.`n3) Use 'Iniciar Espelhamento' ou 'Iniciar DeX' para abrir a tela.`n4) Para audio, clique 'Iniciar Audio' (requer sndcpy ou scrcpy com suporte a audio)."
$panelContent.Controls.Add($lblInfo)

# Show form
$form.Add_Shown({ Write-Log "UI: PhoneDesk shown"; $status.Text = "Pronto" })
[void]$form.ShowDialog()
