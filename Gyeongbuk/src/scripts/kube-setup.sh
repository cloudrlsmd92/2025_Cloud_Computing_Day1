#!/bin/bash
EKS_CLUSTER_NAME="skills-eks-cluster"
APP_EKS_NODE_GROUP_NAME="skills-eks-app-nodegroup"
ADDON_EKS_NODE_GROUP_NAME="skills-eks-addon-nodegroup"
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"

eksctl create cluster -f /home/ec2-user/manifest/cluster.yaml
aws eks --region $REGION_CODE update-kubeconfig --name $EKS_CLUSTER_NAME
su - ec2-user -c 'aws eks update-kubeconfig --region ap-northeast-2 --name skills-eks-cluster'
kubectl create ns skills

kubectl patch deployment coredns -n kube-system --type='merge' -p='{"spec": {"template": {"metadata": {"labels": {"skills": "coredns"}}}}}'
kubectl rollout restart deploy coredns -n kube-system

SECRET_ARN=$(aws secretsmanager list-secrets --query "SecretList[?Name=='skills-secrets'].ARN" --output text)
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

AOS_ARN=$(aws opensearch describe-domain --domain-name skills-opensearch --query "DomainStatus.ARN" --output text)
AOS_EP=$(aws opensearch describe-domain --domain-name skills-opensearch --query "DomainStatus.Endpoint" --output text)
CLUSTER_OIDC=$(aws eks describe-cluster --name $EKS_CLUSTER_NAME --query "cluster.identity.oidc.issuer" --output text | cut -c 9-100)

sed -i "s|AOS_ARN|$AOS_ARN|g" /home/ec2-user/manifest/logging/aos-policy.json
sed -i "s|AOS_EP|$AOS_EP|g" /home/ec2-user/manifest/logging/fluentd.yaml
sed -i "s|ACCOUNT_ID|$ACCOUNT_ID|g" /home/ec2-user/manifest/logging/aos-trust-policy.json
sed -i "s|CLUSTER_OIDC|$CLUSTER_OIDC|g" /home/ec2-user/manifest/logging/aos-trust-policy.json

POLICY_ARN=$(aws --region $REGION_CODE --query Policy.Arn --output text iam create-policy --policy-name aos-policy --policy-document file:///home/ec2-user/manifest/logging/aos-policy.json)
ROLE_ARN=$(aws --query "Role.Arn" --output text iam create-role --role-name aos-role --assume-role-policy-document file:///home/ec2-user/manifest/logging/aos-trust-policy.json)
aws iam attach-role-policy --role-name aos-role --policy-arn $POLICY_ARN

sed -i "s|ROLE_ARN|$ROLE_ARN|g" /home/ec2-user/manifest/logging/fluentd-sa.yaml

kubectl apply -f /home/ec2-user/manifest/logging/fluentd-ns.yaml
kubectl apply -f /home/ec2-user/manifest/logging/fluentd-sa.yaml

kubectl create configmap cluster-info --from-literal=cluster.name=$EKS_CLUSTER_NAME --from-literal=logs.region=$REGION_CODE -n fluentd

kubectl apply -f /home/ec2-user/manifest/logging/fluentd.yaml
kubectl apply -f /home/ec2-user/manifest/logging/service.yaml

SVC_CLUSTER_IP=$(kubectl get svc -n fluentd -o json | jq -r '.items[].spec.clusterIP')

sed -i "s|SVC_IP|$SVC_CLUSTER_IP|g" /home/ec2-user/manifest/logging/green-cm.yaml
sed -i "s|SVC_IP|$SVC_CLUSTER_IP|g" /home/ec2-user/manifest/logging/red-cm.yaml

kubectl apply -f /home/ec2-user/manifest/logging/green-cm.yaml
kubectl apply -f /home/ec2-user/manifest/logging/red-cm.yaml

helm repo add eks https://aws.github.io/eks-charts
helm repo update eks
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$EKS_CLUSTER_NAME \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  -f /home/ec2-user/manifest/ingress/values.yaml

sleep 30

SG_ID=$(aws ec2 describe-security-groups --query "SecurityGroups[?GroupName=='skills-app-ALB-SG'].GroupId" --output text)
sed -i "s|sg_id|$SG_ID|g" /home/ec2-user/manifest/ingress/ingress.yaml
CLUSTER_SG_ID=$(aws eks describe-cluster --name $EKS_CLUSTER_NAME --query "cluster.resourcesVpcConfig.clusterSecurityGroupId" --output text)
aws ec2 authorize-security-group-ingress --group-id $CLUSTER_SG_ID --protocol tcp --port 8080 --source-group $SG_ID > /dev/null

kubectl apply -f /home/ec2-user/manifest/green/service.yaml
kubectl apply -f /home/ec2-user/manifest/red/service.yaml
kubectl apply -f /home/ec2-user/manifest/ingress/ingress.yaml

sleep 180

APP_NLB_TG_ARN=$(aws elbv2 describe-target-groups --names skills-internal-nlb-tg --query "TargetGroups[].TargetGroupArn" --output text)
APP_ALB_ARN=$(aws elbv2 describe-load-balancers --names skills-alb --query "LoadBalancers[].LoadBalancerArn" --output text)

aws elbv2 register-targets --target-group-arn $APP_NLB_TG_ARN --targets Id=$APP_ALB_ARN

EKS_APP_NODEGROUP_ROLE_NAME=$(aws eks describe-nodegroup --cluster-name $EKS_CLUSTER_NAME --nodegroup-name skills-app-nodegroup --query "nodegroup.nodeRole" --output text | cut -d'/' -f2-)
EKS_ADDON_NODEGROUP_ROLE_NAME=$(aws eks describe-nodegroup --cluster-name $EKS_CLUSTER_NAME --nodegroup-name skills-addon-nodegroup --query "nodegroup.nodeRole" --output text | cut -d'/' -f2-)

aws iam attach-role-policy --role-name $EKS_APP_NODEGROUP_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy
aws iam attach-role-policy --role-name $EKS_ADDON_NODEGROUP_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy
aws iam attach-role-policy --role-name $EKS_APP_NODEGROUP_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AWSXrayWriteOnlyAccess
aws iam attach-role-policy --role-name $EKS_ADDON_NODEGROUP_ROLE_NAME --policy-arn arn:aws:iam::aws:policy/AWSXrayWriteOnlyAccess

aws eks create-addon --cluster-name $EKS_CLUSTER_NAME --addon-name amazon-cloudwatch-observability > /dev/null

kubectl create ns argocd

eksctl create iamserviceaccount \
    --name argocd-repo-s3 \
    --region="$REGION_CORD" \
    --cluster "$EKS_CLUSTER_NAME" \
    --namespace=argocd \
    --attach-policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess \
    --override-existing-serviceaccounts \
    --approve


S3_BUCKET=$(aws s3api list-buckets --query "Buckets[?contains(Name, 'skills-chart-bucket')].Name" --output text)
sed -i "s|S3_BUCKET|$S3_BUCKET|g" /home/ec2-user/manifest/argocd/values.yaml

helm create /home/ec2-user/app

rm -rf /home/ec2-user/app/Chart.yaml
rm -rf /home/ec2-user/app/values.yaml
rm -rf /home/ec2-user/app/templates/*

cp /home/ec2-user/manifest/chart/Chart.yaml /home/ec2-user/app/
cp /home/ec2-user/manifest/red/deployment.yaml /home/ec2-user/app/templates/

sed -i 's|red|{{ .Values.appName }}|g' /home/ec2-user/app/templates/deployment.yaml
sed -i 's|v1.0.0|{{ .Values.tag }}|g' /home/ec2-user/app/templates/deployment.yaml

aws s3 cp /home/ec2-user/manifest/chart/green.values.yaml s3://$S3_BUCKET/app/
aws s3 cp /home/ec2-user/manifest/chart/red.values.yaml s3://$S3_BUCKET/app/

helm package /home/ec2-user/app/ --destination /home/ec2-user/app/charts/

helm plugin install https://github.com/hypnoglow/helm-s3.git
helm s3 init s3://$S3_BUCKET/app/

helm repo add skills-app s3://$S3_BUCKET/app/

helm s3 push /home/ec2-user/app/charts/app-0.1.0.tgz skills-app
helm s3 reindex skills-app

helm repo update

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo
helm install argocd argo/argo-cd \
  --set configs.params.server.insecure=true \
  --namespace argocd \
  -f /home/ec2-user/manifest/argocd/values.yaml

kubectl -n argocd patch deployment argocd-server --type='json' -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--insecure"}]'
kubectl rollout restart deployment argocd-server -n argocd

curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
rm -rf argocd-linux-amd64

sleep 180

sudo dnf install -y expect
nohup kubectl port-forward svc/argocd-server -n argocd --address=0.0.0.0 8080:443 > /dev/null &

ARGO_PW=(`kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d`)
echo y | argocd login --insecure --username admin --password $ARGO_PW 127.0.0.1:8080
expect -c "
spawn argocd account update-password
expect -re \".*Enter.*\"
send \"$ARGO_PW\r\"
expect -re \".*Enter.*\"
send \"Skill53##\r\"
expect -re \".*Confirm.*\"
send \"Skill53##\r\"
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
rm -rf kubectl-argo-rollouts-linux-amd64

sleep 60

kubectl apply -f /home/ec2-user/manifest/green/deployment.yaml
kubectl apply -f /home/ec2-user/manifest/red/deployment.yaml

SECRET_NAME=$(aws secretsmanager list-secrets --query "SecretList[?Name=='skills-github-token'].Name" --output text)
GITHUB_USER=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_USER")
GITHUB_ACCESS_TOKEN=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_ACCESS_TOKEN")
S3_BUCKET=$(aws s3api list-buckets --query "Buckets[?contains(Name, 'skills-chart-bucket')].Name" --output text)

sed -i "s|S3_BUCKET|$S3_BUCKET|g" /home/ec2-user/manifest/argocd/app-project.yaml
sed -i "s|GITHUB_USER|$GITHUB_USER|g" /home/ec2-user/manifest/argocd/app-project.yaml

aws s3api put-public-access-block \
  --bucket $S3_BUCKET \
  --public-access-block-configuration '{
    "BlockPublicAcls": false,
    "IgnorePublicAcls": false,
    "BlockPublicPolicy": false,
    "RestrictPublicBuckets": false
}'

aws s3api put-bucket-policy --bucket $S3_BUCKET --policy '{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowPublicReadAccessToCharts",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::'"$S3_BUCKET"'/*"
    }
  ]
}'

argocd repo add https://github.com/$GITHUB_USER/day1-values.git \
  --username $GITHUB_USER \
  --password $GITHUB_ACCESS_TOKEN

helm upgrade --install skills-green-release skills-app/app \
  --version 0.1.0 \
  --namespace skills \
  -f /home/ec2-user/manifest/chart/green.values.yaml

helm upgrade --install skills-red-release skills-app/app \
  --version 0.1.0 \
  --namespace skills \
  -f /home/ec2-user/manifest/chart/red.values.yaml

kubectl apply -f /home/ec2-user/manifest/argocd/app-project.yaml