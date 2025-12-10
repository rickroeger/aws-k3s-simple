#main configuration
region      = "us-east-2"
app         = "simpleapp"
environment = "prd"
profile     = "mvp"

#network configs
cidr                = "192.168.0.0/20"
azs                 = ["us-east-2a", "us-east-2b", "us-east-2c"]
vpc_private_subnets = ["192.168.0.0/24", "192.168.1.0/24", "192.168.2.0/24"]
vpc_public_subnets  = ["192.168.3.0/24", "192.168.4.0/24", "192.168.5.0/24"]

#k3s config
master_first_node = "192.168.0.200"
k3s_token         = "mytoken"
