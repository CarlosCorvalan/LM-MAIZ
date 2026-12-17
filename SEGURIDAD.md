# Seguridad de LM Maíz

Guía de cómo están protegidas las apps de LM Maíz y qué tener en cuenta al cambiarlas.
Última revisión: 30/11/2026.

Comprende tres repos que usan **el mismo proyecto de Supabase** ("Manejo Agronomico"):

| Repo | Qué es |
|---|---|
| `LM-MAIZ` | App de carga (`index.html`), dashboard, páginas de admin y ficha de proyecto (`info.html`) |
| `InstaTRI` | Evidencias TRI (app y dashboard) + GitHub Actions de clima |
| `Plano-siembra-LM` | Armado del plano de siembra; sube proyectos, familias y mapas a Supabase |

Como los tres se publican en el mismo dominio de GitHub Pages, **comparten la sesión de login**
(quien inicia sesión en LM Maíz queda logueado también en Plano-siembra). Por eso un error de
seguridad en cualquiera de los tres afecta a todos.

---

## 1. Quién puede hacer qué

Los permisos los aplica **la base de datos** (políticas RLS de Supabase), no las pantallas.
Aunque alguien modifique el HTML o llame a la API directamente, no puede hacer más de lo que dice esta tabla.

| Tipo de usuario | Cómo se reconoce | Puede |
|---|---|---|
| **Sin login** | — | Nada. No ve datos ni la lista de operarios. |
| **Invitado** | Cuenta `invitado@lmmaiz.com` | Solo **leer** datos de LM Maíz (ficha `info.html`). No escribe nada, no ve datos de InstaTRI, no sube fotos. |
| **Otro usuario logueado** | Tiene cuenta pero no está en `lm_operarios` (ej. usuarios de InstaTRI) | Leer datos de LM Maíz. En InstaTRI, lo que permitan las políticas de InstaTRI. |
| **Operario** | Fila en `lm_operarios` con `activo = true` | Cargar y editar datos de campo y planta, subir fotos, actualizar estado de proyectos. Ver la lista de operarios. |
| **Admin / supervisor** | Operario activo con `rol` = `admin` o `supervisor` | Todo lo anterior + operarios, campañas, familias planificadas, mapas, configuración de esquema, crear y borrar proyectos. |

Detalle por tabla:

- **InstaTRI**: `tri_calidad` y `tri_densidad` las leen los logueados no invitados y se escriben desde el dashboard o por SQL.
- **Alertas InstaTRI**: `tri_push_subs` (cada usuario ve/borra solo sus celulares; alta solo operarios no invitados),
  `tri_alertas_enviadas` sin acceso. Clave VAPID privada y token del cron en Vault, leídos solo por `service_role`.
- **Datos de campo/planta** (siembra, floración, cosecha, observaciones, aplicaciones, recuentos, secado, peso, calidad, trackeo, etc.): leen todos los logueados; escriben **operarios**.
- **Maestros** (`lm_campanas`, `lm_familias_planificadas`, `lm_config_esquema`, `lm_mapa_parcelas`, `lm_perimetro_campana`, `lm_protocolo_herbicida`): leen todos los logueados; escriben **admin/supervisor**.
- **`lm_proyectos`**: los operarios pueden actualizar; crear y borrar solo admin/supervisor.
- **`lm_operarios`**: cada uno ve su fila, los operarios ven a todos; escribe solo admin/supervisor.
- **`lm_visitas_ficha`**: cualquier logueado registra su visita (con su propio mail); solo admin/supervisor la lee.

Las funciones que usan las políticas están en el esquema `private`:
`private.lm_es_operario()`, `private.lm_es_admin()`, `private.lm_es_invitado()`.

---

## 2. Tareas frecuentes

### Dar de alta un operario
1. En Supabase → **Authentication → Users → Add user**: crear el usuario con su mail y una contraseña.
2. Copiar el **UID** del usuario creado.
3. En la tabla `lm_operarios`, agregar una fila con `id` = ese UID, `nombre_completo`, `email`, `rol` (`operario`, `supervisor` o `admin`), `segmento` (`campo`, `planta` o `ambos`) y `activo = true`.

Si el `id` no coincide con el UID de Authentication, la persona puede iniciar sesión pero la app le dice
*"Esta cuenta no está habilitada como operario activo"* y no puede cargar datos.

### Dar de baja un operario
Poner `activo = false` en `lm_operarios`. Pierde el permiso de escritura en el momento.
Si además querés impedir que inicie sesión, borralo o bloquealo en **Authentication → Users**.

### Cuenta de invitado
- Es una sola cuenta compartida (`invitado@lmmaiz.com`). La pantalla pide un mail `@syngenta.com`,
  pero **ese control es solo visual**: cualquiera que tenga la contraseña puede entrar.
- Es de solo lectura, así que el riesgo es que alguien no autorizado **vea** fichas, no que modifique datos.
- **Cambiar la contraseña después de cada visita** (Authentication → Users → invitado → Reset password).
- El mail que escribe el invitado se guarda en `lm_visitas_ficha`, pero no está verificado.

### Contraseñas
- En Supabase → Authentication conviene activar **"Prevent use of leaked passwords"** (requiere plan Pro)
  y un largo mínimo de 10 caracteres.

---

## 3. Reglas para cambios futuros en el código

1. **Nunca poner datos de la base o de un Excel dentro de `innerHTML` sin escapar.**
   Cada página tiene una función para eso: `esc()` en `index.html`, `admin.html`, `admin_historico.html`
   e `info.html`; `escG()` en `dashboard.html`. Ejemplo:
   ```js
   lista.innerHTML = filas.map(r => `<div>${esc(r.comentario)}</div>`).join('');
   ```
   Para pasar un valor a un `onclick` inline, usar `jsArg()`:
   ```js
   `<div onclick="elegirMatid(${jsArg(m)})">`
   ```
   Si el texto va a `textContent`, **no** escapar (ahí ya es seguro).

2. **Librerías externas: versión exacta + `integrity`.** Nunca `@supabase/supabase-js@2` a secas.
   Al actualizar una librería hay que recalcular el hash SRI del archivo nuevo, o la página no carga.

3. **Nunca poner claves secretas en el código.** Solo pueden figurar la URL del proyecto y la clave
   *publishable* (`sb_publishable_...`). La clave `service_role` va únicamente en los *secrets* de
   GitHub Actions (InstaTRI) y nunca en el HTML.

4. **Los permisos se cambian en la base, no en la pantalla.** Ocultar un botón no protege nada.
   Si una función nueva necesita escribir en una tabla, revisar que la política de esa tabla lo permita
   para el rol correcto. Cada cambio de políticas va como archivo nuevo en `supabase/migrations/`.

5. **Service worker (InstaTRI y Plano-siembra):** al cambiar `index.html`, subir la versión de
   `CACHE_NAME` en `sw.js`; si no, los teléfonos siguen usando la versión vieja.

6. **Cerrar sesión** tiene que llamar a `sb.auth.signOut()`. Solo cambiar de pantalla deja la sesión abierta.

---

## 4. Historial y cómo volver atrás

Los cambios de permisos de la base están en `supabase/migrations/`:

| Archivo | Qué hace |
|---|---|
| `20261130000000_rollback_politicas_previas.sql` | Respaldo de las políticas anteriores (para revertir; no se ejecuta solo) |
| `20261130000001_seguridad_rls.sql` | Políticas por rol, invitado solo lectura, límites de fotos, vistas con `security_invoker` |
| `20261130000002_temp_login_lista_operarios.sql` | Política temporal para la transición del login (ya quitada) |
| `20261130000003_funciones_rls_a_esquema_privado.sql` | Mueve las funciones de RLS al esquema `private` |
| `20261130000004_quitar_temp_login.sql` | Quita la política temporal (aplicado el 30/11/2026) |
| `20261217000000_fotos_validacion.sql` | Tabla `lm_fotos_validacion` (fotos del surco de evaluación): leen logueados, escriben operarios |
| `20261217000001_fotos_validacion_sin_matid.sql` | Saca la columna `matid` (las fotos van solo por proyecto) |
| `20261218000000_fotos_validacion_otras.sql` | Renombra las fotos: `foto_raices` (una) y `foto_otras` |
| `20261218000001_fotos_validacion_comentario_por_foto.sql` | Agrega un comentario por cada foto (`com_*`) |

---

## 5. Pendientes conocidos

| Tema | Riesgo | Qué haría falta |
|---|---|---|
| **Fotos públicas** (buckets `lm-fotos`, `tri-fotos`, `fotos`) | Cualquiera con el link de una foto la puede ver sin login | Hacer los buckets privados y mostrar las fotos con URLs firmadas (cambia las 3 apps) |
| **xlsx 0.18.5** | CVEs conocidos al leer archivos maliciosos; bajo, porque solo admins suben sus propios Excel | Pasar a SheetJS 0.20.x (se distribuye desde `cdn.sheetjs.com`) |
| **jsPDF 2.5.1** | CVEs de denegación de servicio; bajo | Evaluar jsPDF 3.x y probar la exportación de la ficha |
| **Acceso de invitados** | Contraseña compartida; el dominio `@syngenta.com` no se verifica | Login con link por mail (OTP) restringido a `@syngenta.com` |
| **Sin Content-Security-Policy** | Menos defensa si apareciera un XSS | Requiere sacar los `onclick` inline para que valga la pena |
| **Leaked password protection** | Se permiten contraseñas filtradas | Activarlo en Supabase (plan Pro) |

---

## 6. Retomar con Claude en un chat nuevo

Pedile: *"Leé `SEGURIDAD.md` del repo LM-MAIZ y la carpeta `supabase/migrations/` antes de hacer cambios."*
