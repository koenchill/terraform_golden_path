# EC_TerraformModules

Shared Terraform modules used by the application stacks. This folder was empty after the earlier import; it is now aligned with `infra/terraform/modules` plus the original EBS and BuildSpec helpers.

| Module | Purpose |
| --- | --- |
| `EC2_Instance` | EC2 with root and extra EBS options |
| `SecurityGroup` | Ingress sanitizer (public 80/443 only unless `allowed_cidr_blocks` is set) |
| `SecurityGroups` | Alias for `SecurityGroup` |
| `DLMPolicy` / `DLMLifecycleRole` | Volume snapshot policy and IAM role |
| `EBS_Volume1` | Standalone encrypted EBS volume |
| `EBS_Volume_Attachment` | Attach a volume to an instance |
| `EBS_Backup_Policy` | DLM wrapper for volume backups |
| `Lambda/InstanceShutOff` / `InstanceTurnOn` | Scheduled start/stop |
| `RDS` | RDS instance and subnet group |
| `S3` | Versioned, encrypted, private bucket |
| `SecretsManager` | Secret and version |
| `AMI/AMI_From_Instance` | AMI from a running instance |
| `AMI/AMI_From_Instances` | Alias for `AMI_From_Instance` |
| `SSM_Document` | SSM command document |
| `BuildSpecs` | Shared CodeBuild plan/apply specs |

Stacks under `infra/terraform/stacks` source `../../modules` (the same implementations). Prefer that path for new work. Use this folder when a stack still references `../EC_TerraformModules/...`.
