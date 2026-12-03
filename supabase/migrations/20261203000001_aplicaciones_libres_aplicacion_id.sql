-- Agrupa los productos de una misma aplicación (mezcla de tanque). Aplicada el 03/12/2026.
ALTER TABLE public.lm_aplicaciones_libres ADD COLUMN IF NOT EXISTS aplicacion_id uuid;
CREATE INDEX IF NOT EXISTS lm_aplicaciones_libres_aplicacion_id_idx ON public.lm_aplicaciones_libres (aplicacion_id);
