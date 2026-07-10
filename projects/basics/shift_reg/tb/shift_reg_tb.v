// shift_reg_tb.v — самопроверяющийся тестбенч для сдвигового регистра.
// Вдвигаем известный шаблон бит и проверяем, что после WIDTH сдвигов
// он полностью оказался в регистре; затем проверяем «замирание» при en=0.
`timescale 1ns / 1ps
`default_nettype none

module shift_reg_tb;

    localparam integer WIDTH   = 4;
    localparam integer CLK_PER = 10;

    reg              clk;
    reg              rst;
    reg              en;
    reg              sin;
    wire             sout;
    wire [WIDTH-1:0] pout;

    integer errors = 0;
    integer i;
    reg [WIDTH-1:0] pattern;

    shift_reg #(.WIDTH(WIDTH)) dut (
        .clk  (clk),
        .rst  (rst),
        .en   (en),
        .sin  (sin),
        .sout (sout),
        .pout (pout)
    );

    initial clk = 1'b0;
    always #(CLK_PER/2) clk = ~clk;

    task check(input [WIDTH-1:0] expected);
        begin
            if (pout !== expected) begin
                $display("[%0t] ОШИБКА: pout=%b, ожидалось %b", $time, pout, expected);
                errors = errors + 1;
            end
            // sout — это старший бит регистра; проверим соответствие.
            if (sout !== expected[WIDTH-1]) begin
                $display("[%0t] ОШИБКА: sout=%b, ожидалось %b", $time, sout, expected[WIDTH-1]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("shift_reg_tb.vcd");
        $dumpvars(0, shift_reg_tb);

        // Сброс
        rst = 1'b1; en = 1'b0; sin = 1'b0;
        @(posedge clk); @(negedge clk);
        rst = 1'b0;
        check(0);

        // Вдвигаем шаблон старшим битом вперёд: sin = pattern[3], [2], [1], [0].
        pattern = 4'b1011;
        en = 1'b1;
        for (i = WIDTH-1; i >= 0; i = i - 1) begin
            sin = pattern[i];
            @(posedge clk); @(negedge clk);
        end
        check(pattern);   // после WIDTH сдвигов регистр = шаблону

        // При en=0 содержимое не меняется, даже если sin активен.
        en = 1'b0; sin = 1'b1;
        repeat (2) begin @(posedge clk); @(negedge clk); end
        check(pattern);

        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
