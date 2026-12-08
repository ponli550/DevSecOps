# DevSecOps training project: case-notes

UTM Cloud Security & DevSecOps, hands-on AWS (region ap-southeast-5). A small web app with a database that reuses the labs' building blocks.

```
browser -> EC2 web (Apache + PHP, IMDSv2) -> RDS MariaDB (private, encrypted, TLS required)
                         |
                         +-> S3 bucket, reports/ prefix only, via the instance role
```

## Layout
- `app/` PHP pages: add and list notes, list S3 reports
- `schema.sql` database, table and least-privilege grants
- `.env.example` shape of the server-side config; the real file lives at `/etc/case-notes.env`
- `evidence/` lab write-ups; screenshots and PDFs are gitignored

## Security rules
- No passwords, keys or account IDs in the repo, chat or screenshots.
- The DB user can only SELECT and INSERT on `notes`, and must use TLS.
- The server is stopped and the database deleted at the end of each session.
