# Lab 1: Secure Account Foundation

Participant ID: mecs1000

Draft for the owner.

## 1. Summary

I did not perform Lab 1 as written. The guide assumes each participant owns a new AWS account and signs in as root. This course uses one shared training account, and I work in it as the IAM user `csdev-irfan`. I cannot reach the root user, and changing the account password policy, creating users or creating budgets would affect the other participants. I therefore did not run Parts A to D, and I did not stage the three misconfiguration challenges in Part E.

What I did instead is a read-only audit of the account from CloudShell, the same checks Part E uses to detect problems. I changed nothing. This report presents what that audit found, and my answers to the three reflection questions. It earns no marks for the build or for remediation and validation, because I did none.

| Part | Task | Status |
|---|---|---|
| A | Create the AWS account | Not done: shared account |
| B | Secure the root user | Not done: no root access; root state audited read-only |
| C | IAM identities and account settings | Not done: shared; existing settings audited read-only |
| D | Billing alerts | Not done: shared account |
| E 1.1 | Over-privileged user without MFA | Not staged; my own user checked for the same flaws |
| E 1.2 | Weak password policy | Not staged; current policy read |
| E 1.3 | Root used for daily work | Audited read-only |
| F | Report and reflection | This report |

## 2. What the audit found

All commands were read-only, run in CloudShell as `csdev-irfan`. The only write was creating the credential report file.

**Password policy (L1-R1).** The account's policy has a minimum length of 14, reuse prevention of 24 remembered passwords, no expiry, no character-mix rules and users allowed to change their own password. These are the values Part C step 04 asks for. I did not set them, someone else configured them, and I made no change.

**My own user (L1-R1, L1-R2).** `csdev-irfan` has a password and one virtual MFA device, and the credential report shows `mfa_active = true`. It has no access keys. It belongs to two course groups and has no policies attached directly, which is the property challenge 1.1 checks (CIS 1.14). I did not check what the groups grant.

**Root user (L1-R2, L1-R3).** The root row shows a password, `mfa_active = true` and both access keys inactive, so root has MFA and no access keys (CIS 1.3 and 1.4). The password was last used on 2026-10-28 at 01:14 UTC. CloudTrail event history shows root events: a `DescribeAvailabilityZones` call in ap-southeast-5 on 2026-10-26 and repeated `ListManagedNotificationEvents` calls in us-east-1 on 2026-10-28. These are read-only console activity. Someone used the root user after the account was set up, and the guide says root should be used only for the few tasks that require it. I cannot tell who did it or why, since the account is shared. The finding is that root was in use on 26 and 28 October, and the fix would be to stop using root and sign in with named users.

**Not checked.** I did not check budgets, the security contact, the account alias, the other participants' users, or whether the other users have MFA. The credential report covers all users, and I printed only the root row and my own to avoid exposing other participants.

## 3. Reflection

**1. Checking 40 accounts every week.** I would not open accounts by hand. I would use AWS Config with an organisation aggregator and the managed rules `iam-user-mfa-enabled` and `iam-user-no-policies-check`, so non-compliant users in all 40 accounts appear in one view. Security Hub with a delegated administrator gives the same result through the CIS controls IAM.2 and IAM.5. For a weekly report I would run a scheduled Lambda that assumes a read-only audit role in each account, pulls the credential report and lists users with console access but no MFA, then publishes the list. EventBridge can alert the owner when a rule fails. The better long-term fix is to remove most IAM users altogether, using IAM Identity Center, so there are fewer users to check.

**2. When read-only is too much.** ReadOnlyAccess is broad. It covers nearly every service, and it can include reading the contents of S3 objects and the data in other stores. Take an auditor or an intern who needs to review how accounts are configured but must not see personal data held in buckets under the PDPA. ReadOnlyAccess would let them open customer files. I would grant SecurityAudit, which reads configuration and security metadata, or ViewOnlyAccess, which lists resources without reading data. If they need less still, I would write a custom policy that allows only the services and actions they need, and deny reading the sensitive buckets explicitly.

**3. Beyond IAM users.** An IAM user holds long-term credentials: a password and possibly access keys that never expire on their own. They get written into code, laptops, tickets and screenshots, and they stay valid after they leak or after someone leaves. With dozens of accounts, nobody can keep track of which keys exist. AWS recommends federating people through IAM Identity Center, connected to the organisation's identity provider, so users sign in once with MFA and receive short-lived credentials for a role. Joiners and leavers are then managed in one place. For software, AWS recommends IAM roles, such as instance roles, which issue temporary credentials, instead of stored access keys.

## 4. Evidence notes

- L1-R1 to L1-R3 are rendered from terminal text I copied, not raw screenshots. The account ID is masked in L1-R1.
- In L1-R2 the `awk` filter in the command was shortened to `{print ...}` for readability. The output lines are as printed.
- None of the guide's ten required screenshots (L1-01 to L1-10) exist, because the build and challenges were not performed.
- The root events are shown as AWS recorded them. I do not know who made them.
