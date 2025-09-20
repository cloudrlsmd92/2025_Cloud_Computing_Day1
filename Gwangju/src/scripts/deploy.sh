#!/bin/bash

cd /home/ec2-user/gj2025-repository

git checkout app-green
cp /home/ec2-user/image/green/v1.0.1/green_1.0.1 ./green
git add green
git commit -m "green v1.0.1"
git push origin app-green

git checkout app-red
cp /home/ec2-user/image/red/v1.0.1/red_1.0.1 ./red
git add red
git commit -m "red v1.0.1"
git push origin app-red

sleep 300

for repo in green red; do
  aws ecr batch-delete-image --repository-name "$repo" --image-ids imageTag=v1.0.0 > /dev/null 2>&1 || true
done

git checkout app-green
rm -rf ./green
cp /home/ec2-user/image/green/v1.0.0/green_1.0.0 ./green
git add green
git commit -m "green v1.0.0"
git push origin app-green

git checkout app-red
rm -rf ./red
cp /home/ec2-user/image/red/v1.0.0/red_1.0.0 ./red
git add red
git commit -m "red v1.0.0"
git push origin app-red

sleep 300

for repo in green red; do
  aws ecr batch-delete-image --repository-name "$repo" --image-ids imageTag=v1.0.1 > /dev/null 2>&1 || true
done

for branch in app-green app-red; do
  git checkout "$branch"
  git rm -rf . > /dev/null 2>&1
  cp -r /home/ec2-user/build/"$branch"/* .
  git add .
  git commit -m "Initialize $branch from build/$branch"
  git push origin "$branch"
done

for repo in green red; do
  aws ecr batch-delete-image --repository-name "$repo" --image-ids imageTag=v1.0.1 > /dev/null 2>&1 || true
done

GREEN_CODEBUILD_LATEST_ID=$(aws codebuild list-builds-for-project --project-name gj2025-app-green-build --sort-order DESCENDING --query 'ids[0]' --output text)
RED_CODEBUILD_LATEST_ID=$(aws codebuild list-builds-for-project --project-name gj2025-app-red-build --sort-order DESCENDING --query 'ids[0]' --output text)
aws codebuild stop-build --id $GREEN_CODEBUILD_LATEST_ID > /dev/null
aws codebuild stop-build --id $RED_CODEBUILD_LATEST_ID > /dev/null