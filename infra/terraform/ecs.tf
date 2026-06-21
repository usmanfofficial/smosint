# ------------------------------------------------------------------------------
# ECS Fargate — cluster, API service (behind ALB) + worker service
# ------------------------------------------------------------------------------

resource "aws_ecs_cluster" "main" {
  name = "${local.name}-cluster"
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

# --- CloudWatch log groups ----------------------------------------------------
resource "aws_cloudwatch_log_group" "api" {
  name              = "/ecs/${local.name}-api"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "worker" {
  name              = "/ecs/${local.name}-worker"
  retention_in_days = 14
}

# ------------------------------------------------------------------------------
# Application Load Balancer (fronts the API)
# ------------------------------------------------------------------------------
resource "aws_lb" "api" {
  name               = "${local.name}-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id
}

resource "aws_lb_target_group" "api" {
  name        = "${local.name}-api-tg"
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }
}

# HTTP listener. In prod, add an HTTPS (443) listener with an ACM cert and
# redirect 80 -> 443. Left as HTTP here to keep the skeleton apply-able.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.api.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.api.arn
  }
}

# ------------------------------------------------------------------------------
# API task definition + service
# ------------------------------------------------------------------------------
resource "aws_ecs_task_definition" "api" {
  family                   = "${local.name}-api"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.api_cpu
  memory                   = var.api_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.api_task.arn

  container_definitions = jsonencode([
    {
      name      = "api"
      image     = var.api_image
      essential = true
      portMappings = [{ containerPort = 8000, protocol = "tcp" }]
      environment = [
        { name = "JOBS_QUEUE_URL", value = aws_sqs_queue.jobs.url },
        { name = "JOBS_TABLE", value = aws_dynamodb_table.jobs.name },
        { name = "ARTIFACTS_BUCKET", value = aws_s3_bucket.artifacts.bucket },
        { name = "AWS_REGION", value = var.aws_region }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.api.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "api"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "api" {
  name            = "${local.name}-api"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private[*].id
    security_groups = [aws_security_group.api.id]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.api.arn
    container_name   = "api"
    container_port   = 8000
  }

  depends_on = [aws_lb_listener.http]
}

# ------------------------------------------------------------------------------
# Worker task definition + service (the "agents")
# ------------------------------------------------------------------------------
# Phase 1: fixed small count on regular Fargate. Phase 3 swaps in Fargate Spot
# via a capacity_provider_strategy and autoscales on SQS queue depth.
# ------------------------------------------------------------------------------
resource "aws_ecs_task_definition" "worker" {
  family                   = "${local.name}-worker"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.worker_cpu
  memory                   = var.worker_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.worker_task.arn

  container_definitions = jsonencode([
    {
      name      = "worker"
      image     = var.worker_image
      essential = true
      environment = [
        { name = "JOBS_QUEUE_URL", value = aws_sqs_queue.jobs.url },
        { name = "JOBS_TABLE", value = aws_dynamodb_table.jobs.name },
        { name = "ARTIFACTS_BUCKET", value = aws_s3_bucket.artifacts.bucket },
        { name = "DOWNLOAD_CONCURRENCY", value = "15" },
        { name = "AWS_REGION", value = var.aws_region }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.worker.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "worker"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "worker" {
  name            = "${local.name}-worker"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.worker.arn
  desired_count   = var.worker_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = aws_subnet.private[*].id
    security_groups = [aws_security_group.worker.id]
  }

  # ---- Phase 3 preview: use Fargate Spot for ~70% savings ----
  # capacity_provider_strategy {
  #   capacity_provider = "FARGATE_SPOT"
  #   weight            = 1
  # }
}

# ------------------------------------------------------------------------------
# Phase 3 preview: autoscale workers on SQS backlog (commented out for MVP)
# ------------------------------------------------------------------------------
# resource "aws_appautoscaling_target" "worker" {
#   max_capacity       = 10
#   min_capacity       = 1
#   resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.worker.name}"
#   scalable_dimension = "ecs:service:DesiredCount"
#   service_namespace  = "ecs"
# }
#
# resource "aws_appautoscaling_policy" "worker_queue_depth" {
#   name               = "${local.name}-worker-scale-on-queue"
#   policy_type        = "TargetTrackingScaling"
#   resource_id        = aws_appautoscaling_target.worker.resource_id
#   scalable_dimension = aws_appautoscaling_target.worker.scalable_dimension
#   service_namespace  = aws_appautoscaling_target.worker.service_namespace
#   target_tracking_scaling_policy_configuration {
#     customized_metric_specification {
#       metric_name = "ApproximateNumberOfMessagesVisible"
#       namespace   = "AWS/SQS"
#       statistic   = "Average"
#       dimensions { name = "QueueName"  value = aws_sqs_queue.jobs.name }
#     }
#     target_value = 5.0 # ~5 queued jobs per worker
#   }
# }
