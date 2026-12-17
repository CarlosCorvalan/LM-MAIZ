-- Fotos de validación (LM campo): fotos del surco de evaluación de cada proyecto.
-- Una fila = una visita; cada tipo de foto en su columna (URL del bucket lm-fotos).
CREATE TABLE IF NOT EXISTS public.lm_fotos_validacion (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  proyecto_id uuid NOT NULL REFERENCES public.lm_proyectos(id) ON DELETE CASCADE,
  fecha date NOT NULL DEFAULT CURRENT_DATE,
  matid text,
  foto_panoja_polen text,
  foto_polen text,
  foto_estigmas text,
  foto_planta text,
  foto_raices_1 text,
  foto_raices_2 text,
  comentario text,
  operario_id uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS lm_fotos_validacion_proyecto_idx ON public.lm_fotos_validacion (proyecto_id);

-- Mismo criterio que los datos de campo: leen los logueados, escriben operarios activos.
ALTER TABLE public.lm_fotos_validacion ENABLE ROW LEVEL SECURITY;
CREATE POLICY sec_select ON public.lm_fotos_validacion FOR SELECT TO authenticated USING (true);
CREATE POLICY sec_insert ON public.lm_fotos_validacion FOR INSERT TO authenticated WITH CHECK ((select private.lm_es_operario()));
CREATE POLICY sec_update ON public.lm_fotos_validacion FOR UPDATE TO authenticated USING ((select private.lm_es_operario())) WITH CHECK ((select private.lm_es_operario()));
CREATE POLICY sec_delete ON public.lm_fotos_validacion FOR DELETE TO authenticated USING ((select private.lm_es_operario()));
REVOKE ALL ON public.lm_fotos_validacion FROM anon;
