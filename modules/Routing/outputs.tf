output "subnet_id" {
  value = {
    for name, subnet in aws_subnet.subnets :
    name => subnet.id
  }
}
output "sg_id" {
  value = module.sg.security_groups_ids
}

output "dns_url" {
  value = aws_lb.lb["alb"].dns_name
}

output "tg_arn" {
    value = aws_lb_target_group.tg.arn
}