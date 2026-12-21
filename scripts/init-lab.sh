#!/usr/bin/env bash
# Initializes and verifies the fintech-core-lab monorepo structure.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== fintech-core-lab: init-lab ==="

missing_required=0

check_tool() {
  local name="$1"
  local required="$2"
  if command -v "$name" >/dev/null 2>&1; then
    echo "[OK] ${name} found at $(command -v "$name")"
  elif [[ "$required" == "true" ]]; then
    echo "[ERROR] Required tool missing: ${name}" >&2
    missing_required=1
  else
    echo "[WARN] Optional tool missing (needed in later phases): ${name}"
  fi
}

check_tool git true
check_tool dotnet false
check_tool docker false

expected_dirs=(
  "docs/00-intent"
  "docs/01-adrs"
  "docs/02-modeling"
  "docs/03-diagrams"
  "docs/04-tradeoffs"
  "docs/05-tech-debt"
  "docs/06-reports/bluf"
  "docs/06-reports/star"
  "docs/07-runbooks"
  "docs/templates"
  "contracts/openapi"
  "contracts/asyncapi"
  "src/services/auth-api"
  "src/services/auth-api/tests/unit"
  "src/services/backoffice-bff"
  "src/services/backoffice-bff/tests/unit"
  "src/services/client-bff"
  "src/services/client-bff/tests/unit"
  "src/services/config-api"
  "src/services/config-api/tests/unit"
  "src/services/ledger-api"
  "src/services/ledger-api/tests/unit"
  "src/services/notification-worker"
  "src/services/notification-worker/tests/unit"
  "src/services/payment-orchestrator"
  "src/services/payment-orchestrator/tests/unit"
  "src/services/reconciliation-worker"
  "src/services/reconciliation-worker/tests/unit"
  "src/apps/backoffice-web"
  "src/apps/backoffice-web/tests/unit"
  "src/apps/client-app"
  "src/apps/client-app/tests/unit"
  "src/building-blocks/contracts"
  "src/building-blocks/contracts/tests/unit"
  "src/building-blocks/idempotency"
  "src/building-blocks/idempotency/tests/unit"
  "src/building-blocks/observability"
  "src/building-blocks/observability/tests/unit"
  "tests/e2e"
  "tests/integration"
  "tests/load-and-chaos"
  "infra"
  "infra/api-gateway"
  "infra/keycloak"
  "infra/localstack"
  "infra/mock-provider"
  "infra/postgres"
  "scripts"
)

created_dirs=0
created_keep=0

for rel_dir in "${expected_dirs[@]}"; do
  full_path="${REPO_ROOT}/${rel_dir}"
  if [[ ! -d "$full_path" ]]; then
    mkdir -p "$full_path"
    created_dirs=$((created_dirs + 1))
    echo "[CREATED] ${rel_dir}"
  fi

  if [[ -z "$(ls -A "$full_path")" ]]; then
    touch "${full_path}/.gitkeep"
    created_keep=$((created_keep + 1))
    echo "[GITKEEP] ${rel_dir}/.gitkeep"
  fi
done

echo "Summary: ${created_dirs} directories created, ${created_keep} .gitkeep files added."

if [[ "$missing_required" -ne 0 ]]; then
  exit 1
fi

exit 0
