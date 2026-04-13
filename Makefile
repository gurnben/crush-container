CRUSH_VERSION ?= 0.56.0
IMG_ORG ?= gurnben
IMG_NAME ?= crush-container
IMG ?= ghcr.io/$(IMG_ORG)/$(IMG_NAME):$(CRUSH_VERSION)
IMG_LATEST ?= ghcr.io/$(IMG_ORG)/$(IMG_NAME):latest

.PHONY: build push build-push

build:
	docker build --build-arg CRUSH_VERSION=$(CRUSH_VERSION) -t $(IMG) -t $(IMG_LATEST) .

push:
	docker push $(IMG)
	docker push $(IMG_LATEST)

build-push: build push
