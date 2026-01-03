#!/bin/bash

source_image_name=$1
account_number=$2
docker_repository_name=$3
region_name=$4
# if the terraform assumes a role, it should be here because this script execution does not benefit from terraform assume role
role_to_assume_arn=$5

if [ ! -z "$role_to_assume_arn" ]
then
    export OLD_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
    export OLD_SECRET_ACCESS_ID=$AWS_SECRET_ACCESS_KEY
    export $(printf "AWS_ACCESS_KEY_ID=%s AWS_SECRET_ACCESS_KEY=%s AWS_SESSION_TOKEN=%s" $(aws sts assume-role --role-arn ${role_to_assume_arn} --role-session-name GitlabRunnerSession --query "Credentials.[AccessKeyId,SecretAccessKey,SessionToken]" --output text))
fi

if ! docker pull $source_image_name;
then
  echo "Cannot pull image $source_image_name"
  exit 1
fi

if ! aws ecr get-login-password --region $region_name | docker login -u AWS ${account_number}.dkr.ecr.${region_name}.amazonaws.com --password-stdin;
then
    echo "Cannot login to ECR"
    exit 1
fi

if ! docker tag $source_image_name ${account_number}.dkr.ecr.${region_name}.amazonaws.com/${docker_repository_name};
then
  echo "Cannot tag docker image"
  exit 1
fi

if ! docker push ${account_number}.dkr.ecr.${region_name}.amazonaws.com/${docker_repository_name};
then
  echo "Cannot push docker image to ECR"
  exit 1
fi

cd -

if [[ -z ${role_to_assume_arn} ]]
then
    export AWS_ACCESS_KEY_ID=$OLD_ACCESS_KEY_ID
    export AWS_SECRET_ACCESS_ID=$OLD_SECRET_ACCESS_KEY
fi
