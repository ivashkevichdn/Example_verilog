# Makefile — диспетчер подпроектов учебного репозитория.
#
# Каждый RTL-модуль — самостоятельный подпроект в
#   projects/<категория>/<модуль>/  (rtl/, tb/, свой Makefile)
# и собирается через общий common.mk. Модуль можно собрать и напрямую:
#   cd projects/basics/counter && make sim
#
# Команды из корня (PRJ — имя модуля или путь <категория>/<модуль>):
#   make sim  PRJ=counter          — собрать и запустить (поиск по имени модуля)
#   make sim  PRJ=basics/counter   — то же, но явным путём
#   make wave PRJ=counter          — симуляция + GTKWave
#   make lint PRJ=counter          — статический анализ RTL
#   make list                      — список всех подпроектов
#   make new  CAT=basics PRJ=adder — создать новый подпроект из шаблона
#   make clean-all                 — очистить build/ во всех подпроектах

PROJECTS_DIR := projects
PRJ ?= counter

# Путь к подпроекту: сначала как явный путь projects/$(PRJ),
# иначе — поиск каталога по имени модуля внутри projects/.
PRJ_PATH := $(firstword $(wildcard $(PROJECTS_DIR)/$(PRJ)) \
              $(shell find $(PROJECTS_DIR) -type d -name '$(notdir $(PRJ))' 2>/dev/null))

.PHONY: sim wave lint verilate schema format clean list clean-all new help

# Делегирование в Makefile подпроекта
sim wave lint verilate schema format clean:
	@test -n "$(PRJ_PATH)" || { echo "Подпроект '$(PRJ)' не найден в $(PROJECTS_DIR)/. См. 'make list'."; exit 1; }
	@$(MAKE) --no-print-directory -C $(PRJ_PATH) $@

# Подпроект = каталог, содержащий rtl/ (на любой глубине под projects/).
list:
	@echo "Подпроекты:"
	@find $(PROJECTS_DIR) -type d -name rtl 2>/dev/null | \
		sed 's|/rtl$$||; s|^$(PROJECTS_DIR)/|  |' | sort || echo "  (нет)"

clean-all:
	@find $(PROJECTS_DIR) -type d -name rtl 2>/dev/null | while read d; do \
		$(MAKE) --no-print-directory -C "$$(dirname $$d)" clean; \
	done

# Создание нового подпроекта из templates/. CAT необязателен:
#   make new PRJ=adder                -> projects/adder/
#   make new CAT=arithmetic PRJ=adder -> projects/arithmetic/adder/
new:
	@test -n "$(PRJ)" || { echo "Укажи имя модуля: make new [CAT=<категория>] PRJ=<модуль>"; exit 1; }
	@dest="$(PROJECTS_DIR)$(if $(CAT),/$(CAT))/$(PRJ)"; \
	 if [ -e "$$dest" ]; then echo "Уже существует: $$dest"; exit 1; fi; \
	 mkdir -p "$$dest/rtl" "$$dest/tb"; \
	 sed 's/MODULE/$(PRJ)/g' templates/rtl/MODULE.v    > "$$dest/rtl/$(PRJ).v"; \
	 sed 's/MODULE/$(PRJ)/g' templates/tb/MODULE_tb.v  > "$$dest/tb/$(PRJ)_tb.v"; \
	 sed 's/MODULE/$(PRJ)/g' templates/README.md       > "$$dest/README.md"; \
	 cp templates/Makefile "$$dest/Makefile"; \
	 echo "Создан подпроект: $$dest"; \
	 echo "Проверка:  make lint PRJ=$(PRJ)  &&  make sim PRJ=$(PRJ)"

help:
	@echo "make sim  PRJ=<модуль>          — собрать и запустить симуляцию"
	@echo "make wave PRJ=<модуль>          — симуляция + открыть волны в GTKWave"
	@echo "make lint PRJ=<модуль>          — статический анализ RTL"
	@echo "make schema PRJ=<модуль>        — синтез в netlist (Yosys) + схема в SVG"
	@echo "make format PRJ=<модуль>        — автоформат через Verible"
	@echo "make clean PRJ=<модуль>         — очистить build/ подпроекта"
	@echo "make list                       — список подпроектов"
	@echo "make clean-all                  — очистить build/ во всех подпроектах"
	@echo "make new [CAT=<кат>] PRJ=<модуль> — создать новый подпроект из шаблона"
