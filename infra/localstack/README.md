# `infra/localstack` (AWS LocalStack 4.0)

Deterministic local AWS emulation initialized automatically via [`init-aws.sh`](init-aws.sh) mounted into `/etc/localstack/init/ready.d/`.

## Startup Configuration Contract (AWS Secrets Manager)

All internal applications store their environment configuration and M2M credentials in **AWS Secrets Manager** (LocalStack locally) under:

```text
fintech-lab/<service-name>/config
```

Seeded services:
- `ledger-api`, `payment-orchestrator`, `reconciliation-worker`, `notification-worker`
- `config-api`, `auth-api`, `client-bff`, `backoffice-bff`
- `external-provider/api-key` (fictional stub credential)

### Rules for Services
1. **Load once at startup (fail-fast):** fetch `fintech-lab/<service-name>/config` before opening HTTP/Kafka listeners. If the secret is missing or invalid, terminate startup immediately.
2. **Never log secret payloads (`INV-10`):** log only the secret name and load status, never raw values.
3. **Bootstrap env vars only:** services receive only `AWS_REGION`, `AWS_ENDPOINT_URL` (local dev), and `CONFIG_SECRET_NAME` via environment variables.
