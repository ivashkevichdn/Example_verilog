# Example_verilog

Учебный репозиторий для изучения **Verilog** и методологии проектирования **RTL-модулей**.
Работа ведётся только в симуляции на open-source тулчейне — целевых ПЛИС и синтеза здесь нет.
Каждый модуль сопровождается самопроверяющимся тестбенчем.

## Требования

Обязательно:

- [Verilator](https://www.veripool.org/verilator/) **5.x** (`verilator`) — сборка и симуляция
  (режим `--binary --timing`), а также статический анализ RTL
- [GTKWave](https://gtkwave.sourceforge.net/) (`gtkwave`) — просмотр волновых диаграмм
- `make`, компилятор `g++` (нужен Verilator)

Рекомендуется доустановить (по мере роста):

- [Verible](https://github.com/chipsalliance/verible) — линтер и автоформат стиля (`make format`)
- [Yosys](https://yosyshq.net/yosys/) — синтез (проверка синтезируемости кода)
- [cocotb](https://www.cocotb.org/) — тестбенчи на Python

## Структура

```
Example_verilog/
├── Makefile              # диспетчер подпроектов
├── common.mk             # общая логика Verilator (включается подпроектами)
├── templates/            # скелеты для `make new` (rtl, tb, README, Makefile)
└── projects/             # подпроекты, сгруппированы по категориям
    └── basics/
        └── counter/
            ├── Makefile  # подключает common.mk (ищет его вверх по дереву)
            ├── README.md # учебное описание модуля
            ├── rtl/counter.v
            ├── tb/counter_tb.v
            └── build/    # артефакты (.vcd, бинарник) — не хранится в git
```

Каждый RTL-модуль — самостоятельный подпроект в `projects/<категория>/<модуль>/`
со своими `rtl/`, `tb/` и `README.md`. Общая логика сборки — в `common.mk`,
подключаемом тонким Makefile подпроекта.

## Учебные модули

| Модуль | Категория | Что демонстрирует |
|--------|-----------|-------------------|
| [counter](projects/basics/counter/README.md)             | basics     | синхронный счётчик, сброс, enable |
| [shift_reg](projects/basics/shift_reg/README.md)         | basics     | сдвиговый регистр (SIPO), enable |
| [adder](projects/arithmetic/adder/README.md)             | arithmetic | комбинационная логика, работа с шириной шин |
| [traffic_light](projects/fsm/traffic_light/README.md)    | fsm        | конечный автомат (FSM) Мура |
| [fifo](projects/memory/fifo/README.md)                   | memory     | синхронная очередь, память, указатели |

У каждого модуля свой `README.md` с описанием, интерфейсом и идеями для
экспериментов.

## Быстрый старт

```bash
make sim  PRJ=counter          # собрать (Verilator) и запустить симуляцию
make wave PRJ=counter          # симуляция + открыть волны в GTKWave
make lint PRJ=counter          # статический анализ RTL без сборки
make format PRJ=counter        # автоформат .v через Verible
make list                      # список всех подпроектов
make clean-all                 # очистить build/ во всех подпроектах
make help                      # список команд
```

`PRJ` — имя модуля (диспетчер найдёт его в `projects/`) или явный путь
`<категория>/<модуль>` (`PRJ=basics/counter`). По умолчанию `counter`.
Подпроект можно собрать и напрямую: `make -C projects/basics/counter sim`.
Тестбенч сам печатает вердикт `РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН` / `ПРОВАЛ`.

## Как добавить свой модуль

Через шаблон (рекомендуется):

```bash
make new CAT=<категория> PRJ=<name>   # напр. make new CAT=arithmetic PRJ=adder
```

Создаст `projects/<категория>/<name>/` с готовыми `rtl/<name>.v`, `tb/<name>_tb.v`
и Makefile. Дальше отредактируй RTL и тестбенч, затем:

```bash
make lint PRJ=<name> && make sim PRJ=<name>
```

Вручную: создай `projects/<категория>/<name>/{rtl/<name>.v, tb/<name>_tb.v, Makefile}`,
где Makefile копируется из `templates/Makefile` (он сам находит `common.mk`),
верхний модуль тестбенча — `<name>_tb`, а `$dumpfile("<name>_tb.vcd")`
использует простое имя без пути.

## Соглашения по коду

- Синхронный дизайн: логика состояния в `always @(posedge clk)` с неблокирующим `<=`.
- Комбинационная логика: `always @(*)` с блокирующим `=`.
- В начале файла — `` `timescale 1ns / 1ps `` и `` `default_nettype none ``.
- Разрядность параметризуется через `parameter` (например, `WIDTH`).
- Тестбенчи самопроверяющиеся: генератор клока, явный сброс, сравнение через `!==`.

Образец методологии — `projects/basics/counter/`.
