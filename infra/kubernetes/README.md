# Kubernetes

**Not adopted as a runtime for the current applications.**

The stacks under `../terraform/stacks` are EC2 (and RDS) vendor appliances. They need durable hosts, extra ENIs, volume snapshots, RDP/SMB/Oracle ports, and AMI baking. Those do not map to Deployments and PersistentVolumeClaims, and the vendors do not support EKS for these products.

This folder is reserved so Docker, Kubernetes, and Terraform stay in one `infra/` tree. Add manifests here only when all of the following are true:

- You own the application (not a licensed VM appliance)
- The vendor or team publishes a supported container image
- You need many replicas and frequent deploys
- You will add an EKS/ECS stack in Terraform and stop treating EC2 + DLM as the source of truth

`future-first-party/` holds a non-deployed skeleton for that case. Do not apply it to Archer, Broadcom, DBProtect, Tenable, IRT Portal, or SharedServices.
