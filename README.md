# aws-k3s-simple
Terraform script to create an K3s cluster on AWS and launch one http application with load balancer

## Components
1. VPC 
 - 3x subnets plubic
 - 3x subnets private
 - 1x nat gateway
 - 1x internet gateway
2. EC2
   - S.O Ubuntu 22.04
   - File System /var/lib/rancher at aditional disk 
   - 2x k3s role masters,etc,controlplane
   - 2x k3s role worker
3. Other components
   - Secrets Manager for store the k3s token
   - S3 bucket for upload yaml file
   - Kubernets httpd deployment and service
   - External load balancer with port http exposed

## How to access the machines
The machines are deployed on private subnet, so is no possible access them using ssh. So, it was configured the SSM to permit this administration access.
Here some examples how access and administrate the machines/

1. Execute one remote command.
```
aws ssm send-command \
    --document-name "AWS-RunShellScript" \
    --parameters commands="kubectl rollout restart deployment/httpd" \
    --instance-ids i-075311662ad298000 \
    --document-version '$LATEST' \
    --profile mvp \
    --region us-east-2
```
2. Connect using ssm
aws ssm start-session --target i-075311662ad298000  --region us-east-2 --profile mvp

## How to use
1. Edit the file ```terraform.tfvars``` for your needs. Remember to change the profile was you account configuration.
2. Execute the ```terraform init```
3. Apply the configuration step by step
Vpc, buckets and secrets manager
```
terraform apply -target=aws_s3_bucket.s3-general \
                  -target=aws_s3_object.copy_file \
                  -target=module.vpc \
                  -target=aws_secretsmanager_secret.k3s_token \
                  -target=aws_secretsmanager_secret_version.k3s_token
```
Iam roles
```
terraform apply   -target=aws_iam_role_policy_attachment.instance_ssm_core_attachment \
                  -target=aws_iam_role.instance_role \
                  -target=aws_iam_policy.custom_policy

```
EC2 Master (needs to creat first to generate the k3 token)
```
terraform apply -target=module.ec2_instance_master \
                  -target=module.instance_key_pair \
                  -target=aws_security_group.instace_security_group \
                  -target=aws_security_group.k3s_security_group
```
Create the other k3s machines
```
terraform apply   -target=module.ec2_instance_master2 \
                  -target=module.ec2_instance_worker \
                  -target=module.ec2_instance_worker2
```
Create the load balancer, target group and security group
```
terraform apply   -target=aws_lb_target_group.tg_30008 \
                  -target=aws_lb_target_group_attachment.tg_3008_1 \
                  -target=aws_lb_target_group_attachment.tg_3008_2 \
                  -target=aws_lb.front_end \
                  -target=aws_lb_listener.front_end \
                  -target=aws_security_group.aws_security_group
```
