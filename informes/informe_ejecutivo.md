# 1. Portada

**UNIVERSIDAD TÉCNICA NACIONAL**  
**Carrera:** Ingeniería del Software | **Curso:** ITI-922 — Seguridad de TI II  
**Profesor:** Misael Matamoros Soto (<mmatamoros@utn.ac.cr>)  

---

## INFORME EJECUTIVO DE EVALUACIÓN DE RIESGOS DE CIBERSEGURIDAD
### Plataforma de Facturación y Administración **YogurJS**

**Preparado para:** Alta Gerencia y Comité Directivo de YogurJS  
**Equipo Consultor:** Daniel Saborio & Alejandro Cordero  
**Fecha:** 1 de diciembre de 2026  

*(Nota: La extensión máxima permitida para este documento es de 5 páginas sin contar esta portada).*

---

# 2. Resumen Ejecutivo (Máximo 1 página)

## ¿Qué se evaluó y por qué?
Se llevó a cabo una evaluación independiente de ciberseguridad sobre la plataforma de facturación para pequeñas empresas **YogurJS** (`https://yogurjs.iti922.tusandbox.com`). El objetivo del ejercicio fue simular el comportamiento de un atacante externo sin conocimiento interno del sistema para identificar riesgos que pudieran comprometer la integridad de la facturación, la confidencialidad de los clientes o la continuidad operativa del negocio.

## Hallazgos Principales
Durante la auditoría se confirmaron **6 debilidades de seguridad** distribuidas en **5 categorías internacionales de riesgo (OWASP Top 10:2025)**. Lo más grave: un atacante **sin ninguna cuenta ni contraseña** logró, en menos de 10 minutos, extraer toda la base de datos y tomar control administrativo del sistema. Las brechas identificadas permitirían a un actor malintencionado:
1. **Robar toda la base de datos del negocio:** obtener la lista completa de clientes (con su cédula jurídica y contacto), todas las facturas y las contraseñas de los usuarios, sin necesidad de iniciar sesión.
2. **Suplantar al administrador del sistema:** descifrar las contraseñas y hacerse pasar por la cuenta administrativa para gestionar usuarios y datos a voluntad.
3. **Consultar facturas ajenas libremente:** ver las facturas de cualquier empresa cliente (nombre y monto) simplemente cambiando un número en la dirección web.

## Recomendación General
Se recomienda **suspender el paso a producción / aplicar un plan de contención urgente de 72 horas** enfocado en corregir los controles de acceso y autenticación antes de exponer la plataforma a clientes reales.

---

# 3. Postura de Seguridad (1 página)

## 3.1 Calificación Global (Semáforo de Riesgo)

> 🔴 **POSTURA DE SEGURIDAD: CRÍTICA (ROJO)**  
> **Justificación Ejecutiva:** Aunque la plataforma cuenta con cifrado de comunicaciones (HTTPS válido) y redirige a los usuarios hacia una pantalla de inicio de sesión, los controles internos que resguardan las operaciones de facturación y la separación de roles administrativos presentan debilidades críticas de fácil aprovechamiento que exponen directamente los activos financieros y datos de clientes.

## 3.2 Distribución de Hallazgos por Nivel de Riesgo

| Nivel de Riesgo | Cantidad | Impacto para el Negocio |
| :--- | :---: | :--- |
| 🔴 **Crítico** | 1 | Compromiso total de datos financieros o control administrativo del sistema |
| 🟠 **Alto** | 2 | Manipulación de facturas, acceso cruzado entre cuentas o fraude operativo |
| 🟡 **Medio** | 3 | Exposición parcial de información comercial o debilidades de configuración |
| 🟢 **Bajo** | 0 | Oportunidades de mejora preventiva en la plataforma |

## 3.3 Comparación con el Estándar Internacional OWASP Top 10:2025
La auditoría reveló exposición en 5 de las 10 categorías de mayor riesgo para aplicaciones web a nivel mundial, destacándose fallas en el **Control de Acceso**, **Validación de Entradas**, **Autenticación de Usuarios**, **Diseño de Reglas de Negocio** y **Configuración de Seguridad**.

---

# 4. Principales Riesgos para el Negocio (1 a 2 páginas)

## 4.1 Matriz de Probabilidad × Impacto

| Probabilidad \ Impacto | Bajo | Moderado | Alto | Catastrófico |
| :--- | :---: | :---: | :---: | :---: |
| **Alta** | Medio | Alto | 🔴 **Riesgo 3, 4** | 🔴 **Riesgo 1, 2** |
| **Media** | Bajo | 🟡 **Riesgo 5** | Alto | Crítico |
| **Baja** | Bajo | Bajo | Medio | Alto |

## 4.2 Detalle de los 5 Riesgos Principales

### Riesgo 1: Robo Total de la Base de Datos del Negocio *(Hallazgo técnico VULN-01 — Inyección SQL)*
- **Escenario de Ataque:** a través del buscador de productos del portal, un atacante **sin cuenta** introduce instrucciones especiales que engañan al sistema para que entregue el contenido completo de la base de datos: la lista de clientes con su cédula jurídica, todas las facturas y las contraseñas de los usuarios.
- **Impacto Financiero:** exposición de toda la cartera de clientes y montos facturados; costo de notificación, investigación forense y posibles multas.
- **Impacto Reputacional:** pérdida inmediata de la confianza de las pequeñas empresas que delegan su facturación en YogurJS; es un evento difícil de comunicar sin dañar la marca.
- **Impacto Legal y Regulatorio:** incumplimiento de la **Ley N.° 8968** (Protección de Datos Personales de Costa Rica) por fuga de datos personales y fiscales de los clientes.
- **Impacto Operacional:** necesidad de rotar todas las contraseñas y auditar la integridad de los datos.
- **Probabilidad:** Alta | **Nivel de Riesgo:** 🔴 Crítico
- **Acción Requerida:** corregir de inmediato la forma en que el sistema construye sus consultas de datos (solución técnica P1).

### Riesgo 2: Suplantación de la Cuenta de Administrador *(VULN-02 y VULN-04)*
- **Escenario de Ataque:** una vez obtenidas las contraseñas (que están protegidas con un método obsoleto y fácil de descifrar), o incluso con una cuenta básica modificando un valor en su navegador, el atacante se convierte en **administrador** del sistema y puede gestionar usuarios y datos.
- **Impacto Financiero:** control total sobre la facturación; posibilidad de crear, alterar o eliminar registros con fines fraudulentos.
- **Impacto Reputacional:** un tercero operando como administrador compromete la credibilidad de toda la plataforma.
- **Impacto Legal:** responsabilidad por accesos no autorizados y alteración de registros contables de los clientes.
- **Impacto Operacional:** necesidad de reconstruir la confianza en todas las cuentas y revisar todos los cambios recientes.
- **Probabilidad:** Alta | **Nivel de Riesgo:** 🔴 Crítico
- **Acción Requerida:** que el sistema determine el nivel de cada usuario internamente (no confiando en datos del navegador) y adoptar un método moderno de protección de contraseñas.

### Riesgo 3: Consulta No Autorizada de Facturas de Otros Clientes *(VULN-03 — IDOR)*
- **Escenario de Ataque:** cualquier persona, **sin iniciar sesión**, puede ver las facturas de todas las empresas clientes simplemente cambiando un número en la dirección web (factura 1, 2, 3…).
- **Impacto Financiero:** exposición de montos y relaciones comerciales que la competencia o un tercero podría aprovechar.
- **Impacto Reputacional:** percepción de que la plataforma no protege la información confidencial de sus clientes.
- **Impacto Legal:** divulgación de datos comerciales y personales (Ley N.° 8968).
- **Impacto Operacional:** revisión de qué información pudo haber sido consultada.
- **Probabilidad:** Alta | **Nivel de Riesgo:** 🟠 Alto
- **Acción Requerida:** exigir inicio de sesión y verificar que cada usuario solo vea sus propias facturas.

### Riesgo 4: Debilidad en la Protección de las Contraseñas *(VULN-04 y VULN-05)*
- **Escenario de Ataque:** las contraseñas se guardan con una técnica anticuada que permite recuperarlas al instante, y el sistema incluso llega a mostrar datos de la contraseña en algunas respuestas. Esto multiplica el daño de cualquier fuga.
- **Impacto Financiero / Reputacional:** una sola filtración expone de inmediato todas las cuentas; además, los usuarios que reutilizan contraseñas quedan expuestos en otros servicios.
- **Impacto Legal:** no aplicar medidas razonables de seguridad sobre datos personales.
- **Impacto Operacional:** obliga a forzar el cambio de contraseña de todos los usuarios.
- **Probabilidad:** Media-Alta | **Nivel de Riesgo:** 🟠 Alto
- **Acción Requerida:** migrar a un método moderno de cifrado de contraseñas y dejar de exponer cualquier dato de credenciales.

### Riesgo 5: Exposición de Información Técnica Interna *(VULN-06 — Configuración de Seguridad)*
- **Escenario de Ataque:** el sistema revela detalles internos de su funcionamiento en sus respuestas, lo que le da pistas a un atacante para preparar ataques más precisos (fue justamente lo que facilitó el Riesgo 1).
- **Impacto Financiero / Reputacional:** por sí solo no causa una fuga, pero acelera y facilita los demás ataques.
- **Impacto Operacional:** denota una configuración de desarrollo expuesta al público.
- **Probabilidad:** Media | **Nivel de Riesgo:** 🟡 Medio
- **Acción Requerida:** ocultar la información técnica interna y endurecer la configuración antes de salir a producción.

---

# 5. Plan de Acción Recomendado (1 página)

| Fase | Plazo | Acciones Clave de Negocio y Tecnología | Responsable | Inversión / Esfuerzo |
| :--- | :---: | :--- | :--- | :---: |
| **Fase 1: Contención Urgente** | **0 – 72 Horas** | Bloquear accesos no autorizados entre cuentas y asegurar el módulo de inicio de sesión y facturación. | Equipo de Desarrollo | Bajo – Medio |
| **Fase 2: Corrección Estructural** | **1 – 2 Semanas** | Auditar todas las reglas de validación de cobros, permisos por rol y blindaje de la base de datos. | Desarrollo y Seguridad | Medio |
| **Fase 3: Prevención Continua** | **1 Mes** | Establecer revisiones de seguridad automatizadas antes de cada actualización del sistema. | Gerencia de TI | Bajo |

---

# 6. Conclusión y Próximos Pasos (0.5 a 1 página)

La plataforma **YogurJS** cuenta con una base tecnológica moderna y ágil, pero requiere cerrar las brechas de control de acceso y validación identificadas antes de operar con información financiera real.

**Próximos pasos sugeridos para la Gerencia:**
1. Aprobar la ejecución inmediata de la **Fase 1 (Contención en 72 horas)**.
2. Solicitar una **prueba de re-evaluación (*re-testing*)** una vez aplicadas las correcciones para certificar que los riesgos críticos y altos han sido mitigados a un nivel aceptable (Semáforo Verde).
