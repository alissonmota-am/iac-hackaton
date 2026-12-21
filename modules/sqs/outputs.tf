output "queue_url" {
  description = "URL da fila SQS (AWS_SQS_URL)"
  value       = aws_sqs_queue.this.url
}

output "queue_arn" {
  description = "ARN da fila SQS"
  value       = aws_sqs_queue.this.arn
}

output "dlq_arn" {
  description = "ARN da dead-letter queue"
  value       = aws_sqs_queue.dlq.arn
}
