Routing = {

  subnets = {
    ecs-subnet = {
      cidr_block              = "10.3.1.0/24"
      availability_zone       = "eu-west-1a"
      Name                    = "ecs-subnet"
      map_public_ip_on_launch = true
    }
    lb-subnet-1 = {
      cidr_block              = "10.3.2.0/24"
      availability_zone       = "eu-west-1a"
      Name                    = "lb-subnet-1"
      map_public_ip_on_launch = true
    }
    lb-subnet-2 = {
      cidr_block              = "10.3.3.0/24"
      availability_zone       = "eu-west-1b"
      Name                    = "lb-subnet-2"
      map_public_ip_on_launch = true
    }
    efs-subnet-1 = {
      cidr_block        = "10.3.4.0/24"
      availability_zone = "eu-west-1a"
      Name              = "efs-subnet-1"
    }
    efs-subnet-2 = {
      cidr_block        = "10.3.5.0/24"
      availability_zone = "eu-west-1b"
      Name              = "efs-subnet-2"
    }

  }
  balanceadores = {
    alb = {
      internal           = false
      load_balancer_type = "application"
      security_groups    = "alb"
      subnets            = ["lb-subnet-1", "lb-subnet-2"]
    }
  }

  listener = {
    ilb-listener = {
      load_balancer = "alb"
      protocol      = "HTTP"
    }
  }

  security_groups = {

    #----------- ILB -----------

    alb = {
      description = "Security Group ALB"

      ingress = [
        {
          rule_name  = "http-entrada-alb"
          from_port  = 80
          to_port    = 80
          protocol   = "tcp"
          cidr_block = "0.0.0.0/0"
        },
        {
          rule_name  = "https-entrada-alb"
          from_port  = 443
          to_port    = 443
          protocol   = "tcp"
          cidr_block = "0.0.0.0/0"
        }
      ]

      egress = [
        {
          rule_name  = "http-salida-alb"
          from_port  = 0
          to_port    = 0
          protocol   = "-1"
          cidr_block = "0.0.0.0/0"
        }
      ]
    }

    ecs-jenkins = {
      description = "Security Group ALB"

      ingress = [
        {
          rule_name = "entrada-jenkins"
          from_port = 8080
          to_port   = 8080
          protocol  = "tcp"
          source_sg = "alb"
        },
        {
          rule_name = "http-entrada-jenins"
          from_port = 80
          to_port   = 80
          protocol  = "tcp"
          source_sg = "alb"
        },
        {
          rule_name = "https-entrada-ecs"
          from_port = 443
          to_port   = 443
          protocol  = "tcp"
          source_sg = "alb"
        }
      ]

      egress = [
        {
          rule_name  = "salida-jenkins"
          from_port  = 0
          to_port    = 0
          protocol   = "-1"
          cidr_block = "0.0.0.0/0"
        }
      ]
    }

    efs = {
      description = "Security Group efs"
      ingress = [
        {
          rule_name  = "entrada-efs"
          from_port  = 2049
          to_port    = 2049
          protocol   = "tcp"
          source_sg = "ecs-jenkins"

        }
        # {
        #   rule_name  = "entrada-jenkins-efs"
        #   from_port  = 8080
        #   to_port    = 8080
        #   protocol   = "tcp"
        #   source_sg = "alb"
        # }
      ]

      egress = [
        {
          rule_name  = "salida-efs"
          from_port  = 0
          to_port    = 0
          protocol   = "-1"
          cidr_block = "0.0.0.0/0"
        }
      ]

    }
    endpoint = {
      description = "para el de endpoint"
      ingress = [
        {
          rule_name = "entrada-https-endpoint"
          from_port = 443
          to_port   = 443
          protocol  = "tcp"
          source_sg = "ecs-jenkins"
        }
      ]
      egress = [
        {
          rule_name  = "salida-endpoint"
          from_port  = 0
          to_port    = 0
          protocol   = "-1"
          cidr_block = "0.0.0.0/0"
        }
      ]

    }
  }


}

ecs = {
  servicio = {
    jenkins-controller = {
      version = "latest"
    }
  }

  agents = {
    agent-1 = {}
    agent-2 = {}
    agent-3 = {}
    agent-4 = {}
  }

  agent_secrets = {
    agent-1 = "arn:aws:secretsmanager:eu-west-1:864981728359:secret:jenkins/agent-1-kEkqL4"
    agent-2 = "arn:aws:secretsmanager:eu-west-1:864981728359:secret:jenkins/agent-2-ietIYf"
    agent-3 = "arn:aws:secretsmanager:eu-west-1:864981728359:secret:jenkins/agent-3-CN0J1g"
    agent-4 = "arn:aws:secretsmanager:eu-west-1:864981728359:secret:jenkins/agent-4-sVftol"
  }
}

ecr = {}


