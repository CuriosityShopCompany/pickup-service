FROM golang:1.27.5-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux \
    go build -trimpath \
    -o /bin/server ./cmd/server


FROM alpine:3.23
RUN apk add --no-cache ca-certificates \
    && addgroup -S app \
    && adduser -S app -G app

WORKDIR /app

COPY --from=builder /bin/server /app/server

USER app

# HTTP REST API
EXPOSE 8080

# gRPC Server
EXPOSE 50051

ENTRYPOINT ["/app/server"]
