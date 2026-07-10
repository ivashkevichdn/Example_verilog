// MODULE.v — краткое описание модуля (замени на своё).
`timescale 1ns / 1ps
`default_nettype none

module MODULE #(
    parameter integer WIDTH = 8          // разрядность (пример параметра)
) (
    input  wire                 clk,     // тактовый сигнал
    input  wire                 rst,     // синхронный сброс, активный высокий
    output reg  [WIDTH-1:0]     out      // выход (замени на свои порты)
);

    // Синхронная логика состояния. Реализуй здесь поведение модуля.
    always @(posedge clk) begin
        if (rst)
            out <= {WIDTH{1'b0}};
        else
            out <= out;                  // TODO: замени на нужную логику
    end

endmodule

`default_nettype wire
