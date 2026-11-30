-- Saca las funciones auxiliares de RLS de la API pública (/rest/v1/rpc).
-- Las políticas las siguen usando (referencian la función, no el nombre).
CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM public, anon;
GRANT USAGE ON SCHEMA private TO authenticated;
ALTER FUNCTION public.lm_es_operario() SET SCHEMA private;
ALTER FUNCTION public.lm_es_admin() SET SCHEMA private;
ALTER FUNCTION public.lm_es_invitado() SET SCHEMA private;
