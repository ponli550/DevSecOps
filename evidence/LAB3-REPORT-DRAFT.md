# Lab 3 report draft: Secure Database

Participant ID: mecs1000 · Alias: ccs-mecs1000 · Region used: Asia Pacific (Malaysia), ap-southeast-5

Draft for the owner to review and edit. Items marked [CONFIRM] could not be verified from the session.

## Notes on how the build differed from the guide

- Region: ap-southeast-5 (Malaysia) was used instead of ap-south-1 (Mumbai).
- Master user: the database shows the master username `admin`, not `dbadmin`. `admin` was used wherever the guide says `dbadmin`.
- Parameter group: the database was created with the default parameter group. `ccs-mecs1000-tls-only` (family mariadb11.8, `require_secure_transport` ON) was applied afterwards with Modify and a reboot, then showed In sync.
- Storage autoscaling: the console showed it enabled after creation. [CONFIRM] it was switched off.
- Security group name: `ccs-mecs1000-rds-sg` was created with a trailing comma in the name. Names cannot be edited.
- L3-03 and L3-06 are renderings of captured terminal text (nothing edited, password hash masked, one long line wrapped for width), not raw screenshots.
- The web server's public IP changed after its Lab 2 stop and start, so SSH and the app used the new address.

## Part D: shared responsibility

| Security task | MariaDB on EC2 | Amazon RDS (how it was done or checked) |
|---|---|---|
| Patch the operating system | You | AWS. Nothing to do on the host. |
| Patch the database engine | You | Both. AWS applies minor upgrades because auto minor upgrade was enabled; I choose the version and window. |
| Remove default accounts and test data | You (`mariadb-secure-installation`) | Both. RDS ships without anonymous users or a test database; I reviewed users with `SHOW GRANTS`. |
| Encrypt data at rest | You (encrypted EBS volume, key management) | Both. I enabled encryption with `aws/rds`; AWS encrypts storage and backups. |
| Encrypt data in transit (TLS) | You (create certificates, configure the server) | Both. AWS provides the certificate bundle; I set `require_secure_transport = ON` and verified the server certificate. |
| Restrict network access | You | You. Private subnets plus a rule allowing 3306 from the web security group only. |
| Create a least-privilege app user | You | You. `appuser` has only `SELECT, INSERT` on `labapp.notes`, from one host. |
| Take and keep backups | You (snapshots or dumps) | Both. AWS automates backups; I set retention to 1 day. |

## Challenge 3.1: Database marked publicly accessible

Staged by modifying the instance to Publicly accessible with Apply immediately.
Detect: `describe-db-instances` in CloudShell showed `PubliclyAccessible = True` and `StorageEncrypted = True`. My first `getent hosts` run still returned a private 10.0.x.x address because the endpoint's DNS had not updated yet; a later run resolved to a public address. [CONFIRM the public-address screenshot is in the report.]
Fix and validate: I modified the instance back to Not publicly accessible. The query then showed `PubliclyAccessible = False`. [CONFIRM the final `getent hosts` returned a private 10.0.x.x address.]
Two controls kept the database unreachable while it was public: the security group allowed 3306 only from the web security group, and the private subnets have no route to an internet gateway.

## Challenge 3.2: Application using the administrator account

Staged by setting the application's `db.ini` to the master account. The page still showed "Amazon RDS for MariaDB (connected, TLS)" and listed the notes, which is why this flaw goes unnoticed. My first attempt mistyped the password and failed with access denied, so I staged it again.
Detect: `SHOW GRANTS` for `admin@%` listed every privilege including `DELETE`, `DROP`, `CREATE USER` and `WITH GRANT OPTION`, while `appuser` has only `SELECT, INSERT` on `labapp.notes` from one host. An SQL injection flaw in an application running as the master account would give an attacker full control of the server.
Fix and validate: I restored the `appuser` settings and the page worked again. As `appuser`, `DELETE FROM notes` and `DROP TABLE notes` both failed with `ERROR 1142 ... command denied`, and the notes were still listed. The two statements were run separately because the client stops a batch at the first error.

## Reflection 1: Choosing a model

I would recommend Amazon RDS. My comparison table shows that for a team without a database administrator, RDS moves operating-system patching, engine minor upgrades, storage encryption and automated backups from the team to AWS, while the team keeps only network rules, users and data protection. On EC2 every one of those eight tasks belongs to the team, and each is a way to fall behind unnoticed, for example an unpatched engine or a backup that was never tested. The control they lose is operating-system access. They cannot log in to the host, install custom agents or plugins, or tune settings outside the parameter group, so any requirement that needs host-level hardening or extra software has to be met another way or by choosing a self-managed database.

## Reflection 2: Why it stayed unreachable

Two layers protected it. First, the security group `ccs-mecs1000-rds-sg` allowed port 3306 only from the web server's security group, so a connection from the internet was dropped even though the instance had a public address. Second, the database sat in private subnets whose route tables have no route to an internet gateway, so traffic from outside had no path in. Relying on them is poor practice because they are separate settings that people change for unrelated reasons. One careless rule such as 0.0.0.0/0 on port 3306, or a gateway route added for convenience, would expose the database with no other barrier left. The public setting should stay off, so that a single mistake is not enough to cause a breach.

## Reflection 3: A better home for the password

A better approach is to keep the password out of files and fetch it at run time. The web server gets an IAM role, and the application reads the credential from AWS Secrets Manager, which can also rotate it automatically. Better still, RDS IAM database authentication lets the role request a token that expires in 15 minutes, so no long-lived password exists at all. This protects against the failures a file invites: a leaked backup or image, a mis-served web path, a screenshot or shell history that shows the password, and a copy that stays valid for years. Access is also recorded in CloudTrail against the role, so it can be audited and revoked in one place. The trade-off is the cost of Secrets Manager and extra setup in every client.
