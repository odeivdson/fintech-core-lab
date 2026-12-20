#!/usr/bin/env pwsh
# Validates docs-as-code rules for fintech-core-lab:
# 1. Every ADR in docs/01-adrs/ADR-*.md contains required sections: Status, Context, Decision, Consequences.
# 2. Every .mmd file in docs/03-diagrams/ is non-empty.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$errors = New-Object System.Collections.Generic.List[string]

Write-Host '=== fintech-core-lab: validate-docs ===' -ForegroundColor Cyan

# 1. Validate ADRs
$adrDir = Join-Path $repoRoot 'docs/01-adrs'
$adrFiles = @(Get-ChildItem -Path $adrDir -Filter 'ADR-*.md' -File -ErrorAction SilentlyContinue)

if ($adrFiles.Count -eq 0) {
    $errors.Add('No ADR-*.md files found in docs/01-adrs/.')
}
else {
    $requiredSections = @(
        @{ Name = 'Status';       Pattern = '(?im)(^##\s+Status\b|\*\*Status:\*\*)' }
        @{ Name = 'Context';      Pattern = '(?im)^##\s+Context\b' }
        @{ Name = 'Decision';     Pattern = '(?im)^##\s+Decision\b' }
        @{ Name = 'Consequences'; Pattern = '(?im)^##\s+Consequences\b' }
    )

    $adrIndexPath = Join-Path $adrDir 'README.md'
    $adrIndexContent = if (Test-Path -Path $adrIndexPath -PathType Leaf) {
        Get-Content -Path $adrIndexPath -Raw -Encoding UTF8
    } else {
        ''
    }

    foreach ($file in $adrFiles) {
        $content = Get-Content -Path $file.FullName -Raw -Encoding UTF8
        $missing = @()
        foreach ($section in $requiredSections) {
            if ($content -notmatch $section.Pattern) {
                $missing += $section.Name
            }
        }

        if ($missing.Count -gt 0) {
            $errors.Add(("ADR missing required section(s) [{0}]: docs/01-adrs/{1}" -f ($missing -join ', '), $file.Name))
        }
        elseif ($adrIndexContent -notmatch [regex]::Escape($file.Name)) {
            $errors.Add(("ADR not indexed in docs/01-adrs/README.md: {0}" -f $file.Name))
        }
        else {
            Write-Host ("[OK] ADR valid and indexed: docs/01-adrs/{0}" -f $file.Name) -ForegroundColor Green
        }
    }
}

# 2. Validate Mermaid diagrams
$diagramsDir = Join-Path $repoRoot 'docs/03-diagrams'
$mmdFiles = @(Get-ChildItem -Path $diagramsDir -Filter '*.mmd' -File -ErrorAction SilentlyContinue)

if ($mmdFiles.Count -eq 0) {
    $errors.Add('No .mmd diagram files found in docs/03-diagrams/.')
}
else {
    foreach ($file in $mmdFiles) {
        $raw = Get-Content -Path $file.FullName -Raw -Encoding UTF8
        if ([string]::IsNullOrWhiteSpace($raw)) {
            $errors.Add(("Diagram file is empty: docs/03-diagrams/{0}" -f $file.Name))
        }
        else {
            Write-Host ("[OK] Diagram non-empty: docs/03-diagrams/{0}" -f $file.Name) -ForegroundColor Green
        }
    }
}

# 3. Result
if ($errors.Count -gt 0) {
    Write-Host ''
    Write-Host 'Validation FAILED:' -ForegroundColor Red
    foreach ($err in $errors) {
        Write-Host ("  - {0}" -f $err) -ForegroundColor Red
    }
    exit 1
}

Write-Host ''
Write-Host ("Validation PASSED: {0} ADR(s) and {1} diagram(s) verified." -f $adrFiles.Count, $mmdFiles.Count) -ForegroundColor Green
exit 0
