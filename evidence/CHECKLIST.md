# Lab 1 evidence checklist

Participant ID: mecs1000 · Alias: ccs-mecs1000 · IAM user: csdev-irfan (pre-registered)

Account is shared: the IAM Users list holds other participants' users.
Ask instructor before challenges 1.1/1.2: password policy and CloudTrail/credential report are account-wide.

Blur before submitting (owner decided no blur; lab rule still says blur): passwords, MFA QR codes, access keys, the full 12-digit account ID.
Also blur name, email and phone in contact screenshots.

## Screenshots (Section 5)

| File | Shows | Status |
|---|---|---|
| L1-01-root-credentials.png | Root MFA devices assigned, no access keys | Blocked: confirm root access with instructor |
| L1-02-security-contact.png | Security alternate contact filled in | Raw captured (raw/raw-security-contact.png), needs blur |
| L1-03-password-policy.png | Length 14, reuse 24, no expiry | Not started |
| L1-04-iam-users-groups.png | Both users, groups, MFA status (IAM > Users list) | Raw captured (raw/raw-iam-users-list.png, raw/raw-csdev-irfan-groups.png); list is account-wide and shows other participants |
| L1-05-signed-in-as-admin.png | Console header `user @ alias` | Not started: csdev-irfan is in two groups that grant AdministratorAccess |
| L1-06-budgets.png | ccs-zero-spend and ccs-monthly-5usd | Not started |
| L1-07-c1-1-detect.png | Intern with direct AdministratorAccess, no MFA, credential report row, CloudTrail AttachUserPolicy | Not started |
| L1-08-c1-1-validate.png | Policy simulator denied, intern access-denied, fix events in CloudTrail | Not started |
| L1-09-c1-2-detect-validate.png | Default policy accepts Password123; restored policy rejects Password1234 | Not started |
| L1-10-c1-3-detect-validate.png | Root row of credential report, CloudTrail root events | Not started |

## Record sheet

- Root sign-out time: (not recorded)
- Free plan end date and starting credit: (not recorded)

## Submission checklist

- [ ] Name, participant ID and alias on page 1
- [ ] All ten screenshots in order, each with a one-line caption
- [ ] Per challenge: 2-3 sentences on detect, change, validate
- [ ] Three reflection answers, 100-150 words each
- [ ] Nothing sensitive visible in any screenshot
- [ ] Intern user deleted
