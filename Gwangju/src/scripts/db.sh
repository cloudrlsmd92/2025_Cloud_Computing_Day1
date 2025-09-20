#!/bin/bash
SECRET_NAME=$(aws secretsmanager list-secrets --query "SecretList[?Name=='gj2025-eks-cluster-catalog-secret'].Name" --output text)
DB_USER=$(aws secretsmanager get-secret-value --secret-id $SECRET_NAME --query "SecretString" --output text | jq -r ".DB_USER")
DB_PASSWD=$(aws secretsmanager get-secret-value --secret-id $SECRET_NAME --query "SecretString" --output text | jq -r ".DB_PASSWD")
DB_URL=$(aws secretsmanager get-secret-value --secret-id $SECRET_NAME --query "SecretString" --output text | jq -r ".DB_URL")
DB_HOST=$(echo "$DB_URL" | cut -d':' -f1)
DB_PORT=$(echo "$DB_URL" | cut -d':' -f2)

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWD" < /home/ec2-user/day1_table_v1.sql