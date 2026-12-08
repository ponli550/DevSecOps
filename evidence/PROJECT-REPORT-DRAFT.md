# Project: case-notes

Participant ID: mecs1000

Draft for the owner. Items marked [CONFIRM] depend on steps I could not see.

## 1. What I built

A small web application with a database on AWS. A browser talks to an EC2 web server (Apache and PHP, IMDSv2 required). The server stores and lists short notes in an Amazon RDS MariaDB database and lists report files from the Lab 4 S3 bucket through its instance role. It reuses the network, security groups, parameter group and bucket from Labs 2 to 4, so the project shows those controls working together.

| Layer | Resource | Security choice |
|---|---|---|
| Web | EC2 `ccs-mecs1000-web`, Amazon Linux 2023, t3.micro | IMDSv2 only, encrypted root volume, SSH limited to one /32 |
| Database | RDS MariaDB 11.8.9, `db.t3.micro`, 20 GB gp3 | Not publicly accessible, storage encrypted, TLS required by the parameter group |
| DB network | `ccs-mecs1000-rds-sg` | One inbound rule: 3306 from the web security group only |
| Storage | S3 `ccs-mecs1000-data-0001` | Reached through the instance role, `reports/` prefix only |
| Code | Git repository, three local commits | `.env` ignored, no secrets committed |

## 2. How it was built

1. Wrote the application skeleton: `app/index.php`, `app/db.php`, `app/reports.php`, `schema.sql` and a config example.
2. Created a new security group for the database with a single inbound rule from the web security group, and reused the Lab 3 subnet group and the TLS-only parameter group (`require_secure_transport` = 1).
3. Created the RDS instance from the command line. The admin password was typed at a hidden prompt and never printed.
4. On the web server I downloaded the RDS CA bundle and ran a setup script. It asked for the admin password once, created `appuser` with a random password and `REQUIRE SSL`, applied the schema, and wrote `/etc/case-notes.env` with owner root, group apache, mode 640. The app password was never shown on screen.
5. Deployed the three PHP files to the web root, keeping the Lab 2 page as a backup.

## 3. Security controls and how I tested them

| Control | Test | Result |
|---|---|---|
| Encrypted connection with certificate check | The page shows the session cipher | TLS_AES_256_GCM_SHA384 (P-01) |
| Database not reachable from the internet | RDS console | Publicly accessible: No. The status query after creation returned `False` for PubliclyAccessible and `True` for StorageEncrypted. The console Security section was not captured before the instance was deleted (P-02 shows the summary) |
| Least-privilege database user | `test-grants.php` run as the web user | SELECT and INSERT allowed; DELETE, UPDATE, DROP and CREATE denied (P-03) |
| Secret handling | File permissions on the server | `/etc/case-notes.env` is root:apache, mode 640; password never in chat, repo or screenshots |
| Bucket access limited | `reports.php` through the instance role | Lists the `reports/` prefix only |
| Input handling | Code review | Prepared statement for inserts, `htmlspecialchars` on output, 500 character limit |

## 4. Problems and what I changed

- RDS rejected my first admin password because it held a character RDS does not allow (`/`, `@`, `"` or a space). Nothing was created. I chose a letters-and-digits password and added a guard so the create command only runs when both entries match.
- My first least-privilege test printed DENIED for every statement after the SELECT. That was a driver error caused by an open result set, not a database decision. I fixed the script, reran it, and the result in P-03 is the valid one.
- The SSH session to the web server timed out from idling and had to be reopened.
- Pasting several lines together fed the later lines into the hidden password prompt, so the password check ran against the wrong values and the guard correctly blocked the create. I now paste the prompt lines on their own.

## 5. Cleanup

After collecting the evidence I deleted the RDS instance and stopped the web server. A CLI check afterwards showed no `ccs-mecs1000` database in the region (the only database listed belongs to another participant) and the web instance in state `stopped`. Cost Explorer for October 2026 shows $0.00 in ap-southeast-5 (P-04). I did not record the credit balance.

## 6. Evidence notes

- P-02b, the console Security section, is missing because the database was deleted before I captured it.
- P-03 is rendered from terminal text, because the output wrapped across lines in the terminal.
- P-01 shows the instance's public IP address in the address bar. It changes on every stop and start.
- The account ID is not shown in any image or in this text.
