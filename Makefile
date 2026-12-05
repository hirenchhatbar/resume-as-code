# Only Docker and make are needed on the host.
# Private values (PHONE) come from the git-ignored .env; see .env.example. No quotes in .env.
-include .env

NODE_IMAGE := node:26.13.1-alpine
TTY := $(shell [ -t 0 ] && echo -it)
NODE := docker run --rm $(TTY) --init --user $(shell id -u):$(shell id -g) -e HOME=/tmp -e SITE_URL -e BASE_PATH \
	-v $(CURDIR):/app -w /app/site $(NODE_IMAGE)

TYPST_IMAGE := ghcr.io/typst/typst:0.15.1
TYPST := docker run --rm $(TTY) --init --user $(shell id -u):$(shell id -g) \
	-v $(CURDIR):/app -w /app $(TYPST_IMAGE)
# Resume style. Override on the command line or in .env (for example make resume SIZE=10.5).
# An empty value uses the template default (Libertinus Serif, 10.5, 20, body size, 0.55, 1.8, 1.6).
# FONT: font family from resume/fonts/ (Inter, IBM Plex Sans, Source Sans 3).
FONT ?= Inter
# SIZE: body font size in pt.
SIZE ?= 10
# NAME_SIZE: name size in pt. HEADING_SIZE: section heading size in pt.
NAME_SIZE ?= 24
HEADING_SIZE ?= 12
# LEADING: gap between lines in em (0.55 is about 1.0x line spacing, 0.65 about 1.15x, 0.78 about 1.25x).
LEADING ?= 0.65
# MARGIN_X, MARGIN_Y: page margins in cm.
MARGIN_X ?= 1.0
MARGIN_Y ?= 1.0
TYPST_INPUTS := --font-path /app/resume/fonts $(if $(PHONE),--input "phone=$(PHONE)") $(if $(FONT),--input "font=$(FONT)") $(if $(SIZE),--input "size=$(SIZE)") \
	$(if $(NAME_SIZE),--input "name_size=$(NAME_SIZE)") $(if $(HEADING_SIZE),--input "heading_size=$(HEADING_SIZE)") $(if $(LEADING),--input "leading=$(LEADING)") \
	$(if $(MARGIN_X),--input "margin_x=$(MARGIN_X)") $(if $(MARGIN_Y),--input "margin_y=$(MARGIN_Y)")
# Owner name from data/profile.yaml: "Jane Doe" -> Jane-Doe
OWNER := $(shell sed -n "s/^name: *//p" data/profile.yaml | tr " " "-")
# Variant file name -> PDF name: senior-golang-engineer -> $(OWNER)-Senior-Golang-Engineer.pdf
pdf = resume/out/$(OWNER)-$(shell echo $(1) | sed -E 's/(^|-)([a-z])/\1\u\2/g').pdf
VARIANTS := $(basename $(notdir $(wildcard resume/variants/*.yaml)))

.PHONY: help install og dev build preview validate shell clean resume resume-watch

help: ## List targets
	@grep -hE '^[a-z-]+:.*## ' Makefile | awk -F':.*## ' '{printf "  %-13s %s\n", $$1, $$2}'

install: ## Install site dependencies (site/node_modules)
	$(NODE) npm ci

og: ## Build Open Graph image site/public/og.png from data (Typst)
	@mkdir -p site/public
	$(TYPST) compile --root /app --format png --ppi 144 $(if $(SITE_URL),--input "site=$(SITE_URL)$(BASE_PATH)") site/og.typ site/public/og.png

dev: og ## Run site dev server on http://localhost:4321
	docker run --rm $(TTY) --init --user $(shell id -u):$(shell id -g) -e HOME=/tmp \
		-v $(CURDIR):/app -w /app/site -p 4321:4321 $(NODE_IMAGE) npm run dev

build: og ## Build static site into site/dist
	$(NODE) npm run build

preview: build ## Serve the built site on http://localhost:4321
	docker run --rm $(TTY) --init --user $(shell id -u):$(shell id -g) -e HOME=/tmp \
		-v $(CURDIR):/app -w /app/site -p 4321:4321 $(NODE_IMAGE) npm run preview

validate: ## Validate data/*.yaml and resume/variants/*.yaml against schema/*.schema.json
	@for f in data/*.yaml resume/variants/*.yaml; do s="schema/$$(basename "$$f" .yaml).schema.json"; \
	case "$$f" in resume/variants/*) s=schema/variant.schema.json;; esac; \
	python3 -I -c "import sys,yaml,json,jsonschema; jsonschema.validate(yaml.safe_load(open(sys.argv[1])), json.load(open(sys.argv[2]))); print('valid', sys.argv[1])" "$$f" "$$s" || exit 1; done

shell: ## Open a shell in the Node container
	$(NODE) sh

resume: ## Build PDF resumes into resume/out (all variants, or V=<variant>; optional FONT, SIZE, NAME_SIZE, HEADING_SIZE, LEADING, MARGIN_X, MARGIN_Y)
	@test -n "$(or $(V),$(VARIANTS))" || { echo "No variants in resume/variants/"; exit 1; }
	@mkdir -p resume/out
	@for v in $(or $(V),$(VARIANTS)); do \
		out="resume/out/$(OWNER)-$$(echo $$v | sed -E 's/(^|-)([a-z])/\1\u\2/g').pdf"; \
		$(TYPST) compile --root /app $(TYPST_INPUTS) --input variant=$$v resume/template.typ "$$out" && echo "built $$out" || exit 1; \
	done

resume-watch: ## Rebuild one PDF on save: make resume-watch V=<variant>
	@test -n "$(V)" || { echo "Usage: make resume-watch V=<variant>"; exit 1; }
	@mkdir -p resume/out
	$(TYPST) watch --root /app $(TYPST_INPUTS) --input variant=$(V) resume/template.typ "$(call pdf,$(V))"

clean: ## Remove site build output and generated PDFs
	rm -rf site/dist site/.astro site/public/og.png resume/out/*.pdf
