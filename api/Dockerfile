FROM golang:1.25.5-alpine AS builder

RUN apk add --no-cache git ca-certificates tzdata
WORKDIR /build

COPY go.mod go.sum ./
RUN go mod download
RUN go mod verify
COPY . .

RUN --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=cache,target=/go/pkg/mod \
    CGO_ENABLE=0 GOOS=linux  GOARCH=amd64 go build \
    -ldflags="-w -s" \
    -o /build/server \
    ./cmd/main.go

FROM --platform=linux/amd64 gcr.io/distroless/static-debian12

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=builder /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=builder /build/server app/server

WORKDIR /app

ARG APP_PORT=8080
EXPOSE ${APP_PORT}

USER nonroot:nonroot
CMD ["./app/server"]

