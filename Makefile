.PHONY: all deps build run test clean

FLUTTER := flutter
GO := go

all: deps build

deps:
	$(FLUTTER) pub get
	cd go && $(GO) mod tidy

run:
	$(FLUTTER) run

test:
	$(FLUTTER) test

clean:
	$(FLUTTER) clean

build-linux:
	cd go/bridge && CGO_ENABLED=1 GOOS=linux GOARCH=amd64 \
		$(GO) build -buildmode=c-shared -o ../../linux/libtailscale.so .
	$(FLUTTER) build linux --release

build-windows:
	cd go/bridge && CGO_ENABLED=1 GOOS=windows GOARCH=amd64 \
		$(GO) build -buildmode=c-shared -o ../../windows/tailscale.dll .
	$(FLUTTER) build windows --release
