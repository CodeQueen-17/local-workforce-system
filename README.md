# Local Workforce Requirements and Availability System

A web platform that connects local businesses needing workers with people seeking nearby work. This repository contains the initial database design deliverable for the final-year project.

## Technology stack

- Frontend: React.js
- Backend: Python FastAPI
- Database: PostgreSQL + PostGIS
- API: REST
- Version control: Git and GitHub

## Repository structure

```text
local-workforce-system/
├── diagram/
│   └── ERD.md
├── documentation/
│   └── DATABASE_DOCUMENTATION.md
├── database/
│   └── schema.sql
└── README.md
```

## Included deliverables

1. **ER diagram:** `diagram/ERD.md` (Mermaid ER diagram; GitHub can render Mermaid in Markdown).
2. **Database documentation:** `documentation/DATABASE_DOCUMENTATION.md` (table purposes, relationships, rules, setup and design notes).
3. **SQL:** `database/schema.sql` (PostgreSQL DDL, constraints, indexes and initial roles).
4. **README:** this file (project introduction and repository instructions).

## Database setup

Requirements: PostgreSQL 14 or later and the PostGIS extension installed on the server.

1. Create a database named `local_workforce_db`.
2. Open the database in pgAdmin Query Tool.
3. Run `database/schema.sql`.
4. Refresh **Schemas → public → Tables** to view the tables.

Or run:

```bash
psql -U postgres -d local_workforce_db -f database/schema.sql
```

If the `postgis` extension is unavailable, install the PostGIS package matching your PostgreSQL version before executing the SQL file.

## Main modules represented

- User accounts and role-based access (worker, employer, admin)
- Worker profiles, skills and experience
- Business profiles and business categories
- Workforce requirements and required skills
- Worker preferences and availability
- Manual and geographic location search support
- Job applications and direct work requests
- Status history and notifications

## GitHub upload

After extracting the project folder, open a terminal inside it and run:

```bash
git init
git add .
git commit -m "Add workforce system database design"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```

Replace the URL with your own GitHub repository URL. Do not commit `.env` files, passwords, API keys or real personal data.

## Development status

This repository is the initial database-design deliverable. The React frontend and FastAPI backend are separate future development tasks.
