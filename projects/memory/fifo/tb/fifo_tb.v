// fifo_tb.v — самопроверяющийся тестбенч для синхронного FIFO.
// Сценарий: сброс -> заполнение до отказа -> проверка игнорирования записи
// в полное FIFO -> вычитывание в порядке FIFO с учётом задержки чтения в 1 такт.
`timescale 1ns / 1ps
`default_nettype none

module fifo_tb;

    localparam integer WIDTH   = 8;
    localparam integer DEPTH   = 4;
    localparam integer CLK_PER = 10;

    reg              clk;
    reg              rst;
    reg              wr_en;
    reg  [WIDTH-1:0] din;
    reg              rd_en;
    wire [WIDTH-1:0] dout;
    wire             full;
    wire             empty;

    integer errors = 0;
    integer i;

    fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (
        .clk   (clk),
        .rst   (rst),
        .wr_en (wr_en),
        .din   (din),
        .rd_en (rd_en),
        .dout  (dout),
        .full  (full),
        .empty (empty)
    );

    initial clk = 1'b0;
    always #(CLK_PER/2) clk = ~clk;

    task check_dout(input [WIDTH-1:0] expected);
        begin
            if (dout !== expected) begin
                $display("[%0t] ОШИБКА: dout=%0d, ожидалось %0d", $time, dout, expected);
                errors = errors + 1;
            end
        end
    endtask

    task check_flag(input value, input expected, input [8*8-1:0] name);
        begin
            if (value !== expected) begin
                $display("[%0t] ОШИБКА: флаг %0s=%b, ожидалось %b", $time, name, value, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("fifo_tb.vcd");
        $dumpvars(0, fifo_tb);

        rst = 1'b1; wr_en = 1'b0; rd_en = 1'b0; din = {WIDTH{1'b0}};
        @(posedge clk); @(negedge clk);
        rst = 1'b0;
        check_flag(empty, 1'b1, "empty");   // после сброса пусто
        check_flag(full,  1'b0, "full");

        // Заполняем FIFO значениями 1..DEPTH
        for (i = 1; i <= DEPTH; i = i + 1) begin
            wr_en = 1'b1; din = i[WIDTH-1:0];
            @(posedge clk); @(negedge clk);
        end
        wr_en = 1'b0;
        check_flag(full,  1'b1, "full");    // теперь полно
        check_flag(empty, 1'b0, "empty");

        // Запись в полное FIFO должна игнорироваться (данные не портятся)
        wr_en = 1'b1; din = 8'hAA;
        @(posedge clk); @(negedge clk);
        wr_en = 1'b0;
        check_flag(full, 1'b1, "full");

        // Вычитываем в порядке FIFO: ожидаем 1..DEPTH (задержка чтения 1 такт)
        for (i = 1; i <= DEPTH; i = i + 1) begin
            rd_en = 1'b1;
            @(posedge clk); @(negedge clk);
            check_dout(i[WIDTH-1:0]);
        end
        rd_en = 1'b0;
        check_flag(empty, 1'b1, "empty");   // всё вычитали

        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
