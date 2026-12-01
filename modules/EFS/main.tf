#---------------EFS--------------
resource "aws_efs_file_system" "fs" {
  creation_token = "my-product"

  tags = {
    Name = "efs-agomgome"
  }
}

resource "aws_efs_mount_target" "mt-1" {
  file_system_id = aws_efs_file_system.fs.id
  subnet_id      = var.subnet_id["ecs-subnet"]
  security_groups = [var.sg_id["efs"]]
}

resource "aws_efs_mount_target" "mt-2" {
  file_system_id = aws_efs_file_system.fs.id
  subnet_id      = var.subnet_id["efs-subnet-2"]
  security_groups = [var.sg_id["efs"]]
}

resource "aws_efs_access_point" "efs-ap" {
  file_system_id = aws_efs_file_system.fs.id

  root_directory {
    path = "/jenkins"

    creation_info {
      owner_uid   = 1000
      owner_gid   = 1000
      permissions = "777"
    }
  }

  posix_user {
    uid = 1000
    gid = 1000
  }
}

