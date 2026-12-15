Set-StrictMode -Version Latest

function Install-GrokCli
{
  if (Get-Command grok -ErrorAction SilentlyContinue)
  {
    Write-Log 'Grok CLI already installed' 'Success'
    return
  }

  Write-Log 'Installing Grok CLI'

  if ($script:DRY_RUN)
  {
    Write-Log 'DRY RUN: irm https://x.ai/cli/install.ps1 | iex'
    return
  }

  Invoke-RestMethod https://x.ai/cli/install.ps1 | Invoke-Expression
}

function Invoke-grok
{
  Write-Log 'Setting up grok'

  Install-GrokCli

  $grokSource = Join-Path $script:CONF_DIR 'grok'
  $agentsSource = Join-Path $grokSource 'AGENTS.md'
  $configSource = Join-Path $grokSource 'config.toml'
  $sandboxSource = Join-Path $grokSource 'windows.sandbox.toml'
  $voiceSource = Join-Path $grokSource 'rules\voice.md'
  $crewSource = Join-Path $grokSource 'agents'

  $grokTarget = Join-Path $HOME '.grok'
  $crewTarget = Join-Path $grokTarget 'agents'

  Assert-File $agentsSource
  Assert-File $configSource
  Assert-File $sandboxSource
  Assert-File $voiceSource
  Assert-Directory $crewSource

  New-GrokDirectory $grokTarget
  New-GrokDirectory $crewTarget

  Install-UserFile -Source $agentsSource -Destination (Join-Path $grokTarget 'AGENTS.md')
  Install-UserFile -Source $configSource -Destination (Join-Path $grokTarget 'config.toml')
  Install-UserFile -Source $sandboxSource -Destination (Join-Path $grokTarget 'sandbox.toml')

  Get-ChildItem -LiteralPath $crewSource -Filter '*.md' -File | ForEach-Object {
    Install-UserFile -Source $_.FullName -Destination (Join-Path $crewTarget $_.Name)
  }

  Install-UserFile -Source $voiceSource -Destination (Join-Path $grokTarget 'rules\voice.md')

  Write-Log "Grok config installed: $grokTarget" 'Success'
}

function New-GrokDirectory
{
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path
  )

  if (Test-Path -LiteralPath $Path -PathType Container)
  {
    return
  }

  if ($script:DRY_RUN)
  {
    Write-Log "DRY RUN: create directory $Path"
  } else
  {
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
  }
}
