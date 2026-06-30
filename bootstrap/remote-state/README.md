# Remote State Bootstrap

This small stack creates the S3 bucket and DynamoDB lock table used by the environment backends.

Run it only after choosing a globally unique bucket name and only when you are ready to use AWS:

```bash
terraform init
terraform plan -var="state_bucket_name=<unique-bucket-name>"
terraform apply
```

Then use the output values in:

- `environments/dev/backend.tf`
- `environments/staging/backend.tf`
- `environments/prod/backend.tf`

Keep this bootstrap state file private. After the backend exists, the main environment states should live in S3.
