## Summary

Describe what changed and why (keep scope focused on a single concern).

## Related Docs / ADRs

- **ADR(s):** (e.g., `ADR-0001`, `N/A`)
- **Invariants checked:** (e.g., `INV-01`, `INV-02`, `INV-04`, `INV-09`, `INV-10`)
- **Contracts touched:** (e.g., `contracts/openapi/client-bff.yaml`, `contracts/asyncapi/fintech-events.yaml`, `None`)

## Verification & Evidence

- [ ] `scripts/validate-docs.ps1` or `scripts/validate-docs.sh` passes
- [ ] Corresponding directory `README.md` updated *(when adding new docs under `docs/`)*
- [ ] Co-located unit tests (`<module>/tests/unit/`) pass *(when code changed)*
- [ ] Integration / E2E / load tests executed *(list command & result, or `N/A`)*

## Safety & Hygiene Checklist

- [ ] Zero raw PII or secrets in code, logs, events, DLQ payloads, or docs (`INV-10`)
- [ ] Breaking API/event changes follow versioning or expand-and-contract rules (`data-contracts.md`)
- [ ] New conscious shortcuts recorded in `docs/05-tech-debt/ledger.md`
