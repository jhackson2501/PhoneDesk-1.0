# PhoneDesk.Common.psm1
# Funcoes comuns: Find-ADB, Find-Scrcpy, Find-Sndcpy, Exec-ADB, Write-Log, Test-PortOpen

function Write-Log {
    param([string]$Message)
    $script:Root = $script:Root -or (Split-Path -Parent $MyInvocation.MyCommand.Path)
    $log = Join-Path $script:Root "phone_desk.log"
    $time = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss.fff")
    "$time`t$Message" | Out-File -FilePath $log -Append -Encoding UTF8
}

function Find-ADB {
    param()
    $root = Split-Path -Parent $MyInvocation.MyCommand.Path
    $candidates = @(
        (Join-Path $root "..\tools\adb\adb.exe"),
        (Join-Path $root "..\tools\scrcpy\adb.exe"),
        (Join-Path $root "..\tools\platform-tools\adb.exe"),
        "adb.exe"
    )
    foreach ($p in $candidates) {
        try {
            $resolved = Resolve-Path -Path $p -ErrorAction SilentlyContinue
            if ($resolved) { Write-Log "Find-ADB: found $($resolved.Path)"; return $resolved.Path }
        } catch {}
    }
    Write-Log "Find-ADB: not found"
    return $null
}

function Find-Scrcpy {
    param()
    $root = Split-Path -Parent $MyInvocation.MyCommand.Path
    $candidates = @(
        (Join-Path $root "..\tools\scrcpy\scrcpy.exe"),
        "scrcpy.exe"
    )
    foreach ($p in $candidates) {
        try {
            $resolved = Resolve-Path -Path $p -ErrorAction SilentlyContinue
            if ($resolved) { Write-Log "Find-Scrcpy: found $($resolved.Path)"; return $resolved.Path }
        } catch {}
    }
    Write-Log "Find-Scrcpy: not found"
    return $null
}

function Find-Sndcpy {
    param()
    $root = Split-Path -Parent $MyInvocation.MyCommand.Path
    $candidates = @(
        (Join-Path $root "..\tools\sndcpy\sndcpy.bat"),
        (Join-Path $root "..\tools\sndcpy\sndcpy.cmd"),
        (Join-Path $root "..\tools\sndcpy\sndcpy"),
        "sndcpy"
    )
    foreach ($p in $candidates) {
        try {
            $resolved = Resolve-Path -Path $p -ErrorAction SilentlyContinue
            if ($resolved) { Write-Log "Find-Sndcpy: found $($resolved.Path)"; return $resolved.Path }
        } catch {}
    }
    Write-Log "Find-Sndcpy: not found"
    return $null
}

function Exec-ADB {
    param(
        [Parameter(Mandatory=$true)][string[]]$Args,
        [int]$TimeoutMs = 15000
    )
    $adb = Find-ADB
    if (-not $adb) {
        Write-Log "Exec-ADB: adb not found"
        return @{ Success = $false; Output = ""; Error = "adb not found" }
    }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $adb
    $psi.Arguments = ($Args -join " ")
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    try {
        $proc = [System.Diagnostics.Process]::Start($psi)
        $out = $proc.StandardOutput.ReadToEnd()
        $err = $proc.StandardError.ReadToEnd()
        if (-not $proc.WaitForExit($TimeoutMs)) {
            $proc.Kill()
            Write-Log "Exec-ADB: timeout for adb $($Args -join ' ')"
            return @{ Success = $false; Output = $out; Error = "timeout" }
        }
        Write-Log "Exec-ADB: adb $($Args -join ' ') => exit $($proc.ExitCode)"
        return @{ Success = ($proc.ExitCode -eq 0); Output = $out.Trim(); Error = $err.Trim() }
    } catch {
        Write-Log "Exec-ADB Exception: $_"
        return @{ Success = $false; Output = ""; Error = $_.Exception.Message }
    }
}

function Test-PortOpen {
    param([string]$Host="127.0.0.1",[int]$Port=3698,[int]$TimeoutMs=1000)
    try {
        $c = New-Object System.Net.Sockets.TcpClient
        $iar = $c.BeginConnect($Host,$Port,$null,$null)
        $ok = $iar.AsyncWaitHandle.WaitOne($TimeoutMs)
        if ($ok) { $c.EndConnect($iar); $c.Close(); return $true }
        $c.Close(); return $false
    } catch {
        return $false
    }
}
Export-ModuleMember -Function * -Alias *
