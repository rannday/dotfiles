Set-StrictMode -Version Latest

function Invoke-chrome
{
  Write-Log 'Setting up Chrome for Testing'

  $installDir = Join-Path $env:USERPROFILE 'tools\chrome-for-testing'
  $chromeDir = Join-Path $installDir 'chrome-win64'
  $binary = Join-Path $chromeDir 'chrome.exe'

  if ($script:DRY_RUN)
  {
    Write-Log "DRY RUN: check and install the latest stable Chrome for Testing to $chromeDir"
    return
  }

  $metadata = Invoke-RestMethod -Uri 'https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json' -ErrorAction Stop
  $stable = $metadata.channels.Stable
  $version = $stable.version
  $download = @($stable.downloads.chrome | Where-Object { $_.platform -eq 'win64' })

  if ($version -notmatch '^\d+\.\d+\.\d+\.\d+$' -or $download.Count -ne 1)
  {
    throw 'Chrome for Testing stable metadata is invalid or lacks a win64 download'
  }

  $expectedUrl = "https://storage.googleapis.com/chrome-for-testing-public/$version/win64/chrome-win64.zip"
  if ($download[0].url -cne $expectedUrl)
  {
    throw 'Chrome for Testing stable metadata contains an unexpected download URL'
  }

  if (Test-Path -LiteralPath $chromeDir)
  {
    if (-not (Test-Path -LiteralPath $binary -PathType Leaf))
    {
      throw "Chrome for Testing destination exists without chrome.exe: $chromeDir"
    }

    if ((Get-Item -LiteralPath $binary).VersionInfo.ProductVersion -eq $version)
    {
      Write-Log "Chrome for Testing $version already installed" 'Success'
      return
    }
  }

  $tempDir = Join-Path $env:TEMP ("chrome-for-testing-" + [guid]::NewGuid().ToString('N'))
  $archive = Join-Path $tempDir 'chrome-win64.zip'
  $stagedChrome = Join-Path $tempDir 'chrome-win64'
  $backupDir = $null

  try
  {
    New-Item -ItemType Directory -Path $tempDir -ErrorAction Stop | Out-Null
    Invoke-WebRequest -Uri $expectedUrl -OutFile $archive -ErrorAction Stop
    Expand-Archive -LiteralPath $archive -DestinationPath $tempDir -ErrorAction Stop

    $stagedBinary = Join-Path $stagedChrome 'chrome.exe'
    if (-not (Test-Path -LiteralPath $stagedBinary -PathType Leaf) -or
        (Get-Item -LiteralPath $stagedBinary).VersionInfo.ProductVersion -ne $version)
    {
      throw "Chrome for Testing archive does not contain version $version"
    }

    New-Item -ItemType Directory -Path $installDir -Force -ErrorAction Stop | Out-Null
    if (Test-Path -LiteralPath $chromeDir)
    {
      $backupDir = Join-Path $installDir ("chrome-win64-backup-" + [guid]::NewGuid().ToString('N'))
      Move-Item -LiteralPath $chromeDir -Destination $backupDir -ErrorAction Stop
    }

    try
    {
      Move-Item -LiteralPath $stagedChrome -Destination $chromeDir -ErrorAction Stop
    }
    catch
    {
      if ($backupDir -and -not (Test-Path -LiteralPath $chromeDir))
      {
        Move-Item -LiteralPath $backupDir -Destination $chromeDir -ErrorAction Stop
      }
      throw
    }

    if ($backupDir)
    {
      Write-Log "Previous Chrome for Testing retained at $backupDir"
    }
    Write-Log "Chrome for Testing $version installed" 'Success'
  }
  finally
  {
    if (Test-Path -LiteralPath $tempDir -PathType Container)
    {
      $resolvedTemp = (Resolve-Path -LiteralPath $tempDir).Path
      $expectedTemp = [System.IO.Path]::GetFullPath($tempDir)
      if ($resolvedTemp -eq $expectedTemp)
      {
        Remove-Item -LiteralPath $resolvedTemp -Recurse -Force -ErrorAction SilentlyContinue
      }
    }
  }
}
