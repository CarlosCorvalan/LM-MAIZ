-- El surco de evaluación no tiene MATID: las fotos de validación van solo por proyecto.
ALTER TABLE public.lm_fotos_validacion DROP COLUMN IF EXISTS matid;
