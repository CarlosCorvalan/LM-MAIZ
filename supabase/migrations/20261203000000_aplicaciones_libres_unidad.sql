-- Unidad de la dosis en Protección de Cultivos (cc/ha, L/ha, g/ha, kg/ha). Aplicada el 03/12/2026.
ALTER TABLE public.lm_aplicaciones_libres ADD COLUMN IF NOT EXISTS unidad text;
COMMENT ON COLUMN public.lm_aplicaciones_libres.unidad IS 'Unidad de la dosis: cc/ha, L/ha, g/ha, kg/ha';
