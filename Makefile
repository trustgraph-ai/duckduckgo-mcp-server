
VERSION=0.1.0
CONTAINER=ddg-mcp-server
DOCKER=podman

all: container

container:
	${DOCKER} build -f Containerfile -t ${CONTAINER}:${VERSION} \
	    --format docker

push:
	${DOCKER} push ${CONTAINER}:${VERSION}

