FROM grafana/grafana:13.4.1

# GF_LOG_FILTERS=migrator:warn keeps the ~700 first-boot migrations from
# hitting Railway's log rate limit. Datasources are provisioned from
# /etc/grafana/provisioning (see provisioning/datasources/lgtm.yaml).
ENV \
    GF_LOG_FILTERS=migrator:warn \
    GF_ANALYTICS_REPORTING_ENABLED=false \
    GF_ANALYTICS_CHECK_FOR_UPDATES=false \
    GF_ANALYTICS_CHECK_FOR_PLUGIN_UPDATES=false

# The entrypoint needs root to fix ownership of the Railway volume before
# handing over to UID 472.
USER root

# su-exec on Alpine, gosu on Ubuntu. Both replace the process instead of forking.
RUN if command -v apk >/dev/null 2>&1; then \
        apk add --no-cache su-exec; \
    else \
        apt-get update && \
        apt-get install -y --no-install-recommends gosu && \
        rm -rf /var/lib/apt/lists/*; \
    fi

# Bundled plugins auto-update on startup; the upstream tree is root-owned.
RUN if [ -d /usr/share/grafana/data/plugins-bundled ]; then \
        chown -R 472:0 /usr/share/grafana/data/plugins-bundled && \
        chmod -R ug+rwX /usr/share/grafana/data/plugins-bundled; \
    fi

COPY provisioning/ /etc/grafana/provisioning/
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/run.sh"]
