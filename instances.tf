locals {
  instance_type = "t3.micro"
  ports_tcp_all = ["30008"]
  k3s_ports_tcp = ["6443", "2379", "2380", "10250", "443", "80"]
  k3s_ports_udp = ["8472", "51820"]
}


module "ec2_instance_master" {
  version = "v6.1.5"
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = format("%s-%s-instance", var.app, var.environment)

  ami = data.aws_ami.ubuntu.id

  user_data = templatefile("${path.module}/scripts/cloud-init-master.sh", {
    NODE_MASTER    = var.master_first_node,
    SECRET_MANAGER = aws_secretsmanager_secret.k3s_token.arn,
    FIST_NODE      = true
  })


  instance_type               = "t3.medium"
  key_name                    = module.instance_key_pair.key_pair_name
  monitoring                  = true
  subnet_id                   = module.vpc.private_subnets[0]
  private_ip                  = var.master_first_node
  iam_role_name               = aws_iam_role.instance_role.name
  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    InstanceCustom               = aws_iam_policy.custom_policy.arn
  }
  vpc_security_group_ids = [aws_security_group.instace_security_group.id, aws_security_group.k3s_security_group.id]

  root_block_device = {
    size                  = 10
    delete_on_termination = true
    type                  = "gp3"
    encrypted             = true
  }
  ebs_volumes = {
    "/dev/sdf" = {
      size                  = 20 # GB
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
      tags = {
        MountPoint = "/var/lib/rancher"
      }
    }
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

module "ec2_instance_master2" {
  version = "v6.1.5"
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = format("%s-%s-instance", var.app, var.environment)

  ami = data.aws_ami.ubuntu.id
  user_data = templatefile("${path.module}/scripts/cloud-init-master.sh", {
    NODE_MASTER    = var.master_first_node,
    SECRET_MANAGER = aws_secretsmanager_secret.k3s_token.arn,
    FIST_NODE      = false
  })


  instance_type               = local.instance_type
  key_name                    = module.instance_key_pair.key_pair_name
  monitoring                  = true
  subnet_id                   = module.vpc.private_subnets[2]
  iam_role_name               = aws_iam_role.instance_role.name
  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    InstanceCustom               = aws_iam_policy.custom_policy.arn
  }
  vpc_security_group_ids = [aws_security_group.instace_security_group.id, aws_security_group.k3s_security_group.id]

  root_block_device = {
    size                  = 10
    delete_on_termination = true
    type                  = "gp3"
    encrypted             = true
  }
  ebs_volumes = {
    "/dev/sdf" = {
      size                  = 20 # GB
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
      tags = {
        MountPoint = "/var/lib/rancher"
      }
    }
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

module "ec2_instance_worker" {
  version = "v6.1.5"
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = format("%s-%s-instance-worker", var.app, var.environment)

  ami = data.aws_ami.ubuntu.id

  user_data = templatefile("${path.module}/scripts/cloud-init-worker.sh", {
    NODE_MASTER    = var.master_first_node,
    SECRET_MANAGER = aws_secretsmanager_secret.k3s_token.arn
  })


  instance_type               = local.instance_type
  key_name                    = module.instance_key_pair.key_pair_name
  monitoring                  = true
  subnet_id                   = module.vpc.private_subnets[0]
  private_ip                  = "192.168.0.20"
  iam_role_name               = aws_iam_role.instance_role.name
  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    InstanceCustom               = aws_iam_policy.custom_policy.arn
  }
  vpc_security_group_ids = [aws_security_group.instace_security_group.id, aws_security_group.k3s_security_group.id]

  root_block_device = {
    size                  = 10
    delete_on_termination = true
    type                  = "gp3"
    encrypted             = true
  }
  ebs_volumes = {
    "/dev/sdf" = {
      size                  = 20 # GB
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
      tags = {
        MountPoint = "/var/lib/rancher"
      }
    }
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

module "ec2_instance_worker2" {
  version = "v6.1.5"
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = format("%s-%s-instance-worker", var.app, var.environment)


  user_data = templatefile("${path.module}/scripts/cloud-init-worker.sh", {
    NODE_MASTER    = var.master_first_node,
    SECRET_MANAGER = aws_secretsmanager_secret.k3s_token.arn
  })

  ami = data.aws_ami.ubuntu.id

  instance_type = local.instance_type
  key_name      = module.instance_key_pair.key_pair_name
  monitoring    = true
  subnet_id     = module.vpc.private_subnets[1]
  iam_role_name = aws_iam_role.instance_role.name

  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    InstanceCustom               = aws_iam_policy.custom_policy.arn
  }
  vpc_security_group_ids = [aws_security_group.instace_security_group.id, aws_security_group.k3s_security_group.id]

  root_block_device = {
    size                  = 10
    delete_on_termination = true
    type                  = "gp3"
    encrypted             = true
  }
  ebs_volumes = {
    "/dev/sdf" = {
      size                  = 20 # GB
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
      tags = {
        MountPoint = "/var/lib/rancher"
      }
    }
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

resource "aws_security_group" "instace_security_group" {
  vpc_id      = module.vpc.vpc_id
  description = "Security group for instace nodes."
  name        = format("%s-%s-instance-sg", lower(var.app), var.environment)

  dynamic "ingress" {
    for_each = local.k3s_ports_tcp
    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.k3s_security_group.id]
    }
  }
  dynamic "ingress" {
    for_each = local.k3s_ports_udp
    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "udp"
      security_groups = [aws_security_group.k3s_security_group.id]
    }
  }
  dynamic "ingress" {
    for_each = local.ports_tcp_all
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = format("sg-%s-%s-instance", lower(var.app), var.environment)
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

resource "aws_security_group" "k3s_security_group" {
  vpc_id      = module.vpc.vpc_id
  description = "Security group to allow k3s traffic."
  name        = format("%s-%s-k3s-sg", lower(var.app), var.environment)
  tags = {
    Name        = format("%s-%s-k3s-sg", lower(var.app), var.environment)
    Terraform   = "true"
    Environment = var.environment
    APP         = var.app
  }
}

##ref: https://github.com/terraform-aws-modules/terraform-aws-key-pair
module "instance_key_pair" {
  version = "v2.1.1"
  source  = "terraform-aws-modules/key-pair/aws"

  key_name           = format("kp-%s-%s-instance", var.app, var.environment)
  create_private_key = true
}


data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

