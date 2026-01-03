# ynorankings dockerfile.
# NOTE: This file expects the build context to be set to the ynorankings source code directory.

ARG GOLANG_VERSION=1.25
FROM golang:${GOLANG_VERSION}-alpine as base

WORKDIR /opt/ynorankings

# Copy the source code into the container
COPY . .

# Build the binary
RUN go build && go clean -cache

# Add yno user
ARG UID=10001
ARG GID=10001
RUN addgroup -g "${GID}" yno
RUN adduser -D -u ${UID} -G yno yno

# Let yno user write to the sockets directory
RUN mkdir -p sockets && \
    chown -R 10001:10001 sockets

# Run ynorankings
USER yno
CMD ./ynorankings --config config.yml
