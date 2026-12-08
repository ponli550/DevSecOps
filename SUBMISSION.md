# Submission: UTM Cloud Security & DevSecOps

Participant ID: mecs1000 · Region: Asia Pacific (Malaysia), ap-southeast-5 · Training dates: October 2026

## What was submitted

| Item | Write-up | State |
|---|---|---|
| Lab 1: Secure account foundation | `evidence/LAB1-REPORT-DRAFT.md` | Read-only audit. The labs ran in one shared training account with no root access, so the lab could not be built as written. |
| Lab 2: Secure Linux web app on EC2 | `evidence/LAB2-REPORT-DRAFT.md` | Built and tested. Some screenshots were not captured and are listed at the end of the report. |
| Lab 3: Secure database | `evidence/LAB3-REPORT-DRAFT.md` | Built and tested. One screenshot was not captured. |
| Lab 4: Protect data in S3 | `evidence/LAB4-REPORT-DRAFT.md` | Parts A to D built and tested. The Part E challenges (4.1 to 4.3) were not run. |
| Project: case-notes | `evidence/PROJECT-REPORT-DRAFT.md`, `app/`, `schema.sql`, `scripts/` | Built and tested, then torn down. |

The reports for upload were built as DOCX files from these drafts. The DOCX and PDF files and the screenshots are gitignored and are not in this repo.

## Project in one paragraph

case-notes is a PHP page on EC2 that stores notes in a private RDS MariaDB database and lists files from one S3 prefix. The database accepts TLS connections only. The app's database user can only SELECT and INSERT on the notes table, and the instance role can only read the `reports/` prefix. `scripts/test-grants.php` shows that DELETE, UPDATE, DROP and CREATE are refused for the app user.

## Demo

There is no live demo. The database was deleted and the web server stopped after testing, so the app cannot be reached. The project report holds the evidence of it working.

## Checks

`bash scripts/check.sh` lints the PHP when PHP is installed, searches the tracked files for access keys, private keys and account ARNs, and confirms that secret files are ignored and untracked. It does not test the AWS setup.
