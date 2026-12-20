#!/usr/bin/env bash
# Deterministic LocalStack bootstrap for fintech-core-lab (local dev only — TD-002).
set -euo pipefail

echo "[localstack-init] Provisioning S3 bucket, SNS topic, SQS queue, and dummy secret..."

# S3 bucket for archived reconciliation reports
awslocal s3 mb s3://fintech-lab-reconciliation-reports 2>/dev/null || true

# SNS topic + SQS queue for outbound edge notifications (NOT domain events — see ADR-0002)
TOPIC_ARN="$(awslocal sns create-topic --name fintech-lab-notifications --query 'TopicArn' --output text)"
QUEUE_URL="$(awslocal sqs create-queue --queue-name fintech-lab-notifications-queue --query 'QueueUrl' --output text)"
QUEUE_ARN="$(awslocal sqs get-queue-attributes --queue-url "${QUEUE_URL}" --attribute-names QueueArn --query 'Attributes.QueueArn' --output text)"
awslocal sns subscribe --topic-arn "${TOPIC_ARN}" --protocol sqs --notification-endpoint "${QUEUE_ARN}" >/dev/null

# Placeholder secret (strictly fictional local dev value)
awslocal secretsmanager create-secret \
  --name fintech-lab/external-provider/api-key \
  --secret-string '{"apiKey":"local-dev-placeholder-not-a-real-secret"}' 2>/dev/null || true

echo "[localstack-init] Done."
