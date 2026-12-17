# AWS network exercise

A lab network across two availability zones. Two edge subnets use the internet gateway. Two private subnets have no internet route. SSH has no ingress rule. The database accepts TCP 3306 only from the web security group. No inbound traffic by default. An optional single IPv4 /32 enables HTTPS. A read-only S3 policy example is generated but never attached.

Use Terraform 1.10+ and provider registry access. From this directory run:

```sh
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
```

See example.tfvars.example. Keep lab and test in separate accounts or working directories with separate state keys and grants. The S3 backend example requires a pre-existing, private, versioned bucket with encryption and locking. Never commit state. No AWS credentials are needed for validation. No resources are created by these checks.

Validation leaves only local provider cache and lock metadata. Keep the provider lock file. For any separately authorised deployment, confirm account and state, preserve backups, review a destroy plan and obtain approval before cleanup. Never reuse existing PROJECT state.
