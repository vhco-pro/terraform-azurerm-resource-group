# Repository instructions

Read the shared [agent instructions](https://github.com/vhco-pro/docs/blob/0f3c2033d925fb59e4a63bda4096633a7bc81e15/AGENTS.md). Use `conventions/terraform-opentofu.md` for HCL and `conventions/delivery.md`, `conventions/github-actions.md` and `knowledge/shared-delivery.md` for CI and releases.

## Local verification

Install the tools in `.tool-versions` and run `scripts/verify.sh` before pushing. Use `git config core.hooksPath .githooks` for the staged HCL format check.

Regenerate the root README with `terraform-docs .` after module interface changes. Verification uses a disposable copy of tracked files and never plans, applies or initializes an Azure backend. Hosted CI runs for pull requests and can also be dispatched. The release workflow verifies the exact default-branch commit before tagging or publishing.
