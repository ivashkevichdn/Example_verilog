// adder.v — параметризуемый сумматор с входным и выходным переносом.
// Учебный пример КОМБИНАЦИОННОЙ логики: нет тактового сигнала, выход
// мгновенно (в модели — без задержки) зависит от входов.
`timescale 1ns / 1ps
`default_nettype none

module adder #(
    parameter integer WIDTH = 8          // разрядность операндов
) (
    input  wire [WIDTH-1:0] a,           // первое слагаемое
    input  wire [WIDTH-1:0] b,           // второе слагаемое
    input  wire             cin,         // входной перенос
    output wire [WIDTH-1:0] sum,         // сумма (младшие WIDTH бит)
    output wire             cout         // выходной перенос
);

    // Складываем в разрядности WIDTH+1, явно расширяя все операнды нулями слева.
    // Явное согласование ширины — правило хорошего тона в RTL (иначе синтезатор
    // и линтер предупреждают о неявном расширении/усечении шин).
    wire [WIDTH:0] full_sum = {1'b0, a} + {1'b0, b} + {{WIDTH{1'b0}}, cin};

    assign sum  = full_sum[WIDTH-1:0];   // младшие WIDTH бит — сумма
    assign cout = full_sum[WIDTH];       // старший бит — выходной перенос

endmodule

`default_nettype wire
