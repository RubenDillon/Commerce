# Instana Observability — E-Commerce Three-Tier

Directorio central con configuraciones del agente Instana para los tres nodos de la aplicación.

## Estructura

```
instana/
├── README.md                        # Este archivo
├── agent-backend.yaml               # Sensor MySQL (nodo backend 10.240.0.60)
├── agent-middleware.yaml            # Sensores JVM/Quarkus (nodo middleware 10.240.0.59)
└── agent-frontend.yaml              # Sensor Nginx (nodo frontend 10.240.0.61)
```

## Prerrequisitos

- El agente Instana debe estar instalado en cada nodo (lo hacen los scripts de instalación).
- Necesitás una **Agent Key** de tu instancia Instana (SaaS o on-prem).
- La clave se configura en `/opt/instana/agent/etc/instana/com.instana.agent.main.config.Agent.cfg`.

## Cómo usar estos archivos

Copiá el archivo correspondiente a cada nodo:

```bash
# Backend (MySQL)
scp instana/agent-backend.yaml root@10.240.0.60:/opt/instana/agent/etc/instana/configuration.yaml
ssh root@10.240.0.60 systemctl restart instana-agent

# Middleware (Quarkus / JVM)
scp instana/agent-middleware.yaml root@10.240.0.59:/opt/instana/agent/etc/instana/configuration.yaml
ssh root@10.240.0.59 systemctl restart instana-agent

# Frontend (Nginx)
scp instana/agent-frontend.yaml root@10.240.0.61:/opt/instana/agent/etc/instana/configuration.yaml
ssh root@10.240.0.61 systemctl restart instana-agent
```

## Lo que Instana observa por nodo

| Nodo | IP | Sensores activos |
|---|---|---|
| Frontend | 10.240.0.61 | Host, Nginx (conexiones, requests, errores) |
| Middleware | 10.240.0.59 | Host, JVM (heap, GC, threads), Quarkus REST (trazas OTLP) |
| Backend | 10.240.0.60 | Host, MySQL (queries, connections, slow queries) |

## Trazas distribuidas

El middleware Quarkus envía trazas OTLP al agente local en el puerto **4317**.
El agente las reenvía a Instana y las correlaciona con el contexto HTTP propagado
mediante los headers `traceparent` / `tracestate` (W3C TraceContext).

Esto permite ver en Instana el flujo completo:

```
Browser → Nginx (frontend) → Quarkus REST (middleware) → MySQL (backend)
```
