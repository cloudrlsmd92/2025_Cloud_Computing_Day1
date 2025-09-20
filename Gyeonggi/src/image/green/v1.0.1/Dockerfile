FROM alpine:3.20

WORKDIR /app
COPY ./green_1.0.1 /app/main
RUN apk update && \
    apk add --no-cache libc6-compat libstdc++ libgcc curl openssl && \
    apk upgrade --no-cache busybox && \
    chmod +x /app/main && \
    mkdir /log && \
    touch /log/green.log && \
    ln -sf /dev/stdout /log/green.log
EXPOSE 8080

CMD ["/app/main"]