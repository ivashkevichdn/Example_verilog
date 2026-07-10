// counter.v — параметризуемый счётчик вверх с синхронным сбросом и разрешением.
// Учебный пример методологии RTL: параметры, синхронная логика, регистр состояния.
`timescale 1ns / 1ps
`default_nettype none

module counter #(
    parameter integer WIDTH = 8          // разрядность счётчика
) (
    input  wire                 clk,     // тактовый сигнал
    input  wire                 rst,     // синхронный сброс, активный высокий
    input  wire                 en,      // разрешение счёта
    output reg  [WIDTH-1:0]     count    // текущее значение счётчика
);

    // Единственный синхронный блок, управляющий регистром состояния.
    // Приоритет: сброс -> разрешение. Всё по фронту clk (синхронный дизайн).
    always @(posedge clk) begin
        if (rst)
            count <= {WIDTH{1'b0}};
        else if (en)
            count <= count + 1'b1;
    end

endmodule

`default_nettype wire
