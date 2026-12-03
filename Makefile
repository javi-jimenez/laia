# ============================================================
#  LAIA — Makefile
#  Generación de PDFs de whitepapers y tareas del proyecto.
# ============================================================

SHELL := /bin/bash

# ---------- Variables ----------
empty :=
space := $(empty) $(empty)

REPO_ROOT := $(CURDIR)
PDF_DIR   := pdf
OUT_DIR   := $(PDF_DIR)/out
WP_DIR    := whitepapers

PANDOC    ?= pandoc
XELATEX   ?= xelatex
PYTHON    ?= python3

# ---------- Ayuda ----------
.PHONY: help
help:
	@echo "LAIA — Inteligencia Artificial Ética"
	@echo ""
	@echo "Objetivos disponibles:"
	@echo "  make deps        Instala dependencias (pandoc + TeX Live) en Ubuntu"
	@echo "  make index       Regenera el índice de whitepapers en los README"
	@echo "  make index-check Verifica que el índice esté actualizado (CI)"
	@echo "  make articles    Regenera el índice de artículos (articles/)"
	@echo "  make articles-check  Verifica que el índice de artículos esté al día"
	@echo "  make dois        Escribe el DOI dentro de cada whitepaper"
	@echo "  make citations   Genera CITATION.cff, references.bib y metadata.json"
	@echo "  make citations-check  Verifica que la citación esté actualizada (CI)"
	@echo "  make orcid-sync  Trae el ORCID desde Redis (cluster-config) y regenera"
	@echo "  make zenodo-list Lista borradores y publicados con sus enlaces"
	@echo "  make zenodo-publish-one SLUG=...  Publica un whitepaper concreto"
	@echo "  make pdfs        Genera los PDFs de todos los whitepapers"
	@echo "  make pdf-one     Genera un PDF concreto (WP=whitepapers/<archivo>.md)"
	@echo "  make release     Genera los PDFs y crea un Release de GitHub (TAG=..., NOTES=...)"
	@echo "  make clean       Elimina los PDFs generados"
	@echo "  make check       Verifica que las dependencias están instaladas"
	@echo ""
	@echo "Ejemplo de un solo PDF:"
	@echo "  make pdf-one WP=whitepapers/acs-assistant-context-standard.md"
	@echo ""
	@echo "Ejemplos de release:"
	@echo "  make release TAG=v1.0.0 NOTES=\"LAIA Whitepapers v1.0\""
	@echo "  make release   (usa TAG vX.Y.Z y NOTES por defecto)"

# ---------- Dependencias (Ubuntu) ----------
.PHONY: deps
deps:
	@echo "▶ Instalando dependencias para la generación de PDFs..."
	sudo apt-get update
	sudo apt-get install -y pandoc texlive-xetex texlive-latex-base \
		texlive-latex-recommended texlive-latex-extra texlive-fonts-recommended \
		texlive-fonts-extra lmodern
	@echo "✅ Dependencias instaladas."

# ---------- Verificación ----------
.PHONY: check
check:
	@command -v $(PANDOC) >/dev/null 2>&1 || { echo "❌ pandoc no está instalado. Ejecuta: make deps"; exit 1; }
	@command -v $(XELATEX) >/dev/null 2>&1 || { echo "❌ xelatex no está instalado. Ejecuta: make deps"; exit 1; }
	@echo "✅ Dependencias disponibles: $(PANDOC) y $(XELATEX)."

# ---------- Índice de whitepapers ----------
# El front matter de cada whitepaper (title, date, status, order, topic) es la
# única fuente de verdad: las tablas de README.md y whitepapers/README.md se
# regeneran a partir de él. Añadir un whitepaper = crear el .md con su front
# matter y ejecutar `make index` (el CI también lo comprueba).
.PHONY: index
index:
	@$(PYTHON) scripts/whitepaper_index.py

.PHONY: index-check
index-check:
	@$(PYTHON) scripts/whitepaper_index.py --check

# ---------- Índice de artículos ----------
# Los artículos viven en articles/, no en whitepapers/: no llevan numeración WP,
# no tienen PDF en la release y su DOI viene de la publicación en el blog, no
# de zenodo-publish. Por eso tienen generador propio y no tocan el de arriba.
.PHONY: articles
articles:
	@$(PYTHON) scripts/article_index.py

.PHONY: articles-check
articles-check:
	@$(PYTHON) scripts/article_index.py --check

# ---------- DOI dentro de cada whitepaper ----------
# GitHub no admite metaetiquetas por fichero en Markdown: la única forma de
# que el DOI se lea al abrir el documento es escribirlo allí. Lo hace este
# target desde whitepapers/dois.json (la fuente).
.PHONY: dois
dois:
	@$(PYTHON) scripts/whitepaper_dois.py

.PHONY: dois-check
dois-check:
	@$(PYTHON) scripts/whitepaper_dois.py --check

# ---------- Metadatos de citación ----------
# Genera CITATION.cff (botón "Cite this repository" de GitHub), el BibTeX y un
# feed JSON que consume la web. Los DOI de whitepapers/dois.json (los escribe
# scripts/zenodo_publish.py) se incorporan automáticamente.
.PHONY: citations
citations:
	@$(PYTHON) scripts/whitepaper_citations.py

.PHONY: citations-check
citations-check:
	@$(PYTHON) scripts/whitepaper_citations.py --check

# ---------- Identidad desde Redis ----------
# El ORCID vive en el cluster-config de Redis (config:laia:author_orcid, repo
# brisecom-config). Este target lo trae a whitepapers/authors.json para no
# escribirlo dos veces.
.PHONY: orcid-sync
orcid-sync:
	@$(PYTHON) scripts/orcid_from_redis.py
	@$(MAKE) index citations

.PHONY: orcid-check
orcid-check:
	@$(PYTHON) scripts/orcid_from_redis.py --check

# ---------- Registro en Zenodo (DOI) ----------
# Sin --publish solo crea borradores privados; publicar es permanente.
.PHONY: zenodo-dry
zenodo-dry:
	@$(PYTHON) scripts/zenodo_publish.py --dry-run

.PHONY: zenodo-draft
zenodo-draft:
	@$(PYTHON) scripts/zenodo_publish.py

.PHONY: zenodo-list
zenodo-list:
	@$(PYTHON) scripts/zenodo_publish.py --list

# Publicar UNO: make zenodo-publish-one SLUG=<slug>
.PHONY: zenodo-publish-one
zenodo-publish-one:
	@test -n "$(SLUG)" || { echo "❌ Usa: make zenodo-publish-one SLUG=<slug>"; echo "   Lista: make zenodo-list"; exit 1; }
	@$(PYTHON) scripts/zenodo_publish.py --publish --only "$(SLUG)"
	@$(MAKE) citations

.PHONY: zenodo-publish
zenodo-publish:
	@$(PYTHON) scripts/zenodo_publish.py --publish
	@$(MAKE) citations

# ---------- Generar todos los PDFs ----------
.PHONY: pdfs
pdfs: check
	@mkdir -p $(OUT_DIR)
	@bash $(PDF_DIR)/generate_pdfs.sh
	@echo ""
	@echo "✅ PDFs generados en $(OUT_DIR)/"

# ---------- Generar un único PDF ----------
.PHONY: pdf-one
pdf-one: check
	@test -n "$(WP)" || { echo "❌ Usa: make pdf-one WP=whitepapers/<archivo>.md"; exit 1; }
	@test -f "$(WP)" || { echo "❌ No existe: $(WP)"; exit 1; }
	@mkdir -p $(OUT_DIR)
	@bash $(PDF_DIR)/generate_pdfs.sh "$(WP)"
	@echo ""
	@echo "✅ PDF generado en $(OUT_DIR)/"

# ---------- Limpiar ----------
.PHONY: clean
clean:
	@rm -rf $(OUT_DIR)
	@echo "✔ Directorio $(OUT_DIR)/ eliminado."

# ---------- Crear Release de GitHub ----------
# Genera los PDFs y crea un release con:
#   - Un zip con los documentos .md de la raíz (Proyecto-IA-*.md + README).
#   - Un zip con los whitepapers .md.
#   - Los PDFs de los whitepapers como assets.
# El tag usa el patrón de los releases históricos: AAAAMMDDHHMM-Nombre
# (ej. 202608270110-LAIA-Whitepapers). Uso: make release NAME="nombre"
.PHONY: release
release: index dois citations pdfs
	@command -v gh >/dev/null 2>&1 || { echo "❌ gh CLI no está instalado. Instala con: sudo apt install gh"; exit 1; }
	@gh auth status >/dev/null 2>&1 || { echo "❌ gh no está autenticado. Ejecuta: gh auth login"; exit 1; }
	$(eval TS := $(shell date +%Y%m%d%H%M))
	$(eval NAME ?= LAIA-Whitepapers)
	$(eval TAG := $(TS)-$(NAME))
	$(eval TITLE := $(subst -,$(space),$(NAME)))
	$(eval DOC_ZIP := $(OUT_DIR)/documentos-$(TS).zip)
	$(eval WP_ZIP := $(OUT_DIR)/whitepapers-$(TS).zip)
	@echo "▶ Empaquetando documentos y whitepapers..."
	@cd "$(REPO_ROOT)" && zip -j "$(DOC_ZIP)" *.md
	@cd "$(REPO_ROOT)" && zip -j "$(WP_ZIP)" whitepapers/*.md
	@echo "▶ Creando release $(TAG)..."
	@gh release create "$(TAG)" "$(DOC_ZIP)" "$(WP_ZIP)" $(OUT_DIR)/*.pdf --title "$(TITLE)" --notes "Documentos y whitepapers de LAIA — $(TS)"
	@echo "✅ Release $(TAG) creado con documentos, whitepapers y PDFs."
