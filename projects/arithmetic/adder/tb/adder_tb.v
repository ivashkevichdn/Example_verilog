// adder_tb.v — самопроверяющийся тестбенч для комбинационного сумматора.
// Особенность: клока нет. Подаём вектор, ждём #1 (пока установится выход),
// сравниваем с эталоном, вычисленным независимо.
`timescale 1ns / 1ps
`default_nettype none

module adder_tb;

    localparam integer WIDTH = 8;

    reg  [WIDTH-1:0] a;
    reg  [WIDTH-1:0] b;
    reg              cin;
    wire [WIDTH-1:0] sum;
    wire             cout;

    integer errors = 0;
    integer i;

    adder #(.WIDTH(WIDTH)) dut (
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    // Сравнение {cout,sum} с независимо посчитанным эталоном (WIDTH+1 бит).
    task check;
        reg [WIDTH:0] expected;
        begin
            expected = {1'b0, a} + {1'b0, b} + {{WIDTH{1'b0}}, cin};
            if ({cout, sum} !== expected) begin
                $display("[%0t] ОШИБКА: a=%0d b=%0d cin=%0d -> {cout,sum}=%0d, ожидалось %0d",
                         $time, a, b, cin, {cout, sum}, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("adder_tb.vcd");
        $dumpvars(0, adder_tb);

        // Граничные векторы
        a = 8'd0;   b = 8'd0;   cin = 1'b0; #1 check;
        a = 8'hFF;  b = 8'h01;  cin = 1'b0; #1 check;   // перенос наружу
        a = 8'h0F;  b = 8'h01;  cin = 1'b0; #1 check;
        a = 8'hFF;  b = 8'hFF;  cin = 1'b1; #1 check;   // максимум

        // Случайные векторы. SV-каст WIDTH'(...) явно приводит 32-битный
        // результат $random к нужной разрядности (без предупреждения об усечении).
        for (i = 0; i < 100; i = i + 1) begin
            a   = WIDTH'($random);
            b   = WIDTH'($random);
            cin = 1'($random);
            #1 check;
        end

        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
