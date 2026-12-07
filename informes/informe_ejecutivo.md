# 1. Portada

**UNIVERSIDAD TÉCNICA NACIONAL**  
**Carrera:** Ingeniería del Software | **Curso:** ITI-922 — Seguridad de TI II  
**Profesor:** Misael Matamoros Soto (<mmatamoros@utn.ac.cr>)

---

## INFORME EJECUTIVO DE EVALUACIÓN DE RIESGOS DE CIBERSEGURIDAD
### Plataforma de Facturación y Administración **YogurJS**

**Preparado para:** Alta Gerencia y Comité Directivo de YogurJS  
**Equipo Consultor:** Daniel Saborio & Alejandro Cordero  
**Aplicación Evaluada:** `https://yogurjs.iti922.tusandbox.com` (Modalidad Caja Negra)  
**Fecha:** 7 de diciembre de 2026  
**Clasificación:** Confidencial — Uso exclusivo gerencial y académico (ITI-922)

<!-- PAGEBREAK -->

# 2. Resumen Ejecutivo

## ¿Qué se evaluó y por qué?
Se realizó una evaluación independiente de ciberseguridad bajo modalidad de **caja negra** sobre la plataforma de facturación para pequeñas empresas **YogurJS** (`https://yogurjs.iti922.tusandbox.com`). El ejercicio simuló el comportamiento de un actor externo sin acceso al código fuente, al servidor ni a cuentas iniciales, con el propósito de identificar riesgos capaces de comprometer la integridad de la facturación, la confidencialidad de los datos de clientes o la continuidad operativa del negocio.

## Hallazgos Principales
Durante la auditoría se confirmaron **6 debilidades de seguridad** distribuidas en **5 categorías del estándar internacional OWASP Top 10:2025**. El hallazgo de mayor criticidad es que un atacante **sin usuario ni contraseña** logró, en **menos de 10 minutos**, extraer la base de datos completa y obtener acceso administrativo total. Las brechas permitirían a un tercero malintencionado:

1. **Sustraer toda la base de datos del negocio:** obtener el registro completo de clientes (incluyendo cédula jurídica, correo y teléfono), todas las facturas y las contraseñas de los usuarios sin iniciar sesión.
2. **Suplantar la cuenta de administrador:** descifrar las credenciales almacenadas con un método obsoleto —o manipular un dato del navegador desde una cuenta de solo lectura— para administrar usuarios y alterar registros financieros.
3. **Consultar facturas ajenas libremente:** visualizar montos y detalles de facturación de cualquier empresa cliente cambiando un número consecutivo en la dirección web, sin autenticación.

## Recomendación General
Se recomienda **suspender el paso a producción** y aprobar de inmediato un **plan de contención urgente de 72 horas (Fase 1)** enfocado en corregir la validación de consultas, el control de acceso por roles y la protección del módulo de facturación antes de exponer la plataforma a clientes reales.

<!-- PAGEBREAK -->

# 3. Postura de Seguridad

## 3.1 Calificación Global (Semáforo de Riesgo)

![Semáforo de Postura de Seguridad y Distribución de Hallazgos](diagramas/semaforo_postura.png)

> **POSTURA DE SEGURIDAD: CRÍTICA (SEMÁFORO ROJO).**  
> **Justificación Ejecutiva:** Aunque la plataforma cuenta con cifrado de transporte válido (HTTPS) y una pantalla de inicio de sesión, los controles internos que protegen la base de datos, las facturas y la separación entre roles administrativos presentan fallas críticas de fácil explotación. Un actor anónimo puede comprometer los activos financieros y datos fiscales en minutos.

## 3.2 Distribución de Hallazgos por Nivel de Riesgo

| Nivel de Riesgo | Cantidad | Proporción | Impacto para el Negocio |
| :--- | :---: | :---: | :--- |
| **Crítico** | 1 | 16.7 % | Exposición total de la base de datos de clientes, facturas y credenciales |
| **Alto** | 2 | 33.3 % | Suplantación de administrador, fraude contable y fuga directa de facturas |
| **Medio** | 3 | 50.0 % | Debilidad en protección de contraseñas y exposición de pistas internas |
| **Bajo** | 0 | 0.0 % | Sin hallazgos de severidad baja clasificados |

## 3.3 Comparación con el Estándar Internacional OWASP Top 10:2025
La auditoría evidenció exposición en **5 de las 10 categorías** de mayor riesgo web a nivel mundial: **Control de Acceso (A01)**, **Configuración de Seguridad (A02)**, **Protección Criptográfica de Contraseñas (A04)**, **Inyección de Datos (A05)** y **Autenticación de Usuarios (A07)**. Esta concentración en controles fundamentales confirma que se requieren correcciones estructurales antes de operar con pymes reales.

<!-- PAGEBREAK -->

# 4. Principales Riesgos para el Negocio

## 4.1 Matriz de Probabilidad × Impacto

![Matriz de Probabilidad por Impacto para el Negocio](diagramas/matriz_riesgo_ejecutiva.png)

## 4.2 Detalle de los 5 Riesgos Principales

### Riesgo 1: Robo Total de la Base de Datos del Negocio *(VULN-01)*
- **Escenario de Ataque:** mediante el buscador de productos del portal, un atacante sin cuenta introduce texto manipulado que obliga al sistema a entregar la base de datos completa: cartera de clientes con cédula jurídica, facturas y credenciales de usuarios.
- **Impacto Financiero:** pérdida de cartera y ventaja comercial; costos estimados de contención, forense y notificación a clientes afectados (estimación conservadora de USD 15 000 – 45 000 para una operación pyme) más eventuales sanciones administrativas.
- **Impacto Reputacional:** daño grave e inmediato a la credibilidad de YogurJS frente a las pequeñas empresas que delegan su facturación en la plataforma, con alto riesgo de cancelación masiva de suscripciones.
- **Impacto Legal y Regulatorio:** incumplimiento directo de la **Ley N.° 8968** (Protección de la Persona frente al Tratamiento de sus Datos Personales de Costa Rica), con multas ante la PRODHAB de **5 a 30 salarios base** según la gravedad de la falta.
- **Impacto Operacional:** obliga a suspender temporalmente el servicio, rotar todas las credenciales y auditar la integridad de los registros.
- **Probabilidad:** Alta | **Nivel de Riesgo:** Crítico | **Acción Requerida:** corregir de inmediato la construcción de consultas de datos (Prioridad P1, 24–72 h).

### Riesgo 2: Suplantación de la Cuenta de Administrador *(VULN-02 y VULN-04)*
- **Escenario de Ataque:** un atacante con credenciales recuperadas —o cualquier usuario básico de solo lectura que modifique un valor en su navegador— asume el rol de administrador y accede a la gestión total de cuentas y datos.
- **Impacto Financiero:** fraude contable por alteración o eliminación de facturas y creación de usuarios no autorizados; posibles pérdidas directas de ingresos y reclamos contractuales de clientes.
- **Impacto Reputacional:** la operación de un tercero con privilegios administrativos destruye la confianza en la plataforma y su gobierno interno.
- **Impacto Legal:** responsabilidad civil y tributaria por alteración de registros contables y accesos no autorizados.
- **Impacto Operacional:** requiere revocar todas las sesiones activas y auditar el historial de cambios administrativos.
- **Probabilidad:** Alta | **Nivel de Riesgo:** Crítico | **Acción Requerida:** validar los roles exclusivamente en el servidor y modernizar el resguardo de contraseñas (Prioridad P1, 24–72 h).

### Riesgo 3: Consulta No Autorizada de Facturas de Otros Clientes *(VULN-03)*
- **Escenario de Ataque:** cualquier persona en Internet, sin iniciar sesión, puede consultar las facturas de todas las empresas clientes simplemente incrementando un número consecutivo en la dirección web (1, 2, 3…).
- **Impacto Financiero:** filtración de precios, volúmenes de venta y relaciones comerciales aprovechables por competidores o actores de ingeniería social.
- **Impacto Reputacional:** percepción de descuido básico sobre información financiera confidencial.
- **Impacto Legal:** divulgación no autorizada de información comercial y personal bajo la **Ley N.° 8968**.
- **Impacto Operacional:** necesidad de rastrear qué facturas fueron consultadas y notificar a los clientes afectados.
- **Probabilidad:** Alta | **Nivel de Riesgo:** Alto | **Acción Requerida:** exigir inicio de sesión, verificar que cada usuario acceda únicamente a sus propias facturas y sustituir numeraciones predecibles (Prioridad P1, 24–72 h).

### Riesgo 4: Debilidad en la Protección de las Contraseñas *(VULN-04 y VULN-05)*
- **Escenario de Ataque:** las contraseñas se resguardan con una técnica obsoleta que permite recuperarlas en segundos ante cualquier filtración; además, el sistema permite descubrir qué correos están registrados y llega a exponer datos de credenciales en sus respuestas.
- **Impacto Financiero y Reputacional:** convierte cualquier fuga parcial en el compromiso inmediato de todas las cuentas y expone a usuarios que reutilizan claves en otros servicios.
- **Impacto Legal:** incumplimiento del deber de aplicar medidas de seguridad razonables sobre datos personales (Ley N.° 8968).
- **Impacto Operacional:** exige forzar el restablecimiento de contraseñas de toda la base de usuarios.
- **Probabilidad:** Alta | **Nivel de Riesgo:** Alto | **Acción Requerida:** migrar a un estándar moderno de protección de contraseñas, unificar mensajes de error y eliminar cualquier dato de credencial en respuestas (Prioridad P2, 1–2 semanas).

### Riesgo 5: Exposición de Información Técnica Interna *(VULN-06)*
- **Escenario de Ataque:** el sistema devuelve detalles internos de sus consultas en respuestas públicas, brindando un mapa exacto que aceleró la ejecución del Riesgo 1.
- **Impacto Financiero y Reputacional:** por sí solo no genera fuga directa, pero reduce al mínimo el esfuerzo de un atacante para encadenar brechas críticas.
- **Impacto Legal y Operacional:** evidencia configuración de desarrollo expuesta al público, aumentando la superficie de auditoría y mantenimiento.
- **Probabilidad:** Media | **Nivel de Riesgo:** Medio | **Acción Requerida:** deshabilitar salidas de depuración y endurecer la configuración de producción (Prioridad P3, 2–4 semanas).

<!-- PAGEBREAK -->

# 5. Plan de Acción Recomendado

La mayoría de los riesgos críticos y altos se concentran en pocas funciones clave y pueden contenerse con **inversión baja a moderada** siguiendo un cronograma escalonado:

| Fase | Plazo | Acciones Clave de Negocio y Tecnología | Responsable | Esfuerzo / Inversión |
| :--- | :---: | :--- | :--- | :---: |
| **Fase 1: Contención Urgente (P1)** | **0 – 72 Horas** | Bloquear la exposición de la base de datos en el buscador, validar permisos por rol exclusivamente en el servidor y exigir sesión y propiedad en las facturas. | Equipo de Desarrollo | Bajo – Medio |
| **Fase 2: Corrección Estructural (P2)** | **1 – 2 Semanas** | Adoptar almacenamiento moderno de contraseñas con cambio obligatorio de claves, unificar mensajes de acceso y suprimir datos de credenciales en respuestas. | Desarrollo y Seguridad | Medio |
| **Fase 3: Prevención Continua (P3)** | **2 – 4 Semanas** | Deshabilitar información de depuración, endurecer la configuración productiva e integrar revisiones automatizadas de seguridad antes de cada despliegue. | Gerencia de TI | Bajo |

# 6. Conclusión y Próximos Pasos

La plataforma **YogurJS** cuenta con una base tecnológica moderna y funcional para atender pequeñas empresas, pero su estado actual (**Semáforo Rojo**) presenta riesgos críticos inaceptables para operar con datos financieros reales. El costo de corregir estas brechas antes del lanzamiento es una fracción mínima del impacto financiero, legal y reputacional que provocaría una filtración real bajo la Ley N.° 8968.

**Próximos pasos recomendados para la Alta Gerencia:**
1. **Aprobar la congelación temporal del paso a producción** y autorizar la ejecución inmediata de la **Fase 1 (0–72 horas)**.
2. **Designar un responsable técnico** para dar seguimiento semanal al cierre de las Fases 1, 2 y 3 con métricas de avance.
3. **Solicitar una prueba de re-evaluación (*re-testing*) independiente** una vez aplicadas las correcciones críticas y altas, a fin de certificar la mitigación del riesgo y autorizar el paso a **Semáforo Verde**.
