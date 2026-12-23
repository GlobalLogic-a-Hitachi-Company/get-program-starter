# get.ps1 - the one command for a new project on Windows. Paste in PowerShell (not as administrator):
#   irm https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.ps1 | iex
# To join a project that exists: $env:JOIN_PROJECT='owner/repository'; and then the same command.
# Installs WSL (Windows' own Linux) with Ubuntu when missing, then runs get.sh in it. Safe to run again:
# after the restart that Windows needs, paste the same command. Holds no secrets.

function Get-StarterUbuntu {
    # wsl.exe may answer in UTF-16: drop the zero characters
    $out = $null | & wsl.exe --list --quiet 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    $names = @($out | ForEach-Object { ("$_" -replace "`0", '').Trim() } | Where-Object { $_ -match '^Ubuntu' })
    if ($names.Count -gt 0) { return $names[0] }
    return $null
}

function Install-ProgramStarter {
    $url = 'https://raw.githubusercontent.com/GlobalLogic-a-Hitachi-Company/get-program-starter/main/get.sh'
    $env:WSL_UTF8 = '1'
    $join = @()
    if ($env:JOIN_PROJECT) {
        if ($env:JOIN_PROJECT -notmatch '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$') { Write-Host 'Give the project as owner/repository.' -ForegroundColor Yellow; return }
        $join = @('--join', $env:JOIN_PROJECT)
    }

    $null | & wsl.exe --status *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Installing WSL (Linux in Windows). Windows asks for administrator approval.'
        try {
            $p = Start-Process -FilePath 'wsl.exe' -ArgumentList '--install', '--no-distribution' -Verb RunAs -Wait -PassThru
        } catch {
            Write-Host 'WSL was not installed: administrator approval is needed. Ask IT to run: wsl --install --no-distribution' -ForegroundColor Yellow
            return
        }
        if ($p.ExitCode -ne 0) {
            Write-Host 'WSL could not be installed. Ask IT to run: wsl --install --no-distribution' -ForegroundColor Yellow
            return
        }
        Write-Host 'Restart your computer now. Then paste the same command again to continue.' -ForegroundColor Green
        return
    }

    $distro = Get-StarterUbuntu
    if (-not $distro) {
        Write-Host 'Installing Ubuntu.'
        & wsl.exe --install -d Ubuntu --no-launch | Out-Host
        $distro = Get-StarterUbuntu
        if (-not $distro) {
            Write-Host 'Ubuntu could not be installed. If you have not restarted since installing WSL, restart and paste the same command again.' -ForegroundColor Yellow
            return
        }
    }

    $id = ("$($null | & wsl.exe -d $distro --exec id -u)" -replace "`0", '').Trim()
    if ($id -notmatch '^\d+$') {
        Write-Host 'Ubuntu does not start. Restart your computer and paste the same command again. If that does not help, ask IT whether virtualization is switched on.' -ForegroundColor Yellow
        return
    }
    if ($id -eq '0') {
        $name = ($env:USERNAME.ToLower() -replace '[^a-z0-9]', '')
        if ($name -notmatch '^[a-z]') { $name = "user$name" }
        Write-Host "Choose a password for Linux (user name: $name). You type it twice; nothing shows while you type."
        & wsl.exe -d $distro -u root --exec id $name *> $null
        if ($LASTEXITCODE -ne 0) { & wsl.exe -d $distro -u root --exec adduser --gecos $name $name }
        else { & wsl.exe -d $distro -u root --exec passwd $name }
        if ($LASTEXITCODE -ne 0) { Write-Host 'No password was set. Paste the same command again.' -ForegroundColor Yellow; return }
        & wsl.exe -d $distro -u root --exec usermod -aG sudo $name
        & wsl.exe -d $distro -u root --exec bash -c "printf '\n[user]\ndefault=%s\n' $name >> /etc/wsl.conf"
        & wsl.exe --terminate $distro | Out-Null
    }

    if (-not (Get-Command code -ErrorAction SilentlyContinue) -and (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        Write-Host 'Installing VS Code.'
        & winget.exe install --id Microsoft.VisualStudioCode -e --scope user --silent --accept-package-agreements --accept-source-agreements | Out-Null
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    }

    & wsl.exe -d $distro --cd '~' --exec curl -fsSL $url -o /tmp/get-program-starter.sh
    if ($LASTEXITCODE -ne 0) { Write-Host 'The installer could not be downloaded. Check your internet connection (or VPN) and paste the same command again.' -ForegroundColor Yellow; return }
    & wsl.exe -d $distro --cd '~' --exec bash /tmp/get-program-starter.sh @join
}

Install-ProgramStarter
