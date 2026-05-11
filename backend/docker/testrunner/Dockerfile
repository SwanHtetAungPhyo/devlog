FROM golang:1.25.7

WORKDIR /go/src/app/backend

RUN go install gotest.tools/gotestsum@latest

ENV CGO_ENABLED=0

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download

CMD ["tail", "-f", "/dev/null"]
