#!/bin/bash
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"
NAMES=("green" "red")

aws ecr get-login-password --region $REGION_CODE | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com"

for NAME in "${NAMES[@]}"
do
    ECR_URI="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/$NAME"

    for VERSION in v1.0.0 v1.0.1
    do
        docker build -t "$ECR_URI:$VERSION" "/home/ec2-user/image/$NAME/$VERSION/"
        docker push "$ECR_URI:$VERSION"
    done
done

for NAME in "${NAMES[@]}"
do
    ECR_URI="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/firelens"

    docker build -t "$ECR_URI:$NAME" "/home/ec2-user/logging/$NAME"
    docker push "$ECR_URI:$NAME"
done