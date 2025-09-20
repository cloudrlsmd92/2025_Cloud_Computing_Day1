#!/bin/bash

SECRET_NAME=$(aws secretsmanager list-secrets --query "SecretList[?Name=='skills-github-token'].Name" --output text)
GITHUB_USER=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_USER")
GITHUB_ACCESS_TOKEN=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_ACCESS_TOKEN")

dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
dnf install -y gh git

echo "$GITHUB_ACCESS_TOKEN" | gh auth login --with-token

if ! gh repo view "$GITHUB_USER/day1-values" > /dev/null 2>&1; then
  gh repo create "$GITHUB_USER/day1-values" --public --confirm
fi

gh repo clone "$GITHUB_USER/day1-values" /home/ec2-user/day1-values
cd /home/ec2-user/day1-values

git remote set-url origin "https://$GITHUB_USER:$GITHUB_ACCESS_TOKEN@github.com/$GITHUB_USER/day1-values.git"
git config --global user.email "skills@localhost"
git config --global user.name "skills"

git checkout --orphan main
cp /home/ec2-user/manifest/chart/green.values.yaml /home/ec2-user/day1-values/
cp /home/ec2-user/manifest/chart/red.values.yaml /home/ec2-user/day1-values/
git add .
git commit -m "day1"
git push origin main

git config --global --add safe.directory /home/ec2-user/day1-values
chown -R ec2-user:ec2-user /home/ec2-user/day1-values

su - ec2-user -c '
SECRET_NAME=$(aws secretsmanager list-secrets \
  --query "SecretList[?Name==\`skills-github-token\`].Name" \
  --output text)

GITHUB_USER=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_NAME" \
  --query "SecretString" \
  --output text | jq -r ".GITHUB_USER")

GITHUB_ACCESS_TOKEN=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_NAME" \
  --query "SecretString" \
  --output text | jq -r ".GITHUB_ACCESS_TOKEN")

git config --global user.email "skills@localhost"
git config --global user.name "skills"
git config --global credential.helper store
echo "https://$GITHUB_USER:$GITHUB_ACCESS_TOKEN@github.com" >> ~/.git-credentials
'