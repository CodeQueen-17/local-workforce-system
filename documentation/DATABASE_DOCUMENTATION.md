# Database Documentation

## 1. Project overview

The Local Workforce Requirements and Availability System is a web platform that connects local businesses that need workers with people looking for nearby work. Employers can publish workforce requirements; workers can describe their skills, availability and preferences, search for work, apply, and respond to direct work requests.

## 2. Technology

- Database: PostgreSQL 14+
- Geographic data: PostGIS extension
- Backend planned: Python FastAPI
- Frontend planned: React.js
- API style: REST

## 3. Database design

The schema is relational and uses primary keys, foreign keys, unique constraints, check constraints and indexes. Most primary keys use `BIGINT GENERATED ALWAYS AS IDENTITY`. Date/time audit fields use `TIMESTAMPTZ`.

### Account and access

| Table | Purpose |
|---|---|
| `roles` | Defines worker, employer and admin roles. |
| `users` | Stores account identity and password hash. Never store a plain-text password. |
| `user_roles` | Connects users to one or more roles. |

### Worker information

| Table | Purpose |
|---|---|
| `worker_profiles` | Worker details, qualification, experience and profile visibility. |
| `skills` | Reusable skill list. |
| `worker_skills` | Skills associated with workers, including proficiency and experience. |
| `work_experience` | Previous or current work history. |
| `worker_preferences` | Expected pay and relocation preference. |
| `worker_preferred_categories` | Job categories a worker prefers. |
| `worker_preferred_employment_types` | Preferred full-time, part-time, temporary or daily-wage work. |
| `worker_preferred_locations` | Areas and search radius preferred by a worker. |
| `worker_availability` | Dates and time windows when a worker is available or unavailable. |

### Business and job requirements

| Table | Purpose |
|---|---|
| `locations` | Address, area, city, postal code and optional PostGIS point. |
| `business_categories` | Expandable categories for local businesses. |
| `business_profiles` | Business details and owner account. One owner can manage multiple businesses. |
| `job_categories` | Categories of job roles. |
| `workforce_requirements` | Job title, description, vacancies, pay, hours, location and status. |
| `requirement_skills` | Skills required for each workforce requirement and whether each is mandatory. |

### Applications, requests and notifications

| Table | Purpose |
|---|---|
| `job_applications` | Worker applications to posted requirements. |
| `work_requests` | Direct invitations sent by employers to workers. |
| `application_status_history` | Audit trail for application status changes. |
| `request_status_history` | Audit trail for work-request status changes. |
| `notifications` | In-app notifications for users. |

## 4. Main relationships

- A user can have multiple roles through `user_roles`.
- A user can have one worker profile; an employer can own multiple businesses.
- A business can publish multiple workforce requirements.
- Workers and skills have a many-to-many relationship through `worker_skills`.
- Requirements and skills have a many-to-many relationship through `requirement_skills`.
- Workers can submit applications to requirements and receive direct work requests.
- Status-history tables preserve changes for applications and requests.

The visual relationship model is in `diagram/ERD.md`.

## 5. Important validation rules

The SQL schema includes checks for valid account and workflow statuses, positive worker counts, non-negative pay and experience, valid work-hour ranges, and valid availability time intervals. Unique constraints prevent duplicate email addresses and duplicate applications by the same worker to the same requirement.

The FastAPI service must additionally:
- Verify the signed-in user's role and ownership before allowing changes.
- Hash passwords (for example, using Argon2id) before saving them.
- Enforce valid status transitions and write status history in the same transaction.
- Prevent accepting more workers than the number of vacancies, using a transaction/locking strategy.
- Ask permission before browser geolocation and provide manual location entry as an alternative.
- Validate that a work request's employer owns the business associated with the requirement.

## 6. Location and matching

`locations.geo_point` uses PostGIS `GEOGRAPHY(POINT, 4326)` and a GiST index to support distance-based searches. The platform should also support manual city/area search. Do not collect continuous worker location history for this project unless a later requirement, privacy review and explicit consent justify it.

Start matching with transparent rule-based criteria: required skills, availability, distance, employment type, experience and preferred job category. AI-based recommendations can be added as a later enhancement; they should not override mandatory eligibility conditions.

## 7. Create the database

1. Install PostgreSQL 14 or later and ensure PostGIS is installed for that PostgreSQL version.
2. Create a database, for example `local_workforce_db`.
3. Open the database in pgAdmin Query Tool.
4. Run the complete `database/schema.sql` script.
5. Refresh the `public` schema and check that the tables have been created.

Command-line alternative:

```bash
psql -U postgres -d local_workforce_db -f database/schema.sql
```

The SQL script creates the PostGIS extension, tables, constraints, indexes and initial roles. The PostgreSQL server account must have permission to create the extension. If PostGIS is unavailable, install the matching PostGIS package/extension before running the script.

## 8. Scope and future work

This deliverable is the database foundation. It does not yet include the React interface, FastAPI endpoints, live notifications, AI matching implementation, chat, ratings, attendance or mobile application. Those can be developed in later project stages.
