#!/usr/bin/env bash
# Sends one OTLP trace, log record and metric to Alloy over OTLP/HTTP.
#
# Usage: OTLP_ENDPOINT=https://<alloy-domain> OTLP_TOKEN=<token> ./test/otlp-smoke.sh
# Prints the generated trace id; look it up in Grafana (Explore -> Tempo),
# query {service_name="lgtm-smoke"} in Loki and lgtm_smoke_requests_total in Mimir.
set -euo pipefail

: "${OTLP_ENDPOINT:?set OTLP_ENDPOINT, e.g. https://alloy-production.up.railway.app}"
: "${OTLP_TOKEN:?set OTLP_TOKEN (the OTLP_TOKEN variable of the Alloy service)}"

trace_id="$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')"
span_id="$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
now_ns="$(date +%s)000000000"
end_ns="$(( $(date +%s) + 1 ))000000000"
resource='{"attributes":[{"key":"service.name","value":{"stringValue":"lgtm-smoke"}}]}'

post() {
  curl -fsS -o /dev/null -w "$1 -> HTTP %{http_code}\n" -X POST "${OTLP_ENDPOINT%/}/v1/$1" \
    -H "Authorization: Bearer ${OTLP_TOKEN}" -H 'Content-Type: application/json' -d "$2"
}

post traces '{"resourceSpans":[{"resource":'"$resource"',"scopeSpans":[{"scope":{"name":"smoke"},"spans":[{"traceId":"'"$trace_id"'","spanId":"'"$span_id"'","name":"smoke-span","kind":2,"startTimeUnixNano":"'"$now_ns"'","endTimeUnixNano":"'"$end_ns"'"}]}]}]}'
post logs '{"resourceLogs":[{"resource":'"$resource"',"scopeLogs":[{"scope":{"name":"smoke"},"logRecords":[{"timeUnixNano":"'"$now_ns"'","severityText":"INFO","body":{"stringValue":"hello from the lgtm smoke test"},"traceId":"'"$trace_id"'","spanId":"'"$span_id"'"}]}]}]}'
post metrics '{"resourceMetrics":[{"resource":'"$resource"',"scopeMetrics":[{"scope":{"name":"smoke"},"metrics":[{"name":"lgtm.smoke.requests","sum":{"aggregationTemporality":2,"isMonotonic":true,"dataPoints":[{"asInt":"1","startTimeUnixNano":"'"$now_ns"'","timeUnixNano":"'"$end_ns"'"}]}}]}]}]}'

echo "trace_id=${trace_id}"
