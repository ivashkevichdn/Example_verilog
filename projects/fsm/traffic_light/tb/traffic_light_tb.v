// traffic_light_tb.v — самопроверяющийся тестбенч для FSM-светофора.
// Идея проверки: независимая эталонная модель расписания (функция
// expected_state) считает, какой цвет должен гореть на каждом такте после
// сброса. Каждый такт сверяем выход DUT с эталоном и проверяем one-hot.
`timescale 1ns / 1ps
`default_nettype none

module traffic_light_tb;

    // Короткие длительности для компактного теста
    localparam integer T_GREEN  = 4;
    localparam integer T_YELLOW = 2;
    localparam integer T_RED    = 3;
    localparam integer CLK_PER  = 10;
    localparam integer PERIOD   = T_RED + T_GREEN + T_YELLOW;

    reg  clk;
    reg  rst;
    wire red, yellow, green;

    integer errors = 0;
    integer c;

    traffic_light #(
        .T_GREEN  (T_GREEN),
        .T_YELLOW (T_YELLOW),
        .T_RED    (T_RED)
    ) dut (
        .clk    (clk),
        .rst    (rst),
        .red    (red),
        .yellow (yellow),
        .green  (green)
    );

    initial clk = 1'b0;
    always #(CLK_PER/2) clk = ~clk;

    // Эталон: какой цвет ожидается на такте `cycle` после сброса.
    // Порядок: RED (T_RED) -> GREEN (T_GREEN) -> YELLOW (T_YELLOW) -> повтор.
    // Код цвета: 2=RED, 0=GREEN, 1=YELLOW (как в RTL).
    function [1:0] expected_state(input integer cycle);
        integer m;
        begin
            m = cycle % PERIOD;
            if (m < T_RED)                expected_state = 2'd2;
            else if (m < T_RED + T_GREEN) expected_state = 2'd0;
            else                          expected_state = 2'd1;
        end
    endfunction

    task check(input integer cycle);
        reg [2:0] onehot;
        reg [1:0] exp;
        begin
            onehot = {red, yellow, green};
            // Ровно один сигнал активен
            if (onehot !== 3'b100 && onehot !== 3'b010 && onehot !== 3'b001) begin
                $display("[%0t] ОШИБКА: не one-hot, {red,yellow,green}=%b", $time, onehot);
                errors = errors + 1;
            end
            // Соответствие расписанию
            exp = expected_state(cycle);
            case (exp)
                2'd2: if (!red)    begin $display("[%0t] такт %0d: ожидался RED",    $time, cycle); errors = errors + 1; end
                2'd0: if (!green)  begin $display("[%0t] такт %0d: ожидался GREEN",  $time, cycle); errors = errors + 1; end
                default: if (!yellow) begin $display("[%0t] такт %0d: ожидался YELLOW", $time, cycle); errors = errors + 1; end
            endcase
        end
    endtask

    initial begin
        $dumpfile("traffic_light_tb.vcd");
        $dumpvars(0, traffic_light_tb);

        rst = 1'b1;
        @(posedge clk); @(negedge clk);
        rst = 1'b0;

        // Проверяем два полных цикла работы светофора
        for (c = 0; c < 2*PERIOD; c = c + 1) begin
            check(c);
            @(posedge clk); @(negedge clk);
        end

        if (errors == 0)
            $display("РЕЗУЛЬТАТ: ТЕСТ ПРОЙДЕН");
        else
            $display("РЕЗУЛЬТАТ: ПРОВАЛ, ошибок = %0d", errors);

        $finish;
    end

endmodule

`default_nettype wire
