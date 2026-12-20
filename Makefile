.PHONY: test lint build compose up down load

test:
	cd app && npm test

lint:
	cd app && npm run lint

build:
	docker build -t devops-pf-api:local ./app --target runtime

compose:
	docker compose up --build -d

up:
	chmod +x scripts/*.sh
	./scripts/local-up.sh

down:
	chmod +x scripts/local-down.sh
	./scripts/local-down.sh

load:
	chmod +x scripts/load-test.sh
	./scripts/load-test.sh

diagnose:
	chmod +x scripts/diagnose.sh
	./scripts/diagnose.sh