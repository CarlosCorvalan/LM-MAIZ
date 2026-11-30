-- TEMPORAL (aplicada 2026-11-30): mantiene funcionando el selector "¿Quién sos?"
-- de las páginas viejas mientras se publica el login por mail.
-- Quitarla con 20261130000004_quitar_temp_login.sql apenas esté publicado el código nuevo.
CREATE POLICY temp_login_lista ON public.lm_operarios FOR SELECT TO anon USING (activo);
