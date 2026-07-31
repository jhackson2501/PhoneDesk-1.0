<#
Install-Tools.ps1
- Baixa platform-tools (adb) e scrcpy (release windows) e extrai em tools\
- Opcional: baixa sndcpy em tools\sndcpy (nota: sndcpy requer Java e VLC; veja README)
#>

param(
    [string]$TargetRoot = (Split-Path -Parent $MyInvocation.MyCommand.Path)
)

$toolsDir = Join-Path $TargetRoot "..\tools" | Resolve-Path -ErrorAction SilentlyContinue
if (-not $toolsDir) {
    $toolsDir = Join-Path $TargetRoot "..\tools"
    New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null
}

function Download-File($Url, $OutPath) {
    Write-Host "Baixando $Url ..."
    try {
        $wc = New-Object System.Net.WebClient
        $wc.DownloadFile($Url,$OutPath)
        Write-Host "Salvo em $OutPath"
        return $true
    } catch {
        Write-Host "Erro ao baixar $Url : $_"
        return $false
    }
}

Write-Host "Instalador: preparando pasta tools em $toolsDir"
# 1) platform-tools (adb)
$platformUrl = "https://dl.google.com/android/repository/platform-tools-latest-windows.zip"
$platformZip = Join-Path $toolsDir "platform-tools.zip"
if (-not (Test-Path (Join-Path $toolsDir "platform-tools\adb.exe"))) {
    Download-File $platformUrl $platformZip | Out-Null
    Expand-Archive -Path $platformZip -DestinationPath $toolsDir -Force
    Remove-Item $platformZip -Force
    Write-Host "Platform-tools instalados."
} else { Write-Host "Platform-tools ja presentes." }

# 2) scrcpy (Windows)
# Uso o release oficial; este script apenas baixa a release mais recente conhecida (ajuste se quiser link fixo)
$scrcpyUrl = "https://github.com/Genymobile/scrcpy/releases/latest/download/scrcpy-win64-v1.zip"
$scrcpyZip = Join-Path $toolsDir "scrcpy.zip"
if (-not (Test-Path (Join-Path $toolsDir "scrcpy\scrcpy.exe"))) {
    Download-File $scrcpyUrl $scrcpyZip | Out-Null
    Expand-Archive -Path $scrcpyZip -DestinationPath (Join-Path $toolsDir "scrcpy") -Force
    Remove-Item $scrcpyZip -Force
    Write-Host "scrcpy instalado em tools\scrcpy"
} else { Write-Host "scrcpy ja presente." }

# 3) sndcpy (opcional)
$sndcpyDir = Join-Path $toolsDir "sndcpy"
if (-not (Test-Path $sndcpyDir)) {
    New-Item -ItemType Directory -Path $sndcpyDir | Out-Null
    $sndcpyUrl = "https://github.com/rom1v/sndcpy/releases/latest/download/sndcpy.zip"
    $sndZip = Join-Path $sndcpyDir "sndcpy.zip"
    if (Download-File $sndcpyUrl $sndZip) {
        Expand-Archive -Path $sndZip -DestinationPath $sndcpyDir -Force
        Remove-Item $sndZip -Force
        Write-Host "sndcpy baixado em tools\sndcpy (verifique requisitos Java e VLC)"
    } else {
        Write-Host "Nao foi possivel baixar sndcpy automaticamente. Visite https://github.com/rom1v/sndcpy"
    }
} else {
    Write-Host "sndcpy ja presente."
}

Write-Host "Instalacao concluida. Verifique tools\\platform-tools, tools\\scrcpy e tools\\sndcpy"
Write-Host "OBS: Para audio via sndcpy, o PC precisa de Java instalado e um player (VLC recomendado)."
