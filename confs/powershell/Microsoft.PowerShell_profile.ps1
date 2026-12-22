starship init powershell | Invoke-Expression

function update {
  $failed = $false

  # rust
  if (Get-Command rustc -ErrorAction SilentlyContinue) {
    Write-Host "Updating rust..." -ForegroundColor Cyan
    rustup update

  } else {
    Write-Warning "rust not found; skipping ..."
    $failed = $true
  }

  # fff-mcp
  if (Get-Command fff-mcp -ErrorAction SilentlyContinue) {
    Write-Host "Updating fff-mcp..." -ForegroundColor Cyan

    $binary = Join-Path $env:LOCALAPPDATA 'fff-mcp\bin\fff-mcp.exe'
    $installer = Join-Path $env:TEMP 'install-fff-mcp.ps1'
    $locked = Get-Process -Name 'fff-mcp' -ErrorAction SilentlyContinue |
      Where-Object { $_.Path -eq $binary }

    if ($locked) {
      Write-Warning "fff-mcp is in use (PID: $($locked.Id -join ', ')). Close active sessions and retry."
      $failed = $true
    } else {
      try {
        Invoke-RestMethod 'https://raw.githubusercontent.com/dmtrKovalenko/fff.nvim/main/install-mcp.ps1' -OutFile $installer
        & $installer -PathScope User
        if ($LASTEXITCODE -ne 0) { throw "exit $LASTEXITCODE" }
      } catch {
        Write-Warning "fff-mcp update failed: $_"
        $failed = $true
      } finally {
        Remove-Item $installer -Force -ErrorAction SilentlyContinue
      }
    }
  } else {
    Write-Warning "fff-mcp not found; skipping."
    $failed = $true
  }

  # Caveman
  if (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "Updating caveman skills..." -ForegroundColor Cyan
    npx --allow-git=all -y skills add JuliusBrussee/caveman --skill '*' -a codex --yes -g
    if ($LASTEXITCODE -ne 0) { $failed = $true }
  } else {
    Write-Warning "npx not found; skipping caveman skills."
    $failed = $true
  }

  # Codex
  if (Get-Command codex -ErrorAction SilentlyContinue) {
    Write-Host "Updating codex..." -ForegroundColor Cyan
    codex update
    if ($LASTEXITCODE -ne 0) { $failed = $true }
  } else {
    Write-Warning "codex not found; skipping."
    $failed = $true
  }

  # Python
  if (Get-Command py -ErrorAction SilentlyContinue) {
    Write-Host "Updating Python ..." -ForegroundColor Cyan
    py install --update
    if ($LASTEXITCODE -ne 0) { $failed = $true }
  } else {
    Write-Warning "py not found; skipping."
    $failed = $true
  }

  # Winget
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    $wingetIds = @(
      'Balena.Etcher'
      'sharkdp.bat'
      'Bitwarden.Bitwarden'
      'Docker.DockerCLI'
      'Docker.DockerDesktop'
      'ente-io.auth-desktop'
      'ArtCraft.FigCraft'
      'Git.Git'
      'GitHub.cli'
      'GitHub.GitHubDesktop'
      'GoLang.Go'
      'Google.Chrome'
      'Insecure.Nmap'
      'OpenJS.NodeJS.LTS'
      'JackieLiu.NotepadsApp'
      'ArtCraft.PdfCraft'
      'ArtCraft.PhotoCraft'
      'PostgreSQL.PostgreSQL.18'
      'Microsoft.PowerShell'
      'Google.Protobuf'
      'PuTTY.PuTTY'
      'BurntSushi.ripgrep.MSVC'
      'koalaman.shellcheck'
      'Starship.Starship'
      'Valve.Steam'
      'Transmission.Transmission'
      'ArtCraft.VectorCraft'
      'Microsoft.WindowsTerminal'
      'WinSCP.WinSCP'
      'WiresharkFoundation.Wireshark'
      'ZedIndustries.Zed'
    )

    foreach ($id in $wingetIds) {
      Write-Host "Updating $id..." -ForegroundColor Cyan
      winget upgrade --id $id --exact --accept-source-agreements --accept-package-agreements --silent --disable-interactivity
      if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) {
        $failed = $true
        $wingetFailed += "$id ($LASTEXITCODE)"
        Write-Warning "$id exited with code $LASTEXITCODE."
      }
    }
  } else {
    Write-Warning "winget not found; skipping."
    $failed = $true
  }

  if ($wingetFailed.Count -gt 0) {
    Write-Warning "Failed winget packages: $($wingetFailed -join ', ')"
  }

  # Debian WSL
  if (Get-Command wsl -ErrorAction SilentlyContinue) {
    Write-Host "Updating Debian WSL..." -ForegroundColor Cyan
    wsl -d Debian -u root -- sh -c "apt-get update && apt-get full-upgrade -y && apt-get autoremove -y && apt-get clean"
    if ($LASTEXITCODE -ne 0) {
      $failed = $true
      Write-Warning "Debian WSL update exited with code $LASTEXITCODE."
    }
  } else {
    Write-Warning "wsl not found; skipping."
    $failed = $true
  }

  # Errors catch
  if ($failed) {
    Write-Warning "Update finished with warnings."
  } else {
    Write-Host "Updates complete." -ForegroundColor Green
  }
}
