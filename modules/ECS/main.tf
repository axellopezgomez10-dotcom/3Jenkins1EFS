
#-----------ROLES-----------
resource "aws_iam_role" "ecs_execution_role" {
  name = "ECS-execution-agomogme"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "agent_secrets_policy" {
  name = "jenkins-agent-secrets-policy"
  role = aws_iam_role.ecs_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "secretsmanager:GetSecretValue"
      ]

      Resource = values(var.agent_secrets)
    }]
  })
}
resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

#Para que los agentes tengan permismos para leer el statefile y ejecuten terraform
resource "aws_iam_role" "jenkins_agent_task_role" {
  name = "ECS-agent-task-agomogme"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

#bucket S3 
resource "aws_iam_role_policy_attachment" "jenkins_agent_poweruser" {
  role       = aws_iam_role.jenkins_agent_task_role.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

#Full access para ver si funciona asi (CAMBIAR EN UN FUTURO, NO SEGURO!!!!!)
resource "aws_iam_role_policy_attachment" "jenkins_agent_iam" {
  role       = aws_iam_role.jenkins_agent_task_role.name
  policy_arn = "arn:aws:iam::aws:policy/IAMFullAccess"
}

#-----------ECS-----------
resource "aws_ecs_cluster" "ecs" {
  name = "ecs-cluster-agomgome"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

}

#Para el controller
resource "aws_ecs_task_definition" "jenkins" {
  for_each = var.servicio

  tags = {
    Name = "${each.key}-task"
  }

  family                   = "agomogme-${each.key}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = each.value.cpu
  memory = each.value.memory

  execution_role_arn = aws_iam_role.ecs_execution_role.arn

  depends_on = [
  aws_iam_role_policy_attachment.ecs_execution_policy,
  aws_iam_role_policy.agent_secrets_policy
  ]

  container_definitions = jsonencode([
    {
      name      = each.key
      image     = "${var.repo_url}:${each.value.version}"
      essential = true

      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.jenkins.name
          "awslogs-region"        = "eu-west-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }

      mountPoints = [
      {
        sourceVolume  = "efs-volume"
        containerPath = "/var/jenkins_home"
        readOnly      = false
      }
    ]
    }
  ])

  volume {
    name      = "efs-volume"
    efs_volume_configuration {
      file_system_id = var.efs_id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = var.ap_id
      }
    }

  }
  
    
}
resource "aws_ecs_service" "jenkins_service" {
  for_each = var.servicio
  name            = "${each.key}-service"
  cluster         = aws_ecs_cluster.ecs.id
  task_definition = aws_ecs_task_definition.jenkins[each.key].arn
  desired_count   = 1
  launch_type     = "FARGATE"
  health_check_grace_period_seconds = 300
  
  # Conectando con lb se conecta con el tg
  load_balancer {
    target_group_arn = var.tg_arn
    container_name   = each.key
    container_port   = 8080
  }

  network_configuration {
    subnets = [
      var.subnet_id["ecs-subnet"]
    ]

    security_groups = [
      var.sg_id["ecs-jenkins"]
    ]

    assign_public_ip = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution_policy
  ]
}


#Para los agentes que distribuyen la tarea
resource "aws_ecs_task_definition" "jenkins_agents" {

  for_each = var.agents

  family                   = "agomogme-${each.key}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  # Sustituir por tus variables predefinidas
  cpu    = each.value.cpu
  memory = each.value.memory

  execution_role_arn = aws_iam_role.ecs_execution_role.arn
  task_role_arn      = aws_iam_role.jenkins_agent_task_role.arn

  container_definitions = jsonencode([
    {
      name      = each.key
      image     = "jenkins/inbound-agent:latest"
      essential = true

      environment = [
        {
          name  = "JENKINS_URL"
          value = "http://${var.dns_url}"
        },
        {
          name  = "JENKINS_AGENT_NAME"
          value = each.key
        },
        {
          name  = "JENKINS_WEB_SOCKET"
          value = "true"
        },
        {
          name  = "JENKINS_AGENT_WORKDIR"
          value = "/home/jenkins/agent"
        }
      ]

    secrets = [
      {
        name      = "JENKINS_SECRET"
        valueFrom = var.agent_secrets[each.key]
      }
    ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.jenkins.name
          "awslogs-region"        = "eu-west-1"
          "awslogs-stream-prefix" = each.key
        }
      }
    }
  ])
  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution_policy,
    aws_iam_role_policy_attachment.jenkins_agent_poweruser,
    aws_iam_role_policy_attachment.jenkins_agent_iam,
    aws_iam_role_policy.agent_secrets_policy,
    aws_cloudwatch_log_group.jenkins
  ]

  
}
resource "aws_ecs_service" "jenkins_agents" {

  for_each = var.agents

  name            = "${each.key}-service"
  cluster         = aws_ecs_cluster.ecs.id
  task_definition = aws_ecs_task_definition.jenkins_agents[each.key].arn

  desired_count = each.key == "agent-4" ? 0 : 1
  lifecycle { 
    ignore_changes = [desired_count]
  }
  launch_type   = "FARGATE"

  network_configuration {
    subnets = [
      var.subnet_id["ecs-subnet"]
    ]

    security_groups = [
      var.sg_id["ecs-jenkins"]
    ]

    assign_public_ip = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution_policy
  ]
}

#-----------MODULO AUTOSCALING AGENTE 4-----------
module "autoscaling" {
  source        = "/home/alex/Terraform/proyecto-docker/modules/ECS/autoscaling"
  
  cluster_name = aws_ecs_cluster.ecs.name
  agent-name = { for k, v in aws_ecs_service.jenkins_agents : k => v.name }
}
#-----------CLOUDWATCH LOGS-----------
resource "aws_cloudwatch_log_group" "jenkins" {
  name              = "/ecs/jenkins"
  retention_in_days = 7
}

