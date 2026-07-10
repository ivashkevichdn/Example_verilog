# Makefile — учебный поток симуляции Verilog на open-source тулчейне.
#
# Соглашение о структуре:
#   rtl/<name>.v        — синтезируемые RTL-модули
#   tb/<name>_tb.v      — тестбенч, верхний модуль называется <name>_tb
#   build/              — артефакты сборки (.out, .vcd); в git не хранится
#
# Основные команды (MOD — имя модуля, по умолчанию counter):
#   make sim  MOD=counter   — скомпилировать и запустить симуляцию
#   make wave MOD=counter   — запустить симуляцию и открыть волны в GTKWave
#   make lint MOD=counter   — проверка синтаксиса без запуска
#   make clean              — удалить каталог build/

# --- Инструменты ---
IVERILOG := iverilog
VVP      := vvp
GTKWAVE  := gtkwave

# --- Каталоги ---
RTL_DIR := rtl
TB_DIR  := tb
BUILD   := build

# --- Флаги компиляции ---
# -g2012  : стандарт Verilog-2001/2005 + SystemVerilog-2012 конструкции
# -Wall   : все предупреждения (важно для дисциплины RTL)
# -I      : путь поиска для `include
IFLAGS := -g2012 -Wall -I$(RTL_DIR)

# --- Параметр: какой модуль симулировать ---
MOD ?= counter

# Все RTL-файлы компилируются вместе (модули = определения, конфликтов нет),
# что автоматически разрешает зависимости между модулями.
RTL_SRCS := $(wildcard $(RTL_DIR)/*.v)
TB_SRC   := $(TB_DIR)/$(MOD)_tb.v
OUT      := $(BUILD)/$(MOD)_tb.out
VCD      := $(BUILD)/$(MOD)_tb.vcd

.PHONY: sim wave lint clean help

help:
	@echo "make sim  MOD=<name>  — скомпилировать и запустить симуляцию"
	@echo "make wave MOD=<name>  — симуляция + открыть волны в GTKWave"
	@echo "make lint MOD=<name>  — проверка синтаксиса без запуска"
	@echo "make clean            — удалить build/"

# Компиляция тестбенча вместе со всеми RTL в исполняемый файл vvp
$(OUT): $(RTL_SRCS) $(TB_SRC) | $(BUILD)
	$(IVERILOG) $(IFLAGS) -s $(MOD)_tb -o $@ $(RTL_SRCS) $(TB_SRC)

# Запуск симуляции. vvp запускается в build/, туда же пишется .vcd
sim: $(OUT)
	@cd $(BUILD) && $(VVP) $(MOD)_tb.out

# Открытие волновой диаграммы (зависит от завершённой симуляции)
wave: sim
	$(GTKWAVE) $(VCD) >/dev/null 2>&1 &

# Быстрая проверка синтаксиса без генерации файла
lint: $(RTL_SRCS) $(TB_SRC)
	$(IVERILOG) $(IFLAGS) -t null -s $(MOD)_tb $(RTL_SRCS) $(TB_SRC)
	@echo "Синтаксис OK: $(MOD)"

$(BUILD):
	mkdir -p $(BUILD)

clean:
	rm -rf $(BUILD)
