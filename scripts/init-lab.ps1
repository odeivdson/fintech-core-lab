#!/usr/bin/env pwsh
# Initializes and verifies the fintech-core-lab monorepo structure.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot

Write-Host '=== fintech-core-lab: init-lab ===' -ForegroundColor Cyan

# 1. Check prerequisites
$tools = @(
    @{ Name = 'git';    Required = $true  }
    @{ Name = 'dotnet'; Required = $false }
    @{ Name = 'docker'; Required = $false }
)

$missingRequired = $false
foreach ($tool in $tools) {
    $cmd = Get-Command $tool.Name -ErrorAction SilentlyContinue
    if ($null -ne $cmd) {
        Write-Host ("[OK] {0} found at {1}" -f $tool.Name, $cmd.Source) -ForegroundColor Green
    }
    elseif ($tool.Required) {
        Write-Host ("[ERROR] Required tool missing: {0}" -f $tool.Name) -ForegroundColor Red
        $missingRequired = $true
    }
    else {
        Write-Host ("[WARN] Optional tool missing (needed in later phases): {0}" -f $tool.Name) -ForegroundColor Yellow
    }
}

# 2. Ensure expected directories exist and place .gitkeep only in empty folders
$expectedDirs = @(
    'docs/00-intent'
    'docs/01-adrs'
    'docs/02-modeling'
    'docs/03-diagrams'
    'docs/04-tradeoffs'
    'docs/05-tech-debt'
    'docs/06-reports/bluf'
    'docs/06-reports/star'
    'docs/07-runbooks'
    'docs/templates'
    'contracts/openapi'
    'contracts/asyncapi'
    'src/services/auth-api'
    'src/services/auth-api/tests/unit'
    'src/services/backoffice-bff'
    'src/services/backoffice-bff/tests/unit'
    'src/services/client-bff'
    'src/services/client-bff/tests/unit'
    'src/services/config-api'
    'src/services/config-api/tests/unit'
    'src/services/ledger-api'
    'src/services/ledger-api/tests/unit'
    'src/services/notification-worker'
    'src/services/notification-worker/tests/unit'
    'src/services/payment-orchestrator'
    'src/services/payment-orchestrator/tests/unit'
    'src/services/reconciliation-worker'
    'src/services/reconciliation-worker/tests/unit'
    'src/apps/backoffice-web'
    'src/apps/backoffice-web/tests/unit'
    'src/apps/client-app'
    'src/apps/client-app/tests/unit'
    'src/building-blocks/contracts'
    'src/building-blocks/contracts/tests/unit'
    'src/building-blocks/idempotency'
    'src/building-blocks/idempotency/tests/unit'
    'src/building-blocks/observability'
    'src/building-blocks/observability/tests/unit'
    'tests/e2e'
    'tests/integration'
    'tests/load-and-chaos'
    'infra'
    'infra/api-gateway'
    'infra/keycloak'
    'infra/localstack'
    'infra/mock-provider'
    'infra/postgres'
    'scripts'
)

$createdDirs = 0
$createdKeep = 0

foreach ($relDir in $expectedDirs) {
    $fullPath = Join-Path $repoRoot $relDir
    if (-not (Test-Path -Path $fullPath -PathType Container)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        $createdDirs++
        Write-Host ("[CREATED] {0}" -f $relDir) -ForegroundColor Green
    }

    $items = @(Get-ChildItem -Path $fullPath -Force)
    if ($items.Count -eq 0) {
        $gitkeep = Join-Path $fullPath '.gitkeep'
        New-Item -ItemType File -Path $gitkeep -Force | Out-Null
        $createdKeep++
        Write-Host ("[GITKEEP] {0}/.gitkeep" -f $relDir) -ForegroundColor DarkGray
    }
}

Write-Host ("Summary: {0} directories created, {1} .gitkeep files added." -f $createdDirs, $createdKeep)

if ($missingRequired) {
    exit 1
}

exit 0
