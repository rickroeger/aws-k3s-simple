#!/bin/bash
sleep 2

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

#install token dependency
apt install -y jq

#if is the first node, execute de --cluster-init then update the secret manager
#else join on the cluster with the master node
if [[ "${FIST_NODE}" = "true" ]];then
  echo "-----FIRST-NODE-------"
  sudo curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --cluster-init" sh -
  token=$(sudo cat /var/lib/rancher/k3s/server/token)
  aws secretsmanager update-secret --secret-id ${SECRET_MANAGER} --secret-string "{\"token\":\"$token\"}"
  aws s3 cp s3://s3-simpleapp-prd-general/kubernetes/initial.yaml /tmp
  kubectl apply -f /tmp/initial.yaml
else
  echo "-----NOT FIST NODE-------"
  export K3S_TOKEN=$(aws secretsmanager get-secret-value --secret-id ${SECRET_MANAGER} | jq -r '.SecretString | fromjson | .token')
  curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --server https://${NODE_MASTER}:6443 --token $K3S_TOKEN" sh -
fi
