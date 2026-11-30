# Proyecto 2 — Auditoría de Seguridad Web (Caja Negra): YogurJS

**Curso:** ITI-922 — Seguridad de TI II · Universidad Técnica Nacional
**Modalidad:** Pentesting de caja negra (PTES + OWASP WSTG v4.2 + OWASP Top 10:2025)
**Objetivo autorizado:** `https://yogurjs.iti922.tusandbox.com` (`192.168.56.80`)

**Equipo consultor**
- **Daniel Saborio** — Líder de pruebas técnicas e informe técnico
- **Alejandro Cordero** — Líder de análisis de impacto e informe ejecutivo

> ⚠️ **Entorno de laboratorio educativo autorizado.** Todas las pruebas se realizaron
> exclusivamente contra la máquina virtual local entregada por el curso, en red privada
> *host-only*. No contiene credenciales ni datos reales de sistemas en producción.

## Resumen de resultados

6 vulnerabilidades confirmadas en 5 categorías del OWASP Top 10:2025:

| ID | Hallazgo | OWASP 2025 | CVSS | Severidad |
|----|----------|-----------|------|-----------|
| VULN-01 | Inyección SQL no autenticada (`/api/products`) | A05 Injection | 9.1 | 🔴 Crítica |
| VULN-02 | Escalada de privilegios por cookie `role` | A01 Broken Access Control | 8.1 | 🟠 Alta |
| VULN-03 | IDOR / falta de auth en `/api/invoices/{id}` | A01 Broken Access Control | 7.5 | 🟠 Alta |
| VULN-04 | Contraseñas en MD5 sin sal | A04 Cryptographic Failures | 5.9 | 🟡 Media |
| VULN-05 | Fuga de `password_hash` y enumeración (`/api/login`) | A07 Authentication Failures | 5.3 | 🟡 Media |
| VULN-06 | Divulgación de la consulta SQL cruda | A02 Security Misconfiguration | 5.3 | 🟡 Media |

## Estructura del repositorio

```
├── bitacora/lab_notebook.md         Bitácora de pruebas (Fases PTES 1–7)
├── evidencias/
│   ├── screenshots/                 Capturas con URL visible
│   ├── tool_outputs/                Salidas de nmap, dumps SQLi, cookies
│   ├── poc_scripts/                 PoC reproducibles (poc_all.sh)
│   └── http/                        Respuestas HTML y chunks capturados
├── informes/
│   ├── informe_tecnico.md           Informe técnico (50%)
│   └── informe_ejecutivo.md         Informe ejecutivo (30%)
├── guion_proyecto.html              Guion y panel de apoyo para la defensa
└── Vagrantfile                      Despliegue de la caja negra
```

## Reproducir las PoC

```bash
bash evidencias/poc_scripts/poc_all.sh
```

Reproduce los 6 hallazgos de forma determinista (solo lectura). Salida de referencia en
`evidencias/tool_outputs/poc_all_output.txt`.
