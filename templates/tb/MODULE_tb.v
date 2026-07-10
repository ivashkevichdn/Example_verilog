// MODULE_tb.v — самопроверяющийся тестбенч для модуля MODULE.
`timescale 1ns / 1ps
`default_nettype none

module MODULE_tb;

    localparam integer WIDTH   = 8;
    localparam integer CLK_PER = 10;   // период клока, нс

    reg              clk;
    reg              rst;
    wire [WIDTH-1:0] out;

    integer errors = 0;

    // Проверяемый модуль (DUT)
    MODULE #(.WIDTH(WIDTH)) dut (
        .clk (clk),
        .rst (rst),
        .out (out)
    );

    // Генератор тактового сигнала
    initial clk = 1'b0;
    always #(CLK_PER/2) clk = ~clk;

    // Проверка ожидаемого значения
    task check(input [WIDTH-1:0] expected);
        begin
            if (out !== expected) begin
                $display("[%0t] ОШИБКА: out=%0d, ожидалось %0d", $time, out, expected);
                errors = errors + 1;
            end
        end
    endtask

    // Сценарий
    initial begin
        $dumpfile("MODULE_tb.vcd");
        $dumpvars(0, MODULE_tb);

        // Сброс
        rst = 1'b1;
        @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        check(0);

        // TODO: добавь стимулы и проверки через check(...)

        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
