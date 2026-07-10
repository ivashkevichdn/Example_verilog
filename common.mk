# common.mk — общая логика симуляции для всех подпроектов.
# Включается из Makefile каждого подпроекта: `include ../../../common.mk`.
#
# Имя модуля берётся из имени каталога подпроекта:
#   projects/<категория>/<name>  ->  MOD = <name>
# Ожидается: rtl/<name>.v и tb/<name>_tb.v (верхний модуль <name>_tb).

# --- Инструменты (можно переопределить извне) ---
VERILATOR   ?= verilator
GTKWAVE     ?= gtkwave
VERIBLE_FMT ?= verible-verilog-format

# --- Имя модуля = имя текущего каталога подпроекта ---
MOD := $(notdir $(CURDIR))

# --- Каталоги и файлы ---
RTL_DIR := rtl
TB_DIR  := tb
BUILD   := build

RTL_SRCS := $(wildcard $(RTL_DIR)/*.v)
TB_SRC   := $(TB_DIR)/$(MOD)_tb.v

BIN := $(MOD)_tb
VCD := $(BUILD)/$(MOD)_tb.vcd

# --- Флаги Verilator ---
# --binary/--timing/--trace : самостоятельный бинарник + поддержка #-задержек + .vcd
# -Wall / -Wno-BLKSEQ       : все предупреждения, кроме идиомы клока в тестбенче
# -Wno-fatal                : предупреждения ПОКАЗЫВАЮТСЯ, но не блокируют запуск sim
#                             (строгая проверка RTL — в цели `lint`)
# -j 0                      : распараллелить компиляцию
VFLAGS := --binary --timing --trace -Wall -Wno-BLKSEQ -Wno-fatal -j 0

.PHONY: sim wave lint verilate format clean help

help:
	@echo "Подпроект: $(MOD)  (каталог: $(CURDIR))"
	@echo "make sim    — собрать и запустить симуляцию"
	@echo "make wave   — симуляция + открыть волны в GTKWave"
	@echo "make lint   — статический анализ RTL без сборки"
	@echo "make format — автоформат .v через Verible"
	@echo "make clean  — удалить build/"

# Сборка + запуск. Бинарник в build/, запускается оттуда, поэтому .vcd
# (простое имя в $dumpfile) появляется в том же каталоге.
sim: $(RTL_SRCS) $(TB_SRC)
	@mkdir -p $(BUILD)
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD) --top-module $(MOD)_tb -o $(BIN) $(RTL_SRCS) $(TB_SRC)
	@cd $(BUILD) && ./$(BIN)

wave: sim
	$(GTKWAVE) $(VCD) >/dev/null 2>&1 &

# Статический анализ только RTL (без тестбенча: в нём #-задержки и initial).
lint: $(RTL_SRCS)
	$(VERILATOR) --lint-only -Wall --top-module $(MOD) $(RTL_SRCS)
	@echo "Lint OK: $(MOD)"

verilate: lint

format:
	@command -v $(VERIBLE_FMT) >/dev/null 2>&1 || \
		{ echo "verible-verilog-format не установлен. Релизы: https://github.com/chipsalliance/verible/releases"; exit 1; }
	$(VERIBLE_FMT) --inplace $(RTL_SRCS) $(wildcard $(TB_DIR)/*.v)
	@echo "Формат применён: $(MOD)"

clean:
	rm -rf $(BUILD)
