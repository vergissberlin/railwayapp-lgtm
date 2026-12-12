FROM grafana/loki:3.7.11

# Railway mounts volumes as root:root while the upstream image runs as an
# unprivileged user (UID 10001). To keep the upstream image untouched (no extra
# packages or entrypoint), the container runs as root so it can write to the
# Railway volume. This is Railway's documented workaround (RAILWAY_RUN_UID=0).
USER 0

COPY loki.yaml /etc/loki/railway.yaml

CMD ["-config.file=/etc/loki/railway.yaml", "-config.expand-env=true"]
