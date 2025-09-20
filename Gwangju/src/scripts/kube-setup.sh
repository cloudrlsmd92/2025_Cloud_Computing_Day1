#!/bin/bash
EKS_CLUSTER_NAME="gj2025-eks-cluster"
APP_EKS_NODE_GROUP_NAME="gj2025-eks-app-nodegroup"
ADDON_EKS_NODE_GROUP_NAME="gj2025-eks-addon-nodegroup"
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"

eksctl create cluster -f /home/ec2-user/manifest/cluster.yaml
aws eks --region $REGION_CODE update-kubeconfig --name $EKS_CLUSTER_NAME
kubectl create ns skills

SECRET_ARN=$(aws secretsmanager list-secrets --query "SecretList[?Name=='gj2025-eks-cluster-catalog-secret'].ARN" --output text)
sed -i "s|SECRET_ARN|$SECRET_ARN|g" /home/ec2-user/manifest/eso/secret-policy.json

POLICY_ARN=$(aws --region $REGION_CODE --query Policy.Arn --output text iam create-policy --policy-name secretsmanager-policy --policy-document file:///home/ec2-user/manifest/eso/secret-policy.json)

eksctl create iamserviceaccount \
    --name external-secrets-cert-controller \
    --region="$REGION_CORD" \
    --cluster "$EKS_CLUSTER_NAME" \
    --namespace=skills \
    --attach-policy-arn "$POLICY_ARN" \
    --override-existing-serviceaccounts \
    --approve

helm repo add external-secrets https://charts.external-secrets.io

kubectl annotate serviceaccount external-secrets-cert-controller \
  meta.helm.sh/release-name=external-secrets \
  meta.helm.sh/release-namespace=skills \
  -n skills \
  --overwrite

kubectl label serviceaccount external-secrets-cert-controller \
  app.kubernetes.io/managed-by=Helm \
  -n skills \
  --overwrite

helm install external-secrets \
   external-secrets/external-secrets \
   -n skills \
   -f /home/ec2-user/manifest/eso/values.yaml \
   --set serviceAccount.create=false

sleep 60

kubectl apply -f /home/ec2-user/manifest/eso/secretstore.yaml
kubectl apply -f /home/ec2-user/manifest/eso/db-eso.yaml

sleep 60

helm repo update
helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
helm install csi-secrets-store secrets-store-csi-driver/secrets-store-csi-driver -n kube-system -f /home/ec2-user/manifest/secrets/values.yaml
kubectl apply -f https://raw.githubusercontent.com/aws/secrets-store-csi-driver-provider-aws/main/deployment/aws-provider-installer.yaml

SECRET_ARN=$(aws secretsmanager list-secrets --query "SecretList[?Name=='gj2025-eks-cluster-catalog-secret'].ARN" --output text)
sed -i "s|SECRET_ARN|$SECRET_ARN|g" /home/ec2-user/manifest/secrets/secret-policy.json
sed -i "s|SECRET_ARN|$SECRET_ARN|g" /home/ec2-user/manifest/secrets/secret-provider.yaml

POLICY_ARN=$(aws --region $REGION_CODE --query Policy.Arn --output text iam create-policy --policy-name secrets-policy --policy-document file:///home/ec2-user/manifest/secrets/secret-policy.json)

eksctl utils associate-iam-oidc-provider \
    --region "$REGION_CORD" \
    --cluster "$EKS_CLUSTER_NAME" \
    --approve

eksctl create iamserviceaccount \
    --name secrets-cert-controller \
    --region "$REGION_CORD" \
    --cluster "$EKS_CLUSTER_NAME" \
    --namespace=skills \
    --attach-policy-arn "$POLICY_ARN" \
    --override-existing-serviceaccounts \
    --approve
   
OIDC_PROVIDER_URL=$(aws eks describe-cluster --name $EKS_CLUSTER_NAME --query "cluster.identity.oidc.issuer" --output text | sed 's/^https:\/\///')
OIDC_PROVIDER_ARN=$(aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?ends_with(Arn, '$OIDC_PROVIDER_URL')].Arn" --output text)

sed -i "s|OIDC_PROVIDER_ARN|$OIDC_PROVIDER_ARN|g" /home/ec2-user/manifest/secrets/assume-role-policy.json
sed -i "s|OIDC_PROVIDER_URL|$OIDC_PROVIDER_URL|g" /home/ec2-user/manifest/secrets/assume-role-policy.json

aws iam create-role --role-name secrets-role --assume-role-policy-document file:///home/ec2-user/manifest/secrets/assume-role-policy.json > /dev/null
aws iam attach-role-policy --role-name secrets-role --policy-arn $POLICY_ARN

kubectl apply -f /home/ec2-user/manifest/secrets/secret-provider.yaml

kubectl apply -f /home/ec2-user/manifest/logging/ns.yaml

POLICY_ARN=$(aws --region "$REGION_CODE" --query Policy.Arn --output text iam create-policy --policy-name fluentbit-cw-logs-policy --policy-document file:///home/ec2-user/manifest/logging/cw-logs.json)

eksctl create iamserviceaccount \
    --name fluent-bit \
    --region "$REGION_CODE" \
    --cluster "$EKS_CLUSTER_NAME" \
    --namespace=amazon-cloudwatch  \
    --attach-policy-arn "$POLICY_ARN" \
    --override-existing-serviceaccounts \
    --approve

APP_EKS_NODE_GROUP_ROLE_NAME=$(aws eks describe-nodegroup --cluster-name $EKS_CLUSTER_NAME --nodegroup-name $APP_EKS_NODE_GROUP_NAME --query "nodegroup.nodeRole" --output text | cut -d'/' -f2-)
ADDON_EKS_NODE_GROUP_ROLE_NAME=$(aws eks describe-nodegroup --cluster-name $EKS_CLUSTER_NAME --nodegroup-name $ADDON_EKS_NODE_GROUP_NAME --query "nodegroup.nodeRole" --output text | cut -d'/' -f2-)

aws iam attach-role-policy --role-name $APP_EKS_NODE_GROUP_ROLE_NAME --policy-arn $POLICY_ARN
aws iam attach-role-policy --role-name $ADDON_EKS_NODE_GROUP_ROLE_NAME --policy-arn $POLICY_ARN

eksctl utils associate-iam-oidc-provider --region=$REGION_CODE --cluster=$EKS_CLUSTER_NAME --approve

kubectl apply -f /home/ec2-user/manifest/logging/green/green-cm.yaml
kubectl apply -f /home/ec2-user/manifest/logging/green/green-ds.yaml
kubectl apply -f /home/ec2-user/manifest/logging/red/red-cm.yaml
kubectl apply -f /home/ec2-user/manifest/logging/red/red-ds.yaml

sleep 60

kubectl apply -f /home/ec2-user/manifest/green/service-blue.yaml
kubectl apply -f /home/ec2-user/manifest/green/service-green.yaml
kubectl apply -f /home/ec2-user/manifest/red/service-blue.yaml
kubectl apply -f /home/ec2-user/manifest/red/service-green.yaml

helm repo add eks https://aws.github.io/eks-charts
helm repo update eks
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$EKS_CLUSTER_NAME \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  -f /home/ec2-user/manifest/ingress/values.yaml

sleep 30

SG_ID=$(aws ec2 describe-security-groups --query "SecurityGroups[?GroupName=='gj2025-app-ALB-SG'].GroupId" --output text)
sed -i "s|sg_id|$SG_ID|g" /home/ec2-user/manifest/ingress/ingress.yaml
CLUSTER_SG_ID=$(aws eks describe-cluster --name $EKS_CLUSTER_NAME --query "cluster.resourcesVpcConfig.clusterSecurityGroupId" --output text)
aws ec2 authorize-security-group-ingress --group-id $CLUSTER_SG_ID --protocol tcp --port 8080 --source-group $SG_ID > /dev/null

kubectl apply -f /home/ec2-user/manifest/ingress/ingress.yaml

sleep 180

APP_NLB_TG_ARN=$(aws elbv2 describe-target-groups --names gj2025-app-internal-nlb-tg --query "TargetGroups[].TargetGroupArn" --output text)
APP_ALB_ARN=$(aws elbv2 describe-load-balancers --names gj2025-app-alb --query "LoadBalancers[].LoadBalancerArn" --output text)

aws elbv2 register-targets --target-group-arn $APP_NLB_TG_ARN --targets Id=$APP_ALB_ARN

kubectl create ns argocd

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo
helm install argocd argo/argo-cd \
    --create-namespace \
    --namespace argocd \
    --values /home/ec2-user/manifest/argocd/values.yaml

curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
rm -rf argocd-linux-amd64

sleep 180

sudo dnf install -y expect
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'
kubectl port-forward svc/argocd-server -n argocd --address=0.0.0.0 8080:443 > /dev/null &

ARGO_PW=(`kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d`)
echo y | argocd login --insecure --username admin --password $ARGO_PW 127.0.0.1:8080
expect -c "
spawn argocd account update-password
expect -re \".*Enter.*\"
send \"$ARGO_PW\r\"
expect -re \".*Enter.*\"
send \"Skills53\r\"
expect -re \".*Confirm.*\"
send \"Skills53\r\"
interact
"

eksctl create iamserviceaccount \
  --cluster $EKS_CLUSTER_NAME \
  --name argocd-image-updater \
  --namespace argocd \
  --attach-policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly \
  --approve

sed -i "s|ACCOUNT_ID|$ACCOUNT_ID|g" /home/ec2-user/manifest/argocd/image-updater/values.yaml
sed -i "s|REGION_CODE|$REGION_CODE|g" /home/ec2-user/manifest/argocd/image-updater/values.yaml

helm install argocd-image-updater argo/argocd-image-updater \
    --namespace argocd \
    --set serviceAccount.create=false \
    --values /home/ec2-user/manifest/argocd/image-updater/values.yaml

kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
curl -LO https://github.com/argoproj/argo-rollouts/releases/latest/download/kubectl-argo-rollouts-linux-amd64
sudo install -o root -g root -m 0755 kubectl-argo-rollouts-linux-amd64 /usr/local/bin/kubectl-argo-rollouts

sleep 60

kubectl get svc argocd-server -n argocd -o yaml > /home/ec2-user/manifest/argocd/argocd-server-svc.yaml

PRIVATE_A_SN_NAME="gj2025-app-private-subnet-a"
PRIVATE_B_SN_NAME="gj2025-app-private-subnet-b"

PRIVATE_A_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=$PRIVATE_A_SN_NAME" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)
PRIVATE_B_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=$PRIVATE_B_SN_NAME" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)

kubectl annotate svc argocd-server -n argocd \
  service.beta.kubernetes.io/aws-load-balancer-type="nlb" \
  service.beta.kubernetes.io/aws-load-balancer-name="gj2025-argo-internal-nlb" \
  service.beta.kubernetes.io/aws-load-balancer-scheme="internal" \
  service.beta.kubernetes.io/aws-load-balancer-nlb-target-type="ip" \
  service.beta.kubernetes.io/aws-load-balancer-healthcheck-interval="5" \
  service.beta.kubernetes.io/aws-load-balancer-healthcheck-timeout="3" \
  service.beta.kubernetes.io/aws-load-balancer-healthcheck-healthy-threshold="3" \
  service.beta.kubernetes.io/aws-load-balancer-healthcheck-unhealthy-threshold="2" \
  service.beta.kubernetes.io/aws-load-balancer-target-group-attributes="deregistration_delay.timeout_seconds=30" \
  service.beta.kubernetes.io/aws-load-balancer-subnets="${PRIVATE_A_SN_ID},${PRIVATE_B_SN_ID}" \
  --overwrite

kubectl get svc argocd-server -n argocd -o yaml > /home/ec2-user/manifest/argocd/argocd-server-svc-release.yaml
kubectl delete svc argocd-server -n argocd

kubectl apply -f /home/ec2-user/manifest/argocd/argocd-server-svc-release.yaml

kubectl scale deploy argocd-server --replicas=2 -n argocd

APP_ARGO_NLB_ARN=$(aws elbv2 describe-load-balancers --names gj2025-argo-internal-nlb --query "LoadBalancers[].LoadBalancerArn" --output text)
HUB_VPC_ID=$(aws ec2 describe-vpcs --filter Name=tag:Name,Values=gj2025-hub-vpc --query "Vpcs[].VpcId" --output text)

PUBLIC_A_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=gj2025-hub-public-subnet-a" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)
PUBLIC_B_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=gj2025-hub-public-subnet-b" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)
SG_ID=$(aws ec2 describe-security-groups --query "SecurityGroups[?GroupName=='gj2025-hub-EP-SG'].GroupId" --output text)

ARGO_VPC_EP_SVC_NAME=$(aws ec2 create-vpc-endpoint-service-configuration \
  --network-load-balancer-arns "$APP_ARGO_NLB_ARN" \
  --no-acceptance-required \
  --tag-specifications 'ResourceType=vpc-endpoint-service,Tags=[{Key=Name,Value=hub-to-app-argo-ep-svc}]' \
  --query "ServiceConfiguration.ServiceName" \
  --output text)

ARGO_VPC_EP_ENIS=$(aws ec2 create-vpc-endpoint \
  --vpc-id $HUB_VPC_ID \
  --vpc-endpoint-type Interface \
  --service-name $ARGO_VPC_EP_SVC_NAME \
  --subnet-ids $PUBLIC_A_SN_ID $PUBLIC_B_SN_ID \
  --security-group-ids $SG_ID \
  --no-private-dns-enabled \
  --tag-specifications 'ResourceType=vpc-endpoint,Tags=[{Key=Name,Value=hub-to-app-argo-ep}]' \
  --query "VpcEndpoint.NetworkInterfaceIds" \
  --output json)

ARGO_VPC_EP_ENI_ID_0=$(echo "$ARGO_VPC_EP_ENIS" | jq -r '.[0]')
ARGO_VPC_EP_ENI_ID_1=$(echo "$ARGO_VPC_EP_ENIS" | jq -r '.[1]')

ARGO_VPC_EP_ENI_IP_0=$(aws ec2 describe-network-interfaces --network-interface-ids "$ARGO_VPC_EP_ENI_ID_0" --query "NetworkInterfaces[0].PrivateIpAddress" --output text)
ARGO_VPC_EP_ENI_IP_1=$(aws ec2 describe-network-interfaces --network-interface-ids "$ARGO_VPC_EP_ENI_ID_1" --query "NetworkInterfaces[0].PrivateIpAddress" --output text)

HUB_ARGO_NLB_TG_ARN=$(aws elbv2 describe-target-groups --names gj2025-argo-external-nlb-tg --query "TargetGroups[].TargetGroupArn" --output text)

aws elbv2 register-targets --target-group-arn $HUB_ARGO_NLB_TG_ARN --targets Id=$ARGO_VPC_EP_ENI_IP_0,Port=80 Id=$ARGO_VPC_EP_ENI_IP_1,Port=80

SECRET_NAME=$(aws secretsmanager list-secrets --query "SecretList[?Name=='gj2025-github-token'].Name" --output text)
GITHUB_USER=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_USER")
GITHUB_ACCESS_TOKEN=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_ACCESS_TOKEN")

argocd repo add https://github.com/$GITHUB_USER/gj2025-repository.git \
  --username $GITHUB_USER \
  --password $GITHUB_ACCESS_TOKEN

sed -i "s|GITHUB_USER|$GITHUB_USER|g" /home/ec2-user/manifest/argocd/app-project.yaml
kubectl apply -f /home/ec2-user/manifest/argocd/app-project.yaml