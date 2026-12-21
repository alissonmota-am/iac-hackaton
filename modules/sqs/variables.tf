variable "queue_name" {
  description = "Nome da fila SQS (a DLQ usa o mesmo nome com o sufixo -dlq)"
  type        = string
}

variable "max_receive_count" {
  description = "Quantas vezes uma mensagem e recebida antes de ir para a DLQ"
  type        = number
  default     = 5
}
