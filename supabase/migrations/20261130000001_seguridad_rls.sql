-- Revisión de seguridad 2026-11-30
-- Objetivo:
--  * Solo operarios activos (lm_operarios.activo) pueden escribir datos de ensayos.
--  * Solo admin/supervisor pueden tocar maestros (operarios, campañas, familias, mapas, config)
--    y crear/borrar proyectos.
--  * Cualquier otro usuario autenticado (invitado, lectores) queda en solo lectura.
--  * lm_operarios deja de ser legible sin login (exponía emails y roles).
--  * La cuenta compartida de invitado no puede escribir en las tablas de otras apps
--    (InstaTRI, chemicals/movements/weeds, storage).
--  * Vistas pasan a security_invoker para respetar RLS.
-- Rollback: 20261130000000_rollback_politicas_previas.sql

-- ---------- Funciones auxiliares ----------
CREATE OR REPLACE FUNCTION public.lm_es_operario()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.lm_operarios o WHERE o.id = auth.uid() AND o.activo);
$$;

CREATE OR REPLACE FUNCTION public.lm_es_admin()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.lm_operarios o
                 WHERE o.id = auth.uid() AND o.activo AND o.rol IN ('admin','supervisor'));
$$;

CREATE OR REPLACE FUNCTION public.lm_es_invitado()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM auth.users u
                 WHERE u.id = auth.uid() AND lower(u.email) = 'invitado@lmmaiz.com');
$$;

REVOKE ALL ON FUNCTION public.lm_es_operario(), public.lm_es_admin(), public.lm_es_invitado() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.lm_es_operario(), public.lm_es_admin(), public.lm_es_invitado() TO authenticated;

ALTER FUNCTION public.lm_set_updated_at() SET search_path = '';

-- ---------- Borrar políticas viejas de todas las tablas lm_* ----------
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT policyname, tablename FROM pg_policies
           WHERE schemaname = 'public' AND tablename LIKE 'lm\_%'
  LOOP
    EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, r.tablename);
  END LOOP;
END $$;

-- ---------- Tablas de datos de campo/planta: lectura autenticados, escritura operarios ----------
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'lm_aplicaciones_libres','lm_aplicaciones_protocolo','lm_campos','lm_control_humedad',
    'lm_cosecha','lm_descartes_familia','lm_floracion','lm_imagenes_etapas','lm_inventario_kg',
    'lm_lecturas_protocolo','lm_lluvias_riego','lm_observaciones_campo','lm_peso_seco',
    'lm_planta_proceso','lm_recuento_espigas','lm_recuentos_especiales','lm_recuentos_fenologia',
    'lm_resultados_calidad','lm_seguimiento_secado','lm_siembra','lm_trackeo',
    'lm_transferencia_semillas','lm_validacion_fenotipica']
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('CREATE POLICY sec_select ON public.%I FOR SELECT TO authenticated USING (true)', t);
    EXECUTE format('CREATE POLICY sec_insert ON public.%I FOR INSERT TO authenticated WITH CHECK ((select public.lm_es_operario()))', t);
    EXECUTE format('CREATE POLICY sec_update ON public.%I FOR UPDATE TO authenticated USING ((select public.lm_es_operario())) WITH CHECK ((select public.lm_es_operario()))', t);
    EXECUTE format('CREATE POLICY sec_delete ON public.%I FOR DELETE TO authenticated USING ((select public.lm_es_operario()))', t);
  END LOOP;
END $$;

-- ---------- Maestros: lectura autenticados, escritura solo admin/supervisor ----------
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'lm_campanas','lm_config_esquema','lm_mapa_parcelas','lm_perimetro_campana',
    'lm_familias_planificadas','lm_protocolo_herbicida']
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('CREATE POLICY sec_select ON public.%I FOR SELECT TO authenticated USING (true)', t);
    EXECUTE format('CREATE POLICY sec_insert ON public.%I FOR INSERT TO authenticated WITH CHECK ((select public.lm_es_admin()))', t);
    EXECUTE format('CREATE POLICY sec_update ON public.%I FOR UPDATE TO authenticated USING ((select public.lm_es_admin())) WITH CHECK ((select public.lm_es_admin()))', t);
    EXECUTE format('CREATE POLICY sec_delete ON public.%I FOR DELETE TO authenticated USING ((select public.lm_es_admin()))', t);
  END LOOP;
END $$;

-- ---------- Proyectos: operarios actualizan estado; alta/baja solo admin ----------
CREATE POLICY sec_select ON public.lm_proyectos FOR SELECT TO authenticated USING (true);
CREATE POLICY sec_insert ON public.lm_proyectos FOR INSERT TO authenticated WITH CHECK ((select public.lm_es_admin()));
CREATE POLICY sec_update ON public.lm_proyectos FOR UPDATE TO authenticated
  USING ((select public.lm_es_operario())) WITH CHECK ((select public.lm_es_operario()));
CREATE POLICY sec_delete ON public.lm_proyectos FOR DELETE TO authenticated USING ((select public.lm_es_admin()));

-- ---------- Operarios: nada sin login; cada uno ve su fila, operarios ven a todos; solo admin escribe ----------
CREATE POLICY sec_select ON public.lm_operarios FOR SELECT TO authenticated
  USING (id = (select auth.uid()) OR (select public.lm_es_operario()));
CREATE POLICY sec_insert ON public.lm_operarios FOR INSERT TO authenticated WITH CHECK ((select public.lm_es_admin()));
CREATE POLICY sec_update ON public.lm_operarios FOR UPDATE TO authenticated
  USING ((select public.lm_es_admin())) WITH CHECK ((select public.lm_es_admin()));
CREATE POLICY sec_delete ON public.lm_operarios FOR DELETE TO authenticated USING ((select public.lm_es_admin()));

-- ---------- Registro de visitas a la ficha ----------
-- Un usuario normal solo puede registrar su propio mail; el invitado queda marcado como invitado.
CREATE POLICY sec_insert ON public.lm_visitas_ficha FOR INSERT TO authenticated
  WITH CHECK (
    ((select public.lm_es_invitado()) AND invitado IS TRUE)
    OR (NOT (select public.lm_es_invitado()) AND coalesce(invitado, false) IS FALSE
        AND lower(email) = lower((select auth.email())))
  );
CREATE POLICY sec_select ON public.lm_visitas_ficha FOR SELECT TO authenticated USING ((select public.lm_es_admin()));

-- ---------- Invitado: sin escritura en tablas de otras apps del mismo proyecto ----------
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'chemicals','movements','push_subscriptions','weeds',
    'tri_campo_estacion_manual','tri_campos','tri_clima_diario','tri_estaciones','tri_etapas',
    'tri_evidencias','tri_lotes','tri_proyectos','tri_vecinos']
  LOOP
    EXECUTE format('CREATE POLICY sec_sin_invitado ON public.%I AS RESTRICTIVE FOR ALL TO authenticated USING (NOT (select public.lm_es_invitado())) WITH CHECK (NOT (select public.lm_es_invitado()))', t);
  END LOOP;
END $$;

-- ---------- Storage ----------
DROP POLICY IF EXISTS lm_fotos_escritura ON storage.objects;
DROP POLICY IF EXISTS lm_fotos_lectura ON storage.objects;
CREATE POLICY sec_lm_fotos_lectura ON storage.objects FOR SELECT TO authenticated USING (bucket_id = 'lm-fotos');
CREATE POLICY sec_lm_fotos_insert ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'lm-fotos' AND (select public.lm_es_operario()));
CREATE POLICY sec_storage_sin_invitado_ins ON storage.objects AS RESTRICTIVE FOR INSERT TO authenticated
  WITH CHECK (NOT (select public.lm_es_invitado()));
CREATE POLICY sec_storage_sin_invitado_upd ON storage.objects AS RESTRICTIVE FOR UPDATE TO authenticated
  USING (NOT (select public.lm_es_invitado()));
CREATE POLICY sec_storage_sin_invitado_del ON storage.objects AS RESTRICTIVE FOR DELETE TO authenticated
  USING (NOT (select public.lm_es_invitado()));

-- Solo imágenes, máx. 20 MB
UPDATE storage.buckets
   SET file_size_limit = 20971520, allowed_mime_types = ARRAY['image/*']
 WHERE id IN ('lm-fotos','tri-fotos');

-- ---------- Vistas: respetar RLS del usuario que consulta ----------
ALTER VIEW public.tri_gdu_acumulado SET (security_invoker = on);
ALTER VIEW public.tri_split_real SET (security_invoker = on);
ALTER VIEW public.v_emergencia SET (security_invoker = on);
ALTER VIEW public.tri_campo_estacion SET (security_invoker = on);
ALTER VIEW public.tri_clima_hist SET (security_invoker = on);
ALTER VIEW public.tri_proyeccion SET (security_invoker = on);
