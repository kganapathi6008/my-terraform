# Terraform AWS Infrastructure Deployment

This Terraform script allows you to deploy AWS infrastructure using Terraform.

There are couple of scripts, each has different responsibilities

### accounts

Default roles, configurations which are required for the core setup
needs to be run account level

### infrastructre

Spinning up the default services required for each environment incl: 
- eks, 
- jumpbox
- rds
- elasticache
- etc 

### projects

Should be running after the `infrastructure` script per environment
Will create for each project:
- configured sqs
- configured s3
- kubernetes configs
- role for deployment

## Prerequisites

For consistency build a Dockerfile which creates a docker image, 
so we can run it on any environment without directly installing terraform and aws-cli to host machines

to build the image
```shell
docker build -t 'itc-terraform' .
```

After that run the container and in the cli you should be able to perform `aws-cli`and `terraform` and `eksctl` commands
```shell
docker run --rm -it -v .:/workspace itc-terraform
```

## Configuring AWS Credentials

To configure AWS credentials for Terraform, follow these steps:

1. **AWS CLI Installation**: If you haven't already, install the AWS Command Line Interface (CLI) by following the instructions [here](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-install.html).

2. **AWS Access Key and Secret Key**: Obtain your AWS Access Key ID and Secret Access Key from the AWS Management Console or through IAM.

3. **AWS CLI Configuration**: Configure your AWS CLI with the obtained credentials by running the following command and following the prompts:

    ```
    aws configure
    ```

    Enter your Access Key ID, Secret Access Key, preferred region, and default output format when prompted.

## Running the Terraform Script

Follow these steps to run the Terraform script:

1. **Clone Repository**: Clone this repository to your local machine.

2. **Navigate to Directory**: Navigate to the directory containing the Terraform script.

3. **Initialize Terraform**: Run `terraform init` to initialize the working directory containing Terraform configuration files.

    ```bash
    terraform init -backend-config=../environments/uat-backend.tf
    ```

4. **Review Terraform Plan (Optional)**: Run `terraform plan` to see the execution plan. Review the proposed changes before applying them.

    ```bash
    terraform plan
    ```

5. **Apply Terraform Changes**: Run `terraform apply` to apply the changes required to reach the desired state of the configuration.

    ```bash
    terraform apply --auto-approve
    ```

    If you don't use --auto-approve then may be prompted to confirm the changes. Type `yes` to proceed.

6. **Verify Resources**: Once Terraform has finished applying the changes, verify the created AWS resources through the AWS Management Console or using the AWS CLI.

    To avoid incurring unnecessary costs, always clean up the resources created by Terraform when they are no longer needed. Run `terraform destroy` to destroy all resources managed by your Terraform configuration.

    ```bash
    terraform destroy --auto-approve
    ```
