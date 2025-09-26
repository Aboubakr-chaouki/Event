# Stage 1: Build
FROM golang:1.23-alpine AS builder

WORKDIR /app

RUN apk add --no-cache gcc g++ make

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN go build -o server main.go

# Stage 2: Runtime
FROM alpine:latest

WORKDIR /app

COPY --from=builder /app/server .
COPY .env .env

EXPOSE 4242

CMD ["./server"]
