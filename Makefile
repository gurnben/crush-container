CRUSH_VERSION ?= 0.57.0
IMG_ORG       ?= gurnben
IMG_NAME      ?= crush-container
IMG           ?= ghcr.io/$(IMG_ORG)/$(IMG_NAME):$(CRUSH_VERSION)
IMG_LATEST    ?= ghcr.io/$(IMG_ORG)/$(IMG_NAME):latest

.PHONY: build push build-push test

build:  ## Build the container image (UBI 9 based)
	docker build --build-arg CRUSH_VERSION=$(CRUSH_VERSION) -t $(IMG) -t $(IMG_LATEST) .

push:  ## Push to GHCR
	docker push $(IMG)
	docker push $(IMG_LATEST)

build-push: build push

test:  ## Verify crush runs inside the image
	docker run --rm $(IMG_LATEST) crush --version
	docker run --rm -e INIT_MODE=1 -v /tmp/crush-test:/tools $(IMG_LATEST)
	@test -x /tmp/crush-test/crush && echo "Init mode OK" && rm -rf /tmp/crush-test
