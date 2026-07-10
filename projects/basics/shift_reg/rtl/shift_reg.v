// shift_reg.v — сдвиговый регистр: последовательный вход, параллельный выход (SIPO).
// Учебный пример работы с регистром как с набором бит: каждый такт содержимое
// сдвигается влево, а в младший разряд вдвигается новый бит sin.
`timescale 1ns / 1ps
`default_nettype none

module shift_reg #(
    parameter integer WIDTH = 8          // разрядность регистра
) (
    input  wire                 clk,     // тактовый сигнал
    input  wire                 rst,     // синхронный сброс, активный высокий
    input  wire                 en,      // разрешение сдвига
    input  wire                 sin,     // последовательный вход (вдвигаемый бит)
    output wire                 sout,    // последовательный выход (старший бит)
    output reg  [WIDTH-1:0]     pout     // параллельный выход (всё содержимое)
);

    // Синхронный сдвиг влево с вдвиганием sin в младший бит.
    always @(posedge clk) begin
        if (rst)
            pout <= {WIDTH{1'b0}};
        else if (en)
            pout <= {pout[WIDTH-2:0], sin};
    end

    // Старший бит «выпадает» из регистра — это последовательный выход.
    assign sout = pout[WIDTH-1];

endmodule

`default_nettype wire
