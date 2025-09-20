#!/bin/bash
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"
NAMES=("green" "red")

aws ecr get-login-password --region $REGION_CODE | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com"
docker pull alpine:latest
docker tag alpine:latest $ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/alpine:latest
docker push $ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/alpine:latest

for NAME in "${NAMES[@]}"
do
    ECR_URI="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/$NAME"

    for VERSION in v1.0.0
    do
        docker build -t "$ECR_URI:$VERSION" "/home/ec2-user/image/$NAME/$VERSION/"
        docker push "$ECR_URI:$VERSION"
    done
done