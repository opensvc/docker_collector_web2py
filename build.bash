#!/bin/bash
#
# build.bash             dev image opensvc/collector_web2py:dev
# build.bash <version>   release image, eg 1.13: build without cache from the
#                        committed tree, base image pulled, tagged for ghcr.io
#                        and docker.io; push both tags afterwards
#
# DOCKERFILE selects the Dockerfile (default: Dockerfile.ubuntu2204)

set -e
cd "$(dirname "$0")"

DOCKERFILE=${DOCKERFILE:-Dockerfile.ubuntu2204}
VERSION=$1
IMAGE=opensvc/collector_web2py

if [ -z "$VERSION" ]; then
    exec docker build -f "$DOCKERFILE" -t "$IMAGE:dev" .
fi

if [ -n "$(git status --porcelain --untracked-files=normal)" ]; then
    echo "the working tree is not clean: commit or stash first" >&2
    exit 1
fi

docker build --no-cache --pull -f "$DOCKERFILE" \
    --label org.opencontainers.image.source=https://github.com/opensvc/docker_collector_web2py \
    --label org.opencontainers.image.revision="$(git rev-parse HEAD)" \
    --label org.opencontainers.image.version="$VERSION" \
    -t "ghcr.io/$IMAGE:$VERSION" \
    -t "docker.io/$IMAGE:$VERSION" \
    .

echo
echo "built ghcr.io/$IMAGE:$VERSION and docker.io/$IMAGE:$VERSION, publish with:"
echo "  git tag $VERSION && git push origin $VERSION"
echo "  docker push ghcr.io/$IMAGE:$VERSION"
echo "  docker push docker.io/$IMAGE:$VERSION"
