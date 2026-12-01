#-----------SUBNETS-----------
resource "aws_subnet" "subnets" {

  for_each = var.subnets

  vpc_id                  = var.vpc_id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.map_public_ip_on_launch


  tags = {
    Name = "${each.value.Name}-agomgome"
  }

}

#--------INTERNET GATEWAY--------
resource "aws_internet_gateway" "gw-student-agomgome" {
  vpc_id = var.vpc_id

  tags = {
    Name    = "gw-student-agomgome"
    Student = "agomgome"
  }
}


#-----------TABLE ROUTE-----------
resource "aws_route_table" "rt" {
  
  vpc_id = var.vpc_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id     = aws_internet_gateway.gw-student-agomgome.id
  }
  tags = {
    Name = "tableroute-ECS-agomgome"
  }
}
resource "aws_route_table_association" "association1" {
  
  subnet_id      = aws_subnet.subnets["lb-subnet-1"].id
  route_table_id = aws_route_table.rt.id
}
resource "aws_route_table_association" "association2" {
  
  subnet_id      = aws_subnet.subnets["lb-subnet-2"].id
  route_table_id = aws_route_table.rt.id
}
resource "aws_route_table_association" "association3" {
  
  subnet_id      = aws_subnet.subnets["ecs-subnet"].id
  route_table_id = aws_route_table.rt.id
}

#--------SECURITY GROUPS--------

module "sg"{
  source = "/home/alex/Terraform/proyecto-docker/modules/Routing/modules/SecurityGroups"
  
  security_groups = var.security_groups
  vpc_id = var.vpc_id
}#Outputs: security_groups_ids


#-------BALANCEADORES----------
resource "aws_lb" "lb" {
  for_each           = var.balanceadores
  name               = "${each.key}-student-agomgome"
  internal           = each.value.internal
  load_balancer_type = each.value.load_balancer_type

  security_groups = [module.sg.security_groups_ids["alb"]]
  subnets = [
    for subnet in each.value.subnets :
    aws_subnet.subnets[subnet].id
  ]

  enable_deletion_protection = false
}
resource "aws_lb_listener" "listener" {
  for_each          = var.listener
  load_balancer_arn = aws_lb.lb[each.value.load_balancer].arn
  port              = 80
  protocol          = each.value.protocol

  default_action {
    type             = each.value.type
    target_group_arn = aws_lb_target_group.tg.arn
    #Arreglar esto, en variables y tfvars tambien
  }

}

#----------TARGET GROUP-------------
resource "aws_lb_target_group" "tg" {
  name        = "jenkins-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/login"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }
  tags = {
    Name = "tg-jenkins-agomgome"
  }

}

#----------ENDPOINT-------------
#solo puede estar en una AZ asi que cuidado
resource "aws_vpc_endpoint" "logs_endpoint" {
  
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.region}.logs"
  vpc_endpoint_type   = "Interface"

  subnet_ids = [
    aws_subnet.subnets["ecs-subnet"].id
  ]
  security_group_ids  = [module.sg.security_groups_ids["endpoint"]]

  private_dns_enabled = true

  tags = {
    Name = "logs_endpoint_agomgome"
  }
}

