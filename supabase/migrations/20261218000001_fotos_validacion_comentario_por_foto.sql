-- Fotos de validación: un comentario por cada foto (el comentario general queda para registros viejos).
ALTER TABLE public.lm_fotos_validacion
  ADD COLUMN IF NOT EXISTS com_panoja_polen text,
  ADD COLUMN IF NOT EXISTS com_polen text,
  ADD COLUMN IF NOT EXISTS com_estigmas text,
  ADD COLUMN IF NOT EXISTS com_planta text,
  ADD COLUMN IF NOT EXISTS com_raices text,
  ADD COLUMN IF NOT EXISTS com_otras text;
