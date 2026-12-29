FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine AS build

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG TARGETOS TARGETARCH VERSION=dev
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath \
    -ldflags "-s -w -X main.version=$VERSION" \
    -o /gitlab-ci-pipelines-exporter ./cmd/gitlab-ci-pipelines-exporter

# CA certificates only: no shell, no package manager
FROM gcr.io/distroless/static-debian13:nonroot

COPY --from=build /gitlab-ci-pipelines-exporter /usr/local/bin/gitlab-ci-pipelines-exporter

# Same user as upstream (nobody)
USER 65534

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/gitlab-ci-pipelines-exporter"]
CMD ["run"]
