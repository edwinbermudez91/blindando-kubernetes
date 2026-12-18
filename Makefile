PROFILE ?= kind
export PROFILE
.PHONY: help doctor cluster-up bootstrap status cluster-down validate lab-08
help:
	@echo 'make doctor | cluster-up | bootstrap | status | validate | practicas | charts | schemas | cluster-down'
	@echo 'make lab-05 | test-05 | clean-05  (01 a 09)'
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
