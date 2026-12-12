Set-StrictMode -Version Latest

function Invoke-bat
{
  Write-Log 'Setting up bat configuration'

  $sourceConfig = Join-Path $script:CONF_DIR 'bat/config'
  $targetConfig = Join-Path $HOME '.config/bat/config'
  Install-UserFile -Source $sourceConfig -Destination $targetConfig

  if ($script:DRY_RUN)
  {
    Write-Log "DRY RUN: set user environment variable BAT_CONFIG_PATH=$targetConfig"
    return
  }

  [Environment]::SetEnvironmentVariable('BAT_CONFIG_PATH', $targetConfig, [EnvironmentVariableTarget]::User)
  $env:BAT_CONFIG_PATH = $targetConfig
}
