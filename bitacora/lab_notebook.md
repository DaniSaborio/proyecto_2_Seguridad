# Bitácora de Auditoría de Seguridad Web (Caja Negra)
**Curso:** ITI-922 — Seguridad de TI II (Universidad Técnica Nacional)  
**Aplicación Objetivo:** YogurJS (`https://yogurjs.iti922.tusandbox.com` / `192.168.56.80`)  
**Marco Metodológico:** PTES (7 Fases) + OWASP WSTG v4.2 + OWASP Top 10:2025  
**Equipo Consultor:** Daniel Saborio & Alejandro Cordero

---

## Reglas de Registro en Bitácora
- Registrar **mientras ocurre la prueba** (incluyendo pruebas fallidas o negativas).
- Formato estándar: `[AAAA-MM-DD HH:MM] [Fase PTES / Código WSTG] Descripción de la prueba/observación → RESULTADO (archivo_evidencia.png / output.txt)`
- Nombrado de capturas en `evidencias/screenshots/`: `[modulo]_[categoria]_[numero].png` (con la URL completa visible).

---

## Fase 1: Pre-engagement Interactions
- `[2026-11-30 14:15] [PTES-F1]` Definición del alcance autorizado únicamente para `https://yogurjs.iti922.tusandbox.com` (`192.168.56.80`), excluyendo las otras 7 aplicaciones y la infraestructura del hipervisor/contenedor.
- `[2026-11-30 14:39] [PTES-F1]` Despliegue y verificación de la máquina virtual `iti922-cajanegra` con `vagrant up`. Conectividad HTTPS verificada hacia `192.168.56.80:443`.

---

## Fase 2: Intelligence Gathering (Reconocimiento)
- `[2026-11-30 14:40] [WSTG-INFO-02 / WSTG-INFO-08]` Escaneo de puertos y cabeceras HTTP/TLS en `yogurjs.iti922.tusandbox.com` (`80/tcp`, `443/tcp`) → COMPLETADO (`evidencias/tool_outputs/nmap_scan.txt`).
  - **Hallazgos preliminares de arquitectura:**
    - Servidor proxy inverso: `nginx`.
    - Certificado TLS válido emitido por Let's Encrypt (`CN=*.iti922.tusandbox.com`, ECDSA 256 bits).
    - Framework de aplicación: **Next.js** (cabecera `X-Powered-By: Next.js`, cabeceras RSC `Vary: rsc, next-router-state-tree...`, bundles Turbopack `/_next/static/chunks/...`).
    - Descripción meta: *"Invoicing app for small businesses"*.
    - Redirección inicial: `/` → `HTTP 307` → `/dashboard`, y `/dashboard` sin sesión → `HTTP 307` → `/login`.
    - Formulario `/login`: Next.js Server Actions (`ActionForm`, Server Action ID `602b7589653bfeea4d5d49aed277d97d83c7dd3741`, campos `email` y `password`).
- `[2026-11-30 15:05] [WSTG-INFO-03]` Revisión de metadatos (`/robots.txt`, `/sitemap.xml`, `/.well-known/`) → NEGATIVO (sin archivos sensibles expuestos).
- `[2026-11-30 15:15] [WSTG-ATHZ-01]` Acceso directo sin cookies a `/dashboard` y `/users` → NEGATIVO (`HTTP 307` hacia `/login`; redirección de interfaz activa).
- `[2026-11-30 15:18] [WSTG-SESS-02]` Revisión de atributos de cookies emitidas: `session` cuenta con `HttpOnly` → NEGATIVO para robo vía XSS directo sobre `session`, pero se detecta cookie independiente `role` sin `HttpOnly` ni firma (ver VULN-02).
- `[2026-11-30 15:20] [WSTG-INFO-05]` Inspección de bundles de cliente `/_next/static/chunks/*.js` (en especial `0umf92h1sb77c.js`, `1wtwwuk742q_t.js`) → se identifican rutas `/dashboard`, `/users` y endpoints de API `/api/products`, `/api/invoices/{id}`, `/api/login`. (`evidencias/http/login.html`, `evidencias/http/chunks/`)
- `[2026-11-30 15:35] [WSTG-CONF-05]` Enumeración de puntos de entrada EP-01 a EP-06 → COMPLETADO (ver tabla §5.3 del informe técnico).

---

## Fase 3: Threat Modeling (Modelado de Amenazas)
- `[2026-11-30 15:50] [PTES-F3]` Identificación de activos críticos (facturas/pagos, credenciales/sesiones, control de roles RBAC, datos fiscales de clientes, servidor Next.js) y mapeo contra OWASP Top 10:2025 → matriz de activos vs. amenazas elaborada (§6 del informe técnico).

---

## Fase 4: Vulnerability Analysis (Análisis de Vulnerabilidades)
> **Requisito mínimo:** al menos **5 vulnerabilidades de 5 categorías distintas del OWASP Top 10:2025** → **CUMPLIDO: 6 hallazgos / 5 categorías.**

| Marca de Tiempo | Código WSTG | Ruta / Funcionalidad | Hipótesis / Prueba Realizada | Resultado | Evidencia |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `[2026-11-30 16:05]` | `WSTG-ERRH-01 / INFO-05` | `/api/products?q=` | ¿La API devuelve detalles internos? Se observa campo `query` con la SQL cruda | `VULNERABLE` (VULN-06, A02) | `conf_products_queryecho_01.png`, `poc_all_output.txt` |
| `[2026-11-30 16:20]` | `WSTG-INPV-05` | `/api/products?q=` | Inyección `'` y `UNION SELECT`; lectura de `version()`, `current_database`, `current_user` | `VULNERABLE` (VULN-01, A05) | `inpv_sqli_version_01.png` |
| `[2026-11-30 16:35]` | `WSTG-INPV-05` | `/api/products?q=` | `UNION SELECT` sobre tabla `users` → correos, roles y `password_hash` | `VULNERABLE` (VULN-01, A05) | `inpv_sqli_users_01.png`, `sqli_users_dump.json` |
| `[2026-11-30 16:45]` | `WSTG-INPV-05` | `/api/products?q=` | `UNION SELECT` sobre tabla `clients` → correo, teléfono, cédula jurídica | `VULNERABLE` (VULN-01, A05) | `sqli_clients_dump.json` |
| `[2026-11-30 17:00]` | `WSTG-CRYP / ATHN-07` | tabla `users.password_hash` | Los hash son MD5 sin sal; crackeo por diccionario | `VULNERABLE` (VULN-04, A04) | `poc_all_output.txt` |
| `[2026-11-30 17:15]` | `WSTG-ATHZ-04` | `/api/invoices/{id}` | Enumeración de IDs 1–5 sin cookies de sesión | `VULNERABLE` (VULN-03, A01 / IDOR) | `authz_idor_invoice_01.png` |
| `[2026-11-30 17:30]` | `WSTG-ATHN-03` | `/api/login` | Mensajes distintos: `No such user` vs `Wrong password`; respuesta incluye `password_hash` | `VULNERABLE` (VULN-05, A07) | `login_athn_01.png` |
| `[2026-11-30 17:45]` | `WSTG-ATHZ-02 / 03` | `/users` | Sesión `viewer` + cookie `role=admin` → acceso admin (`307` vs `200`) | `VULNERABLE` (VULN-02, A01) | `authz_privesc_viewer_as_admin_01.png` |

---

## Fase 5: Verificación / Pruebas de Concepto (PoC)
> Script consolidado reproducible: `evidencias/poc_scripts/poc_all.sh` → salida en `evidencias/tool_outputs/poc_all_output.txt`. Todas las PoC son de solo lectura.

- `[2026-11-30 18:00] [VULN-01 / A05]` SQLi UNION-based en `/api/products?q=`: volcado de `users` (3 cuentas con hash+rol) y `clients` (5 registros). → `sqli_users_dump.json`, `sqli_clients_dump.json`, `inpv_sqli_*.png`
- `[2026-11-30 18:10] [VULN-04 / A04]` Crackeo de hash: `admin`=admin, `password`=accountant, `viewer`=viewer. → `poc_all_output.txt`
- `[2026-11-30 18:20] [VULN-03 / A01]` IDOR facturas 1–5 sin autenticación (cliente + total). → `authz_idor_invoice_01.png`
- `[2026-11-30 18:30] [VULN-05 / A07]` Login como `admin@yogur.test:admin`; respuesta expone `role` y `password_hash`. Enumeración de usuarios confirmada. → `login_athn_01.png`, `admin_cookies.txt`
- `[2026-11-30 18:40] [VULN-02 / A01]` Escalada: cookie `role=admin` concede `/users` partiendo de sesión `viewer`. → `authz_privesc_viewer_as_admin_01.png`, `authz_admin_users_01.png`, `authz_admin_dashboard_01.png`
- `[2026-11-30 18:50] [VULN-06 / A02]` La respuesta de `/api/products` refleja la consulta SQL completa. → `conf_products_queryecho_01.png`

---

## Fase 6: Análisis de Impacto y Post-Evaluación
- `[2026-11-30 19:10] [PTES-F6]` Cadena de ataque confirmada: Recon (VULN-06) → SQLi dump de `users` (VULN-01) → crackeo MD5 (VULN-04) → login/cookie admin (VULN-02) → control total (facturas y datos de clientes, VULN-03). Tiempo de ejecución estimado < 10 minutos desde acceso anónimo. Diagrama en §8.2 del informe técnico.

---

## Fase 7: Documentación y Reportes
- `[2026-12-01 09:30] [PTES-F7]` Cálculo de vectores CVSS v3.1, mapeo CWE y redacción de `informes/informe_tecnico.md` e `informes/informe_ejecutivo.md`.
  - Resumen: 6 hallazgos → 1 Crítica (VULN-01, 9.1), 2 Altas (VULN-02 8.1, VULN-03 7.5), 3 Medias (VULN-04 5.9, VULN-05 5.3, VULN-06 5.3).
  - Categorías cubiertas: A05, A01, A04, A07, A02 (5 distintas).
- `[2026-12-04 20:33] [PTES-F4 / F5]` Intercepción y reproducción de las 6 vulnerabilidades mediante proxy **OWASP ZAP** (`127.0.0.1:8080`, 14 transacciones HTTP) → COMPLETADO (`evidencias/burp_zap/yogurjs.session`, `reporte_zap.html`, `history_zap.har`).
- `[2026-12-07 17:02] [PTES-F7]` Renderizado de diagramas y gráficos en PNG (`informes/diagramas/*.png`), completado de Anexos A–F y compilación final de `informes/informe_tecnico.pdf` (24 págs sin anexos + 4 de anexos) e `informes/informe_ejecutivo.pdf` (portada + 5 págs).
