# Start-Scrcpy.ps1
# Funcoes: Start-Scrcpy, Stop-Scrcpy, Start-AudioForward (sndcpy), Is-ScrcpyRunning

. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "PhoneDesk.Common.psm1")

$script:ScrcpyProc = $null

function Is-ScrcpyRunning {
    if ($script:ScrcpyProc -and -not $script:ScrcpyProc.HasExited) { return $true }
    $list = Get-Process -Name scrcpy -ErrorAction SilentlyContinue
    return ($list -ne $null -and $list.Count -gt 0)
}

function Start-Scrcpy {
    param(
        [string]$Resolution = "1080p",
        [switch]$DeX,          # if true, use DeX-like args (virtual display)
        [int]$Bitrate = 8000000,
        [int]$MaxFps = 30,
        [switch]$ScreenOff    # send screen off command after start
    )
    $scrcpy = Find-Scrcpy
    if (-not $scrcpy) {
        Write-Log "Start-Scrcpy: scrcpy not found"
        return @{ Success=$false; Message="scrcpy not found" }
    }

    # Map resolution presets to scrcpy args (user-editable)
    $argsList = @()
    switch ($Resolution) {
        "1080p" { $argsList += "--max-size 1080" }
        "Compacto" { $argsList += "--max-size 900" }
        "1440p" { $argsList += "--max-size 1440" }
        "720p" { $argsList += "--max-size 720" }
        default { if ($Resolution -match "^\d+") { $argsList += "--max-size $Resolution" } }
    }
    $argsList += "--bit-rate $Bitrate"
    $argsList += "--max-fps $MaxFps"
    # enable new display (scrcpy 4.x) if user wants virtual display
    if ($DeX) { $argsList += "--display 0" } # placeholder; scrcpy will create display as requested by server
    # allow clipboard sync and other useful flags
    $argsList += "--stay-awake"
    $argsList += "--no-control"   # default no control? remove if you want control
    # If you want mouse/keyboard control, remove --no-control
    $argsStr = $argsList -join " "

    Write-Log "Start-Scrcpy: starting scrcpy with args: $argsStr"
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $scrcpy
        $psi.Arguments = $argsStr
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $proc = [System.Diagnostics.Process]::Start($psi)
        $script:ScrcpyProc = $proc
        Start-Sleep -Milliseconds 300
        # try waiting a bit for window/connection
        Write-Log "Start-Scrcpy: process started PID $($proc.Id)"
        return @{ Success=$true; PID=$proc.Id }
    } catch {
        Write-Log "Start-Scrcpy ERROR: $_"
        return @{ Success=$false; Message = $_.Exception.Message }
    }
}

function Stop-Scrcpy {
    try {
        if ($script:ScrcpyProc -and -not $script:ScrcpyProc.HasExited) {
            $id = $script:ScrcpyProc.Id
            $script:ScrcpyProc.Kill()
            Write-Log "Stop-Scrcpy: killed PID $id"
            return @{ Success=$true }
        } else {
            Get-Process -Name scrcpy -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue; Write-Log "Stop-Scrcpy: stopped $_" }
            return @{ Success=$true }
        }
    } catch {
        Write-Log "Stop-Scrcpy ERROR: $_"
        return @{ Success=$false; Message = $_.Exception.Message }
    }
}

function Start-AudioForward {
    param(
        [switch]$UseSndcpy,
        [switch]$AutoVlc  # if true, try to launch VLC automatically (if available)
    )
    $snd = Find-Sndcpy
    if ($UseSndcpy -and $snd) {
        Write-Log "Start-AudioForward: launching sndcpy ($snd)"
        try {
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = $snd
            $psi.Arguments = ""
            $psi.UseShellExecute = $true
            $proc = [System.Diagnostics.Process]::Start($psi)
            Write-Log "Start-AudioForward: sndcpy started"
            return @{ Success=$true; Method="sndcpy" }
        } catch {
            Write-Log "Start-AudioForward ERROR: $_"
            return @{ Success=$false; Error = $_.Exception.Message }
        }
    } else {
        # Fall back: scrcpy may provide audio depending on build; attempt using scrcpy '--audio' if available
        $scrcpy = Find-Scrcpy
        if ($scrcpy) {
            $verTry = & $scrcpy --help 2>$null | Out-String
            if ($verTry -match "--audio") {
                Write-Log "Start-AudioForward: scrcpy supports --audio, launching separate instance for audio"
                try {
                    $psi = New-Object System.Diagnostics.ProcessStartInfo
                    $psi.FileName = $scrcpy
                    $psi.Arguments = "--audio"
                    $psi.UseShellExecute = $false
                    $psi.CreateNoWindow = $true
                    $proc = [System.Diagnostics.Process]::Start($psi)
                    Write-Log "Start-AudioForward: scrcpy --audio started PID $($proc.Id)"
                    return @{ Success=$true; Method="scrcpy_audio" }
                } catch {
                    Write-Log "Start-AudioForward ERROR launching scrcpy --audio: $_"
                    return @{ Success=$false; Error = $_.Exception.Message }
                }
            } else {
                Write-Log "Start-AudioForward: neither sndcpy nor scrcpy-audio available"
                return @{ Success=$false; Error="no audio method found (sndcpy not found and scrcpy has no --audio support)" }
            }
        } else {
            Write-Log "Start-AudioForward: scrcpy not found to attempt audio fallback"
            return @{ Success=$false; Error="scrcpy not found" }
        }
    }
}
Export-ModuleMember -Function * -Alias *
