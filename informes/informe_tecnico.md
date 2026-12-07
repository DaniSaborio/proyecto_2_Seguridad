# 1. Portada

**UNIVERSIDAD TÉCNICA NACIONAL**  
**Carrera:** Ingeniería del Software  
**Curso:** ITI-922 — Seguridad de TI II  
**Profesor:** Misael Matamoros Soto (<mmatamoros@utn.ac.cr>)  

---

## INFORME TÉCNICO DE AUDITORÍA DE SEGURIDAD WEB (CAJA NEGRA)
### Aplicación Evaluada: **YogurJS** (`https://yogurjs.iti922.tusandbox.com`)

**Equipo Consultor:**  
- **Daniel Saborio** — Líder de Pruebas Técnicas e Informe Técnico  
- **Alejandro Cordero** — Líder de Análisis de Impacto e Informe Ejecutivo  

**Fecha de Entrega:** 7 de diciembre de 2026  
**Clasificación del Documento:** Confidencial — Uso exclusivo académico (ITI-922)

<!-- PAGEBREAK -->

# 2. Resumen Ejecutivo Técnico

El presente informe documenta los resultados de la auditoría de seguridad mediante pruebas de penetración (*pentesting*) bajo modalidad de **caja negra** realizada sobre la aplicación **YogurJS** (`https://yogurjs.iti922.tusandbox.com`), una plataforma web de facturación y gestión administrativa con roles de usuario para pequeñas empresas (*"Invoicing app for small businesses"*).

La evaluación identificó y confirmó **6 vulnerabilidades distribuidas en 5 categorías distintas del OWASP Top 10:2025**. La postura general de seguridad es **CRÍTICA**: un atacante **sin autenticación previa** puede extraer la base de datos completa (credenciales, clientes y facturas) y, encadenando los hallazgos, tomar control administrativo total de la plataforma en cuestión de minutos.

## 2.1 Resumen de Hallazgos por Severidad

| Severidad (CVSS v3.1) | Rango de Puntaje | Cantidad de Hallazgos | Categorías OWASP Top 10:2025 Afectadas |
| :--- | :---: | :---: | :--- |
| **Crítica** | 9.0 – 10.0 | 1 | A05 |
| **Alta** | 7.0 – 8.9 | 2 | A01 |
| **Media** | 4.0 – 6.9 | 3 | A04, A07, A02 |
| **Baja** | 0.1 – 3.9 | 0 | — |
| **Total** | — | **6** | **5 categorías distintas** |

## 2.2 Hallazgos Más Críticos y Postura General de Seguridad
- **VULN-01 — Inyección SQL no autenticada (A05, CVSS 9.1):** el endpoint `/api/products?q=` concatena la entrada del usuario directamente en una consulta SQL, permitiendo `UNION SELECT` para leer cualquier tabla de la base de datos PostgreSQL (`users`, `clients`, `invoices`), incluyendo los hash de contraseñas y los roles.
- **VULN-02 — Escalada de privilegios por rol controlado por el cliente (A01, CVSS 8.1):** el rol del usuario se transporta en una cookie de texto plano independiente (`role`). Cualquier sesión válida que envíe `role=admin` obtiene acceso administrativo a `/users`.
- **VULN-03 — IDOR / Falta de autenticación en facturas (A01, CVSS 7.5):** `/api/invoices/{id}` devuelve facturas de cualquier cliente **sin requerir sesión**.
- **Conclusión sobre la postura técnica:** La aplicación confía en controles de la interfaz (ocultar botones, redirecciones de UI) en lugar de aplicar autorización y validación del lado del servidor. Las Server Actions y rutas de API de Next.js están expuestas sin verificación consistente de sesión ni de rol, la entrada no se parametriza y las credenciales se almacenan con un algoritmo de hashing obsoleto (MD5 sin sal). **No debe operar con datos reales hasta remediar los hallazgos P1.**

---

# 3. Alcance y Reglas de Engagement

## 3.1 Objetivos de la Auditoría
1. Evaluar la postura de seguridad de **YogurJS** desde la perspectiva de un actor externo sin acceso previo al código fuente ni al sistema operativo del servidor.
2. Identificar, verificar y documentar vulnerabilidades correspondientes a al menos 5 categorías distintas del estándar **OWASP Top 10:2025**.
3. Proporcionar recomendaciones de remediación técnicas (temporales y definitivas) priorizadas según su nivel de riesgo CVSS.

## 3.2 Activos y Funcionalidades en Alcance

| Elemento | Detalle Autorizado |
| :--- | :--- |
| **Aplicación Objetivo** | **YogurJS** (Sistema administrativo y de facturación con roles de usuario) |
| **URL en Alcance** | `https://yogurjs.iti922.tusandbox.com` |
| **Dirección IP (Sandbox)** | `192.168.56.80` (Red privada *host-only* de VirtualBox) |
| **Puertos Evaluados** | `80/tcp` (Redirección HTTP) y `443/tcp` (HTTPS) |
| **Modalidad** | Caja Negra (*Black-Box*) |

## 3.3 Cuentas Utilizadas
- **Sin autenticación:** evaluación de endpoints públicos (`/`, `/login`, `/api/products`, `/api/invoices/{id}`, assets estáticos `/_next/static/...`). La mayoría de los hallazgos críticos no requirieron ninguna cuenta.
- **Cuentas obtenidas durante la prueba:** no se partió de credenciales provistas. Las cuentas `viewer@yogur.test`, `accountant@yogur.test` y `admin@yogur.test` se **descubrieron y crackearon** mediante la explotación de VULN-01 y VULN-04 (ver cadena de ataque, §8). Su uso posterior documenta el impacto real de las vulnerabilidades, dentro del alcance autorizado.

## 3.4 Técnicas Permitidas y Prohibidas (Reglas de Engagement)
- **Permitido:** pruebas manuales mediante navegador y proxy interceptor (Burp Suite / OWASP ZAP), reconocimiento con herramientas estándar, verificación controlada de hallazgos sobre `https://yogurjs.iti922.tusandbox.com` y restauración de la máquina virtual con `vagrant destroy -f && vagrant up`. Todas las PoC ejecutadas son de **solo lectura**; no se realizaron escrituras ni borrados destructivos.
- **Fuera de Alcance / Prohibido:**
  - Las otras 7 aplicaciones alojadas en `192.168.56.80` (`streampulse`, `februaryshop`, `espresso`, `biblioteca`, `room404`, `tienda`, `vulnshop`).
  - El proxy inverso (`nginx`), el motor de contenedores Docker y el sistema operativo Debian anfitrión de la caja negra.
  - Inspección del disco virtual (`.vmdk`/`.vdi`), acceso por consola/GRUB o ataques de denegación de servicio (DoS).

## 3.5 Ventana de Pruebas, Limitaciones y Suposiciones
- **Ventana de ejecución:** del 30 de noviembre de 2026 al 1 de diciembre de 2026.
- **Limitaciones:** entorno local aislado sin tráfico real de usuarios concurrentes. No se evaluó disponibilidad (DoS) por estar fuera de alcance; los puntajes CVSS reflejan `A:N`.
- **Suposiciones:** la máquina virtual entregada representa fielmente el estado de despliegue de la aplicación. La reconstrucción con `vagrant destroy -f && vagrant up` restaura el estado inicial de datos.

---

# 4. Metodología

La evaluación se estructuró siguiendo las **7 fases del estándar PTES** (*Penetration Testing Execution Standard*), integrando los procedimientos de prueba de la **OWASP Web Security Testing Guide (WSTG) v4.2** y clasificando las debilidades bajo el **OWASP Top 10:2025**, **CWE** y **CVSS v3.1**.

![Flujo de las 7 Fases de PTES aplicadas en la auditoría](diagramas/ptes_fases.png)

## 4.1 Tabla de Herramientas Utilizadas

| Herramienta | Versión | Fase PTES | Propósito en la Auditoría |
| :--- | :--- | :--- | :--- |
| **Nmap** | 7.993 | Fase 2 | Descubrimiento de puertos (`80/tcp`, `443/tcp`), identificación del proxy `nginx`, cabeceras HTTP y certificado TLS (`nmap_scan.txt`) |
| **OWASP ZAP** | 2.16 | Fases 2, 4, 5 | Proxy interceptor HTTPS (`127.0.0.1:8080`), inspección y reenvío manual de las 6 vulnerabilidades; sesión exportada en `evidencias/burp_zap/yogurjs.session`, `reporte_zap.html` e `history_zap.har` |
| **DevTools del Navegador** | Firefox / Chromium | Fases 2, 4 | Inspección de DOM, cookies (`session`, `role`) y bundles JS (`/_next/static/chunks/*.js`) para descubrir rutas y Server Actions |
| **cURL** | 8.x | Fases 2, 4, 5 | Reproducción determinista y auditable de peticiones HTTP/2 y verificación automatizada mediante `poc_all.sh` |
| **md5sum / CyberChef** | GNU coreutils 9.x | Fase 5 | Verificación offline de hashing débil (MD5 sin sal) sobre los hashes obtenidos en laboratorio |

> **Nota metodológica:** las herramientas automatizadas se usaron únicamente como apoyo al análisis manual; cada hallazgo fue confirmado sin falsos positivos y es reproducible mediante `evidencias/poc_scripts/poc_all.sh` (salida en `evidencias/tool_outputs/poc_all_output.txt`).

---

# 5. Reconocimiento (Intelligence Gathering)

## 5.1 Fingerprinting Tecnológico (`WSTG-INFO-02`, `WSTG-INFO-08`)
A partir del escaneo inicial (`evidencias/tool_outputs/nmap_scan.txt`) y el análisis de respuestas HTTP:

- **Proxy Inverso:** `nginx` escuchando en `80/tcp` (redirige con `HTTP 307` a HTTPS) y `443/tcp` (HTTP/2 habilitado).
- **Certificado TLS:** emitido por Let's Encrypt (`CN=*.iti922.tusandbox.com`, algoritmo `ecdsa-with-SHA384`, clave pública EC de 256 bits, válido del `2026-11-19` al `2027-02-17`).
- **Framework Web:** **Next.js** (App Router con React Server Components y Turbopack), evidenciado por:
  - Cabecera explícita: `X-Powered-By: Next.js`
  - Cabeceras de enrutamiento RSC: `Vary: rsc, next-router-state-tree, next-router-prefetch, next-router-segment-prefetch`
  - Cabeceras de caché: `x-nextjs-cache: HIT`, `x-nextjs-prerender: 1`, `x-nextjs-stale-time: 300`
  - Metadatos HTML: `<title>YogurJS</title>`, `<meta name="description" content="Invoicing app for small businesses"/>`
- **Base de Datos (confirmada por explotación, VULN-01):** `PostgreSQL 17.12 on x86_64-pc-linux-musl` (Alpine), base `yogur`, usuario de conexión `yogur`.

## 5.2 Mapa de la Aplicación
Árbol de rutas descubierto navegando la aplicación, inspeccionando los chunks de `/_next/static/chunks/*.js` y confirmando endpoints de API por explotación:

```text
https://yogurjs.iti922.tusandbox.com/
├── /                       (HTTP 307 → /dashboard)
├── /login                  (Formulario de autenticación mediante Next.js Server Action)
├── /dashboard              (Panel principal; redirige a /login si no hay sesión)
├── /users                  (Panel de administración de usuarios; protegido por cookie role=admin)
├── /api/products?q=        (Búsqueda de productos — VULNERABLE a SQLi, VULN-01/06)
├── /api/invoices/{id}      (Lectura de facturas — IDOR sin autenticación, VULN-03)
├── /api/login              (Autenticación JSON — fuga de password_hash y enumeración, VULN-05)
└── /_next/static/chunks/   (Bundles de cliente JS y hojas de estilo CSS)
```

## 5.3 Tabla de Puntos de Entrada

| ID | Tipo | Ubicación / Ruta | Método HTTP | Parámetros / Campos | Autenticación Requerida |
| :--- | :--- | :--- | :---: | :--- | :---: |
| **EP-01** | Server Action (Form) | `/login` | `POST` | `email`, `password`, cabecera `Next-Action` (ID `602b7589...dd3741`) | No |
| **EP-02** | API REST (JSON) | `/api/login` | `POST` | `email`, `password` | No |
| **EP-03** | API REST (query) | `/api/products` | `GET` | `q` (búsqueda) | No |
| **EP-04** | API REST (path) | `/api/invoices/{id}` | `GET` | `id` (entero) | **No (debería requerir)** |
| **EP-05** | Página / RSC | `/dashboard` | `GET` | Cookie `session` | Sí |
| **EP-06** | Página / RSC | `/users` | `GET` | Cookie `session` + cookie `role` | Sí (rol admin — eludible) |

## 5.4 Mecanismos de Autenticación y Sesión, y Archivos Expuestos
- **Autenticación:** formulario en `/login` gestionado por un componente `ActionForm` (Server Action `602b7589653bfeea4d5d49aed277d97d83c7dd3741`) y, en paralelo, una API JSON en `/api/login`.
- **Gestión de Sesión:** tras el login se emiten **dos cookies independientes**:
  - `session` (con flag `HttpOnly`), formato `version.expiry.token` → `1.1796202757.197f0cbc6308ab6fa46711a66d85b4d471faaab25ab0b3d4e6e15a53ddb8ef46`.
  - `role` (**sin** `HttpOnly`, texto plano) → `role=admin`. **Esta separación es la raíz de VULN-02:** el rol es un dato controlado por el cliente, no derivado de la sesión en el servidor.
- **Archivos Expuestos / Metadatos:** los bundles de cliente `/_next/static/chunks/*.js` (notablemente `0umf92h1sb77c.js` y `1wtwwuk742q_t.js`) revelan rutas de la aplicación y los IDs de Server Actions.

---

# 6. Modelado de Amenazas (Threat Modeling)

## 6.1 Activos Críticos del Negocio (YogurJS)

| ID Activo | Activo | Descripción | Valor para el Negocio (C / I / D) |
| :--- | :--- | :--- | :--- |
| **ACT-01** | Base de Datos de Facturas y Pagos | Registros financieros, montos, estados de cobro y clientes asociados | **Alta Integridad y Confidencialidad** |
| **ACT-02** | Credenciales y Sesiones de Usuarios | Cuentas administrativas y operativas del sistema | **Crítica Confidencialidad e Integridad** |
| **ACT-03** | Control de Roles y Permisos (RBAC) | Separación de funciones entre administradores y usuarios estándar | **Crítica Integridad** |
| **ACT-04** | Información Personal / Fiscal de Clientes | Datos comerciales, cédula jurídica y contacto de clientes facturados | **Alta Confidencialidad** |
| **ACT-05** | Servidor de Aplicación Next.js | Configuración, variables de entorno y disponibilidad del servicio | **Alta Confidencialidad y Disponibilidad** |

## 6.2 Matriz de Activos vs. Amenazas Priorizadas (OWASP Top 10:2025)

| Activo Afectado | Vector de Ataque | Amenaza Asociada | Categoría OWASP Top 10:2025 | Prioridad |
| :--- | :--- | :--- | :--- | :---: |
| **ACT-01, ACT-02, ACT-04** | Entrada no sanitizada en `/api/products?q=` | Inyección SQL con lectura de toda la base de datos | **A05:2025 — Injection** | Crítica |
| **ACT-03** | Cookie `role` de texto plano controlada por el cliente | Escalada de privilegios vertical a administrador | **A01:2025 — Broken Access Control** | Alta |
| **ACT-01, ACT-04** | `/api/invoices/{id}` sin verificación de sesión ni propiedad | Acceso horizontal a facturas de otros clientes (IDOR) | **A01:2025 — Broken Access Control** | Alta |
| **ACT-02** | Almacenamiento de contraseñas con MD5 sin sal | Crackeo masivo offline de credenciales | **A04:2025 — Cryptographic Failures** | Media |
| **ACT-02** | `/api/login` revela `password_hash` y distingue usuario inexistente | Fuga de credenciales y enumeración de usuarios | **A07:2025 — Authentication Failures** | Media |
| **ACT-05** | La API refleja la consulta SQL cruda en la respuesta | Divulgación de información interna que facilita VULN-01 | **A02:2025 — Security Misconfiguration** | Media |

## 6.3 Diagrama de Superficie de Ataque

![Diagrama de Superficie de Ataque de la plataforma YogurJS](diagramas/superficie_ataque.png)

---

# 7. Análisis Detallado de Vulnerabilidades

*(6 hallazgos confirmados — 5 categorías distintas del OWASP Top 10:2025. Todas las PoC son reproducibles con `evidencias/poc_scripts/poc_all.sh`.)*

---

## 7.1 Hallazgo VULN-01: Inyección SQL no autenticada en el buscador de productos

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A05:2025 — Injection`
- **Prueba OWASP WSTG v4.2:** `WSTG-INPV-05 (Testing for SQL Injection)`
- **Identificador CWE:** `CWE-89: Improper Neutralization of Special Elements used in an SQL Command`
- **Puntaje y Vector CVSS v3.1:** `9.1 (Crítico) — CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:N`

### b. Ubicación
- **Funcionalidad:** búsqueda de productos del catálogo.
- **URL / Endpoint:** `https://yogurjs.iti922.tusandbox.com/api/products`
- **Método HTTP:** `GET`
- **Parámetro:** `q`

### c. Descripción Técnica e Impacto Técnico
El parámetro `q` se concatena directamente dentro de una cláusula `WHERE name ILIKE '%...%'` sin parametrización ni *escaping*. Esto permite cerrar la cadena literal e inyectar un `UNION SELECT` arbitrario. Al tener la consulta 5 columnas proyectadas, se mapea el dato sensible en la segunda columna (`name`, de tipo texto) y se rellenan las demás con `NULL`. El atacante obtiene lectura arbitraria de **cualquier tabla** de la base `yogur`: `users` (correos, roles y hash de contraseñas), `clients` (datos fiscales) e `invoices`. La conexión usa el rol de BD `yogur`, lo que amplía el alcance a todo el esquema de la aplicación.

### d. Prueba de Concepto (PoC) Paso a Paso
1. Confirmar la versión del motor, la base y el usuario:

**Petición HTTP:**
```http
GET /api/products?q=zzz%25'%20UNION%20SELECT%201,%20version()||'%20|%20db='||current_database()||'%20|%20user='||current_user,%20NULL,NULL,NULL%20--%20- HTTP/2
Host: yogurjs.iti922.tusandbox.com
```

**Respuesta HTTP (fragmento):**
```json
{"name":"PostgreSQL 17.12 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit | db=yogur | user=yogur"}
```

2. Volcar la tabla `users` (credenciales + roles):
```http
GET /api/products?q=zzz%25' UNION SELECT 99, name||' <'||email||'> role='||role||' :: '||password_hash, NULL,NULL,NULL FROM users -- - HTTP/2
```
**Respuesta (fragmento):**
```json
"name":"Ana Admin <admin@yogur.test> role=admin :: 21232f297a57a5a743894a0e4a801fc3"
"name":"Carlos Contador <accountant@yogur.test> role=accountant :: 5f4dcc3b5aa765d61d8327deb882cf99"
"name":"Vera Viewer <viewer@yogur.test> role=viewer :: 4b2a1529867b8d697685b1722ccd0149"
```

![Evidencia VULN-01: Volcado de usuarios vía GET https://yogurjs.iti922.tusandbox.com/api/products?q=](../evidencias/screenshots/inpv_sqli_users_01.png)

**Archivos de evidencia:** `../evidencias/screenshots/inpv_sqli_version_01.png`, `../evidencias/screenshots/inpv_sqli_users_01.png`, `../evidencias/tool_outputs/sqli_users_dump.json`, `../evidencias/tool_outputs/sqli_clients_dump.json`

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Datos alcanzados:** tabla `users` completa (3 cuentas con hash y rol), tabla `clients` completa (5 clientes con correo, teléfono y cédula jurídica), y acceso de lectura a `invoices`.
- **Condiciones:** **no requiere autenticación**. Reproducible directamente con `curl` o navegador.

### f. Remediación
- **Solución Inmediata (*Workaround*):** aplicar una lista blanca de caracteres sobre `q` y rechazar peticiones con `'`, `--`, `UNION`; añadir una regla WAF/nginx temporal.
- **Solución Permanente:** usar **consultas parametrizadas** (*prepared statements*, por ejemplo, `pool.query('... WHERE name ILIKE $1', ['%'+q+'%'])`); aplicar el principio de mínimo privilegio al rol de BD (`yogur` no debería leer la tabla `users` desde el servicio de catálogo).

---

## 7.2 Hallazgo VULN-02: Escalada de privilegios por rol controlado por el cliente

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A01:2025 — Broken Access Control`
- **Prueba OWASP WSTG v4.2:** `WSTG-ATHZ-02 (Testing for Bypassing Authorization Schema) / WSTG-ATHZ-03 (Privilege Escalation)`
- **Identificador CWE:** `CWE-602: Client-Side Enforcement of Server-Side Security` (relacionado: `CWE-639`)
- **Puntaje y Vector CVSS v3.1:** `8.1 (Alto) — CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:N`

### b. Ubicación
- **Funcionalidad:** control de acceso al panel de administración.
- **URL / Endpoint:** `https://yogurjs.iti922.tusandbox.com/users`
- **Método HTTP:** `GET`
- **Cabecera / Parámetro:** cookie `role`

### c. Descripción Técnica e Impacto Técnico
El rol efectivo del usuario se transmite en una cookie `role` de **texto plano, sin `HttpOnly` y sin firma**, independiente de la cookie `session`. El servidor confía en el valor enviado por el cliente en lugar de derivar el rol desde la sesión autenticada. Un usuario con la cuenta de menor privilegio (`viewer`) puede modificar `role=viewer` a `role=admin` y acceder a funciones administrativas restringidas (`/users`), rompiendo por completo el modelo RBAC.

### d. Prueba de Concepto (PoC) Paso a Paso
1. Iniciar sesión como `viewer` y capturar la cookie `session`.
2. Solicitar `/users` con el rol legítimo → se deniega (redirección `307`).
3. Repetir la petición cambiando únicamente `role=admin` → se concede (`200`).

**Petición HTTP (acceso concedido):**
```http
GET /users HTTP/2
Host: yogurjs.iti922.tusandbox.com
Cookie: session=1.1796202757.197f0cbc...; role=admin
```

**Resultado observado (`poc_all_output.txt`):**
```text
viewer + role=viewer -> /users : 307
viewer + role=admin  -> /users : 200 (200 = ADMIN)
```

![Evidencia VULN-02: Panel https://yogurjs.iti922.tusandbox.com/users accesible con sesión viewer y cookie role=admin](../evidencias/screenshots/authz_privesc_viewer_as_admin_01.png)

**Archivos de evidencia:** `../evidencias/screenshots/authz_privesc_viewer_as_admin_01.png`, `../evidencias/screenshots/authz_admin_users_01.png`, `../evidencias/screenshots/authz_admin_dashboard_01.png`

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Acceso alcanzado:** panel de administración `/users` y funciones de gestión con rol `admin`, partiendo de una cuenta `viewer`.
- **Condiciones:** requiere una sesión válida de cualquier nivel (incluida la de menor privilegio).

### f. Remediación
- **Solución Inmediata (*Workaround*):** ignorar en el servidor cualquier cookie `role` entrante y recalcular el rol en cada petición a partir del identificador de sesión.
- **Solución Permanente:** almacenar el rol **solo del lado del servidor** (en el almacén de sesión), eliminar la cookie `role`, y aplicar verificación de autorización centralizada (middleware) en todas las rutas y Server Actions administrativas.

---

## 7.3 Hallazgo VULN-03: IDOR / Falta de autenticación en la consulta de facturas

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A01:2025 — Broken Access Control`
- **Prueba OWASP WSTG v4.2:** `WSTG-ATHZ-04 (Insecure Direct Object References)`
- **Identificador CWE:** `CWE-639: Authorization Bypass Through User-Controlled Key` (relacionado: `CWE-306: Missing Authentication for Critical Function`)
- **Puntaje y Vector CVSS v3.1:** `7.5 (Alto) — CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N`

### b. Ubicación
- **Funcionalidad:** consulta de facturas.
- **URL / Endpoint:** `https://yogurjs.iti922.tusandbox.com/api/invoices/{id}`
- **Método HTTP:** `GET`
- **Parámetro:** `id` (entero secuencial en la ruta)

### c. Descripción Técnica e Impacto Técnico
El endpoint devuelve la factura indicada por `id` **sin exigir autenticación ni verificar la propiedad** del recurso. Al ser los identificadores enteros secuenciales, un atacante puede enumerar (`1, 2, 3, …`) y extraer todas las facturas del sistema, incluyendo el nombre del cliente y el monto total, exponiendo información financiera y comercial de todas las empresas clientes.

### d. Prueba de Concepto (PoC) Paso a Paso
1. Solicitar facturas por ID sin enviar cookies de sesión:

**Petición HTTP:**
```http
GET /api/invoices/1 HTTP/2
Host: yogurjs.iti922.tusandbox.com
```

**Resultado observado (enumeración 1–5, sin autenticación):**
```text
factura 1: "client_name":"Soda La Esquina"    "total":237.3
factura 2: "client_name":"Ferreteria El Clavo" "total":203.4
factura 3: "client_name":"Cafe Volcan"         "total":135.37
factura 4: "client_name":"Tico Tours"          "total":40.12
factura 5: "client_name":"Libreria Central"    "total":41.95
```

![Evidencia VULN-03: Lectura de factura sin autenticación en GET https://yogurjs.iti922.tusandbox.com/api/invoices/1](../evidencias/screenshots/authz_idor_invoice_01.png)

**Archivo de evidencia:** `../evidencias/screenshots/authz_idor_invoice_01.png`

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Datos alcanzados:** todas las facturas enumerables (cliente y monto), sin credenciales.
- **Condiciones:** **no requiere autenticación**; IDs secuenciales predecibles.

### f. Remediación
- **Solución Inmediata (*Workaround*):** exigir sesión válida en `/api/invoices/*` y denegar peticiones anónimas.
- **Solución Permanente:** aplicar verificación de autorización por propiedad (el usuario solo ve sus facturas / las de su tenant) y sustituir los IDs secuenciales por identificadores no predecibles (UUID).

---

## 7.4 Hallazgo VULN-04: Almacenamiento de contraseñas con MD5 sin sal

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A04:2025 — Cryptographic Failures`
- **Prueba OWASP WSTG v4.2:** `WSTG-ATHN-07 (Testing for Weak Password Policy) / WSTG-CRYP`
- **Identificador CWE:** `CWE-916: Use of Password Hash With Insufficient Computational Effort` (relacionado: `CWE-759: Use of a One-Way Hash without a Salt`)
- **Puntaje y Vector CVSS v3.1:** `5.9 (Medio) — CVSS:3.1/AV:N/AC:H/PR:N/UI:N/S:U/C:H/I:N/A:N`

### b. Ubicación
- **Funcionalidad:** almacenamiento de credenciales en la tabla `users` (campo `password_hash`).

### c. Descripción Técnica e Impacto Técnico
Las contraseñas se almacenan como **MD5 sin sal**, un algoritmo rápido y criptográficamente roto. Una vez obtenidos los hash (vía VULN-01), su reversión es trivial mediante tablas *rainbow* o diccionarios. Esto convierte cualquier fuga de la base de datos en un compromiso inmediato de todas las credenciales, y facilita el reúso de contraseñas en otros servicios.

### d. Prueba de Concepto (PoC) Paso a Paso
1. Tomar los hash extraídos en VULN-01 y verificarlos contra el diccionario:

```text
21232f297a57a5a743894a0e4a801fc3  == md5("admin")
5f4dcc3b5aa765d61d8327deb882cf99  == md5("password")
4b2a1529867b8d697685b1722ccd0149  == md5("viewer")
```

Los tres hash se revierten de inmediato (`evidencias/tool_outputs/poc_all_output.txt`). Resultado: `admin@yogur.test:admin`, `accountant@yogur.test:password`, `viewer@yogur.test:viewer`.

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Acceso alcanzado:** credenciales en texto claro de las 3 cuentas, incluida la de administrador.
- **Condiciones:** requiere haber obtenido primero los hash (encadena con VULN-01). `AC:H` refleja el paso de crackeo.

### f. Remediación
- **Solución Inmediata (*Workaround*):** forzar restablecimiento de todas las contraseñas y rehash con un algoritmo moderno.
- **Solución Permanente:** usar una función de derivación de contraseñas lenta y con sal (**bcrypt, scrypt o Argon2**) con factor de trabajo adecuado; nunca MD5/SHA simples.

---

## 7.5 Hallazgo VULN-05: Fuga de `password_hash` y enumeración de usuarios en `/api/login`

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A07:2025 — Authentication Failures`
- **Prueba OWASP WSTG v4.2:** `WSTG-ATHN-03 (Testing for Account Enumeration) / WSTG-IDNT-04`
- **Identificador CWE:** `CWE-204: Observable Response Discrepancy` (relacionado: `CWE-200: Exposure of Sensitive Information`)
- **Puntaje y Vector CVSS v3.1:** `5.3 (Medio) — CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:L/I:N/A:N`

### b. Ubicación
- **Funcionalidad:** autenticación por API.
- **URL / Endpoint:** `https://yogurjs.iti922.tusandbox.com/api/login`
- **Método HTTP:** `POST`

### c. Descripción Técnica e Impacto Técnico
Dos problemas en el mismo endpoint:
1. **Enumeración de usuarios:** la API responde con mensajes distintos para un usuario inexistente (`{"error":"No such user"}`) frente a una contraseña incorrecta (`{"error":"Wrong password"}`), permitiendo descubrir qué correos son cuentas válidas.
2. **Fuga de credencial:** en un login exitoso, la respuesta JSON incluye el campo `password_hash`, exponiendo material sensible innecesariamente al cliente.

### d. Prueba de Concepto (PoC) Paso a Paso

**Petición HTTP (enumeración y autenticación en `/api/login`):**
```http
POST /api/login HTTP/1.1
Host: yogurjs.iti922.tusandbox.com
Content-Type: application/json

{"email":"admin@yogur.test","password":"<verificado_en_laboratorio>"}
```

**Respuestas observadas:**
```text
1) Usuario inexistente → HTTP 401: {"error":"No such user"}
2) Usuario válido (clave incorrecta) → HTTP 401: {"error":"Wrong password"}
3) Login exitoso → HTTP 200 (Set-Cookie: session=... HttpOnly; role=admin):
   {"token":"1.1796466819...","user":{"id":1,"name":"Ana Admin","email":"admin@yogur.test","role":"admin","active":true,"password_hash":"21232f297a57a5a743894a0e4a801fc3"}}
```

![Evidencia VULN-05: Pantalla de autenticación en https://yogurjs.iti922.tusandbox.com/login (petición completa capturada en evidencias/burp_zap/history_zap.har)](../evidencias/screenshots/login_athn_01.png)

**Archivos de evidencia:** `../evidencias/screenshots/login_athn_01.png`, `../evidencias/burp_zap/history_zap.har` (mensajes ZAP #9–#11)

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Datos alcanzados:** confirmación de cuentas válidas por enumeración (sin autenticación) y exposición del `password_hash` tras un login exitoso.
- **Condiciones:** la enumeración no requiere credenciales; la fuga de hash requiere un login válido.

### f. Remediación
- **Solución Inmediata (*Workaround*):** unificar el mensaje de error a uno genérico (`"Credenciales inválidas"`) y eliminar `password_hash` del cuerpo de respuesta.
- **Solución Permanente:** nunca devolver material de credenciales al cliente; aplicar limitación de intentos (*rate limiting*) y tiempos de respuesta constantes para mitigar enumeración por temporización.

---

## 7.6 Hallazgo VULN-06: Divulgación de la consulta SQL cruda en la respuesta de la API

### a. Clasificación
- **Categoría OWASP Top 10:2025:** `A02:2025 — Security Misconfiguration`
- **Prueba OWASP WSTG v4.2:** `WSTG-ERRH-01 (Testing for Improper Error Handling) / WSTG-INFO-05`
- **Identificador CWE:** `CWE-209: Generation of Error Message Containing Sensitive Information` (relacionado: `CWE-200`)
- **Puntaje y Vector CVSS v3.1:** `5.3 (Medio) — CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:L/I:N/A:N`

### b. Ubicación
- **URL / Endpoint:** `https://yogurjs.iti922.tusandbox.com/api/products`
- **Método HTTP:** `GET` — campo `query` del JSON de respuesta.

### c. Descripción Técnica e Impacto Técnico
La respuesta de `/api/products` incluye un campo `query` con la **sentencia SQL completa ejecutada en el servidor**. Esto expone la estructura interna de la base de datos (tablas, columnas, cláusula `ILIKE`) y confirma directamente el punto de inyección, reduciendo drásticamente el esfuerzo necesario para explotar VULN-01.

### d. Prueba de Concepto (PoC) Paso a Paso
**Petición:** `GET /api/products?q=Web`

**Respuesta (fragmento):**
```json
{"query":"SELECT id, name, kind, price, tax_rate FROM products WHERE name ILIKE '%Web%' ORDER BY name","rows":[{"id":1,"name":"Web hosting","kind":"service","price":120,"tax_rate":13}]}
```

![Evidencia VULN-06: Campo query con sentencia SQL cruda en GET https://yogurjs.iti922.tusandbox.com/api/products?q=zzz](../evidencias/screenshots/conf_products_queryecho_01.png)

**Archivo de evidencia:** `../evidencias/screenshots/conf_products_queryecho_01.png`

### e. Datos o Acceso Obtenido y Condiciones de Reproducibilidad
- **Datos alcanzados:** esquema parcial de la base de datos y confirmación del vector de inyección.
- **Condiciones:** no requiere autenticación.

### f. Remediación
- **Solución Inmediata (*Workaround*):** eliminar el campo `query` de la respuesta en producción.
- **Solución Permanente:** separar entornos; nunca devolver detalles de depuración, consultas ni *stack traces* al cliente; registrar esa información solo en logs internos.

---

# 8. Post-Explotación y Cadenas de Ataque

## 8.1 Análisis de Impacto por Hallazgo Crítico

| Hallazgo | Acceso Inicial | Escalamiento Alcanzado | Persistencia Posible | Datos Accesibles | Impacto CIA (C / I / D) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **VULN-01** | Ninguno (anónimo) | Lectura total de la BD `yogur` | Reutilización de credenciales extraídas | `users`, `clients`, `invoices` completas | **C:** Alto / **I:** Alto / **D:** Bajo |
| **VULN-02** | Cuenta `viewer` | Rol `admin` en `/users` | Cookie `role=admin` persistente | Panel de administración y gestión de usuarios | **C:** Alto / **I:** Alto / **D:** Bajo |
| **VULN-03** | Ninguno (anónimo) | — (acceso horizontal) | — | Todas las facturas (cliente, monto) | **C:** Alto / **I:** Ninguno / **D:** Ninguno |

## 8.2 Diagrama de Cadena de Ataque

La auditoría demostró una cadena completa de compromiso que parte de un atacante **sin credenciales** y culmina en control administrativo:

![Diagrama de la Cadena de Ataque de anónimo a administrador en YogurJS](diagramas/cadena_ataque.png)

**Narrativa:** la divulgación de la consulta (VULN-06) confirma el punto de inyección; la SQLi (VULN-01) extrae la tabla `users`; el hashing débil (VULN-04) revierte las contraseñas al instante; con ellas —o directamente manipulando la cookie `role` (VULN-02)— se obtiene acceso administrativo; y de forma paralela (VULN-03) ya se exponía toda la facturación sin autenticación alguna. El tiempo estimado de ejecución de la cadena completa es inferior a 10 minutos.

---

# 9. Matriz de Vulnerabilidades

## 9.1 Tabla Consolidada de Hallazgos

| ID | Nombre del Hallazgo | Categoría OWASP Top 10:2025 | CWE | CVSS v3.1 | Severidad | Estado |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: |
| **VULN-01** | Inyección SQL no autenticada en `/api/products` | A05:2025 — Injection | CWE-89 | 9.1 | Crítica | Confirmado |
| **VULN-02** | Escalada de privilegios por cookie `role` | A01:2025 — Broken Access Control | CWE-602 | 8.1 | Alta | Confirmado |
| **VULN-03** | IDOR / falta de auth en `/api/invoices/{id}` | A01:2025 — Broken Access Control | CWE-639 | 7.5 | Alta | Confirmado |
| **VULN-04** | Contraseñas en MD5 sin sal | A04:2025 — Cryptographic Failures | CWE-916 | 5.9 | Media | Confirmado |
| **VULN-05** | Fuga de `password_hash` y enumeración en `/api/login` | A07:2025 — Authentication Failures | CWE-204 | 5.3 | Media | Confirmado |
| **VULN-06** | Divulgación de la consulta SQL cruda | A02:2025 — Security Misconfiguration | CWE-209 | 5.3 | Media | Confirmado |

## 9.2 Distribución por Severidad y Categoría

![Gráficos de Distribución de Hallazgos por Severidad y Categoría OWASP Top 10:2025](diagramas/hallazgos_severidad_categoria.png)

- **Por severidad:** 1 Crítica (16.7 %), 2 Altas (33.3 %), 3 Medias (50.0 %), 0 Bajas.
- **Por categoría OWASP Top 10:2025:** A01 (2), A05 (1), A04 (1), A07 (1), A02 (1) → **5 categorías distintas**, cumpliendo el requisito mínimo del enunciado.

---

# 10. Conclusiones y Recomendaciones

## 10.1 Patrones de Debilidad Observados
1. **Confianza en el cliente en arquitecturas Next.js:** el rol se transporta en una cookie manipulable (VULN-02) y la interfaz asume controles que el servidor no aplica. Las rutas de API y Server Actions son endpoints HTTP públicos y deben validar sesión y autorización en cada invocación.
2. **Ausencia de validación y parametrización de entradas:** la concatenación directa en SQL (VULN-01) y el eco de la consulta (VULN-06) revelan que la entrada del usuario llega sin saneamiento al motor de base de datos.
3. **Gestión criptográfica y de credenciales deficiente:** MD5 sin sal (VULN-04) y la exposición de `password_hash` (VULN-05) convierten cualquier fuga en un compromiso total e inmediato.
4. **Falta de defensa en profundidad:** no hay verificación de autenticación en endpoints sensibles (VULN-03) ni mensajes de error genéricos (VULN-05).

## 10.2 Plan de Remediación Priorizado

| Prioridad | Hallazgo(s) a Mitigar | Acción Recomendada | Esfuerzo | Impacto de Mitigación | Plazo Sugerido |
| :---: | :--- | :--- | :---: | :---: | :---: |
| **P1 (Inmediata)** | VULN-01, VULN-03 | Consultas parametrizadas y verificación obligatoria de autenticación/propiedad en todos los endpoints de API | Medio | Crítico | 24 – 72 horas |
| **P1 (Inmediata)** | VULN-02 | Derivar el rol desde la sesión del servidor; eliminar la cookie `role` | Bajo | Crítico | 24 – 72 horas |
| **P2 (Corto Plazo)** | VULN-04, VULN-05 | Migrar a bcrypt/Argon2 + reset de contraseñas; quitar `password_hash` de respuestas y unificar errores de login | Medio | Alto | 1 – 2 semanas |
| **P3 (Mediano Plazo)** | VULN-06 | Eliminar salida de depuración; endurecer cabeceras de seguridad (CSP, HSTS, ocultar `X-Powered-By`) | Bajo | Medio | 2 – 4 semanas |

## 10.3 Mejoras de Arquitectura
- Implementar un **middleware de autorización centralizado** en Next.js que valide sesión y rol antes de ejecutar cualquier Server Action o ruta de API.
- Aplicar **mínimo privilegio** al usuario de base de datos del servicio de catálogo (sin acceso a `users`).
- Incorporar **análisis estático (SAST) y revisión de seguridad** en el pipeline antes de cada despliegue.

---

<!-- PAGEBREAK -->

# 11. Anexos

## Anexo A — Glosario de Términos Técnicos

| Término | Definición |
| :--- | :--- |
| **PTES** | *Penetration Testing Execution Standard*: estándar metodológico de 7 fases para ejecutar auditorías de seguridad profesionales. |
| **OWASP WSTG v4.2** | *Web Security Testing Guide*: guía técnica de OWASP con casos de prueba estandarizados (ej. `WSTG-INPV-05`, `WSTG-ATHZ-04`). |
| **OWASP Top 10:2025** | Clasificación internacional de las 10 categorías de riesgo más críticas en aplicaciones web. |
| **CVSS v3.1** | *Common Vulnerability Scoring System*: métrica estándar de 0.0 a 10.0 que cuantifica severidad según vector de ataque e impacto CIA. |
| **CWE** | *Common Weakness Enumeration*: catálogo estándar que identifica la causa raíz de una debilidad de software (ej. `CWE-89`). |
| **SQLi** | Inyección SQL: vulnerabilidad que permite alterar consultas a la base de datos mediante entrada no parametrizada. |
| **IDOR** | *Insecure Direct Object Reference*: acceso no autorizado a registros de otros usuarios cambiando un identificador directo (ej. `/api/invoices/1`). |
| **RBAC** | *Role-Based Access Control*: modelo de control de acceso basado en los roles asignados a cada usuario. |
| **RSC / Server Actions** | *React Server Components* y acciones de servidor en Next.js que exponen endpoints HTTP internos (`Next-Action`). |
| **MD5 sin sal** | Algoritmo criptográfico obsoleto y rápido, vulnerable a diccionarios y tablas *rainbow*; inadecuado para contraseñas. |
| **Workaround vs. Permanente** | Contención temporal rápida para reducir exposición inmediata frente a la eliminación estructural de la causa raíz. |

## Anexo B — Salidas Relevantes de Herramientas

### B.1 Extracto de Reconocimiento Nmap (`evidencias/tool_outputs/nmap_scan.txt`)
```text
PORT    STATE SERVICE  VERSION
80/tcp  open  http     nginx
443/tcp open  ssl/http nginx
|_http-title: YogurJS
| http-headers:
|   Server: nginx
|   X-Powered-By: Next.js
|   Vary: rsc, next-router-state-tree, next-router-prefetch
| ssl-cert: Subject: commonName=*.iti922.tusandbox.com
| Issuer: commonName=E8/organizationName=Let's Encrypt (ECDSA 256 bits)
```

### B.2 Sesión Exportada de OWASP ZAP (`evidencias/burp_zap/`)
- **Archivos en repositorio:** `yogurjs.session` (+ `.data`, `.properties`, `.script`), `reporte_zap.html` e `history_zap.har`.
- **Cobertura interceptada (14 transacciones HTTP):** reconocimiento inicial (`/login`, `/dashboard`), eco de consulta y SQLi en `/api/products` (VULN-06, VULN-01), enumeración de facturas `/api/invoices/1` (VULN-03), enumeración y fuga de `password_hash` en `/api/login` (VULN-05), y comparación de respuesta `307` vs. `200` en `/users` al modificar la cookie `role` (VULN-02).

## Anexo C — Desglose de Cálculos CVSS v3.1

| ID | AV | AC | PR | UI | S | C | I | A | Puntaje | Justificación Clave |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **VULN-01** | N | L | N | N | U | H | H | N | **9.1** | Remoto sin login, acceso completo al esquema `yogur`; `A:N` por DoS fuera de alcance. |
| **VULN-02** | N | L | L | N | U | H | H | N | **8.1** | Requiere cuenta mínima (`PR:L`), eleva a administrador completo en `/users`. |
| **VULN-03** | N | L | N | N | U | H | N | N | **7.5** | Remoto sin login; lectura directa de facturas de clientes (`C:H`, solo lectura). |
| **VULN-04** | N | H | N | N | U | H | N | N | **5.9** | Requiere obtener previamente los hashes (`AC:H`); compromete todas las cuentas. |
| **VULN-05** | N | L | N | N | U | L | N | N | **5.3** | Enumeración sin login + exposición parcial de hash en respuesta autenticada (`C:L`). |
| **VULN-06** | N | L | N | N | U | L | N | N | **5.3** | Divulgación de sentencia SQL interna y estructura de columnas sin autenticación (`C:L`). |

## Anexo D — Scripts de PoC Reproducibles

- **`evidencias/poc_scripts/poc_all.sh`:** script Bash consolidado de **solo lectura** (no destructivo) que reproduce en orden determinista las 6 vulnerabilidades (VULN-06, VULN-01, VULN-04, VULN-03, VULN-05 y VULN-02) contra `https://yogurjs.iti922.tusandbox.com`. Salida de referencia guardada en `evidencias/tool_outputs/poc_all_output.txt`.
- **`evidencias/poc_scripts/login_try.sh`:** script auxiliar de verificación de autenticación y cookies de sesión.

## Anexo E — Resumen Cronológico de la Bitácora (`bitacora/lab_notebook.md`)

| Fecha y Hora | Fase / WSTG | Prueba Ejecutada | Resultado |
| :--- | :--- | :--- | :--- |
| `2026-11-30 14:15` | PTES-F1 | Definición de alcance autorizado y arranque de VM (`vagrant up`) | Completado (`HTTP 200`) |
| `2026-11-30 14:40` | WSTG-INFO-02/08 | Escaneo Nmap puertos 80/443, TLS Let's Encrypt y cabeceras Next.js | Completado (`nmap_scan.txt`) |
| `2026-11-30 15:05` | WSTG-INFO-03 | Verificación de `/robots.txt`, `/sitemap.xml` y `/.well-known/` | Negativo (sin fuga) |
| `2026-11-30 15:15` | WSTG-ATHZ-01 | Acceso anónimo directo a `/dashboard` y `/users` sin cookies | Negativo (`HTTP 307` a `/login`) |
| `2026-11-30 15:20` | WSTG-INFO-05 | Inspección de bundles `/_next/static/chunks/*.js` | Descubiertas rutas `/api/*` y `/users` |
| `2026-11-30 16:05` | WSTG-ERRH-01 | Prueba de respuesta en `/api/products?q=` | **VULNERABLE** (VULN-06) |
| `2026-11-30 16:20` | WSTG-INPV-05 | Prueba de inyección SQL en `/api/products?q=` (`version()`, `users`, `clients`) | **VULNERABLE** (VULN-01) |
| `2026-11-30 17:00` | WSTG-CRYP | Análisis offline de hashes `password_hash` (MD5 sin sal) | **VULNERABLE** (VULN-04) |
| `2026-11-30 17:15` | WSTG-ATHZ-04 | Enumeración de `/api/invoices/{1..5}` sin cookies | **VULNERABLE** (VULN-03) |
| `2026-11-30 17:30` | WSTG-ATHN-03 | Pruebas de enumeración y respuesta JSON en `/api/login` | **VULNERABLE** (VULN-05) |
| `2026-11-30 17:45` | WSTG-ATHZ-02/03 | Sesión `viewer` + modificación de cookie `role=admin` hacia `/users` | **VULNERABLE** (VULN-02) |
| `2026-12-04 20:33` | PTES-F4/F5 | Reproducción e intercepción de las 6 vulnerabilidades en OWASP ZAP | Completado (`yogurjs.session`) |

## Anexo F — Contribuciones por Integrante

| Integrante | Rol Principal | Contribuciones Documentadas (Pruebas, Informes y Git) |
| :--- | :--- | :--- |
| **Daniel Saborio** | Líder Técnico | Configuración de entorno Vagrant, reconocimiento (Nmap y bundles JS), verificación y explotación de VULN-01 a VULN-06, desarrollo de `poc_all.sh`, capturas técnicas y redacción del Informe Técnico. |
| **Alejandro Cordero** | Líder de Impacto y Negocio | Definición de alcance y reglas de engagement, registro de bitácora, captura y exportación de sesión OWASP ZAP, modelado de amenazas, análisis de impacto CIA/negocio (Ley 8968), cálculos CVSS y redacción del Informe Ejecutivo. |
