FROM docker.io/library/golang:1.25-alpine AS build

RUN apk add --no-cache git

ENV GOPRIVATE=github.com/Trozz/*

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/prometheus-paperless-exporter .

FROM docker.io/library/alpine:latest

RUN apk add --no-cache tzdata ca-certificates

LABEL org.opencontainers.image.licenses=BSD-3-Clause
LABEL org.opencontainers.image.description="Prometheus metrics for Paperless-ngx"
LABEL org.opencontainers.image.source="https://github.com/Trozz/prometheus-paperless-exporter"

COPY --from=build /src/LICENSE /src/README.md /
COPY --from=build /out/prometheus-paperless-exporter /

ENTRYPOINT ["/prometheus-paperless-exporter"]
