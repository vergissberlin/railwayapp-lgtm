FROM grafana/alloy:v1.23.0

COPY config.alloy /etc/alloy/config.alloy

CMD ["run", "--server.http.listen-addr=[::]:12345", "--storage.path=/var/lib/alloy/data", "--disable-reporting", "/etc/alloy/config.alloy"]
