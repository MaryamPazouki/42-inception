NAME = inception

COMPOSE = docker compose -f srcs/docker-compose.yml

all: setup up  #Setup hosts and builds your 3 images from your Dockerfiles

setup: generate-secrets setup-hosts

generate-secrets:
	@mkdir -p secrets
	@if [ ! -f secrets/db_root_password ]; then \
		openssl rand -base64 32 | tr -d '\n' > secrets/db_root_password && echo "✓ Generated db_root_password"; \
	fi
	@if [ ! -f secrets/db_user_password ]; then \
		openssl rand -base64 32 | tr -d '\n' > secrets/db_user_password && echo "✓ Generated db_user_password"; \
	fi
	@if [ ! -f secrets/wp_admin_password ]; then \
		openssl rand -base64 16 | tr -d '\n' > secrets/wp_admin_password && echo "✓ Generated wp_admin_password"; \
	fi
	@if [ ! -f secrets/wp_user_password ]; then \
		openssl rand -base64 16 | tr -d '\n' > secrets/wp_user_password && echo "✓ Generated wp_user_password"; \
	fi

setup-hosts:
	@grep -q "mpazouki.42.fr" /etc/hosts || (echo "127.0.0.1 mpazouki.42.fr" | sudo tee -a /etc/hosts > /dev/null && echo "✓ Added mpazouki.42.fr to /etc/hosts") || true

up:
	$(COMPOSE) up --build -d

down:
	$(COMPOSE) down  #stops everything but keeps volumes.

clean:
	$(COMPOSE) down --rmi all --volumes   #Stops everything and deletes images + volumes.

fclean: clean    #resets your project to zero.
	sudo rm -rf /home/mpazouki/data/mariadb/*
	sudo rm -rf /home/mpazouki/data/wordpress/*
	rm -rf secrets/*

re: fclean up  #Full rebuild from scratch.
