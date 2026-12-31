<#
.SYNOPSIS
  Install reusable AI agent skills into Antigravity, Claude Code, and/or OpenAI Codex on Windows.

.DESCRIPTION
  Copies or links skill folders from ./skills/<name> (each containing SKILL.md) into the
  target agent's global skills directory (or a project directory when -Project is passed).

.EXAMPLE
  .\install.ps1 -Antigravity -Skill buying-research
  .\install.ps1 -Claude -Codex -Force
  .\install.ps1 -All -DryRun
  .\install.ps1 -All -Mode link -Force
  .\install.ps1 -Claude -Project C:\path\to\repo
  .\install.ps1 -List
#>

[CmdletBinding()]
param(
    [switch]$Antigravity,
    [switch]$Claude,
    [switch]$Codex,
    [switch]$All,
    [string[]]$Skill = @(),
    [ValidateSet('copy', 'link')]
    [string]$Mode = 'copy',
    [string]$Project = '',
    [switch]$Force,
    [switch]$DryRun,
    [switch]$List
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillsRoot = Join-Path $ScriptDir 'skills'

if (-not (Test-Path -LiteralPath $SkillsRoot -PathType Container)) {
    throw "Skills directory not found: $SkillsRoot"
}

# Discover valid skills (subfolders containing SKILL.md)
$AvailableSkills = Get-ChildItem -LiteralPath $SkillsRoot -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf } |
    Sort-Object Name

if ($List) {
    Write-Host "Available skills in ${SkillsRoot}:"
    foreach ($s in $AvailableSkills) {
        Write-Host "  - $($s.Name)"
    }
    exit 0
}

if ($All) {
    $Antigravity = $true
    $Claude = $true
    $Codex = $true
}

if (-not ($Antigravity -or $Claude -or $Codex)) {
    Write-Host "Error: Specify at least one target flag: -Antigravity, -Claude, -Codex, or -All (or -List)." -ForegroundColor Red
    exit 1
}

# Resolve which skills to install
$SelectedSkills = @()
if ($Skill.Count -gt 0) {
    foreach ($name in $Skill) {
        $match = $AvailableSkills | Where-Object { $_.Name -eq $name } | Select-Object -First 1
        if (-not $match) {
            throw "Skill '$name' not found (or missing SKILL.md) under $SkillsRoot. Run with -List to see available skills."
        }
        $SelectedSkills += $match
    }
} else {
    $SelectedSkills = @($AvailableSkills)
}

if ($SelectedSkills.Count -eq 0) {
    throw "No valid skills found under $SkillsRoot."
}

# Resolve destination roots per target
$Targets = @()
if ($Project) {
    $ProjectRoot = (Resolve-Path -LiteralPath $Project).Path
    if ($Antigravity) { $Targets += [PSCustomObject]@{ Agent = 'Antigravity'; Root = Join-Path $ProjectRoot '.agents\skills' } }
    if ($Codex)       { $Targets += [PSCustomObject]@{ Agent = 'Codex';       Root = Join-Path $ProjectRoot '.agents\skills' } }
    if ($Claude)      { $Targets += [PSCustomObject]@{ Agent = 'Claude';      Root = Join-Path $ProjectRoot '.claude\skills' } }
} else {
    $HomeDir = $env:USERPROFILE
    if ($Antigravity) {
        $Targets += [PSCustomObject]@{ Agent = 'Antigravity'; Root = Join-Path $HomeDir '.gemini\config\skills' }
    }
    if ($Claude) {
        $Targets += [PSCustomObject]@{ Agent = 'Claude'; Root = Join-Path $HomeDir '.claude\skills' }
    }
    if ($Codex) {
        $CodexRoot = if ($env:CODEX_HOME) {
            Join-Path $env:CODEX_HOME 'skills'
        } else {
            Join-Path $HomeDir '.agents\skills'
        }
        $Targets += [PSCustomObject]@{ Agent = 'Codex'; Root = $CodexRoot }
    }
}

# Deduplicate destinations (e.g., Antigravity + Codex in -Project mode share .agents\skills)
$UniqueTargets = @()
$SeenRoots = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($t in $Targets) {
    if ($SeenRoots.Add($t.Root)) {
        $UniqueTargets += $t
    } else {
        $existing = $UniqueTargets | Where-Object { $_.Root -ieq $t.Root } | Select-Object -First 1
        $existing.Agent = "$($existing.Agent)+$($t.Agent)"
    }
}

foreach ($target in $UniqueTargets) {
    Write-Host "`n[$($target.Agent)] -> $($target.Root)" -ForegroundColor Cyan

    if (-not $DryRun -and -not (Test-Path -LiteralPath $target.Root)) {
        New-Item -ItemType Directory -Path $target.Root -Force | Out-Null
    }

    foreach ($sk in $SelectedSkills) {
        $dest = Join-Path $target.Root $sk.Name
        $exists = Test-Path -LiteralPath $dest

        if ($exists -and -not $Force) {
            Write-Host "  SKIP  $($sk.Name) (already exists; pass -Force to overwrite)" -ForegroundColor Yellow
            continue
        }

        if ($DryRun) {
            $verb = if ($exists) { "OVERWRITE ($Mode)" } else { "INSTALL ($Mode)" }
            Write-Host "  DRY   $verb $($sk.Name) -> $dest" -ForegroundColor DarkGray
            continue
        }

        if ($exists) {
            $item = Get-Item -LiteralPath $dest -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                # Remove junction/symlink without recursing into source directory
                cmd /c "rmdir `"$dest`"" | Out-Null
            } else {
                Remove-Item -LiteralPath $dest -Recurse -Force
            }
        }

        if ($Mode -eq 'link') {
            try {
                New-Item -ItemType SymbolicLink -Path $dest -Target $sk.FullName -ErrorAction Stop | Out-Null
                Write-Host "  LINK  $($sk.Name) -> $($sk.FullName)" -ForegroundColor Green
            } catch {
                # Junction works on Windows without Admin/Developer Mode
                New-Item -ItemType Junction -Path $dest -Target $sk.FullName -ErrorAction Stop | Out-Null
                Write-Host "  JUNC  $($sk.Name) -> $($sk.FullName)" -ForegroundColor Green
            }
        } else {
            Copy-Item -LiteralPath $sk.FullName -Destination $dest -Recurse -Force
            Write-Host "  COPY  $($sk.Name) -> $dest" -ForegroundColor Green
        }
    }
}

Write-Host "`nDone." -ForegroundColor Green
