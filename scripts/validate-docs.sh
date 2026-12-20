#!/usr/bin/env bash
# Validates docs-as-code rules for fintech-core-lab:
# 1. Every ADR in docs/01-adrs/ADR-*.md contains required sections: Status, Context, Decision, Consequences.
# 2. Every .mmd file in docs/03-diagrams/ is non-empty.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

errors=()

echo "=== fintech-core-lab: validate-docs ==="

# 1. Validate ADRs
adr_dir="${REPO_ROOT}/docs/01-adrs"
shopt -s nullglob
adr_files=("${adr_dir}"/ADR-*.md)
shopt -u nullglob

if [[ "${#adr_files[@]}" -eq 0 ]]; then
  errors+=("No ADR-*.md files found in docs/01-adrs/.")
else
  adr_index="${adr_dir}/README.md"

  for file in "${adr_files[@]}"; do
    base="$(basename "$file")"
    missing=()

    if ! grep -qiE '(^##[[:space:]]+Status\b|\*\*Status:\*\*)' "$file"; then
      missing+=("Status")
    fi
    if ! grep -qiE '^##[[:space:]]+Context\b' "$file"; then
      missing+=("Context")
    fi
    if ! grep -qiE '^##[[:space:]]+Decision\b' "$file"; then
      missing+=("Decision")
    fi
    if ! grep -qiE '^##[[:space:]]+Consequences\b' "$file"; then
      missing+=("Consequences")
    fi

    if [[ "${#missing[@]}" -gt 0 ]]; then
      errors+=("ADR missing required section(s) [${missing[*]}]: docs/01-adrs/${base}")
    elif [[ ! -f "$adr_index" ]] || ! grep -qF "$base" "$adr_index"; then
      errors+=("ADR not indexed in docs/01-adrs/README.md: ${base}")
    else
      echo "[OK] ADR valid and indexed: docs/01-adrs/${base}"
    fi
  done
fi

# 2. Validate Mermaid diagrams
diagrams_dir="${REPO_ROOT}/docs/03-diagrams"
shopt -s nullglob
mmd_files=("${diagrams_dir}"/*.mmd)
shopt -u nullglob

if [[ "${#mmd_files[@]}" -eq 0 ]]; then
  errors+=("No .mmd diagram files found in docs/03-diagrams/.")
else
  for file in "${mmd_files[@]}"; do
    base="$(basename "$file")"
    if [[ ! -s "$file" ]] || [[ -z "$(tr -d '[:space:]' < "$file")" ]]; then
      errors+=("Diagram file is empty: docs/03-diagrams/${base}")
    else
      echo "[OK] Diagram non-empty: docs/03-diagrams/${base}"
    fi
  done
fi

# 3. Result
if [[ "${#errors[@]}" -gt 0 ]]; then
  echo ""
  echo "Validation FAILED:" >&2
  for err in "${errors[@]}"; do
    echo "  - ${err}" >&2
  done
  exit 1
fi

echo ""
echo "Validation PASSED: ${#adr_files[@]} ADR(s) and ${#mmd_files[@]} diagram(s) verified."
exit 0
