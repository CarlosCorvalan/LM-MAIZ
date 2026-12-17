-- Fotos de validación: una sola foto de raíces de anclaje y una categoría "Otras".
ALTER TABLE public.lm_fotos_validacion RENAME COLUMN foto_raices_1 TO foto_raices;
ALTER TABLE public.lm_fotos_validacion RENAME COLUMN foto_raices_2 TO foto_otras;
