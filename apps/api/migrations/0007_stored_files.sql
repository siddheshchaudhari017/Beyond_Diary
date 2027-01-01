-- Photos, recordings and finished books, for a server without R2 (D-58).
-- Keys start with users/<id>/, so an account's files can be removed together.
CREATE TABLE stored_files (
  object_key text COLLATE "C" PRIMARY KEY,
  content_type text NOT NULL,
  body bytea NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- These files are compressed already. Trying again would only cost time.
ALTER TABLE stored_files ALTER COLUMN body SET STORAGE EXTERNAL;
