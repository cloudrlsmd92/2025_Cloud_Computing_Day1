FROM alpine:latest

WORKDIR /app
COPY ./green_1.0.0 /app/main
RUN apk update && \
    apk add --no-cache libc6-compat libstdc++ libgcc curl openssl && \
    apk upgrade --no-cache busybox && \
    chmod +x /app/main && \
    mkdir -p /log
EXPOSE 8080

CMD ["/bin/sh", "-c", "/app/main >> /log/green.log 2>&1"]