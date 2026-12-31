-- The short line under the name on Profile (OD-18).
ALTER TABLE users ADD COLUMN tagline text CHECK (char_length(tagline) <= 80);

-- The owner made the white and blue board the main design (D-43).
ALTER TABLE preferences ALTER COLUMN theme SET DEFAULT 'light';
