# Lab 2 report draft: Secure Linux Web Application on EC2

Participant ID: mecs1000 · Alias: ccs-mecs1000 · Region used: Asia Pacific (Malaysia), ap-southeast-5

Draft for the owner to review and edit. Do not paste the account ID, private key, or full IP addresses into the report.

## Notes on how the build differed from the guide

- Region: ap-southeast-5 (Malaysia) was used instead of ap-south-1 (Mumbai). Commands used `--region ap-southeast-5`.
- Availability zone: t3.micro had no capacity in ap-southeast-5a, so the server runs in the second public subnet in ap-southeast-5b.
- SSH rule: the outbound address rotated across four addresses (a pool), so the web security group has one /32 SSH rule per address.
- Challenge 2.1 was first staged as "All traffic" by mistake and corrected to SSH (port 22) before the saved exposure window.
- Flow-log role: the account holds a role created by the flow log wizard (`write-flow-logs`) in addition to `ccs-mecs1000-flowlogs-role`.

## Challenge 2.1: SSH open to the internet

Staged at 19:41 Malaysia time (11:41 UTC) by changing one SSH rule of `ccs-mecs1000-web-sg` to 0.0.0.0/0.  
Detect: the `describe-security-groups` query listed `ccs-mecs1000-web-sg`, a CloudShell port test printed OPEN, and Logs Insights showed ACCEPT entries on port 22 from addresses I did not recognise (11:42, 11:47 and 11:51 UTC).  
Fix and validate: I set the rule back to specific /32 sources. The query then returned an empty table, the port test printed CLOSED, Logs Insights showed REJECT for the same outside sources and for CloudShell, and SSH from my laptop still worked. The login banner showed no new login during the exposure window.

## Challenge 2.2: IMDSv1 allowed

Staged by setting the instance metadata option to Optional.  
Detect: the CloudShell `describe-instances` query showed `optional` for the instance, and a token-less request to the metadata service returned 200.  
Fix and validate: I set the option back to Required. The query showed `required`, the token-less request returned 401, and a request with a session token still returned the instance ID with HTTP 200. The Region default did not prevent the change, because defaults apply only at launch.

## Challenge 2.3: Web server information disclosure

Detect: `curl -sI` from CloudShell showed `Server: Apache/2.4.69 (Amazon Linux)` and `X-Powered-By: PHP/8.5.12`, which reveal exact versions.  
Fix and validate: I added `ServerTokens Prod`, `ServerSignature Off` and `TraceEnable Off`, set `expose_php = Off`, and restarted Apache and PHP-FPM. The header then showed only `Server: Apache` with no `X-Powered-By`, and the application page still loaded.

## Reflection 1: Administration without inbound SSH

I would remove inbound SSH entirely and use AWS Systems Manager Session Manager. The instance gets an IAM role with the AmazonSSMManagedInstanceCore policy, port 22 is closed in the security group, and administrators open a shell through the console or CLI using their IAM identity. Access is then controlled by IAM policies and MFA instead of a source IP, which mattered here because my outbound address rotated across four addresses and kept locking me out. Every session can be logged to CloudTrail and optionally to S3 or CloudWatch Logs, which gives better audit evidence than SSH. The trade-off is dependency. The instance needs the SSM agent plus either internet access or VPC endpoints for SSM, which this lab's no-NAT private design would have to add, at extra cost. If the agent or IAM breaks, there is no fallback door.

## Reflection 2: Patching at scale, with proof

I would stop patching by hand and use AWS Systems Manager Patch Manager. Servers are tagged into a patch group, a patch baseline defines which updates are approved, and a maintenance window applies them on a schedule, starting with a few servers as a canary. Where possible I would go further and treat servers as replaceable: build a patched image with EC2 Image Builder each month and roll it out through an Auto Scaling group instance refresh, so nobody logs in at all. For an auditor, Patch Manager compliance reports show each instance as compliant or non-compliant against the baseline and can be exported to S3 on a schedule. Amazon Inspector findings and the Systems Manager execution history, together with CloudTrail records of who approved the baseline, give dated evidence rather than a screenshot taken once.

## Reflection 3: What the flow logs told me

Yes. While SSH was open to 0.0.0.0/0, the flow logs recorded accepted connections on port 22 from addresses I did not recognise, the first within two minutes of my change (about 11:42 UTC). Before and after that window, the same log showed many rejected attempts on ports such as 22, 23, 5432 and 9000. This means any service exposed to the internet is found and probed within minutes, whether or not anyone knows it exists, so an open admin port is a matter of when, not if. An accepted packet is not a login, because the server accepts keys only, and the last-login banner showed no new session. Amazon GuardDuty could alert on this automatically by analysing VPC flow logs and DNS logs for activity such as SSH brute force, although it is not part of this Free-plan account.
