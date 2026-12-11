@echo off
title Tasfik Terminal Auto-Setup
echo ====================================================
echo   Installing Terminal Setup (Oh My Posh, Fastfetch,
echo   Clink, MesloLGM Nerd Font & Custom Logos)
echo ====================================================
echo.

:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please right-click this file and select "Run as administrator"!
    pause
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ErrorActionPreference = 'SilentlyContinue'; ^
Write-Host '[1/6] Installing Oh My Posh, Fastfetch & Clink via Winget...' -ForegroundColor Cyan; ^
winget install --id JanDeDobbeleer.OhMyPosh -e --accept-source-agreements --accept-package-agreements; ^
winget install --id Fastfetch-cli.Fastfetch -e --accept-source-agreements --accept-package-agreements; ^
winget install --id chrisant996.Clink -e --accept-source-agreements --accept-package-agreements; ^
$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User'); ^
Write-Host '[2/6] Installing MesloLGM Nerd Font System-Wide...' -ForegroundColor Cyan; ^
$zip = \"$env:TEMP\MesloNerd.zip\"; $dir = \"$env:TEMP\MesloNerdExtracted\"; ^
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; ^
Invoke-WebRequest -Uri 'https://github.com' -OutFile $zip; ^
Expand-Archive -Path $zip -DestinationPath $dir -Force; ^
$regPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'; ^
Get-ChildItem -Path $dir -Filter 'MesloLGM*.ttf' | ForEach-Object { Copy-Item $_.FullName -Destination \"C:\Windows\Fonts\$($_.Name)\" -Force; New-ItemProperty -Path $regPath -Name \"$($_.BaseName) (TrueType)\" -Value $_.Name -PropertyType String -Force | Out-Null }; ^
Restart-Service -Name FontCache -Force; ^
Write-Host '[3/6] Setting up Logos & Fastfetch Configs...' -ForegroundColor Cyan; ^
$scriptDir = '%~dp0'.TrimEnd('\'); ^
$ffDir = \"$env:USERPROFILE\.config\fastfetch\"; New-Item -Path $ffDir -ItemType Directory -Force | Out-Null; ^
$pwshLogo = \"$ffDir\pwsh-logo.png\"; $cmdLogo = \"$ffDir\cmd-logo.png\"; ^
if (Test-Path \"$scriptDir\pwsh-logo.png\") { Copy-Item \"$scriptDir\pwsh-logo.png\" $pwshLogo -Force } elseif (Test-Path \"$scriptDir\pwsh-logo.jpeg\") { Copy-Item \"$scriptDir\pwsh-logo.jpeg\" $pwshLogo -Force }; ^
if (Test-Path \"$scriptDir\cmd-logo.png\") { Copy-Item \"$scriptDir\cmd-logo.png\" $cmdLogo -Force } elseif (Test-Path \"$scriptDir\cmd-logo.jpeg\") { Copy-Item \"$scriptDir\cmd-logo.jpeg\" $cmdLogo -Force }; ^
$pwshLogoJson = $pwshLogo -replace '\\', '/'; $cmdLogoJson = $cmdLogo -replace '\\', '/'; ^
$pwshFf = '{\"logo\":{\"type\":\"sixel\",\"source\":\"' + $pwshLogoJson + '\",\"width\":28,\"preserveAspectRatio\":true,\"padding\":{\"top\":1,\"left\":1,\"right\":3}},\"modules\":[\"title\",\"separator\",\"os\",\"kernel\",\"uptime\",\"shell\",\"terminal\",\"cpu\",\"gpu\",\"memory\",\"disk\"]}'; ^
$cmdFf = '{\"logo\":{\"type\":\"sixel\",\"source\":\"' + $cmdLogoJson + '\",\"width\":28,\"preserveAspectRatio\":true,\"padding\":{\"top\":1,\"left\":1,\"right\":3}},\"modules\":[\"title\",\"separator\",\"os\",\"kernel\",\"uptime\",\"shell\",\"terminal\",\"cpu\",\"gpu\",\"memory\",\"disk\"]}'; ^
[System.IO.File]::WriteAllText(\"$ffDir\config.jsonc\", $pwshFf, (New-Object System.Text.UTF8Encoding $false)); ^
[System.IO.File]::WriteAllText(\"$ffDir\cmd-config.jsonc\", $cmdFf, (New-Object System.Text.UTF8Encoding $false)); ^
Write-Host '[4/6] Creating Oh My Posh Theme (clean-detailed + Python + Node)...' -ForegroundColor Cyan; ^
$themeDir = \"$env:LOCALAPPDATA\Programs\oh-my-posh\themes\"; New-Item -Path $themeDir -ItemType Directory -Force | Out-Null; ^
$themePath = \"$themeDir\clean-detailed.omp.json\"; ^
$themeObj = [ordered]@{ version = 3; final_space = $true; blocks = @( [ordered]@{ type = 'prompt'; alignment = 'left'; segments = @( [ordered]@{ type = 'os'; style = 'diamond'; foreground = '#3EC669'; background = '#29315A'; leading_diamond = [char]0xe0b6; template = ' {{ if .WSL }}WSL at {{ end }}{{.Icon}} ' }, [ordered]@{ type = 'session'; style = 'plain'; foreground = '#E4F34A'; background = '#29315A'; template = '{{ .UserName }} ' }, [ordered]@{ type = 'path'; style = 'powerline'; powerline_symbol = [char]0xe0b0; foreground = '#7FD5EA'; background = '#29315A'; template = \" $([char]0xf07b) {{ .Path }} \"; properties = @{ style = 'folder'; folder_icon = [char]0xf07b; home_icon = '~' } }, [ordered]@{ type = 'git'; style = 'powerline'; powerline_symbol = [char]0xe0b0; foreground = '#29315A'; background = '#29315A'; background_templates = @('{{ if or (.Working.Changed) (.Staging.Changed) }}#FF9248{{ end }}'); template = ' {{ .UpstreamIcon }}{{ .HEAD }} ' }, [ordered]@{ type = 'root'; style = 'diamond'; trailing_diamond = [char]0xe0b4; foreground = '#E4F34A'; background = '#29315A'; template = \" $([char]0xf0e7) \" } ) }, [ordered]@{ type = 'prompt'; alignment = 'right'; segments = @( [ordered]@{ type = 'python'; style = 'diamond'; leading_diamond = [char]0xe0b6; trailing_diamond = [char]0xe0b4; foreground = '#FFE873'; background = '#29315A'; template = \" $([char]0xe235) {{ if .Venv }}{{ .Venv }} {{ end }}{{ .Full }} \"; properties = @{ display_mode = 'always'; fetch_virtual_env = $true } }, [ordered]@{ type = 'node'; style = 'diamond'; leading_diamond = [char]0xe0b6; trailing_diamond = [char]0xe0b4; foreground = '#6CA35E'; background = '#29315A'; template = \" $([char]0xe718) {{ .Full }} \"; properties = @{ display_mode = 'always' } }, [ordered]@{ type = 'executiontime'; style = 'diamond'; leading_diamond = [char]0xe0b6; trailing_diamond = [char]0xe0b4; foreground = '#3EC669'; background = '#29315A'; template = \" $([char]0xf252) {{ .FormattedMs }} \"; properties = @{ threshold = 0; style = 'roundrock' } } ) }, [ordered]@{ type = 'prompt'; alignment = 'left'; newline = $true; segments = @( [ordered]@{ type = 'text'; style = 'plain'; foreground = '#7FD5EA'; template = \"$([char]0x2570)$([char]0x2500)\" }, [ordered]@{ type = 'status'; style = 'plain'; foreground = '#E4F34A'; foreground_templates = @('{{ if gt .Code 0 }}#ef5350{{ end }}'); template = \"$([char]0xe285) \"; properties = @{ always_enabled = $true } } ) } ) }; ^
[System.IO.File]::WriteAllText($themePath, ($themeObj | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding $false)); ^
Write-Host '[5/6] Configuring PowerShell Profile & CMD AutoRun...' -ForegroundColor Cyan; ^
$psDir = Split-Path $PROFILE -Parent; New-Item -Path $psDir -ItemType Directory -Force | Out-Null; ^
$psProfile = \"fastfetch`nGet-NetAdapter | Where-Object {`$_.Status -eq 'Up'} | Select-Object Name, LinkSpeed | Format-Table -AutoSize`noh-my-posh init pwsh --config `\"$themePath`\" | Invoke-Expression\"; ^
[System.IO.File]::WriteAllText($PROFILE, $psProfile, (New-Object System.Text.UTF8Encoding $false)); ^
$clinkExe = Get-ChildItem -Path \"${env:ProgramFiles(x86)}\clink\", \"$env:ProgramFiles\clink\", \"$env:LOCALAPPDATA\Programs\clink\" -Filter 'clink*.exe' -Recurse | Where-Object { $_.Name -notlike '*uninstall*' } | Select-Object -First 1 -ExpandProperty FullName; ^
if ($clinkExe) { & $clinkExe autorun install; & $clinkExe set clink.logo none; $clinkDir = Split-Path $clinkExe -Parent; $cmdCfg = \"$ffDir\cmd-config.jsonc\"; Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Command Processor' -Name 'AutoRun' -Value \"fastfetch --config `\"$cmdCfg`\"&`\"$clinkDir\clink.bat`\" inject --autorun\" -Force }; ^
Write-Host '[6/6] Applying MesloLGM Nerd Font to Windows Terminal...' -ForegroundColor Cyan; ^
$wtSettings = \"$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json\"; ^
if (Test-Path $wtSettings) { $wt = Get-Content $wtSettings -Raw | ConvertFrom-Json; if (-not $wt.profiles.defaults) { $wt.profiles | Add-Member -MemberType NoteProperty -Name 'defaults' -Value ([PSCustomObject]@{}) -Force }; $wt.profiles.defaults | Add-Member -MemberType NoteProperty -Name 'font' -Value ([PSCustomObject]@{ face = 'MesloLGM Nerd Font' }) -Force; [System.IO.File]::WriteAllText($wtSettings, ($wt | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding $false)) }"

echo.
echo ====================================================
echo   Setup Complete! Restart Windows Terminal now.
echo ====================================================
pause
