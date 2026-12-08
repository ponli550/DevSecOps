# Lab 4: Protect Data in Amazon S3

Participant ID: mecs1000

Draft for the owner.

## 1. Summary

I built the layered bucket in Parts A to D and tested every checkpoint. I created the IAM Access Analyzer and recorded its clean baseline. I did not run Part E, the three misconfiguration challenges (4.1, 4.2 and 4.3), so this report has no detect, remediate and validate evidence for them. The lab guide gives 60% of the marks to those three phases, so this report can only earn the secure-build and reflection shares. The reflection answers for challenges 4.1 and 4.3 are based on the policy design and the Part D tests, not on a staged exposure.

| Part | Task | Status |
|---|---|---|
| A | Secure bucket `ccs-mecs1000-data-0001` | Done, Checkpoint A met |
| B | Dummy data, tamper and version restore | Done, Checkpoint B met |
| C | Web server role, `reports/` only | Done, Checkpoint C met |
| D | Bucket policy: TLS only, KMS only, admin-only delete | Done, Checkpoint D met |
| E | Analyzer and challenges 4.1 to 4.3 | Analyzer created (0 findings); challenges not run |
| F | Evidence and stop | Web server stopped; bucket kept until Day 5; credits not re-checked |

Region: Asia Pacific (Malaysia), ap-southeast-5, instead of the guide's Mumbai. The account is shared, and the admin identity is the IAM user `csdev-irfan`, so the bucket policy's admin condition names that user rather than `ccs-mecs1000-admin`.

## 2. Build record

**Part A.** The bucket has ACLs disabled, Block Public Access on (all four settings), versioning enabled, tags `Programme=CSDO` and `Lab=4`, and default encryption SSE-KMS with the AWS managed `aws/s3` key and the Bucket Key enabled (L4-01a, b, c). My first upload was encrypted with AES256 because the default encryption had been left as SSE-S3. I changed it to SSE-KMS, then re-uploaded the files, and `head-object` now returns `aws:kms` and `true`.

**Part B.** I uploaded the three dummy files, overwrote `q1-summary.csv` with zeros, and listed two versions. I copied the original version over the current one, which gave three versions and the original Q1 and Q2 rows back (L4-02). I ran the sequence more than once at first and got extra versions, so I deleted the object's versions, uploaded again and ran the evidence block once.

**Part C.** The role `ccs-mecs1000-web-role` has one inline policy, `read-reports-only`, and no managed policies (L4-03). My first test failed on both reads because I had never created the inline policy: `list-role-policies` returned an empty list. I created it from CloudShell with `put-role-policy` and repeated the tests. Two reads succeeded. Listing the bucket root, reading `public-notice.txt` and uploading to `reports/` were all denied (L4-04).

**Part D.** I applied a bucket policy with three deny statements: insecure transport, non-KMS encryption and delete by anyone except the admin user. I applied it with a script that checks the caller is the admin user first. The tests behaved as required: plain HTTP was denied, an upload asking for SSE-S3 was denied, and an upload with default encryption succeeded and shows `aws:kms` (L4-06).

## 3. Part E: analyzer and challenges

I created the external access analyzer `ccs-mecs1000-analyzer` with the current account as the zone of trust. It was accepted on this account, so the "not offered" fallback was not needed. The baseline shows no active findings, which is expected while the bucket is private (L4-07a).

I did not stage challenges 4.1, 4.2 or 4.3. That means there is no before-and-after evidence for a public bucket, for plain HTTP being allowed, or for the over-privileged role, and no L4-07 to L4-10 screenshots. The related protections are tested only in their final state: Part D proves plain HTTP is denied and the role tests prove the role cannot write.

## 4. Reflection

**1. File names are data too.** In 4.1 an outsider could list names but not download. Three controls would stop the download. The only public statement grants `s3:ListBucket`, never `s3:GetObject`, so no object read is allowed. ACLs are disabled, so nobody can grant object access that way. Objects are encrypted with a KMS key, and an anonymous caller has no permission on it. File names alone can still be an incident because they reveal what the organisation holds: a name such as a customer list or a case file tells an attacker what to target, and it can identify people. Under the PDPA a listing of personal data may count as a breach to assess and notify. I did not stage this exposure, so this is from the policy design.

**2. When deny beats allow.** AWS evaluates every applicable policy together. It starts with an implicit deny, an allow in an identity policy or a bucket policy can lift that, but an explicit deny in any policy always wins and cannot be overridden. My bucket policy denies `DeleteObject`, `DeleteObjectVersion` and `DeleteBucket` to every principal except the admin user. So the web role would still fail to delete even with AmazonS3FullAccess attached. This is why defence in depth works: each layer is independent, so a mistake in one, such as an over-broad identity policy, does not defeat another. The policy simulator may disagree with the real result because it evaluates only the role's identity policies unless the bucket policy is supplied. I did not run 4.3, so I have no output to show.

**3. Three hundred buckets.** To prevent public buckets I would turn on S3 Block Public Access for every account, and enforce it centrally with AWS Organizations: a service control policy that denies changing the Block Public Access settings, and the organisation-level S3 policy where available. To detect one, I would use IAM Access Analyzer with the organisation as its zone of trust, AWS Config rules for public read and for account-level Block Public Access, and Security Hub CSPM controls S3.1 and S3.8 aggregated across the 20 accounts. EventBridge could trigger an automatic remediation that turns Block Public Access back on, and Macie would find sensitive data in any bucket that did become exposed. Some of these are not available on a Free-plan account.

## 5. Cleanup (Part F)

- The web server `ccs-mecs1000-web` is stopped (checked with the CLI).
- The bucket has all four Block Public Access settings on at bucket level (checked with `get-public-access-block`). I did not check or turn on the account-level setting.
- The web role has only its inline policy (L4-03). AmazonS3FullAccess was never attached.
- I did not re-check the Credits page after Part F, so I have no final balance. The balance I noted earlier on the Credits page was about USD 109.34 remaining.
- The bucket, the role and the analyzer remain until the Day 5 teardown.

## 6. Evidence notes

- L4-02, L4-04 and L4-06 are rendered from terminal text I copied, not raw screenshots, and the account ID is masked in them.
- L4-05 (the console bucket policy page) and L4-07 to L4-10 are not included. The policy statements are shown through the Part D tests.
- The account ID is blacked out in every image that showed it.
