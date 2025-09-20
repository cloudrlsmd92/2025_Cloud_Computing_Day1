resource "aws_cloudwatch_log_group" "hub" {
  name = "/ws25/flow/hub"

  tags = {
    Name = "/ws25/flow/hub"
  }
}

resource "aws_cloudwatch_log_group" "app" {
  name = "/ws25/flow/app"

  tags = {
    Name = "/ws25/flow/app"
  }
}

resource "aws_cloudwatch_log_group" "green" {
  name = "/ws25/logs/green"

  tags = {
    Name = "/ws25/logs/green"
  }
}

resource "aws_cloudwatch_log_group" "red" {
  name = "/ws25/logs/red"

  tags = {
    Name = "/ws25/logs/red"
  }
}

resource "aws_cloudwatch_metric_alarm" "app_alb_4xx" {
  alarm_name                = "ws25-app-alb-4xx"
  namespace                 = "AWS/ApplicationELB"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  evaluation_periods        = 1
  metric_name               = "HTTPCode_ELB_4XX_Count"
  period                    = 300
  statistic                 = "Sum"
  threshold                 = 10

  dimensions = {
    LoadBalancer = var.app_alb_arn_suffix
  }
}

resource "aws_cloudwatch_metric_alarm" "app_alb_5xx" {
  alarm_name          = "ws25-app-alb-5xx"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 5

  dimensions = {
    LoadBalancer = var.app_alb_arn_suffix
  }
}

resource "aws_cloudwatch_log_metric_filter" "hub" {
  name           = "ws25-hub-vpc-accept-count"
  log_group_name = aws_cloudwatch_log_group.hub.name
  pattern        = "\"ACCEPT OK\""

  metric_transformation {
    name      = "ws25-hub-vpc-accept"
    namespace = "VPCFlowLogs"
    value     = "1"
  }
}

resource "aws_cloudwatch_log_metric_filter" "app" {
  name           = "ws25-app-vpc-accept-count"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "\"ACCEPT OK\""

  metric_transformation {
    name      = "ws25-app-vpc-accept"
    namespace = "VPCFlowLogs"
    value     = "1"
  }
}


resource "aws_cloudwatch_log_metric_filter" "green_get" {
  name           = "green-get-count"
  log_group_name = aws_cloudwatch_log_group.green.name
  pattern        = "\"GET /green\""

  metric_transformation {
    name      = "green-get-count"
    namespace = "Custom/ALB"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.green]
}

resource "aws_cloudwatch_log_metric_filter" "green_post" {
  name           = "green-post-count"
  log_group_name = aws_cloudwatch_log_group.green.name
  pattern        = "\"POST /green\""

  metric_transformation {
    name      = "green-post-count"
    namespace = "Custom/ALB"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.green]
}

resource "aws_cloudwatch_log_metric_filter" "red_get" {
  name           = "red-get-count"
  log_group_name = aws_cloudwatch_log_group.red.name
  pattern        = "\"GET /red\""

  metric_transformation {
    name      = "red-get-count"
    namespace = "Custom/ALB"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.red]
}

resource "aws_cloudwatch_log_metric_filter" "red_post" {
  name           = "red-post-count"
  log_group_name = aws_cloudwatch_log_group.red.name
  pattern        = "\"POST /red\""

  metric_transformation {
    name      = "red-post-count"
    namespace = "Custom/ALB"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.red]
}

resource "aws_cloudwatch_dashboard" "cw" {
  dashboard_name = "ws25-metrics"
  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric",
        x = 0, y = 0, width = 6, height = 5,
        properties = {
          title = "ws25-app-vpc accept, ws25-hub-vpc accept",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [ "VPCFlowLogs", "ws25-hub-vpc-accept", {"label": "ws-hub-vpc-accept" }],
            [ "VPCFlowLogs", "ws25-app-vpc-accept", {"label": "ws-app-vpc-accept" }]
          ],
          stat = "Sum",
          period = 60
        }
      },

      {
        type = "metric",
        x = 6, y = 0, width = 6, height = 5,
        properties = {
          title = "GET /green, POST /green",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [ "Custom/ALB", "green-get-count", {"label": "GET /green" }],
            [ "Custom/ALB", "green-post-count", {"label": "POST /green" } ]
          ],
          stat = "Sum",
          period = 60
        }
      },

      {
        type = "metric",
        x = 12, y = 0, width = 6, height = 5,
        properties = {
          title = "GET /red, POST /red",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [ "Custom/ALB", "red-get-count", {"label": "GET /red" }],
            [ "Custom/ALB", "red-post-count", {"label": "POST /red" } ]
          ],
          stat = "Sum",
          period = 60
        }
      },

      {
        type = "metric",
        x = 18, y = 0, width = 6, height = 5,
        properties = {
          title = "Top 서비스 per CPU 사용률",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [ "ECS/ContainerInsights", "CpuUtilized", "ServiceName", "${var.green_ecs_service_name}", "ClusterName", "${var.ecs_cluster_name}" ],
            [ "ECS/ContainerInsights", "CpuUtilized", "ServiceName", "${var.red_ecs_service_name}", "ClusterName", "${var.ecs_cluster_name}" ]
          ],
          stat = "Average",
          period = 60,
          legend = {
            position = "right"
          },
          yAxis = {
            left = {
              label = "",
              min   = 0,
              max   = 80
            }
          },
          annotations = {
            horizontal = [
              {
                label = "High Utilization >=",
                value = 80
              }
            ]
          }
        }
      },

      {
        type = "metric",
        x = 0, y = 6, width = 6, height = 5,
        properties = {
          title = "Top 작업 per CPU 사용률",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [{expression = "SELECT MAX(TaskCpuUtilization) FROM SCHEMA(\"ECS/ContainerInsights\", ClusterName, TaskDefinitionFamily, TaskId) GROUP BY ClusterName, TaskDefinitionFamily, TaskId ORDER BY MAX() DESC LIMIT 10"}]
          ],
          stat = "Average",
          period = 60
          legend = {
            position = "right"
          }
        }
      },

      {
        type = "metric",
        x = 6, y = 6, width = 6, height = 5,
        properties = {
          title = "Top 컨테이너 per CPU 사용률",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [{expression = "SELECT MAX(ContainerCpuUtilization) FROM SCHEMA(\"ECS/ContainerInsights\", ClusterName, TaskDefinitionFamily, TaskId, ContainerName) GROUP BY ClusterName, TaskDefinitionFamily, TaskId, ContainerName ORDER BY MAX() DESC LIMIT 10"}]
          ],
          stat = "Average",
          period = 60
          legend = {
            position = "right"
          }
        }
      },
    
      {
        type = "metric",
        x = 12, y = 6, width = 6, height = 5,
        properties = {
          title = "HTTPCode_ELB_4XX_Count, HTTPCode_ELB_5XX_Count",
          view = "timeSeries",
          region = "${data.aws_region.caller.name}",
          metrics = [
            [ "AWS/ApplicationELB", "HTTPCode_ELB_4XX_Count", "LoadBalancer", "${var.app_alb_arn_suffix}" ],
            [ ".", "HTTPCode_ELB_5XX_Count", ".", "." ]
          ],
          stat = "Sum",
          period = 60
        }
      }
    ]
  })
}