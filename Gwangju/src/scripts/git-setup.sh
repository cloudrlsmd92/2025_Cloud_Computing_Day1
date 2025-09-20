#!/bin/bash

SECRET_NAME=$(aws secretsmanager list-secrets --query "SecretList[?Name=='gj2025-github-token'].Name" --output text)
GITHUB_USER=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_USER")
GITHUB_ACCESS_TOKEN=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --query "SecretString" --output text | jq -r ".GITHUB_ACCESS_TOKEN")

dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
dnf install -y gh git

echo "$GITHUB_ACCESS_TOKEN" | gh auth login --with-token

if ! gh repo view "$GITHUB_USER/gj2025-repository" > /dev/null 2>&1; then
  gh repo create "$GITHUB_USER/gj2025-repository" --public --confirm
fi

gh repo clone "$GITHUB_USER/gj2025-repository" /home/ec2-user/gj2025-repository
cd /home/ec2-user/gj2025-repository

git remote set-url origin "https://$GITHUB_USER:$GITHUB_ACCESS_TOKEN@github.com/$GITHUB_USER/gj2025-repository.git"
git config --global user.email "skills@localhost"
git config --global user.name "skills"

git checkout --orphan main
touch README.md
git add README.md
git commit -m "init empty main"
git push origin main

for branch in app-green gitops-green app-red gitops-red; do
  git checkout -b "$branch"
  git rm -rf . > /dev/null 2>&1
  cp -r /home/ec2-user/build/$branch/* .
  git add .
  git commit -m "Initialize $branch from build/$branch"
  git push origin "$branch"
done

git checkout app-green
gh api -X PATCH repos/$GITHUB_USER/gj2025-repository -F default_branch=app-green > /dev/null
git push origin --delete main
git config --global --add safe.directory /home/ec2-user/gj2025-repository
sudo chown -R ec2-user:ec2-user /home/ec2-user/gj2025-repository

rm -rf README.md

su - ec2-user -c '
SECRET_NAME=$(aws secretsmanager list-secrets \
  --query "SecretList[?Name==\`gj2025-github-token\`].Name" \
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