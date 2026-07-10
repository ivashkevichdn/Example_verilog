// counter_tb.v — самопроверяющийся тестбенч для модуля counter.
// Демонстрирует методологию верификации: генерация клока, последовательность
// сброса, подача стимулов, автоматическая проверка (self-checking), дамп волн.
`timescale 1ns / 1ps
`default_nettype none

module counter_tb;

    // Параметры теста
    localparam integer WIDTH   = 4;
    localparam integer CLK_PER = 10;   // период клока, нс

    // Сигналы для подключения к DUT (Device Under Test)
    reg              clk;
    reg              rst;
    reg              en;
    wire [WIDTH-1:0] count;

    integer errors = 0;

    // Экземпляр проверяемого модуля
    counter #(.WIDTH(WIDTH)) dut (
        .clk   (clk),
        .rst   (rst),
        .en    (en),
        .count (count)
    );

    // Генератор тактового сигнала: меандр с периодом CLK_PER
    initial clk = 1'b0;
    always #(CLK_PER/2) clk = ~clk;

    // Задача проверки ожидаемого значения
    task check(input [WIDTH-1:0] expected);
        begin
            if (count !== expected) begin
                $display("[%0t] ОШИБКА: count=%0d, ожидалось %0d", $time, count, expected);
                errors = errors + 1;
            end
        end
    endtask

    // Основной сценарий
    initial begin
        // Настройка дампа волн для GTKWave (файл создаётся в каталоге запуска)
        $dumpfile("counter_tb.vcd");
        $dumpvars(0, counter_tb);

        // Начальные значения и сброс
        rst = 1'b1;
        en  = 1'b0;
        @(posedge clk);           // применяем сброс на одном фронте
        @(negedge clk);
        rst = 1'b0;
        check(0);

        // Считаем 5 тактов с разрешением
        en = 1'b1;
        repeat (5) @(posedge clk);
        @(negedge clk);
        check(5);

        // Снимаем разрешение — значение должно замереть
        en = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        check(5);

        // Повторный сброс на лету
        rst = 1'b1;
        @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        check(0);

        // Итог
        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
