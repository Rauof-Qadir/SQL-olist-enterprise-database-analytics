
-- Inspect all user-created views in public schema

SELECT
    table_schema,
    table_name AS view_name
FROM information_schema.views
WHERE table_schema = 'public'
ORDER BY table_name;
