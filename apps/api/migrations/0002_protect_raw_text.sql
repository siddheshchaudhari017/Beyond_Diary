-- The user's original words never change once stored.
CREATE FUNCTION refuse_raw_text_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'raw_text cannot be changed'
    USING ERRCODE = 'integrity_constraint_violation';
END;
$$;

CREATE TRIGGER entries_raw_text_immutable
  BEFORE UPDATE ON entries
  FOR EACH ROW
  WHEN (OLD.raw_text IS DISTINCT FROM NEW.raw_text)
  EXECUTE FUNCTION refuse_raw_text_change();

CREATE TRIGGER preview_sessions_raw_text_immutable
  BEFORE UPDATE ON preview_sessions
  FOR EACH ROW
  WHEN (OLD.raw_text IS DISTINCT FROM NEW.raw_text)
  EXECUTE FUNCTION refuse_raw_text_change();
