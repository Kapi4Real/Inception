SHELL := /bin/bash
COMPOSE_BIN := $(shell if docker compose version >/dev/null 2>&1; then printf 'docker compose'; elif command -v docker-compose >/dev/null 2>&1; then printf 'docker-compose'; else printf 'docker-compose'; fi)
ifeq ($(shell docker info >/dev/null 2>&1; echo $$?),0)
COMPOSE_PREFIX :=
else
COMPOSE_PREFIX := sudo
endif
COMPOSE := $(COMPOSE_PREFIX) $(COMPOSE_BIN) --env-file srcs/.env -f srcs/docker-compose.yml

.DEFAULT_GOAL := up
.PHONY: help setup check-env build up down logs ps clean fclean re start stop restart

help:
	@echo "Inception - commands:"
	@echo "  make setup     Create data folders, srcs/.env, and local password secrets"
	@echo "  make           Validate configuration, build images and start services"
	@echo "  make build     Build service images"
	@echo "  make up        Build and start the stack"
	@echo "  make ps        Show service status"
	@echo "  make logs      Follow service logs"
	@echo "  make stop      Stop services without removing containers"
	@echo "  make down      Stop and remove containers and network"
	@echo "  make clean     Same as down; persistent host data is kept"
	@echo "  make fclean    Remove Compose volumes too; host data folders are kept"
	@echo "  make re        Rebuild and start the stack"

setup:
	@bash ./setup.sh

check-env: setup
	@bash ./setup.sh --check-env

build: check-env
	@$(COMPOSE) build

up: check-env
	@$(COMPOSE) up --build -d
	@echo "Services started. Open https://ccouton.42.fr/"

start: up

stop:
	@$(COMPOSE) stop

down:
	@$(COMPOSE) down --remove-orphans

restart:
	@$(COMPOSE) restart

logs:
	@$(COMPOSE) logs -f

ps:
	@$(COMPOSE) ps

clean: down

fclean:
	@$(COMPOSE) down -v --remove-orphans
	@echo "Compose volumes removed; data in USER_DATA_PATH remains on the host."

re: down
	@$(MAKE) up
