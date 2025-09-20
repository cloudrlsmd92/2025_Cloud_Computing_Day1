#!/bin/bash
PRIVATE_A_SN_NAME="skills-workload-subnet-a"
PRIVATE_B_SN_NAME="skills-workload-subnet-b"

PRIVATE_A_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=$PRIVATE_A_SN_NAME" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)
PRIVATE_B_SN_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=$PRIVATE_B_SN_NAME" --query "Subnets[].SubnetId[]" --output text --region ap-northeast-2)
SG_ID=$(aws ec2 describe-security-groups --query "SecurityGroups[?GroupName=='skills-EKS-Control-Plane-SG'].GroupId" --output text)

KMS_KEYS=$(aws kms list-keys --output json)
KMS_KEY_IDS=$(echo $KMS_KEYS | jq -r '.Keys[].KeyId')
KMS_ARN=$(aws kms describe-key --key-id alias/eks-kms --query KeyMetadata.Arn --output text)

sed -i "s|sg_id|$SG_ID|g" /home/ec2-user/manifest/cluster.yaml
sed -i "s|kms_arn|$KMS_ARN|g" /home/ec2-user/manifest/cluster.yaml
sed -i "s|private_a|$PRIVATE_A_SN_ID|g" /home/ec2-user/manifest/cluster.yaml
sed -i "s|private_b|$PRIVATE_B_SN_ID|g" /home/ec2-user/manifest/cluster.yaml

PRIVATE_SN_IDS=("$PRIVATE_A_SN_ID" "$PRIVATE_B_SN_ID")

for name in "${PRIVATE_SN_IDS[@]}"
do
    aws ec2 create-tags --resources $name --tags Key=kubernetes.io/role/internal-elb,Value=1
done
