#!/bin/bash
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
S3_BUCKET_NAME=$(aws s3api list-buckets --query "Buckets[?contains(Name, 'skills-chart-bucket')].Name" --output text)
REGION_CODE="ap-northeast-2"
NAMES=("green" "red")

aws ecr get-login-password --region $REGION_CODE | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com"

for NAME in "${NAMES[@]}"
do
    ECR_URI="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/skills-${NAME}-repo"

    mkdir -p /home/ec2-user/images/$NAME/
    cp /home/ec2-user/image/$NAME/v1.0.1/Dockerfile /home/ec2-user/images/$NAME/
    chown -R ec2-user:ec2-user /home/ec2-user/images/$NAME
    aws s3 cp "/home/ec2-user/image/${NAME}/v1.0.1/${NAME}_1.0.1" "s3://${S3_BUCKET_NAME}/images/"

    docker build -t "$ECR_URI:v1.0.0" "/home/ec2-user/image/$NAME/v1.0.0"
    docker push "$ECR_URI:v1.0.0"
done
