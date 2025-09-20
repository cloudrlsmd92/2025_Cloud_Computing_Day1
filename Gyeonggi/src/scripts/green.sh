#!/bin/bash
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION_CODE="ap-northeast-2"
SECRET_ARN=$(aws secretsmanager list-secrets --query "SecretList[?Name=='ws25/secret/key'].ARN" --output text)
GREEN_BUCKET_NAME=$(aws s3api list-buckets --query "Buckets[?starts_with(Name, 'ws25-cd-green-artifact-')].Name" --output text)
ALB_ARN=$(aws elbv2 describe-load-balancers --query "LoadBalancers[?LoadBalancerName=='ws25-app-alb'].LoadBalancerArn" --output text)
ALB_LISTENER_ARN=$(aws elbv2 describe-listeners --load-balancer-arn $ALB_ARN --query "Listeners[?Port==\`80\`].ListenerArn" --output text)
APP_IMAGE="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/green:v1.0.1"
LOG_IMAGE="$ACCOUNT_ID.dkr.ecr.$REGION_CODE.amazonaws.com/firelens:green"
APP_DIR="/home/ec2-user/pipeline/artifact/green"
ZIP_PATH="$APP_DIR/artifact.zip"

rm -rf $APP_DIR/* 2> /dev/null
cp /home/ec2-user/ecs/green/* "$APP_DIR"

sed -i "s|ACCOUNT_ID|$ACCOUNT_ID|g" "$APP_DIR/taskdef.json" 2> /dev/null
sed -i "s|APP_IMAGE|$APP_IMAGE|g" "$APP_DIR/taskdef.json" 2> /dev/null
sed -i "s|LOG_IMAGE|$LOG_IMAGE|g" "$APP_DIR/taskdef.json" 2> /dev/null
sed -i "s|SECRET_ARN|$SECRET_ARN|g" "$APP_DIR/taskdef.json" 2> /dev/null
sed -i "s|REGION_CODE|$REGION_CODE|g" "$APP_DIR/taskdef.json" 2> /dev/null

aws s3 rm s3://$GREEN_BUCKET_NAME/ --recursive 2> /dev/null
zip -j "$ZIP_PATH" "$APP_DIR"/* 2> /dev/null
aws s3 cp "$ZIP_PATH" "s3://$GREEN_BUCKET_NAME/artifact.zip" 2> /dev/null

aws elbv2 describe-rules --listener-arn "$ALB_LISTENER_ARN" --output json |
jq -c '.Rules[] 
    | select(.Actions[0].Type=="forward" and .IsDefault==false) 
    | {RuleArn, TargetGroups: .Actions[0].ForwardConfig.TargetGroups}' |
while read -r r; do
    RULE_ARN=$(echo "$r" | jq -r '.RuleArn')
    TG_LIST=$(echo "$r" | jq '.TargetGroups')

    W1=$(echo "$TG_LIST" | jq -r '.[] | select(.TargetGroupArn | contains("ws25-app-alb-green-tg1")) | .Weight')
    W2=$(echo "$TG_LIST" | jq -r '.[] | select(.TargetGroupArn | contains("ws25-app-alb-green-tg2")) | .Weight')

    if [[ -z "$W1" || -z "$W2" ]]; then
        continue
    fi

    TG_LIST_UPDATED=$(echo "$TG_LIST" | jq \
        --argjson w1 "$W1" --argjson w2 "$W2" '
        map(
            if .TargetGroupArn | contains("ws25-app-alb-green-tg1") then .Weight = $w2
            elif .TargetGroupArn | contains("ws25-app-alb-green-tg2") then .Weight = $w1
            else .
            end
        )
    ')

    aws elbv2 modify-rule --rule-arn "$RULE_ARN" --actions "[{\"Type\":\"forward\",\"ForwardConfig\":{\"TargetGroups\":$TG_LIST_UPDATED,\"TargetGroupStickinessConfig\":{\"Enabled\":false}}}]" > /dev/null
done