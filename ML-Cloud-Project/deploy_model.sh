#!/bin/bash
set -euo pipefail

# Usage: LAMBDA_ROLE_ARN=arn:aws:iam::<account>:role/<role> bash deploy_model.sh
ROLE_ARN="${LAMBDA_ROLE_ARN:?set LAMBDA_ROLE_ARN to the IAM role ARN for the function}"

# Package your code and dependencies
zip deployment_package.zip app.py model.joblib

# Deploy your model/application using AWS CLI.
# The python3.8 runtime is deprecated in Lambda; use a supported version.
aws lambda create-function --function-name my_model --runtime python3.12 --role "$ROLE_ARN" --handler app.predict --zip-file fileb://deployment_package.zip
