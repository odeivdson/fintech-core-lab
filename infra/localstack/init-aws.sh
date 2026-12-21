#!/usr/bin/env bash
# Deterministic LocalStack bootstrap for fintech-core-lab (local dev only — TD-002).
set -euo pipefail

echo "[localstack-init] Provisioning S3 bucket, SNS topic, SQS queue, and startup configuration secrets..."

# S3 bucket for archived reconciliation reports
awslocal s3 mb s3://fintech-lab-reconciliation-reports 2>/dev/null || true

# SNS topic + SQS queue for outbound edge notifications (NOT domain events — see ADR-0002)
TOPIC_ARN="$(awslocal sns create-topic --name fintech-lab-notifications --query 'TopicArn' --output text)"
QUEUE_URL="$(awslocal sqs create-queue --queue-name fintech-lab-notifications-queue --query 'QueueUrl' --output text)"
QUEUE_ARN="$(awslocal sqs get-queue-attributes --queue-url "${QUEUE_URL}" --attribute-names QueueArn --query 'Attributes.QueueArn' --output text)"
awslocal sns subscribe --topic-arn "${TOPIC_ARN}" --protocol sqs --notification-endpoint "${QUEUE_ARN}" >/dev/null

# Helper to seed non-production placeholder startup secrets (idempotent)
seed_secret() {
  local name="$1"
  local value="$2"
  awslocal secretsmanager create-secret --name "${name}" --secret-string "${value}" 2>/dev/null || true
}

# External provider placeholder credential (strictly fictional)
seed_secret "fintech-lab/external-provider/api-key" '{"providerUrl":"http://localhost:8090","apiKey":"local-dev-placeholder"}'

# Per-service startup configuration & credentials (retrieved once at startup, fail-fast if missing)
seed_secret "fintech-lab/ledger-api/config" '{"postgresDatabase":"ledger_db","postgresHost":"localhost","postgresPort":5432,"kafkaBootstrap":"localhost:9092","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab"}'
seed_secret "fintech-lab/payment-orchestrator/config" '{"postgresDatabase":"payments_db","postgresHost":"localhost","postgresPort":5432,"redisHost":"localhost:6379","kafkaBootstrap":"localhost:9092","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab","keycloakClientId":"payment-orchestrator"}'
seed_secret "fintech-lab/reconciliation-worker/config" '{"mongoDatabase":"reconciliation_db","mongoUri":"mongodb://localhost:27017","kafkaBootstrap":"localhost:9092","s3ReportsBucket":"fintech-lab-reconciliation-reports","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab","keycloakClientId":"reconciliation-worker"}'
seed_secret "fintech-lab/notification-worker/config" '{"mongoDatabase":"notifications_db","mongoUri":"mongodb://localhost:27017","kafkaBootstrap":"localhost:9092","snsTopicName":"fintech-lab-notifications","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab","keycloakClientId":"notification-worker"}'
seed_secret "fintech-lab/config-api/config" '{"mongoDatabase":"config_db","mongoUri":"mongodb://localhost:27017","redisHost":"localhost:6379","kafkaBootstrap":"localhost:9092","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab"}'
seed_secret "fintech-lab/auth-api/config" '{"mongoDatabase":"auth_db","mongoUri":"mongodb://localhost:27017","redisHost":"localhost:6379","kafkaBootstrap":"localhost:9092","keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab"}'
seed_secret "fintech-lab/client-bff/config" '{"keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab","keycloakClientId":"client-bff","paymentsBaseUrl":"http://localhost:5100","ledgerBaseUrl":"http://localhost:5200","authApiBaseUrl":"http://localhost:5400"}'
seed_secret "fintech-lab/backoffice-bff/config" '{"keycloakIssuer":"http://localhost:8080/realms/fintech-core-lab","keycloakClientId":"backoffice-bff","configApiBaseUrl":"http://localhost:5300","reconciliationBaseUrl":"http://localhost:5500","ledgerBaseUrl":"http://localhost:5200","authApiBaseUrl":"http://localhost:5400"}'

echo "[localstack-init] Done."
