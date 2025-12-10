#!/bin/bash
sleep 2

##tshhoott
echo "-----------BEGIN SCRIPT-----------"
echo "--NODE_MASTER: ${NODE_MASTER}--"
echo "--SECRET_MANAGER: ${SECRET_MANAGER}"

#update
sudo apt update -y

#disable swapp
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

#install aws cli
apt install unzip -y
cd /tmp
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
rm -rf aws/ awscliv2.zip

#allow firewall
sudo ufw allow 443/tcp
sudo ufw allow 6443/tcp
sudo ufw allow 2379/tcp
sudo ufw allow 2380/tcp
sudo ufw allow 10250/tcp
sudo ufw allow 8472/udp
sudo ufw allow 51820/udp

#sudo apt upgrade -y
mkfs.xfs /dev/nvme1n1
mkdir -p /var/lib/rancher
mount /dev/nvme1n1 /var/lib/rancher
echo "/dev/nvme1n1 /var/lib/rancher xfs defaults,noatime 0 2" >> /etc/fstab

#get token
apt install -y jq

#get token
export K3S_TOKEN=$(aws secretsmanager get-secret-value --secret-id ${SECRET_MANAGER} | jq -r '.SecretString | fromjson | .token')

#install k3s
curl -sfL https://get.k3s.io | K3S_URL="https://${NODE_MASTER}:6443" sh -