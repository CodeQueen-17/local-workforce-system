# Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    ROLES ||--o{ USER_ROLES : assigned_to
    USERS ||--o{ USER_ROLES : has
    USERS ||--o| WORKER_PROFILES : owns
    USERS ||--o{ BUSINESS_PROFILES : manages
    LOCATIONS ||--o{ WORKER_PROFILES : located_at
    LOCATIONS ||--o{ BUSINESS_PROFILES : located_at
    LOCATIONS ||--o{ WORKFORCE_REQUIREMENTS : hosted_at
    WORKER_PROFILES ||--o{ WORKER_SKILLS : has
    SKILLS ||--o{ WORKER_SKILLS : describes
    WORKER_PROFILES ||--o{ WORK_EXPERIENCE : records
    BUSINESS_CATEGORIES ||--o{ BUSINESS_PROFILES : classifies
    BUSINESS_PROFILES ||--o{ WORKFORCE_REQUIREMENTS : posts
    JOB_CATEGORIES ||--o{ WORKFORCE_REQUIREMENTS : classifies
    WORKFORCE_REQUIREMENTS ||--o{ REQUIREMENT_SKILLS : needs
    SKILLS ||--o{ REQUIREMENT_SKILLS : identifies
    WORKER_PROFILES ||--o| WORKER_PREFERENCES : sets
    WORKER_PROFILES ||--o{ WORKER_PREFERRED_CATEGORIES : chooses
    JOB_CATEGORIES ||--o{ WORKER_PREFERRED_CATEGORIES : preferred_by
    WORKER_PROFILES ||--o{ WORKER_PREFERRED_EMPLOYMENT_TYPES : chooses
    WORKER_PROFILES ||--o{ WORKER_PREFERRED_LOCATIONS : chooses
    LOCATIONS ||--o{ WORKER_PREFERRED_LOCATIONS : preferred_by
    WORKER_PROFILES ||--o{ WORKER_AVAILABILITY : updates
    WORKFORCE_REQUIREMENTS ||--o{ JOB_APPLICATIONS : receives
    WORKER_PROFILES ||--o{ JOB_APPLICATIONS : submits
    WORKFORCE_REQUIREMENTS ||--o{ WORK_REQUESTS : relates_to
    USERS ||--o{ WORK_REQUESTS : sends
    WORKER_PROFILES ||--o{ WORK_REQUESTS : receives
    JOB_APPLICATIONS ||--o{ APPLICATION_STATUS_HISTORY : tracks
    USERS ||--o{ APPLICATION_STATUS_HISTORY : changes
    WORK_REQUESTS ||--o{ REQUEST_STATUS_HISTORY : tracks
    USERS ||--o{ REQUEST_STATUS_HISTORY : changes
    USERS ||--o{ NOTIFICATIONS : receives
```

## Notes
- `USER_ROLES` supports a user having multiple roles.
- One employer account may own multiple business profiles.
- Worker skills and requirement skills are many-to-many relationships resolved by junction tables.
- `LOCATIONS.geo_point` stores a geographic point for nearby search. It is not intended for continuous worker tracking.
- See `database/schema.sql` for exact columns, constraints and indexes.
