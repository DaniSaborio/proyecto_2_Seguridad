> **AVISO DE CONTEXTO Y AUTORIZACIÓN (ENTORNO DE LABORATORIO EDUCATIVO)**
> * **Propósito:** Ejercicio académico oficial de la **Universidad Técnica Nacional (UTN)** para el curso *ITI-922: Seguridad de TI II*.
> * **Entorno Aislado (Sandbox Local):** Todas las pruebas se realizan exclusivamente contra una máquina virtual local desplegada con Vagrant/VirtualBox en una red privada *host-only* (`192.168.56.80`), sin conexión ni impacto en sistemas externos o de producción.
> * **Objetivos Autorizados:** Aplicaciones web **intencionalmente vulnerables** creadas específicamente por estudiantes para fines de evaluación defensiva y aprendizaje de remediación (OWASP WSTG v4.2 / OWASP Top 10:2025).
> * **Alcance Estricto:** Está estrictamente prohibido ejecutar pruebas fuera de la aplicación asignada dentro de la máquina virtual local. El objetivo final es documentar hallazgos, analizar el impacto y redactar recomendaciones de remediación.

---

# Universidad Técnica Nacional
**Carrera:** Ingeniería del Software  
**Curso:** ITI-922, Seguridad de TI II  
**Profesor:** Misael Matamoros Soto (<mmatamoros@utn.ac.cr>)  
**Evaluación:** 2° PROYECTO (25%)  
**Fecha de entrega:** Ver en Campus Virtual  

---

## Descripción general

Cada pareja realizará una auditoría de seguridad mediante *pentesting* de caja negra sobre una de las aplicaciones web intencionalmente vulnerables que construyeron sus compañeros en el Proyecto 1. La pareja actúa como un equipo de consultores externos contratado para evaluar esa aplicación, sin acceso a su código ni a su servidor.

Las ocho aplicaciones corren dentro de una única máquina virtual, la **caja negra**, que el profesor entrega lista para ejecutarse con `vagrant up`. Cada aplicación responde en su propio subdominio HTTPS de `iti922.tusandbox.com` (resuelto localmente a `192.168.56.80`).

El trabajo sigue el estándar **PTES** (*Penetration Testing Execution Standard*) como marco del proceso y la **OWASP Web Security Testing Guide (WSTG) v4.2** para las pruebas. Los hallazgos se clasifican contra el **OWASP Top 10:2025**. El proyecto termina con dos informes y una defensa:

- Un **informe técnico** para el equipo de desarrollo y de seguridad.
- Un **informe ejecutivo** para la alta gerencia.
- Una **defensa presencial** con demostración en vivo.

---

## Objetivos de aprendizaje

### Técnicos
1. Aplicar las 7 fases de PTES a una aplicación web real cuyo diseño interno se desconoce.
2. Ejecutar pruebas con las técnicas de la OWASP WSTG v4.2 y clasificar los hallazgos con el OWASP Top 10:2025.
3. Usar herramientas profesionales (Burp Suite o OWASP ZAP, Nmap, SQLMap, ffuf o Gobuster, entre otras) como apoyo al análisis manual, no como sustituto.
4. Demostrar la viabilidad y el impacto de cada hallazgo con una prueba de concepto (PoC) reproducible.
5. Calificar el riesgo de cada hallazgo con CVSS v3.1 o v4.0 y mapearlo a su CWE.

### De documentación y comunicación
1. Documentar hallazgos con evidencia verificable: peticiones y respuestas HTTP, capturas, bitácora y pasos de reproducción.
2. Redactar un informe técnico con recomendaciones de remediación concretas y priorizadas.
3. Traducir los riesgos técnicos a impacto de negocio para una audiencia no técnica.

### Éticos y profesionales
1. Respetar un alcance autorizado y unas reglas de *engagement* escritas, como en un contrato real.
2. Trabajar en pareja con una distribución equitativa de las pruebas y de la documentación.

---

## Instrucciones generales

- El proyecto se realiza en parejas (pueden ser las mismas del Proyecto 1).
- **Distribución de roles sugerida:** una persona lidera las pruebas técnicas y el informe técnico, y la otra el análisis de impacto y el informe ejecutivo. Ambas participan en las pruebas y en ambos informes.
- Está prohibido copiar trabajos. Todo intento de fraude o plagio se sanciona con todo el peso del reglamento institucional.
- Las fechas de solicitud de la aplicación, de entrega y de defensa se publican en el Campus Virtual.
- Los rubros pueden establecer requisitos adicionales a los de este enunciado, cada uno con su propio peso.

---

## Alcance del proyecto

### Asignación de la aplicación objetivo
Cada pareja audita una sola aplicación, distinta de la que desarrolló en el Proyecto 1. La asignación funciona por orden de llegada:

1. La pareja solicita la aplicación por el medio que indique el profesor en el Campus, con una primera y una segunda opción.
2. Cada aplicación se asigna a la primera pareja que la pida. Hay 8 aplicaciones y 8 parejas, así que ninguna se repite.
3. No se puede solicitar la aplicación propia. Si las opciones de la pareja ya están tomadas, el profesor le asigna una de las restantes.
4. La asignación es definitiva una vez publicada.

### Catálogo de aplicaciones

| Aplicación | URL | Giro del negocio |
| :--- | :--- | :--- |
| **StreamPulse** | `https://streampulse.iti922.tusandbox.com` | Plataforma de streaming de audio y contenido |
| **FebruaryShop** | `https://februaryshop.iti922.tusandbox.com` | Tienda en línea de cuidado de la piel |
| **Espresso Exploit** | `https://espresso.iti922.tusandbox.com` | Tienda en línea de café costarricense |
| **Biblioteca** | `https://biblioteca.iti922.tusandbox.com` | Gestión de catálogo y préstamos de libros |
| **Room 404** | `https://room404.iti922.tusandbox.com` | Reservas de hotel |
| **Tienda** | `https://tienda.iti922.tusandbox.com` | Tienda en línea de artículos de tecnología |
| **VulnShop** | `https://vulnshop.iti922.tusandbox.com` | Tienda en línea |
| **YogurJS** | `https://yogurjs.iti922.tusandbox.com` | Sistema administrativo con roles de usuario |

### Modalidad: caja negra
La pareja evalúa la aplicación desde la perspectiva de un atacante externo.

#### Conocimiento permitido
- La URL de la aplicación asignada y su giro de negocio.
- Las cuentas que la pareja cree por sí misma mediante las funciones de la aplicación (por ejemplo, el registro). Si la aplicación no ofrece registro público, el profesor entrega a la pareja una cuenta de bajo privilegio.
- Lo que la pareja descubra mediante las pruebas, incluido el código que obtenga al explotar una vulnerabilidad, siempre que documente la cadena de explotación que lo hizo posible.

#### Conocimiento no permitido
- El repositorio, el README, el catálogo de vulnerabilidades o los materiales de defensa del Proyecto 1 de la aplicación asignada.
- Pistas, credenciales o explicaciones de los autores de la aplicación (aplica en ambos sentidos: el grupo autor tampoco puede darlas).
- El acceso directo al sistema operativo, al disco o a la consola de la máquina virtual (ver *Reglas de engagement*).

#### Fuera de alcance
- Las otras siete aplicaciones de la caja negra.
- La infraestructura de la caja: el proxy inverso, el sistema operativo, Docker y la máquina virtual.
- Cualquier sistema fuera de la caja negra, incluidos la red de la universidad, los equipos de los compañeros y el dominio `tusandbox.com` en Internet.

---

## Entorno de pruebas

### La caja negra
El profesor entrega un archivo `Vagrantfile`. Al ejecutar `vagrant up`, Vagrant descarga la caja (unos 2–3 GB, solo la primera vez) y levanta una máquina Debian con las 8 aplicaciones. La máquina queda en la red *host-only* de VirtualBox con la IP fija **`192.168.56.80`**.

El estudiante solo ve lo que el proxy publica en el puerto `443`; cada subdominio lleva a una aplicación distinta.

#### Requisitos del equipo anfitrión

| Requisito | Mínimo |
| :--- | :--- |
| VirtualBox | 7.0 o superior |
| Vagrant | 2.4 o superior |
| Memoria libre para la caja | 4 GB |
| Disco libre | 10 GB |
| Procesador | x86-64 (Intel o AMD) |

> **Nota:** Las Mac con procesador Apple Silicon (M1 a M4) no pueden ejecutar la caja en VirtualBox. Si un integrante tiene ese equipo, la pareja usa la máquina del otro integrante o una del laboratorio.

#### Comandos útiles
- `vagrant up`: levanta la caja.
- `vagrant halt`: la apaga.
- `vagrant destroy -f && vagrant up`: la reconstruye desde cero (útil para volver al estado inicial si una prueba dañó los datos de la aplicación).

La caja no permite `vagrant ssh` ni ningún acceso de consola. Es parte del ejercicio: todo se hace a través de HTTP y HTTPS.

### Nombres de dominio y HTTPS
El DNS público ya resuelve `*.iti922.tusandbox.com` a `192.168.56.80`, así que no hace falta configurar nada. Los sitios usan un certificado TLS válido emitido por Let's Encrypt.

Algunos routers domésticos bloquean respuestas DNS que apuntan a IPs privadas. Si `ping streampulse.iti922.tusandbox.com` no resuelve, agregue estas líneas al archivo `hosts` del equipo anfitrión (`/etc/hosts` en Linux y macOS, `C:\Windows\System32\drivers\etc\hosts` en Windows):

```text
192.168.56.80 streampulse.iti922.tusandbox.com februaryshop.iti922.tusandbox.com
192.168.56.80 espresso.iti922.tusandbox.com biblioteca.iti922.tusandbox.com
192.168.56.80 room404.iti922.tusandbox.com tienda.iti922.tusandbox.com
192.168.56.80 vulnshop.iti922.tusandbox.com yogurjs.iti922.tusandbox.com
```

### Sistema atacante
- **Recomendado:** Kali Linux, en VirtualBox o instalado. Alternativas: Parrot Security OS o cualquier Linux con las herramientas instaladas.
- Si Kali corre como máquina virtual, agréguele un adaptador conectado a la misma red *host-only* de VirtualBox (por lo general `vboxnet0`, `192.168.56.0/24`) para que alcance la caja.
- Configure Burp Suite o OWASP ZAP como proxy interceptor e instale su certificado de CA en el navegador de pruebas.

### Verificación del entorno
Antes de iniciar las pruebas, confirme:
- [ ] La caja levantó y la aplicación asignada abre en el navegador con candado válido.
- [ ] El sistema atacante alcanza `192.168.56.80`.
- [ ] Burp Suite o ZAP intercepta el tráfico HTTPS de la aplicación.
- [ ] La bitácora de pruebas y el repositorio Git están creados.

---

## Reglas de engagement y conducta ética

Estas reglas forman parte del contrato simulado. Su incumplimiento se trata con el mismo peso que el plagio.

### Permitido
- Cualquier técnica de prueba web contra la aplicación asignada, a través de su URL: manual, con proxy interceptor o con escáneres automatizados.
- Explotar las vulnerabilidades encontradas y, si se obtiene ejecución de comandos, hacer post-explotación dentro del contenedor de esa aplicación.
- Reconstruir la caja con `vagrant destroy -f && vagrant up` cuantas veces haga falta.

### Prohibido
- Abrir, montar o inspeccionar el disco virtual de la caja, o leer su memoria, fuera de los mecanismos que ofrecen las aplicaciones.
- Intentar obtener consola de la máquina virtual: GRUB, modo de recuperación, `VBoxManage` u otra vía.
- Atacar el proxy inverso, Docker, el sistema operativo de la caja o las otras siete aplicaciones. Esto incluye intentar salir del contenedor hacia el anfitrión.
- Usar ataques de denegación de servicio o pruebas que dejen la aplicación inutilizable de forma intencional.
- Consultar el material del Proyecto 1 de la aplicación asignada o pedir ayuda a sus autores.
- Usar estas herramientas contra cualquier sistema fuera de la caja negra: sistemas de la universidad, sitios de terceros o equipos de compañeros.

> **Consecuencias:** Una falta a estas reglas puede implicar la nota mínima en el proyecto, la reprobación del curso y las acciones disciplinarias del reglamento institucional. El uso no autorizado de herramientas de ataque contra sistemas reales puede constituir delito según la legislación costarricense.

---

## Metodología de trabajo

La pareja sigue las **7 fases de PTES** en orden. Cada fase deja un producto que se incluye en el informe técnico.

| Fase PTES | Actividades clave | Técnicas WSTG | Producto para el informe |
| :--- | :--- | :--- | :--- |
| **1. Pre-engagement** | Definir objetivos, alcance, reglas y ventana de pruebas a partir de este enunciado | — | Documento de alcance y reglas |
| **2. Intelligence Gathering** | Mapear páginas y endpoints, identificar tecnologías, enumerar entradas, revisar archivos expuestos, entender el login y las sesiones | `WSTG-INFO`, `WSTG-CONF` | Mapa de la aplicación y tabla de puntos de entrada |
| **3. Threat Modeling** | Identificar activos, vectores de ataque y amenazas probables según el OWASP Top 10:2025 | — | Matriz de activos vs. amenazas y diagrama de superficie de ataque |
| **4. Vulnerability Analysis** | Probar cada funcionalidad contra las categorías de la WSTG y registrar cada hallazgo con ubicación y evidencia preliminar | `WSTG-ATHN`, `-AUTHZ`, `-SESS`, `-INPV`, `-ERRH`, `-CRYP`, `-BUSL`, `-CLNT` | Lista de hallazgos candidatos |
| **5. Exploitation** | Confirmar cada hallazgo con una PoC controlada y documentar payload, pasos, capturas y resultado | Según el hallazgo | PoC reproducible por vulnerabilidad |
| **6. Post-Exploitation** | Evaluar escalamiento de privilegios, datos accesibles, persistencia y cadenas de ataque, sin salir del contenedor de la aplicación | — | Análisis de impacto por vulnerabilidad crítica |
| **7. Reporting** | Calificar con CVSS, priorizar la remediación y redactar ambos informes | — | Informe técnico e informe ejecutivo |

**Requisito mínimo:** identificar, explotar y documentar **al menos 5 vulnerabilidades de 5 categorías distintas del OWASP Top 10:2025**. Los falsos positivos de escáneres no cuentan.

### Herramientas
- **Obligatorias:** Burp Suite Community u OWASP ZAP, las herramientas de desarrollador del navegador y Nmap.
- **Sugeridas:** SQLMap, ffuf o Gobuster, Nikto, WhatWeb, Hydra, cURL, `jwt_tool` y CyberChef.

---

## Bitácora y evidencias

Documente el proceso mientras ocurre, no al final. La bitácora es la evidencia principal de que el trabajo fue de caja negra.

- **Bitácora (`bitacora/lab_notebook.md`):** fecha y hora, prueba, comando o payload y resultado, incluidas las pruebas fallidas.  
  *Ejemplo:* `[2026-11-24 14:35] Payload ' OR '1'='1 en /login → VULNERABLE (login_sqli_01.png)`.
- **Capturas:** legibles, con la URL completa visible y nombradas como `[modulo]_[vuln]_[numero].png`.
- **Proyecto exportado de Burp o sesión de ZAP:** con el historial de las peticiones relevantes.
- **Salidas de herramientas y scripts de PoC:** en `evidencias/`.

### Estructura sugerida del repositorio

```text
proyecto2_pentesting/
├── bitacora/
│   └── lab_notebook.md
├── evidencias/
│   ├── screenshots/
│   ├── burp_zap/
│   ├── tool_outputs/
│   └── poc_scripts/
└── informes/
    ├── informe_tecnico.md
    ├── informe_tecnico.pdf
    └── informe_ejecutivo.pdf
```

---

## Entregables

| Entregable | Peso en el proyecto | Audiencia | Formato |
| :--- | :---: | :--- | :--- |
| **Informe técnico** | 50 % | Equipo de desarrollo y de seguridad | Markdown y PDF, 15–25 páginas sin anexos |
| **Informe ejecutivo** | 30 % | Alta gerencia, sin formación técnica | PDF, máximo 5 páginas sin portada |
| **Defensa presencial** | 20 % | Profesor y clase | 15 minutos con demostración en vivo |

### Informe técnico
Debe permitir que otro profesional entienda qué se hizo, qué se encontró, cómo se explotó y cómo se corrige. **Estructura obligatoria:**

1. **Portada.**
2. **Resumen ejecutivo técnico (1–2 páginas):** hallazgos por severidad, los más críticos y la conclusión sobre la postura de seguridad.
3. **Alcance y reglas de engagement (2–3 páginas):** objetivos, URL y funcionalidades en alcance, cuentas usadas, técnicas permitidas y prohibidas, ventana de pruebas, limitaciones y suposiciones.
4. **Metodología (2–3 páginas):** PTES y WSTG, cómo se aplicó cada fase y una tabla de herramientas con versión, propósito y fase.
5. **Reconocimiento (3–5 páginas):** mapa de la aplicación, *fingerprinting* tecnológico, tabla de puntos de entrada (ID, tipo, ubicación, método, parámetros, autenticación requerida), mecanismos de autenticación y sesión, y archivos expuestos.
6. **Modelado de amenazas (2–3 páginas):** tabla de activos críticos, vectores de ataque, amenazas priorizadas y diagrama de superficie de ataque.
7. **Análisis detallado de vulnerabilidades (8–12 páginas).** Por cada hallazgo:
   - a. **Clasificación:** categoría OWASP Top 10:2025, prueba WSTG, CWE y puntaje CVSS con su vector.
   - b. **Ubicación:** funcionalidad, URL, parámetro y método HTTP.
   - c. **Descripción técnica e impacto técnico.**
   - d. **PoC paso a paso**, con la petición y la respuesta HTTP completas y las capturas.
   - e. **Datos o acceso obtenido** y condiciones de reproducibilidad.
   - f. **Remediación:** solución inmediata (*workaround*) y solución permanente.
8. **Post-explotación (3–5 páginas):** por cada hallazgo crítico, acceso inicial, escalamiento, persistencia, datos accesibles e impacto en confidencialidad, integridad y disponibilidad. Incluya las cadenas de ataque con su diagrama.
9. **Matriz de vulnerabilidades (1–2 páginas):** tabla consolidada (ID, nombre, categoría, CWE, CVSS, severidad, estado) y gráficos por severidad y por categoría.
10. **Conclusiones y recomendaciones (3–4 páginas):** patrones observados, plan de remediación priorizado (prioridad, esfuerzo, impacto, plazo) y mejoras de arquitectura.
11. **Anexos:** glosario, logs relevantes, scripts de PoC, cálculos CVSS, bitácora completa y contribuciones de cada integrante.

### Informe ejecutivo
Comunica los hallazgos en términos de riesgo para el negocio, sin jerga técnica innecesaria y con visualizaciones. **Estructura obligatoria:**

1. **Portada.**
2. **Resumen ejecutivo (1 página máximo):** qué se auditó y por qué, los hallazgos principales y la recomendación general.
3. **Postura de seguridad (1 página):** calificación tipo semáforo justificada, distribución de hallazgos por severidad y comparación con el OWASP Top 10.
4. **Principales riesgos para el negocio (1–2 páginas):** los 5 riesgos más importantes. Para cada uno: nombre no técnico, escenario de ataque narrado, impacto financiero, reputacional, legal y operacional, probabilidad, nivel de riesgo en una matriz probabilidad × impacto y acción requerida.
5. **Plan de acción recomendado (1 página).**
6. **Conclusión y próximos pasos (media página a 1 página).**

### Repositorio
- Repositorio Git privado en GitHub o GitLab, compartido solo con la pareja y con el profesor.
- Commits frecuentes y descriptivos de ambos integrantes durante todo el proyecto, no solo al final.
- Incluye la bitácora, las evidencias, los scripts de PoC y las versiones finales de ambos informes en PDF.
- No incluye credenciales reales, datos personales reales ni evidencias de sistemas fuera del alcance.

### Defensa del proyecto
La defensa es presencial, ante la clase y el profesor, en la fecha del cronograma del curso. Dura **15 minutos** por pareja:

- **Resumen de la auditoría (3 min):** alcance, metodología y postura de seguridad encontrada.
- **Demostración en vivo (8 min):** explotación de al menos 2 hallazgos y una cadena de ataque, si la hay, sobre una caja recién levantada.
- **Preguntas (4 min):** del profesor y del grupo autor de la aplicación.

El grupo autor asiste a la defensa de su aplicación y puede señalar hallazgos que no se encontraron. Esos hallazgos no restan puntos, pero sirven para discutir la cobertura de las pruebas. Ambos integrantes de la pareja presentan y responden.

---

## Rubros de calificación

El proyecto vale **25 %** de la nota del curso y se califica sobre **100 puntos**. Cada criterio se evalúa en 5 niveles: 0 %, 25 %, 50 %, 75 % y 100 % de sus puntos.

| Criterio | Puntos | Nivel 5 (100 %) | Nivel 3 (50 %) | Nivel 1 (0 %) |
| :--- | :---: | :--- | :--- | :--- |
| **1. Metodología, alcance y control de versiones** | 10 | Fase 1 de PTES impecable. Bitácora continua que evidencia el trabajo de caja negra. Git con aportes de ambos durante todo el proyecto | Alcance definido, pero omite reglas. Bitácora escrita al final. Git básico | Sin metodología, bitácora ni Git |
| **2. Reconocimiento y modelado de amenazas** | 10 | Mapa completo de la aplicación. Matriz de activos vs. amenazas y diagrama de superficie de ataque profesionales | Fingerprinting hecho. Modelado superficial sin matriz de activos | Sin evidencia de reconocimiento |
| **3. Análisis de vulnerabilidades y explotación** | 20 | 5 o más hallazgos de categorías distintas, clasificados con OWASP Top 10:2025, CWE y CVSS con vector. PoC reproducibles paso a paso | Explota vulnerabilidades, pero no cubre 5 categorías distintas. Capturas pobres | Menos de 2 hallazgos, o falsos positivos |
| **4. Post-explotación, remediación y anexos** | 10 | Análisis profundo de impacto y cadenas de ataque. Remediación priorizada (workaround vs. permanente). Anexos completos | Impacto superficial. Recomendaciones sin priorizar | Sin análisis de post-explotación |
| **5. Enfoque de negocio y traducción de riesgos** | 15 | Traduce los riesgos a impacto financiero, legal y reputacional con una narrativa efectiva | Intenta traducir al negocio, pero sin estimar el impacto | Copia del informe técnico o jerga excesiva |
| **6. Calidad ejecutiva y visualización** | 15 | Diseño conciso. Semáforo, gráfico de severidad y matriz de riesgo claros. Comunica la urgencia | Estructura correcta con gráficos básicos. Postura sin justificar | Formato pobre o extensión excesiva |
| **7. Defensa oral y dominio técnico** | 20 | Demostración en vivo impecable. Ambos dominan lo técnico y lo de negocio | Aceptable, con dudas al responder o desequilibrio entre integrantes | No se presenta o solo lee |
| **Total** | **100** | | | |