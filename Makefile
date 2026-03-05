SHELL := /bin/bash

.PHONY: new-instance

new-instance:
	@if [[ -z "$(NAME)" ]]; then \
		echo "Usage: make new-instance NAME=<instance>"; \
		exit 1; \
	fi
	@mkdir -p hooks/$(NAME)
	@if [[ -f $(NAME).env ]]; then \
		echo "$(NAME).env already exists"; \
	else \
		cp template/.env.example $(NAME).env; \
		echo "Created $(NAME).env from template/.env.example"; \
	fi
	@GREP_CMD=$$(command -v rg >/dev/null 2>&1 && echo "rg -q" || echo "grep -q"); \
	if $$GREP_CMD "^$(NAME)\\.adelbeit\\.com" Caddyfile; then \
		echo "Caddyfile already has $(NAME).adelbeit.com"; \
	else \
		echo "" >> Caddyfile; \
		echo "$(NAME).adelbeit.com {" >> Caddyfile; \
		echo "  reverse_proxy pocketbase_$(NAME):8090" >> Caddyfile; \
		echo "  # Local dev only: enable internal TLS" >> Caddyfile; \
		echo "  # tls internal" >> Caddyfile; \
		echo "}" >> Caddyfile; \
		echo "Appended host block to Caddyfile"; \
	fi
	@GREP_CMD=$$(command -v rg >/dev/null 2>&1 && echo "rg -q" || echo "grep -q"); \
	if $$GREP_CMD "^  pocketbase_$(NAME):" docker-compose.yml; then \
		echo "docker-compose.yml already has pocketbase_$(NAME)"; \
	else \
		echo "" >> docker-compose.yml; \
		echo "  pocketbase_$(NAME):" >> docker-compose.yml; \
		echo "    build:" >> docker-compose.yml; \
		echo "      context: ./template" >> docker-compose.yml; \
		echo "      args:" >> docker-compose.yml; \
		echo "        PB_VERSION: \$${PB_VERSION:-0.35.1}" >> docker-compose.yml; \
		echo "    env_file:" >> docker-compose.yml; \
		echo "      - ./$(NAME).env" >> docker-compose.yml; \
		echo "    volumes:" >> docker-compose.yml; \
		echo "      - type: bind" >> docker-compose.yml; \
		echo "        source: ./hooks/$(NAME)" >> docker-compose.yml; \
		echo "        target: /pb/pb_hooks" >> docker-compose.yml; \
		echo "        bind:" >> docker-compose.yml; \
		echo "          create_host_path: true" >> docker-compose.yml; \
		echo "      - pb_$(NAME)_data:/pb/pb_data" >> docker-compose.yml; \
		echo "    networks:" >> docker-compose.yml; \
		echo "      - pb_net" >> docker-compose.yml; \
		echo "Appended service to docker-compose.yml"; \
	fi
	@GREP_CMD=$$(command -v rg >/dev/null 2>&1 && echo "rg -q" || echo "grep -q"); \
	if $$GREP_CMD "^  pb_$(NAME)_data:" docker-compose.yml; then \
		echo "docker-compose.yml already has volume pb_$(NAME)_data"; \
	else \
		echo "  pb_$(NAME)_data:" >> docker-compose.yml; \
		echo "Appended volume to docker-compose.yml"; \
	fi
