#!/bin/bash
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"
NAMES=("green" "red")

for NAME in "${NAMES[@]}"
do
    ECR_URI="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/$NAME"
    sed -i "s|IMAGE|$ECR_URI:v1.0.0|g" /home/ec2-user/manifest/$NAME/rollout.yaml
    sed -i "s|IMAGE|$ECR_URI:v1.0.0|g" /home/ec2-user/build/gitops-$NAME/rollout.yaml
done