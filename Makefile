
VERSION=0.1.0
CONTAINER_BASE=docker.io/trustgraph
CONTAINER=ddg-mcp-server
DOCKER=podman

all: container

container:
	${DOCKER} build -f Containerfile -t ${CONTAINER_BASE}/${CONTAINER}:${VERSION} \
	    --format docker .

push:
	${DOCKER} push ${CONTAINER_BASE}/${CONTAINER}:${VERSION}

# Multi-arch: build both platforms sequentially into one manifest (local use)
manifest:
	-@${DOCKER} manifest rm \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}
	${DOCKER} build --platform linux/amd64,linux/arm64 \
	    -f Containerfile \
	    --manifest \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION} .

# Multi-arch: build a single platform image (for parallel CI)
platform-amd64:
	${DOCKER} build --platform linux/amd64 \
	    -f Containerfile \
	    -t ${CONTAINER_BASE}/${CONTAINER}:${VERSION}-amd64 .

platform-arm64:
	${DOCKER} build --platform linux/arm64 \
	    -f Containerfile \
	    -t ${CONTAINER_BASE}/${CONTAINER}:${VERSION}-arm64 .

# Push a single platform image
push-platform-amd64:
	${DOCKER} push \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}-amd64

push-platform-arm64:
	${DOCKER} push \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}-arm64

# Combine per-platform images into a multi-arch manifest
combine-manifest:
	-@${DOCKER} manifest rm \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}
	${DOCKER} manifest create \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION} \
	    docker://${CONTAINER_BASE}/${CONTAINER}:${VERSION}-amd64 \
	    docker://${CONTAINER_BASE}/${CONTAINER}:${VERSION}-arm64
	${DOCKER} manifest push \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}

# Push a manifest (from local multi-arch build)
push-manifest:
	${DOCKER} manifest push \
	    ${CONTAINER_BASE}/${CONTAINER}:${VERSION}

docker-hub-login:
	cat docker-token.txt | \
	    ${DOCKER} login -u trustgraph --password-stdin registry-1.docker.io
