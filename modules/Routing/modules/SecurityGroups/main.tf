#--------SECURITY GROUPS--------

resource "aws_security_group" "sg" {

  for_each = var.security_groups

  name        = each.key
  description = each.value.description
  vpc_id      = var.vpc_id

  tags = {
    Name = "${each.key}-agomgome"
  }
}

#----------LOCALS-------------
locals {

  ingress_rules = merge({}, [
    for sg_name, sg in var.security_groups : {
      for rule in sg.ingress :
      "${sg_name}-${rule.rule_name}" => merge(rule, {
        sg_name = sg_name
      })
    }
  ]...)

  egress_rules = merge({}, [
    for sg_name, sg in var.security_groups : {
      for rule in sg.egress :
      "${sg_name}-${rule.rule_name}" => merge(rule, {
        sg_name = sg_name
      })
    }
  ]...)
}

#-----------RULES------------
resource "aws_vpc_security_group_ingress_rule" "ingress" {

  for_each = local.ingress_rules

  security_group_id = aws_security_group.sg[each.value.sg_name].id

  from_port   = each.value.protocol == "-1" ? null : each.value.from_port
  to_port     = each.value.protocol == "-1" ? null : each.value.to_port
  ip_protocol = each.value.protocol

  cidr_ipv4 = each.value.cidr_block

  referenced_security_group_id = each.value.source_sg == null ? null : (
  aws_security_group.sg[each.value.source_sg].id) 

  description = each.value.rule_name
}


resource "aws_vpc_security_group_egress_rule" "egress" {

  for_each = local.egress_rules

  security_group_id = aws_security_group.sg[each.value.sg_name].id

  #solo si hay protocoles especificos
  from_port   = each.value.protocol == "-1" ? null : each.value.from_port
  to_port     = each.value.protocol == "-1" ? null : each.value.to_port
  ip_protocol = each.value.protocol

  cidr_ipv4 = each.value.cidr_block

  referenced_security_group_id = each.value.destination_sg == null ? null : (
  aws_security_group.sg[each.value.destination_sg].id)

  description = each.value.rule_name
}
