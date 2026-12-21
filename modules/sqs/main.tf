################################################################################
# Dead-letter queue: recebe as mensagens que falharam max_receive_count vezes
################################################################################
resource "aws_sqs_queue" "dlq" {
  name                      = "${var.queue_name}-dlq"
  message_retention_seconds = 1209600 # 14 dias

  tags = {
    Name = "${var.queue_name}-dlq"
  }
}

################################################################################
# Fila principal (eventos de doacao publicados pelo donation-service)
################################################################################
resource "aws_sqs_queue" "this" {
  name                       = var.queue_name
  visibility_timeout_seconds = 30
  message_retention_seconds  = 345600 # 4 dias

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = {
    Name = var.queue_name
  }
}
