resource "aws_appautoscaling_target" "agent_4" {
  max_capacity       = 1
  min_capacity       = 0
  resource_id        = "service/${var.cluster_name}/${var.agent-name["agent-4"]}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

#--------------POLITICAS----------
resource "aws_appautoscaling_policy" "agent_4_up" {
  name               = "agent-4-up"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.agent_4.resource_id
  scalable_dimension = aws_appautoscaling_target.agent_4.scalable_dimension
  service_namespace  = aws_appautoscaling_target.agent_4.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 60
    metric_aggregation_type = "Maximum"

    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = 1
    }
  }
}
resource "aws_appautoscaling_policy" "agent_4_down" {
  name               = "agent-4-down"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.agent_4.resource_id
  scalable_dimension = aws_appautoscaling_target.agent_4.scalable_dimension
  service_namespace  = aws_appautoscaling_target.agent_4.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 300
    metric_aggregation_type = "Maximum"

    step_adjustment {
      metric_interval_upper_bound = 0
      scaling_adjustment          = -1
    }
  }
}

#--------------ALARMAS------------
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "agents-cpu-encima-40"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 40
  alarm_actions       = [aws_appautoscaling_policy.agent_4_up.arn]

  metric_query {
    id          = "max_cpu"
    expression  = "MAX([m1, m2, m3])"
    return_data = true
  }

  metric_query {
    id = "m1"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-1"]
      }
    }
  }

  metric_query {
    id = "m2"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-2"]
      }
    }
  }

  metric_query {
    id = "m3"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-3"]
      }
    }
  }
}
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "agents-cpu-debajo-35"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 5
  threshold           = 35
  alarm_actions       = [aws_appautoscaling_policy.agent_4_down.arn]

  metric_query {
    id          = "max_cpu"
    expression  = "MAX([m1, m2, m3])"
    return_data = true
  }

  metric_query {
    id = "m1"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-1"]
      }
    }
  }

  metric_query {
    id = "m2"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-2"]
      }
    }
  }

  metric_query {
    id = "m3"
    metric {
      metric_name = "CPUUtilization"
      namespace   = "AWS/ECS"
      period      = 60
      stat        = "Average"
      dimensions = {
        ClusterName = var.cluster_name
        ServiceName = var.agent-name["agent-3"]
      }
    }
  }
}