# Install the Cedar plugin for your AI assistant (Windows PowerShell).
#
#   irm https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.ps1 | iex
#
# Or download it and run with options:
#   .\install.ps1 -ClaudeCode           Install the Cedar plugin into Claude Code (default when `claude` is installed)
#   .\install.ps1 -SkillsDir <folder>   Copy the Cedar skills into a folder
#   .\install.ps1 -Zip <folder>         Build one .zip per skill, ready to upload to Claude (Settings > Capabilities > Skills)
#   .\install.ps1 -Ref <branch|tag>     Branch or tag for -SkillsDir / -Zip (default: main)
param(
    [switch]$ClaudeCode,
    [string]$SkillsDir,
    [string]$Zip,
    [string]$Ref = "main"
)

$ErrorActionPreference = "Stop"
$Repo = "cedar-fintech/cedar-public-ai"
$Marketplace = "cedar-public-ai"
$Plugin = "cedar"
$ConnectorUrl = "https://fe-server.service.cedar.money/mcp/api/v2/User"

function Show-ConnectorHelp {
    Write-Host ""
    Write-Host "Connect Cedar to your assistant"
    Write-Host "-------------------------------"
    Write-Host "Connector URL: $ConnectorUrl"
    Write-Host ""
    Write-Host "1. In your AI assistant, open its settings and add a custom connector (sometimes called an"
    Write-Host "   MCP server or integration)."
    Write-Host "2. Paste the connector URL above and save."
    Write-Host "3. When asked, sign in to Cedar, choose the business to connect and click Allow."
    Write-Host ""
    Write-Host "The assistant can only do what your own role in the business allows. You can remove the"
    Write-Host "connector at any time. You also find the URL in the Cedar app, under AI Assistant."
}

# Downloads the repo (at $Ref) into a temp folder and returns the path of its skills folder.
function Get-Skills {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("cedar-public-ai-" + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    $archive = Join-Path $tmp "repo.zip"
    Invoke-WebRequest -Uri "https://codeload.github.com/$Repo/zip/$Ref" -OutFile $archive -UseBasicParsing
    Expand-Archive -Path $archive -DestinationPath $tmp
    $root = Get-ChildItem -Path $tmp -Directory | Where-Object { $_.Name -like "cedar-public-ai-*" } | Select-Object -First 1
    return (Join-Path $root.FullName "plugins\$Plugin\skills")
}

$hasClaude = [bool](Get-Command claude -ErrorAction SilentlyContinue)
if (-not $ClaudeCode -and -not $SkillsDir -and -not $Zip) { $ClaudeCode = $hasClaude }

if ($SkillsDir) {
    $src = Get-Skills
    New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
    foreach ($d in Get-ChildItem -Path $src -Directory) {
        $dest = Join-Path $SkillsDir $d.Name
        if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
        Copy-Item -Recurse -Path $d.FullName -Destination $dest
        Write-Host "Installed skill: $($d.Name)"
    }
    Write-Host "Skills copied to $SkillsDir"
    Show-ConnectorHelp
}
elseif ($Zip) {
    $src = Get-Skills
    New-Item -ItemType Directory -Force -Path $Zip | Out-Null
    $out = (Resolve-Path $Zip).Path
    foreach ($d in Get-ChildItem -Path $src -Directory) {
        $zipPath = Join-Path $out "$($d.Name).zip"
        if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
        Compress-Archive -Path $d.FullName -DestinationPath $zipPath
        Write-Host "Built $zipPath"
    }
    Write-Host ""
    Write-Host "Upload each zip in Claude: Settings > Capabilities > Skills > Upload skill."
    Write-Host "Upload 'cedar.zip' first: the other skills rely on it."
    Show-ConnectorHelp
}
elseif ($ClaudeCode) {
    if (-not $hasClaude) { throw "Claude Code (the 'claude' command) is not installed." }
    Write-Host "Adding the Cedar marketplace to Claude Code..."
    claude plugin marketplace add $Repo
    if ($LASTEXITCODE -ne 0) { claude plugin marketplace update $Marketplace }
    Write-Host "Installing the Cedar plugin (skills + connector)..."
    claude plugin install "$Plugin@$Marketplace"
    if ($LASTEXITCODE -ne 0) { throw "Installing the plugin failed." }
    Write-Host ""
    Write-Host "Done. Start Claude Code, run /mcp, choose 'cedar' and sign in to Cedar to connect your business."
    Write-Host "Then ask, for example: ""What's waiting for me in Cedar?"""
}
else {
    Write-Host "Claude Code isn't installed, so there is nothing to install automatically."
    Write-Host "Use -SkillsDir <folder> or -Zip <folder> to get the skills for another assistant."
    Show-ConnectorHelp
}
