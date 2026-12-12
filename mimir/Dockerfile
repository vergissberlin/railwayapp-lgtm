FROM grafana/mimir:3.2.7

# Railway mounts volumes as root:root while the upstream image runs as an
# unprivileged user (non-root). To keep the upstream image untouched (no extra
# packages or entrypoint), the container runs as root so it can write to the
# Railway volume. This is Railway's documented workaround (RAILWAY_RUN_UID=0).
USER 0

COPY mimir.yaml /etc/mimir/railway.yaml

CMD ["-target=all", "-config.file=/etc/mimir/railway.yaml", "-config.expand-env=true"]
