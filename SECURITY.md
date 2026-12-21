# Security Policy

## Scope

**`fintech-core-lab`** is a public educational architecture laboratory using **100% fictional data, accounts, and credentials**. It is **not** intended for production financial workloads (see `docs/05-tech-debt/ledger.md` — `TD-002`).

## Reporting a Vulnerability or Accidental Secret Exposure

If you discover a security issue, misconfiguration, or accidentally committed secret in this repository:

1. **Do not** open a public issue containing sensitive details.
2. Report it privately via GitHub **Private Vulnerability Reporting** (Security tab → *Report a vulnerability*) or contact the repository owner directly.

## Guardrails

- Automated secret scanning runs on every push and pull request via [`.github/workflows/security-ci.yml`](.github/workflows/security-ci.yml) (`gitleaks`).
- Dependency updates are monitored weekly via [`.github/dependabot.yml`](.github/dependabot.yml).
- No raw PII or secrets are permitted in immutable ledgers, events, logs, or docs (`INV-10`).
