-- EJECUTAR DESPUÉS de publicar (merge a main) el login por mail en LM-MAIZ.
-- Desde ahí, la lista de operarios (con emails) deja de ser visible sin sesión.
DROP POLICY IF EXISTS temp_login_lista ON public.lm_operarios;
