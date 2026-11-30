-- ROLLBACK de 20261130000001_seguridad_rls.sql
-- Políticas tal como estaban el 2026-11-30 antes de la revisión de seguridad.
-- Uso (solo si hace falta revertir): primero borrar las políticas nuevas
-- (las que empiezan con "sec_") y luego ejecutar este archivo.
-- No se ejecuta automáticamente.

-- Restaurar opciones de vistas
ALTER VIEW public.tri_gdu_acumulado RESET (security_invoker);
ALTER VIEW public.tri_split_real RESET (security_invoker);
ALTER VIEW public.v_emergencia RESET (security_invoker);
ALTER VIEW public.tri_campo_estacion RESET (security_invoker);
ALTER VIEW public.tri_clima_hist RESET (security_invoker);
ALTER VIEW public.tri_proyeccion RESET (security_invoker);

CREATE POLICY app_select ON public.lm_aplicaciones_libres AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_aplicaciones_libres AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_aplicaciones_protocolo AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_aplicaciones_protocolo AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY escritura_autenticada ON public.lm_campanas AS PERMISSIVE FOR ALL TO public USING ((auth.uid() IS NOT NULL)) WITH CHECK ((auth.uid() IS NOT NULL));
CREATE POLICY lectura_general_campanas ON public.lm_campanas AS PERMISSIVE FOR SELECT TO public USING (true);
CREATE POLICY app_select ON public.lm_campos AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_campos AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY escritura_autenticada ON public.lm_config_esquema AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY lectura_abierta ON public.lm_config_esquema AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_control_humedad AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_control_humedad AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_cosecha AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_cosecha AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_descartes_familia AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_descartes_familia AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_familias_planificadas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_familias_planificadas AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY lectura_general_familias_planificadas ON public.lm_familias_planificadas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_floracion AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_floracion AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_imagenes_etapas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_imagenes_etapas AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_inventario_kg AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_inventario_kg AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_lecturas_protocolo AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_lecturas_protocolo AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_lluvias_riego AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_lluvias_riego AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY escritura_autenticada ON public.lm_mapa_parcelas AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY lectura_abierta ON public.lm_mapa_parcelas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_observaciones_campo AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_observaciones_campo AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_operarios AS PERMISSIVE FOR SELECT TO public USING (true);
CREATE POLICY app_write_auth ON public.lm_operarios AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY escritura_autenticada ON public.lm_perimetro_campana AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY lectura_abierta ON public.lm_perimetro_campana AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_peso_seco AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_peso_seco AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_planta_proceso AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_planta_proceso AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "lectura protocolo" ON public.lm_protocolo_herbicida AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_proyectos AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_proyectos AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY lectura_general_proyectos ON public.lm_proyectos AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY proyectos_admin ON public.lm_proyectos AS PERMISSIVE FOR ALL TO public USING ((auth.uid() IN ( SELECT lm_operarios.id FROM lm_operarios WHERE (lm_operarios.rol = ANY (ARRAY['supervisor'::text, 'admin'::text])))));
CREATE POLICY app_select ON public.lm_recuento_espigas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_recuento_espigas AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_recuentos_especiales AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_recuentos_especiales AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_recuentos_fenologia AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_recuentos_fenologia AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_resultados_calidad AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_resultados_calidad AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_seguimiento_secado AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_seguimiento_secado AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_siembra AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_siembra AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_trackeo AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_trackeo AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY insert_operarios_activos_trackeo ON public.lm_trackeo AS PERMISSIVE FOR INSERT TO public WITH CHECK ((auth.uid() IN ( SELECT lm_operarios.id FROM lm_operarios WHERE lm_operarios.activo)));
CREATE POLICY lectura_general_trackeo ON public.lm_trackeo AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_select ON public.lm_transferencia_semillas AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_transferencia_semillas AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY app_select ON public.lm_validacion_fenotipica AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY app_write_auth ON public.lm_validacion_fenotipica AS PERMISSIVE FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY visitas_insert ON public.lm_visitas_ficha AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY visitas_select ON public.lm_visitas_ficha AS PERMISSIVE FOR SELECT TO authenticated USING (true);
CREATE POLICY lm_fotos_escritura ON storage.objects AS PERMISSIVE FOR INSERT TO public WITH CHECK (((bucket_id = 'lm-fotos'::text) AND (auth.uid() IS NOT NULL)));
CREATE POLICY lm_fotos_lectura ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING ((bucket_id = 'lm-fotos'::text));
UPDATE storage.buckets SET file_size_limit = NULL, allowed_mime_types = NULL WHERE id IN ('lm-fotos','tri-fotos');
