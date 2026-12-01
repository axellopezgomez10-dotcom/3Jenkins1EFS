output "security_groups_ids" {
  value = {
    for name, sg in aws_security_group.sg :
    name => sg.id
  }
}

