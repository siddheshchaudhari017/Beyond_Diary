-- Email verification and password reset by code (D-38).
ALTER TABLE users ADD COLUMN email_verified_at timestamptz;

-- One row per user and purpose. A new code replaces the previous one.
CREATE TABLE email_codes (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  purpose text NOT NULL CHECK (purpose IN ('verify_email','reset_password')),
  -- Empty until the worker sends the code, and again after it is used.
  code_hash text,
  expires_at timestamptz,
  attempts integer NOT NULL DEFAULT 0,
  requested_at timestamptz NOT NULL DEFAULT now(),
  hour_started_at timestamptz NOT NULL DEFAULT now(),
  requests_this_hour integer NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id, purpose)
);
