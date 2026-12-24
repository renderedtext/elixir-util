.PHONY: console test

ELIXIR_IMAGE?=elixir:1.20.5-otp-28
CMD?=/bin/bash

DOCKER_RUN=docker run --rm -v $(PWD):/app -w /app -e MIX_ENV=test
SETUP=(command -v git || (apt-get update && apt-get install -y --no-install-recommends git ca-certificates)) && mix local.hex --force && mix local.rebar --force

console:
	$(DOCKER_RUN) -it $(ELIXIR_IMAGE) $(CMD)

test:
	$(DOCKER_RUN) $(ELIXIR_IMAGE) sh -c "$(SETUP) && mix do deps.get, test"
