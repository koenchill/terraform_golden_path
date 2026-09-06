# Legacy AWS pipeline modules

These modules create CodeCommit repositories, CodeBuild projects, and CodePipeline stages. They are **not** the golden-path deploy path.

GitHub is the source of truth. GitHub Actions in `.github/workflows/terraform.yml` plans and applies stacks through GitHub OIDC.

The parent stack instantiates these modules only when `enable_legacy_codecommit_pipelines = true`. Leave that flag false unless you are draining an existing CodeCommit pipeline. Applying the parent stack with the flag false destroys those AWS resources if they are already in state.
