# =====================================================================
#  ArtiShop : Makefile du projet
#  Une commande pour chaque tÃ¢che : installer, lancer, tester, livrer.
#  Tapez Â« make Â» ou Â« make help Â» pour voir les commandes disponibles.
# =====================================================================
 
# ---------------------------------------------------------------------
# Partie B : variables (modifiables en ligne de commande : make start PORT=4000)
# ---------------------------------------------------------------------
APP      := artishop
PORT     ?= 3000
NPM      := npm
NODE     := node
URL      := http://localhost:$(PORT)
PID_FILE := .$(APP).pid
LOG_FILE := $(APP).log
 
# ---------------------------------------------------------------------
# Partie D : fonctions
#   shell    : lit la version dans package.json (une seule source de vÃ©ritÃ©)
#   wildcard : liste les fichiers sources ; s'ils changent, l'archive est refaite
# ---------------------------------------------------------------------
VERSION  := $(shell $(NODE) -p "require('./package.json').version")
SRC      := $(wildcard src/*.js src/data/*.js public/*)
DIST     := dist
ARCHIVE  := $(DIST)/$(APP)-$(VERSION).tar.gz
 
# ---------------------------------------------------------------------
# Partie E : conditions
#   En CI (make CI=true â€¦), installation stricte Ã  partir de package-lock.json
# ---------------------------------------------------------------------
ifeq ($(CI),true)
  INSTALL_CMD := $(NPM) ci
else
  INSTALL_CMD := $(NPM) install
endif
 
# Partie A : toutes les cibles Â« actions Â» sont dÃ©clarÃ©es .PHONY
.PHONY: help install start dev test-unit test-integration test coverage check health package \
        start-bg stop restart status ci clean distclean
 
# ---------------------------------------------------------------------
# Partie F (bonus) : aide gÃ©nÃ©rÃ©e automatiquement Ã  partir des commentaires Â« ## Â»
# C'est la premiÃ¨re cible : Â« make Â» tout seul affiche donc l'aide.
# ($$ = un vrai Â« $ Â» transmis au shell, et non une variable make)
# ---------------------------------------------------------------------
#help: ## Affiche cette aide
#	@echo "ArtiShop $(VERSION) : commandes disponibles"
#	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
#		awk 'BEGIN {FS = ":.*## "}; {printf "  make %-10s %s\n", $$1, $$2}'
# ---------------------------------------------------------------------
# Partie C : installation incrÃ©mentale
#   node_modules est un VRAI fichier (un dossier) : make compare sa date
#   avec celle de package.json et package-lock.json.
#   npm n'est relancÃ© que si l'un des deux a changÃ©.
#   touch : met Ã  jour la date du dossier, car npm ne le fait pas toujours.
# ---------------------------------------------------------------------
install: node_modules ## Installe les dÃ©pendances (seulement si nÃ©cessaire)
 
node_modules: package.json package-lock.json
	$(INSTALL_CMD)
	@touch $@
 
# ---------------------------------------------------------------------
# Partie A : lancer et tester (aprÃ¨s installation, grÃ¢ce Ã  la dÃ©pendance)
# ---------------------------------------------------------------------
start: node_modules ## Lance ArtiShop (Ctrl+C pour arrÃªter)
	PORT=$(PORT) $(NPM) start
 
dev: node_modules ## Lance ArtiShop en mode dev (redÃ©marre Ã  chaque modification)
	PORT=$(PORT) $(NPM) run dev
 
test: node_modules ## Lance les tests
	$(NPM) test
 
check: test ## Alias de test (nom standard GNU)
 
health: ## VÃ©rifie que le serveur rÃ©pond (il doit Ãªtre lancÃ©)
	@curl -fsS $(URL)/health && echo "" || \
		(echo "ArtiShop ne rÃ©pond pas sur $(URL)" && exit 1)
 
# ---------------------------------------------------------------------
# Partie D : livrable
#   L'archive dÃ©pend des sources : elle n'est refaite que si un fichier change.
#   Â« | $(DIST) Â» : dÃ©pendance d'ordre. Le dossier doit exister,
#   mais sa date ne dÃ©clenche pas de reconstruction.
# ---------------------------------------------------------------------
package: test $(ARCHIVE) ## CrÃ©e l'archive de livraison dans dist/
 
$(ARCHIVE): $(SRC) package.json package-lock.json README.md | $(DIST)
	tar -czf $@ src public package.json package-lock.json README.md
	@echo "Archive crÃ©Ã©e : $@"
 
$(DIST):
	mkdir -p $@
 
# ---------------------------------------------------------------------
# Partie F (bonus) : serveur en arriÃ¨re-plan (comme l'exercice WebAppli)
#   On lance node directement (et non npm start) pour connaÃ®tre son PID.
#   restart rÃ©utilise stop et start-bg au lieu de dupliquer les commandes.
# ---------------------------------------------------------------------
start-bg: node_modules ## Lance ArtiShop en arriÃ¨re-plan
	@if [ -f $(PID_FILE) ] && kill -0 $$(cat $(PID_FILE)) 2>/dev/null; then \
		echo "ArtiShop tourne dÃ©jÃ  (PID $$(cat $(PID_FILE)))"; \
	else \
		PORT=$(PORT) $(NODE) src/server.js > $(LOG_FILE) 2>&1 & echo $$! > $(PID_FILE); \
		echo "ArtiShop dÃ©marrÃ© sur $(URL) (PID $$(cat $(PID_FILE)), logs : $(LOG_FILE))"; \
	fi
 
stop: ## ArrÃªte le serveur lancÃ© en arriÃ¨re-plan
	@if [ -f $(PID_FILE) ]; then \
		kill $$(cat $(PID_FILE)) 2>/dev/null || true; \
		rm -f $(PID_FILE); \
		echo "ArtiShop arrÃªtÃ©"; \
	else \
		echo "ArtiShop ne tourne pas"; \
	fi
 
restart: ## RedÃ©marre le serveur en arriÃ¨re-plan
	@$(MAKE) --no-print-directory stop
	@$(MAKE) --no-print-directory start-bg
 
status: ## Indique si le serveur tourne
	@if [ -f $(PID_FILE) ] && kill -0 $$(cat $(PID_FILE)) 2>/dev/null; then \
		echo "ArtiShop tourne (PID $$(cat $(PID_FILE))) sur $(URL)"; \
	else \
		echo "ArtiShop est arrÃªtÃ©"; \
	fi
 
# ---------------------------------------------------------------------
# Teaser de la sÃ©ance suivante : ce que lancera le serveur d'intÃ©gration continue
# ---------------------------------------------------------------------
ci: ## Installation stricte + tests + archive (comme en CI)
	@$(MAKE) --no-print-directory CI=true install test package
 
# ---------------------------------------------------------------------
# Nettoyage (cibles standards GNU)
# ---------------------------------------------------------------------
clean: ## Supprime l'archive et les logs
	rm -rf $(DIST) $(LOG_FILE)
 
distclean: stop clean ## Remet le projet Ã  l'Ã©tat du dÃ©pÃ´t Git
	rm -rf node_modules

