# Grafana LGTM Stack for Railway

![Template Header](https://raw.githubusercontent.com/vergissberlin/railwayapp-lgtm/main/template-header.svg)

Deploy a complete, pre-wired observability stack on Railway with one click:
**Grafana**, **Loki** (logs), **Tempo** (traces), **Mimir** (metrics) and **Grafana Alloy** as the
single OpenTelemetry (OTLP) entry point. Send OTLP from any app and explore traces, logs and
metrics, correlated with each other, in Grafana within minutes.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/grafana-lgtm-stack?referralCode=2_sIT9)

# Deploy and Host Grafana LGTM Stack

This template deploys five services (Grafana, Loki, Tempo, Mimir and Alloy) that are already
connected over Railway's private network. Alloy accepts OTLP over HTTPS on a public domain and
over gRPC on the private network, and routes traces to Tempo, logs to Loki and metrics to Mimir.

## About Hosting Grafana LGTM Stack

Hosting the LGTM stack on Railway means every component runs as its own service with a
persistent volume, pinned image versions and health checks. Grafana is the only service with a
public UI; Loki, Tempo and Mimir stay private. Datasources, trace-to-logs, trace-to-metrics,
exemplars and the service graph are provisioned automatically, so there is nothing to click
together after the deploy.

## Why Deploy Grafana LGTM Stack on Railway

* One click instead of wiring five services, configs and volumes by hand
* OTLP-native ingest through Grafana Alloy, protected by a generated bearer token
* Mimir instead of a bare Prometheus: long-term metrics storage with native OTLP and remote write
* Pinned versions, Renovate update PRs and Release-Please releases, no `latest` surprises
* Lean defaults (single-binary modes, retention limits) that fit the Hobby plan

## Common Use Cases

* Central tracing, logging and metrics for apps running on Railway
* OpenTelemetry backend for SDKs, the OpenTelemetry Collector or Alloy agents elsewhere
* Service graphs and RED metrics generated from traces (Tempo metrics-generator)
* A self-hosted, cost-controlled alternative to SaaS observability for side projects and startups
* A sandbox to learn OpenTelemetry and the Grafana LGTM stack

## Dependencies for Grafana LGTM Stack

| Service | Image | Port(s) | Volume |
| --- | --- | --- | --- |
| Grafana | `grafana/grafana:13.4.0` | 3000 (public) | `/var/lib/grafana` |
| Loki | `grafana/loki:3.7.11` | 3100 | `/loki` |
| Tempo | `grafana/tempo:3.1.2` | 3200, 4317, 4318 | `/var/tempo` |
| Mimir | `grafana/mimir:3.2.7` | 9009 | `/data` |
| Alloy | `grafana/alloy:v1.22.1` | 4318 (public), 4317, 12345 | – |

### Deployment Dependencies

* [Grafana](https://grafana.com/oss/grafana/), [Loki](https://grafana.com/oss/loki/),
  [Tempo](https://grafana.com/oss/tempo/), [Mimir](https://grafana.com/oss/mimir/),
  [Alloy](https://grafana.com/oss/alloy/)
* [OpenTelemetry Protocol (OTLP)](https://opentelemetry.io/docs/specs/otlp/)

## 🏗️ Architecture

```mermaid
flowchart LR
    App(["📦 Your apps / OTel SDKs"]) -->|"OTLP/HTTP (HTTPS) + Bearer"| Alloy
    Internal(["🔒 Railway services"]) -->|"OTLP/gRPC :4317 (private)"| Alloy
    Alloy["Grafana Alloy"] -->|traces| Tempo
    Alloy -->|logs| Loki
    Alloy -->|metrics| Mimir
    Tempo -->|"service graph / span metrics"| Mimir
    User(["🌐 Browser"]) -->|HTTPS| Grafana
    Grafana --> Loki & Tempo & Mimir
```

## ✨ Features

* Grafana with provisioned **Mimir**, **Loki** and **Tempo** datasources (fixed UIDs `mimir`, `loki`, `tempo`)
* Correlations out of the box: trace → logs, trace → metrics, metric exemplars → trace, log `trace_id` → trace
* Tempo metrics-generator writes **service graphs** and **span metrics** to Mimir
* Alloy self-monitoring: Alloy, Loki, Tempo and Mimir metrics are scraped into Mimir every 60 s
* Generated Grafana admin password and OTLP bearer token
* Retention limits per backend via variables
* Railway config as code: one `railway.toml` per service

## 👩‍💻 How to Use

1. Click **Deploy on Railway** and wait until all five services are healthy.
2. Open the Grafana domain and log in with `GF_SECURITY_ADMIN_USER` / `GF_SECURITY_ADMIN_PASSWORD`
   (Grafana service → Variables).
3. Point your OpenTelemetry SDK or collector at Alloy:

```bash
# From anywhere (OTLP over HTTPS)
OTEL_EXPORTER_OTLP_ENDPOINT=https://<alloy-public-domain>
OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer <OTLP_TOKEN>"

# From another Railway service in the same project (OTLP over gRPC, private network)
OTEL_EXPORTER_OTLP_ENDPOINT=http://${{Alloy.RAILWAY_PRIVATE_DOMAIN}}:4317
OTEL_EXPORTER_OTLP_PROTOCOL=grpc
OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer ${{Alloy.OTLP_TOKEN}}"
```

4. Verify the pipeline with the bundled smoke test:

```bash
OTLP_ENDPOINT=https://<alloy-public-domain> OTLP_TOKEN=<token> ./test/otlp-smoke.sh
```

   It sends one trace, one log line and one metric (`lgtm_smoke_requests_total`) for the service
   `lgtm-smoke`.

### OTLP over gRPC from outside Railway

Railway public domains terminate HTTPS for HTTP traffic, so the public endpoint is **OTLP/HTTP**.
gRPC (4317) is available on the private network. If you really need public gRPC, add a TCP proxy
to port 4317 on the Alloy service — note that it is plain TCP without TLS, so the bearer token
would travel unencrypted.

## ⚙️ Variables

| Service | Variable | Default | Purpose |
| --- | --- | --- | --- |
| Grafana | `GF_SECURITY_ADMIN_USER` | `admin` | Admin login |
| Grafana | `GF_SECURITY_ADMIN_PASSWORD` | generated | Admin password |
| Grafana, Alloy | `LOKI_HOST`, `TEMPO_HOST`, `MIMIR_HOST` | private domains | Service discovery |
| Alloy | `OTLP_TOKEN` | generated | Bearer token required on every OTLP request |
| Alloy | `ALLOY_MEMORY_LIMIT` | `200MiB` | memory_limiter threshold |
| Loki | `LOKI_RETENTION_PERIOD` | `168h` | Log retention |
| Tempo | `TEMPO_RETENTION_PERIOD` | `168h` | Trace retention |
| Mimir | `MIMIR_RETENTION_PERIOD` | `720h` | Metrics retention |
| Mimir | `MIMIR_MAX_SERIES` | `300000` | Active series limit |

## 📏 Resource requirements

Measured on a fresh Railway deploy (December 2026, idle after a smoke test):

| Service | RAM (idle / peak) | Volume after first boot |
| --- | --- | --- |
| Grafana | ~0.38 GB | ~0.19 GB |
| Alloy | ~0.26 GB / 0.35 GB | – |
| Loki | ~0.07 GB | ~0.08 GB |
| Mimir | ~0.07 GB | ~0.08 GB |
| Tempo | ~0.03 GB | ~0.08 GB |
| **Total** | **~0.8 GB** | **~0.45 GB** |

* **CPU:** short spike on first boot (Grafana migrations), close to zero when idle
* **Cost:** roughly 8–10 USD/month on usage-based pricing at idle; RAM and volumes grow with ingest volume and retention
* **Plan:** Hobby or higher. Trial/Free RAM and volume caps are too small for five services
* Lower the retention variables to keep volumes small; raise `MIMIR_MAX_SERIES` only when needed

## 💾 Volume permissions

Railway mounts volumes as `root:root`. Grafana keeps the approach of the
[Grafana template](https://github.com/vergissberlin/railwayapp-grafana): the entrypoint fixes the
ownership of `/var/lib/grafana` once and then drops to UID 472. Loki, Tempo and Mimir run
as unprivileged users upstream; to keep those images unmodified, their Dockerfiles set `USER 0`
so they can write to the volume (equivalent to Railway's `RAILWAY_RUN_UID=0`).

## 🪲 Bug Reporting

If you find a bug in the template for Railway, you can
[submit an issue](https://github.com/vergissberlin/railwayapp-lgtm/issues/new) to the GitHub
repository. Even better you can submit a pull request with a fix.

## 📜 License

MIT, see [LICENSE](LICENSE).

<!-- footer -->
---

[![Airbyte](https://img.shields.io/badge/Airbyte-615EFF?style=for-the-badge&logo=airbyte&logoColor=white)](https://github.com/vergissberlin/railwayapp-airbyte) [![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?style=for-the-badge&logo=apacheairflow&logoColor=white)](https://github.com/vergissberlin/railwayapp-airflow) [![CloudBeaver](https://img.shields.io/badge/CloudBeaver-382923?style=for-the-badge&logo=dbeaver&logoColor=white)](https://github.com/vergissberlin/railwayapp-cloudbeaver-ce) [![CodiMD](https://img.shields.io/badge/CodiMD-0F766E?style=for-the-badge&logo=markdown&logoColor=white)](https://github.com/vergissberlin/railwayapp-codimd) [![Django](https://img.shields.io/badge/Django-092E20?style=for-the-badge&logo=django&logoColor=white)](https://github.com/vergissberlin/railwayapp-django) [![Email Service](https://img.shields.io/badge/Email%20Service-2563EB?style=for-the-badge&logo=maildotru&logoColor=white)](https://github.com/vergissberlin/railwayapp-email) [![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://github.com/vergissberlin/railwayapp-fastapi) [![Flask](https://img.shields.io/badge/Flask-3fad48?style=for-the-badge&logo=flask&logoColor=white)](https://github.com/vergissberlin/railwayapp-flask) [![Flowise](https://img.shields.io/badge/Flowise-4F46E5?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-flowise) [![GitLab CE](https://img.shields.io/badge/GitLab%20CE-FC6D26?style=for-the-badge&logo=gitlab&logoColor=white)](https://github.com/vergissberlin/railwayapp-gitlab) [![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://github.com/vergissberlin/railwayapp-grafana) [![Home Assistant](https://img.shields.io/badge/Home%20Assistant-18BCF2?style=for-the-badge&logo=homeassistant&logoColor=white)](https://github.com/vergissberlin/railwayapp-homeassistant) [![InfluxDB](https://img.shields.io/badge/InfluxDB-22ADF6?style=for-the-badge&logo=influxdb&logoColor=white)](https://github.com/vergissberlin/railwayapp-influxdb) [![Grafana LGTM](https://img.shields.io/badge/Grafana%20LGTM-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://github.com/vergissberlin/railwayapp-lgtm) [![MJML](https://img.shields.io/badge/MJML-F45E43?style=for-the-badge&logo=mjml&logoColor=white)](https://github.com/vergissberlin/railwayapp-mjml) [![MongoDB](https://img.shields.io/badge/MongoDB-47A248?style=for-the-badge&logo=mongodb&logoColor=white)](https://github.com/vergissberlin/railwayapp-mongodb) [![Mosquitto MQTT](https://img.shields.io/badge/Mosquitto%20MQTT-3C5280?style=for-the-badge&logo=eclipsemosquitto&logoColor=white)](https://github.com/vergissberlin/railwayapp-mqtt) [![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://github.com/vergissberlin/railwayapp-mysql) [![n8n](https://img.shields.io/badge/n8n-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://github.com/vergissberlin/railwayapp-n8n) [![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodejs) [![Node-RED](https://img.shields.io/badge/Node-RED-8F0000?style=for-the-badge&logo=nodered&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodered) [![OpenSearch](https://img.shields.io/badge/OpenSearch-005EB8?style=for-the-badge&logo=opensearch&logoColor=white)](https://github.com/vergissberlin/railwayapp-opensearch) [![Open WebUI](https://img.shields.io/badge/Open%20WebUI-D68E42?style=for-the-badge&logo=ollama&logoColor=white)](https://github.com/vergissberlin/railwayapp-openwebui) [![Operately](https://img.shields.io/badge/Operately-3185FF?style=for-the-badge&logo=operately&logoColor=white)](https://github.com/vergissberlin/railwayapp-operately) [![Outerbase Studio](https://img.shields.io/badge/Outerbase%20Studio-000000?style=for-the-badge&logo=outerbase&logoColor=white)](https://github.com/vergissberlin/railwayapp-outerbase-studio) [![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://github.com/vergissberlin/railwayapp-postgresql) [![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://github.com/vergissberlin/railwayapp-redis) [![TYPO3 CMS](https://img.shields.io/badge/TYPO3%20CMS-FF8700?style=for-the-badge&logo=typo3&logoColor=white)](https://github.com/vergissberlin/railwayapp-typo3)
