# Project 18 · Microsoft Entra ID — Automated Identity Lifecycle Management with Terraform

![Microsoft Entra ID Joiner–Mover–Leaver Terraform lab](./entra-jml-thumbnail.png)

This lab demonstrates Joiner–Mover–Leaver (JML) identity lifecycle management in Microsoft Entra ID using Terraform. It covers user provisioning, assigned security group membership, departmental transfers, account disabling, and Microsoft Graph session revocation. GitHub Actions validates the Terraform configuration on each push.

## Project objectives

- Manage user identities and group memberships as infrastructure as code.
- Demonstrate onboarding, departmental access changes, and offboarding.
- Apply identity security controls and protect sensitive Terraform state.
- Validate configuration changes through continuous integration and verify deployed results in Microsoft Entra ID.

## Deployment results

| Lifecycle operation | Verified lab result |
| --- | --- |
| Joiner | 12 lab users provisioned across two deployments |
| Group management | 3 assigned security groups created: Area813 sales, DevOps, and IT |
| Mover | Desirae Jackson transferred from Sales to IT |
| Leaver | 2 accounts disabled; sessions revoked for both; Michael removed from Sales |
| CI | Terraform formatting, initialization, and validation checks passed |

## Security controls

- Unique 24-character initial passwords with mandatory change at first sign-in.
- Explicit group membership changes to align access with departmental assignments.
- Sign-in blocked for departing users, with applicable direct group membership removed and sessions revoked through Microsoft Graph.
- Sensitive Terraform state and initial passwords must be protected using encrypted, access-controlled storage and secure distribution channels.

## Repository layout

- `users.tf` defines multi-user provisioning, account status, and initial password generation.
- `groups.tf` contains the group definitions and assigned memberships.
- `main.tf` defines the tenant domain input and safeguards the retirement of an earlier standalone test identity.
- `versions.tf` defines Terraform and provider version requirements.
- `.terraform.lock.hcl` records the selected provider versions and checksums.
- `.github/workflows/terraform.yml` runs the Terraform checks.

## Automated checks

```shell
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
```

The workflow checks formatting, initializes Terraform without configuring a backend, and validates the configuration. The validation job passed and reported `Success! The configuration is valid.` The workflow runs configuration checks only.

## Evidence

[Successful GitHub Actions run](https://github.com/Hallmario912/Project-18-M365-Terraform/actions/runs/47946412126) · [Lab screenshots](./screenshots/)

### User provisioning

Terraform provisioned 11 lab users in Microsoft Entra ID during the initial
deployment. A follow-up deployment added Desirae Jackson, bringing the total
to **12 new lab users**. The same deployment added her as a direct member of
[Area813 sales](#area813-sales-members).

Corey Clark and Dania Jackson were intentionally left without departmental group assignments. Account provisioning and departmental access are managed independently, so not every provisioned identity needs a team assignment.

![Desirae Jackson listed as a member user in Microsoft Entra ID](./screenshots/added%20new%20user%20.png)

### Area813 sales and DevOps groups

Terraform created **Area813 sales** and **DevOps** as Microsoft Entra ID security
groups with assigned membership. The Entra groups list shows both groups after
deployment.

![Microsoft Entra groups list showing Area813 sales and DevOps as security groups with assigned membership](./screenshots/groups%20added.png)

#### Area813 sales members

At group creation, the five direct members were Desirae Jackson, Marcus Hall,
Michael Jordan, Steve Rogers, and Tony Stark.

![Area813 sales direct members in Microsoft Entra ID](./screenshots/Area813%20members.png)

#### DevOps members

The group has three direct members: Justin Timberlake, Paula Patton, and Shelly Long.

![DevOps direct members in Microsoft Entra ID](./screenshots/DevOps%20members.png)

### Mover transfer to IT

Terraform moved Desirae Jackson from **Area813 sales** to the new **IT**
security group. After the transfer, the Area813 sales direct member list shows
four members, and the IT direct member list shows Desirae Jackson and Britney
Spears.

![Area813 sales direct members after Desirae Jackson transferred to IT](./screenshots/desirae%20moved%20from%20Area813.png)

![Desirae Jackson and Britney Spears listed as direct members of IT](./screenshots/IT%20members.png)

### Leaver offboarding

Terraform blocked sign-in for Michael Jordan and Jason Statham by setting
`account_enabled = false` in [`users.tf`](./users.tf). Both user records remain
in Microsoft Entra ID as disabled accounts. [`groups.tf`](./groups.tf) removed
Michael's direct membership in Area813 sales. Jason had no direct group
memberships. As a separate offboarding step, session revocation was performed through Microsoft Graph for both users. The exact command was not retained in the lab documentation. This is a documented manual Graph step outside the Terraform configuration.

![Terraform configuration showing both leaver accounts set to disabled](./screenshots/leavers.png)

The Microsoft Entra admin center shows **Disabled** under Account status for
both users after offboarding.

![Michael Jordan's account status is Disabled in Microsoft Entra ID](./screenshots/michael%20disabled.png)

![Jason Statham's account status is Disabled in Microsoft Entra ID](./screenshots/jason%20disabled.png)

## Multi-user provisioning

**Review the plan before every apply.** The `provision_users` variable defaults to `false`; applying without explicitly enabling it against an existing lab state can plan to remove all managed lab users. Confirm that the plan matches the intended lifecycle operation before applying.

`users.tf` provisions the users in its `users` map in the tenant domain supplied
through the existing `tenant_domain` variable. It generates a unique 24-character
initial password for each account and requires a password change at first
sign-in. It does not assign Microsoft 365 licenses or create mailboxes.

Add users by editing the `users` map in `users.tf`. Removing an entry causes
Terraform to delete that managed account. Use a verified domain from your
tenant, and review the plan before applying:

```powershell
terraform init
terraform plan -out="jml.tfplan" -var="tenant_domain=<verified-domain>" -var="provision_users=true"
terraform apply "jml.tfplan"
```

After applying, retrieve the passwords locally with
`terraform output -json initial_passwords` and distribute them through a secure
channel. Passwords are stored in Terraform state. Never commit state files,
plans, or variable files; use an encrypted, access-controlled state backend.
The repository ignores these files, but `.gitignore` does not protect state
that has already been committed.

If these accounts already exist in the tenant, do not apply with a fresh state:
import the existing users into the Terraform state first, or Terraform will
attempt to create duplicate accounts.

## Legacy configuration cleanup

The current JML demonstration is scoped to the 12 users and three departmental security groups documented above. A separate standalone test identity and its earlier lab groups (`P18-Support`, `P18-Operations`, and `P18-License-Ready`) were retired from the active configuration after the demonstration. The License-Ready group was a historical eligibility marker; it did not assign Microsoft 365 licenses.

The Terraform `removed` blocks use `destroy = false` so an existing state can stop tracking those older resources without deleting them from Entra ID. This repository cleanup did not change the tenant or its Terraform state. Before using an older state, review the plan and verify which legacy objects are still present. Confirm that no unintended deletions are planned.

## FinOps and resource retention

The lab uses unlicensed directory identities and security groups without provisioning Azure compute resources or Microsoft 365 mailboxes. This limits infrastructure and licensing requirements; no measured cost figure is claimed.

The lab identities and groups are retained for planned follow-up identity and access management testing. The two offboarded accounts remain disabled. Future services or premium identity features may introduce separate licensing or resource costs.

## Deprovision the multi-user accounts

Use the same Terraform state that provisioned the users. Setting
`provision_users` to `false` and applying removes the users and generated
password resources managed by `users.tf` and their assigned departmental memberships, while leaving the three departmental groups intact:

```powershell
terraform plan -out="deprovision.tfplan" -var="tenant_domain=<verified-domain>" -var="provision_users=false"
terraform apply "deprovision.tfplan"
```

Review the plan to confirm that only the intended user accounts, password resources and their departmental memberships will be removed, with any legacy state retirement explicitly shown as non-destructive. Do not
re-enable `provision_users` unless you intend to create those accounts again.
