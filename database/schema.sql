-- Local Workforce Requirements and Availability System
-- PostgreSQL database schema | Initial academic project version
-- Requires PostgreSQL 14+ and PostGIS for geographic search.

BEGIN;

CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. Roles and accounts. A user may have more than one role.
CREATE TABLE roles (
    role_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE users (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    password_hash TEXT NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (account_status IN ('active', 'inactive', 'suspended', 'pending_verification')),
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_email_unique UNIQUE (email),
    CONSTRAINT users_phone_unique UNIQUE (phone)
);

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    role_id BIGINT NOT NULL REFERENCES roles(role_id) ON DELETE RESTRICT,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id)
);

-- 2. Reusable locations. Store an approximate worker location or preferred area;
-- do not use this table for continuous/live worker tracking.
CREATE TABLE locations (
    location_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address_line TEXT,
    area VARCHAR(120),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL DEFAULT 'Tamil Nadu',
    postal_code VARCHAR(12),
    country VARCHAR(80) NOT NULL DEFAULT 'India',
    geo_point GEOGRAPHY(POINT, 4326),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_locations_geo_point ON locations USING GIST (geo_point);
CREATE INDEX idx_locations_city_area ON locations (city, area);

-- 3. Worker information and skills.
CREATE TABLE worker_profiles (
    worker_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    location_id BIGINT REFERENCES locations(location_id) ON DELETE SET NULL,
    date_of_birth DATE,
    qualification VARCHAR(150),
    total_experience_years NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (total_experience_years >= 0),
    bio TEXT,
    profile_photo_url TEXT,
    is_profile_public BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE skills (
    skill_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE worker_skills (
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    skill_id BIGINT NOT NULL REFERENCES skills(skill_id) ON DELETE RESTRICT,
    proficiency_level VARCHAR(20) CHECK (proficiency_level IN ('beginner', 'intermediate', 'advanced', 'expert')),
    years_experience NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (years_experience >= 0),
    PRIMARY KEY (worker_id, skill_id)
);
CREATE INDEX idx_worker_skills_skill_worker ON worker_skills (skill_id, worker_id);

CREATE TABLE work_experience (
    experience_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    organization_name VARCHAR(160),
    job_title VARCHAR(120) NOT NULL,
    start_date DATE,
    end_date DATE,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    description TEXT,
    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CHECK (NOT is_current OR end_date IS NULL)
);
CREATE INDEX idx_work_experience_worker ON work_experience(worker_id);

-- 4. Business and job categories are separate because a business type and a job role differ.
CREATE TABLE business_categories (
    business_category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE job_categories (
    job_category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE business_profiles (
    business_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    business_category_id BIGINT REFERENCES business_categories(business_category_id) ON DELETE SET NULL,
    location_id BIGINT REFERENCES locations(location_id) ON DELETE SET NULL,
    business_name VARCHAR(180) NOT NULL,
    description TEXT,
    contact_number VARCHAR(20),
    verification_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (verification_status IN ('pending', 'verified', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_business_owner ON business_profiles(owner_user_id);
CREATE INDEX idx_business_category ON business_profiles(business_category_id);

-- 5. Workforce requirements posted by businesses.
CREATE TABLE workforce_requirements (
    requirement_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    business_id BIGINT NOT NULL REFERENCES business_profiles(business_id) ON DELETE RESTRICT,
    job_category_id BIGINT REFERENCES job_categories(job_category_id) ON DELETE SET NULL,
    work_location_id BIGINT REFERENCES locations(location_id) ON DELETE SET NULL,
    job_title VARCHAR(160) NOT NULL,
    job_description TEXT,
    workers_needed INTEGER NOT NULL CHECK (workers_needed > 0),
    employment_type VARCHAR(20) NOT NULL
        CHECK (employment_type IN ('full_time', 'part_time', 'temporary', 'daily_wage')),
    salary_amount NUMERIC(12,2) CHECK (salary_amount IS NULL OR salary_amount >= 0),
    salary_type VARCHAR(20) CHECK (salary_type IN ('hourly', 'daily', 'weekly', 'monthly', 'fixed')),
    working_hours_per_day NUMERIC(4,2) CHECK (working_hours_per_day IS NULL OR working_hours_per_day BETWEEN 0 AND 24),
    required_experience_years NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (required_experience_years >= 0),
    joining_date DATE,
    application_deadline DATE,
    requirement_status VARCHAR(20) NOT NULL DEFAULT 'draft'
        CHECK (requirement_status IN ('draft', 'published', 'paused', 'filled', 'closed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (application_deadline IS NULL OR joining_date IS NULL OR application_deadline <= joining_date)
);
CREATE INDEX idx_requirements_status_created ON workforce_requirements(requirement_status, created_at DESC);
CREATE INDEX idx_requirements_category ON workforce_requirements(job_category_id);
CREATE INDEX idx_requirements_business ON workforce_requirements(business_id);
CREATE INDEX idx_requirements_location ON workforce_requirements(work_location_id);

CREATE TABLE requirement_skills (
    requirement_id BIGINT NOT NULL REFERENCES workforce_requirements(requirement_id) ON DELETE CASCADE,
    skill_id BIGINT NOT NULL REFERENCES skills(skill_id) ON DELETE RESTRICT,
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (requirement_id, skill_id)
);
CREATE INDEX idx_requirement_skills_skill ON requirement_skills(skill_id, requirement_id);

-- 6. Worker preferences and availability.
CREATE TABLE worker_preferences (
    worker_id BIGINT PRIMARY KEY REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    expected_salary NUMERIC(12,2) CHECK (expected_salary IS NULL OR expected_salary >= 0),
    preferred_salary_type VARCHAR(20) CHECK (preferred_salary_type IN ('hourly', 'daily', 'weekly', 'monthly', 'fixed')),
    willing_to_relocate BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE worker_preferred_categories (
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    job_category_id BIGINT NOT NULL REFERENCES job_categories(job_category_id) ON DELETE RESTRICT,
    PRIMARY KEY (worker_id, job_category_id)
);

CREATE TABLE worker_preferred_employment_types (
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    employment_type VARCHAR(20) NOT NULL
        CHECK (employment_type IN ('full_time', 'part_time', 'temporary', 'daily_wage')),
    PRIMARY KEY (worker_id, employment_type)
);

CREATE TABLE worker_preferred_locations (
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    location_id BIGINT NOT NULL REFERENCES locations(location_id) ON DELETE CASCADE,
    search_radius_km NUMERIC(6,2) NOT NULL DEFAULT 10 CHECK (search_radius_km > 0),
    PRIMARY KEY (worker_id, location_id)
);
CREATE INDEX idx_worker_preferred_locations_location ON worker_preferred_locations(location_id);

CREATE TABLE worker_availability (
    availability_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE CASCADE,
    available_date DATE NOT NULL,
    start_time TIME,
    end_time TIME,
    availability_status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (availability_status IN ('available', 'unavailable')),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK ((start_time IS NULL AND end_time IS NULL) OR (start_time IS NOT NULL AND end_time IS NOT NULL AND end_time > start_time)),
    UNIQUE (worker_id, available_date, start_time, end_time)
);
CREATE INDEX idx_worker_availability_date_status ON worker_availability(available_date, availability_status);
CREATE INDEX idx_worker_availability_worker_date ON worker_availability(worker_id, available_date);

-- 7. Applications and direct work invitations.
CREATE TABLE job_applications (
    application_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    requirement_id BIGINT NOT NULL REFERENCES workforce_requirements(requirement_id) ON DELETE RESTRICT,
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE RESTRICT,
    cover_message TEXT,
    application_status VARCHAR(20) NOT NULL DEFAULT 'submitted'
        CHECK (application_status IN ('submitted', 'under_review', 'shortlisted', 'accepted', 'rejected', 'withdrawn', 'completed')),
    applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (requirement_id, worker_id)
);
CREATE INDEX idx_applications_requirement_status ON job_applications(requirement_id, application_status);
CREATE INDEX idx_applications_worker_status ON job_applications(worker_id, application_status);

CREATE TABLE work_requests (
    request_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    requirement_id BIGINT NOT NULL REFERENCES workforce_requirements(requirement_id) ON DELETE RESTRICT,
    employer_user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    worker_id BIGINT NOT NULL REFERENCES worker_profiles(worker_id) ON DELETE RESTRICT,
    request_message TEXT,
    request_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (request_status IN ('pending', 'accepted', 'rejected', 'completed', 'cancelled')),
    sent_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responded_at TIMESTAMPTZ,
    CHECK (responded_at IS NULL OR responded_at >= sent_at)
);
CREATE INDEX idx_work_requests_worker_status ON work_requests(worker_id, request_status);
CREATE INDEX idx_work_requests_requirement_status ON work_requests(requirement_id, request_status);
CREATE UNIQUE INDEX uq_pending_work_request
    ON work_requests(requirement_id, worker_id)
    WHERE request_status = 'pending';

-- 8. Status histories. The FastAPI service should insert history rows in the
-- same database transaction whenever an application/request status changes.
CREATE TABLE application_status_history (
    history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    application_id BIGINT NOT NULL REFERENCES job_applications(application_id) ON DELETE CASCADE,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_by BIGINT REFERENCES users(user_id) ON DELETE SET NULL,
    remarks TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_application_history_application_time ON application_status_history(application_id, changed_at);

CREATE TABLE request_status_history (
    history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    request_id BIGINT NOT NULL REFERENCES work_requests(request_id) ON DELETE CASCADE,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_by BIGINT REFERENCES users(user_id) ON DELETE SET NULL,
    remarks TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_request_history_request_time ON request_status_history(request_id, changed_at);

-- 9. Notifications for application and request updates.
CREATE TABLE notifications (
    notification_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    title VARCHAR(160) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(40),
    related_record_type VARCHAR(30),
    related_record_id BIGINT,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMPTZ
);
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, created_at DESC) WHERE is_read = FALSE;

-- Starter role records. Add business/job categories and skills through admin screens or seed data.
INSERT INTO roles (role_name, description) VALUES
    ('worker', 'Individual looking for local work'),
    ('employer', 'Business owner or representative posting workforce requirements'),
    ('admin', 'Platform administrator')
ON CONFLICT (role_name) DO NOTHING;

COMMIT;

-- Implementation notes:
-- 1. Hash passwords in FastAPI (Argon2id); never store plain-text passwords.
-- 2. Check role ownership in the API before editing businesses, requirements, or applications.
-- 3. Enforce valid status transitions in the backend and write status history transactionally.
-- 4. Prevent overbooking by checking/locking a requirement in a transaction before accepting workers.
-- 5. Ask permission before browser GPS access; allow manual location entry as an alternative.
-- 6. Begin with rule-based matching. Store any future AI score/explanation in a separately designed feature.
