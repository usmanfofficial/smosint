# ------------------------------------------------------------------------------
# SQS — job queue + dead-letter queue
# ------------------------------------------------------------------------------
# The API enqueues a job; workers poll this queue. Failed messages (after N
# receives) move to the DLQ for inspection instead of looping forever.
# ------------------------------------------------------------------------------

resource "aws_sqs_queue" "jobs_dlq" {
  name                      = "${local.name}-jobs-dlq"
  message_retention_seconds = 1209600 # 14 days
}

resource "aws_sqs_queue" "jobs" {
  name                       = "${local.name}-jobs"
  visibility_timeout_seconds = 900 # >= worker max processing time
  message_retention_seconds  = 345600 # 4 days

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.jobs_dlq.arn
    maxReceiveCount     = 3
  })
}
