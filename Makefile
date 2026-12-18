PROFILE ?= kind
export PROFILE
.PHONY: help doctor cluster-up bootstrap status cluster-down validate lab-08
help:
	@echo 'make doctor | cluster-up | bootstrap | status | validate | practicas | charts | schemas | cluster-down'
	@echo 'make lab-05 | test-05 | clean-05  (01 a 13)'
	@echo 'make proyectos | proyecto-p1 | test-p1 | clean-p1  (p1 a p3)'
doctor bootstrap status:
	@./scripts/setup.sh $@
cluster-up:
	@./scripts/setup.sh up
cluster-down:
	@./scripts/setup.sh down
validate:
	@./scripts/validate.sh
lab-08:
	@./scripts/lab.sh run 08
lab-%: bootstrap
	@./scripts/lab.sh run $*
test-p%:
	@bash scripts/proyecto.sh test p$*
clean-p%:
	@bash scripts/proyecto.sh clean p$*
test-%:
	@./scripts/lab.sh test $*
clean-%:
	@./scripts/lab.sh clean $*

.PHONY: charts
charts:
	@bash scripts/charts.sh

.PHONY: schemas
schemas:
	@bash scripts/charts.sh schemas


.PHONY: practicas
practicas:
	@python3 -m unittest discover -s tests -p 'test_practicas.py' -v

.PHONY: proyectos
proyectos:
	@set -e; for id in p1 p2 p3; do \
	  $(MAKE) "proyecto-$$id" && $(MAKE) "test-$$id" || exit 1; \
	  $(MAKE) "clean-$$id"; \
	done
proyecto-%:
	@bash scripts/proyecto.sh run $*
