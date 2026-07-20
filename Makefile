IMAGE := ns3
TAG := 3.48

NS3_HOME := /opt/ns-3.48

.PHONY: build start

build:
	DOCKER_BUILDKIT=1 docker build \
		--progress=plain \
		-t $(IMAGE):$(TAG) \
		.

start:
	mkdir -p scratch results
	docker run --rm -it \
		--workdir $(NS3_HOME) \
		-e DISPLAY=$(DISPLAY) \
		-v /tmp/.X11-unix:/tmp/.X11-unix:rw \
		-v $(PWD)/scratch:$(NS3_HOME)/scratch \
		-v $(PWD)/results:/workspace/results \
		$(IMAGE):$(TAG)

