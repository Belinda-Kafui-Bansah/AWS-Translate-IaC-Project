# AWS Translate  IaC Project
## Project Overview

Welcome to the AWS Translate Infrastructure-as-Code (IaC) Project. This project demonstrates how to design, develop, and implement a serverless solution on AWS using Terraform for infrastructure provisioning, AWS Translate for automated language translation, and Amazon S3 for object storage. The solution uses Python and Boto3 to process translation requests from JSON files and store both input and translated output in S3 buckets. 

### Objectives
- Design, develop, and implement an Infrastructure-as-Code (IaC) solution on AWS using CloudFormation or Terraform.
- Integrate AWS Translate for automated language translation and Amazon S3 for object storage.
- Use Python and Boto3 to process translation requests from JSON files and store data in S3 buckets.
- Automate using lambda

### Final Outcome
- Real-time or batch translation via AWS Translate.
- Secure and organized data storage in Amazon S3.
- Zero-cost infrastructure under Free Tier usage (if usage limits are observed).

## Prerequisites

Before starting, ensure you have the following installed:
- **AWS Account**: Sign up at [aws.amazon.com](https://aws.amazon.com/) and note your Access Key ID and Secret Access Key.
- **Python 3.x**: Download from [python.org](https://www.python.org/) and verify with `python --version`.
- **AWS CLI**: Install from [aws.amazon.com/cli/](https://aws.amazon.com/cli/) and verify with `aws --version`.
- **Terraform**: Install from [terraform.io](https://www.terraform.io/downloads.html) and verify with `terraform -v`.
- **Git**: Install from [git-scm.com](https://git-scm.com/) and verify with `git --version`.
- **Code Editor**: Use VS Code, PyCharm, or any text editor you prefer.

## Getting Started

### Phase 1: Initial Setup & AWS Resource Configuration
This phase sets up the foundational AWS resources and tools.

#### Activities
- **Research AWS Translate and Amazon S3 capabilities**: Understand their features (e.g., Translate supports 75+ languages, S3 offers 5 GB free storage).
- **Set up 2 S3 buckets**:
  - `request-bucket` for translation input files.
  - `response-bucket` for storing translated output.
- **Draft IAM policy for Translate and S3 access**: Create a policy to allow necessary permissions.
- **Configure AWS CLI & SDK (Boto3) locally**: Set up your local environment.

#### Steps
1. **Configure AWS CLI**:
   - Run `aws configure` in your terminal.
   - Enter your Access Key ID, Secret Access Key, region (e.g., `us-east-1`), and output format (e.g., `json`).
   - Test with `aws s3 ls`.

2. **Install Boto3**:
   - Run `pip install boto3` in your terminal.

3. **Create S3 Buckets Manually**:
   - Log in to the AWS Management Console.
   - Navigate to S3 and click "Create Bucket."
   - Name your buckets (e.g., `request-bucket15102025` for input, `response-bucket15102025` for output).
   - Leave default settings and create both.
   - Verify with `aws s3 ls`.

4. **Create IAM Policy**:
   - Go to IAM in the AWS Console.
   - Select "Policies" > "Create Policy."
   - Use the JSON editor and paste (see `iam_policy.json` in the GitHub repo).
   - Name it `TranslateS3AccessPolicy` and create.


### Phase 2: Infrastructure-as-Code (IaC) Design
This phase automates resource provisioning with Terraform.

#### Activities
- Write a Terraform script to:
  - Provision S3 buckets with lifecycle policies.
  - Create IAM role with Translate and S3 access.
- Validate stack with test deployment and teardown.

#### Steps
1. **Set Up Terraform Project**:
   - Create a directory (e.g., `aws-translate-iac`) and navigate to it.
   - Run `terraform init`.

2. **Create `main.tf`**:
   - Use the Terraform configuration in `main.tf` from the GitHub repo.

3. **Deploy and Validate**:
   - Run `terraform plan` to preview.
   - Run `terraform apply` and type `yes` to deploy.
   - Verify buckets and IAM role in the AWS Console.
   - Run `terraform destroy` to clean up.

### Phase 3: Backend Script Development (Translation Logic)
This phase develops the Python script for translation.

#### Activities
- Develop Python script using Boto3 to:
  - Accept a JSON file with language metadata.
  - Submit text blocks to AWS Translate.
  - Save translated text as new JSON.
  - Upload results to `response-bucket`.

#### Steps
1. **Create Translation Script**:
   - Create `translate_script.py` using the code in `translate_script.py` from the GitHub repo.

2. **Create Sample Input File**:
   - Create `input.json` with the structure in `input.json` from the GitHub repo. Whatever the name of your json file is, update it as such in the python script in the next step.

3. **Test Locally**:
   - Run `python translate_script.py` and check S3 for `translated_output.json`.


### Phase 4: Automation with AWS Lambda (Optional but Recommended)
This phase automates the process with Lambda.

#### Activities
- Package Python script as an AWS Lambda function.
- Configure S3 event trigger on `request-bucket` to invoke Lambda.
- Lambda reads file, performs translation, and writes output to `response-bucket`.

#### Steps
1. **Package Lambda Function**:
   - Create a `lambda_function` directory in the existing project directory.
   - Copy `translate_script.py` as `lambda_function.py` and modify using `lambda_function.py` from the GitHub repo.
   - Run `pip install boto3 -t .` and `Compress-Archive -Path * -DestinationPath lambda_function.zip -Force` in PowerShell or equivalent command for whatever OS you use.

2. **Deploy Lambda**:
   - In AWS Lambda Console, create `TranslateFunction` with Python 3.9 runtime oe newer.
   - Upload `lambda_function.zip` and attach `LambdaTranslateRole` (after Terraform redeploy).
   - Add an S3 trigger for `request-bucket-iac-15102025`.

3. **Redeploy Terraform**:
   - Run `terraform apply` to recreate resources.
   - Update Lambda bucket names.

4. **Test**:
   - Upload `input.json` to `request-bucket-iac-15102025` and check `response-bucket-iac-15102025`.


### Phase 5: Testing, Debugging & Documentation
This phase tests the solution and documents it.

#### Activities
- Test script and Lambda with:
  - Various language pairs (within 2M characters).
  - Small JSON files.
- Fix errors, optimize code.
- Document:
  - Infrastructure setup.
  - IAM roles.
  - Script usage.
  - Troubleshooting.

#### Steps
1. **Test with Various Languages**:
   - Use `input1.json` and `input2.json` from the GitHub repo.
   - Upload to `request-bucket-iac-15102025` and verify translations.

2. **Optimize Code**:
   - Add error handling using the updated `lambda_function.py` from the GitHub repo.

3. **Document**:
   - This README serves as the main document.

#### Deliverables
- GitHub repo with:
  - `main.tf` (Terraform template)
  - `translate_script.py` and `lambda_function.py` (Python scripts)
  - Sample JSON files (e.g., `input.json`, `input1.json`, `input2.json`)
  - This `README.md`

## Usage
- Upload a JSON file (e.g., `input.json`) to `request-bucket-iac-15102025`.
- Lambda processes it and saves the result to `response-bucket-iac-15102025`.

## Troubleshooting
- **Permission Denied**: Ensure `LambdaTranslateRole` has `TranslateS3AccessPolicy-IAC`.
- **File Not Found**: Check bucket names and file keys.
- **Terraform Errors**: Run `terraform validate` and review warnings.
- **Lambda Failure**: Check CloudWatch logs for errors.

## Free Tier Compliance
- S3: 5 GB + free request quotas
- AWS Translate: 2 million characters/month (first 12 months)
- Lambda: 1M requests + 400,000 GB-seconds/month
- Use small files and low execution times

## Resources
- [Terraform](https://www.terraform.io/docs)
- [Boto3](https://boto3.amazonaws.com/v1/documentation/api/latest/index.html)
- [AWS Translate](https://aws.amazon.com/translate/)
- [AWS S3](https://aws.amazon.com/s3/)
- [AWS Lambda](https://aws.amazon.com/lambda/)
- [AWS IAM](https://aws.amazon.com/iam/)
- [Python](https://docs.python.org/3/)

## GitHub Setup
1. Initialize a Git repository: `git init`.
2. Add files: `git add .`.
3. Commit: `git commit -m "Initial commit with Terraform, Lambda script, and docs"`.
4. Create a repository on GitHub and push: `git remote add origin <your-repo-url>` and `git push -u origin master`.

