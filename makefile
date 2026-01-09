.PHONY: build run test

build:
	docker build -t distcc-server:latest --force-rm=true .

run:
	docker-compose up -d

test:
	./tests/test_image.sh
