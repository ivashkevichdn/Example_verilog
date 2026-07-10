// fifo.v — синхронная очередь FIFO (один тактовый домен).
// Учебный пример работы с памятью и указателями: кольцевой буфер, где
// указатели записи/чтения на 1 бит шире адреса — старший бит («бит оборота»)
// позволяет отличить состояние «полно» от «пусто» при равных адресах.
`timescale 1ns / 1ps
`default_nettype none

module fifo #(
    parameter integer WIDTH = 8,         // разрядность данных
    parameter integer DEPTH = 4          // число ячеек (степень двойки)
) (
    input  wire             clk,
    input  wire             rst,         // синхронный сброс
    input  wire             wr_en,       // запрос записи
    input  wire [WIDTH-1:0] din,         // данные для записи
    input  wire             rd_en,       // запрос чтения
    output reg  [WIDTH-1:0] dout,        // прочитанные данные (через 1 такт)
    output wire             full,
    output wire             empty
);

    localparam integer AW = $clog2(DEPTH);   // разрядность адреса

    reg [WIDTH-1:0] mem [0:DEPTH-1];

    // Указатели на 1 бит шире адреса (старший бит — «бит оборота»).
    reg [AW:0] wr_ptr;
    reg [AW:0] rd_ptr;

    // Операция выполняется только при запросе и отсутствии блокировки.
    wire do_write = wr_en & ~full;
    wire do_read  = rd_en & ~empty;

    // Запись данных в ячейку по младшим битам указателя.
    always @(posedge clk) begin
        if (rst)
            wr_ptr <= {(AW+1){1'b0}};
        else if (do_write) begin
            mem[wr_ptr[AW-1:0]] <= din;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // Чтение: данные регистрируются, поэтому появляются на dout через 1 такт.
    always @(posedge clk) begin
        if (rst) begin
            rd_ptr <= {(AW+1){1'b0}};
            dout   <= {WIDTH{1'b0}};
        end else if (do_read) begin
            dout   <= mem[rd_ptr[AW-1:0]];
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    // Пусто: указатели совпали полностью (адреса и биты оборота).
    assign empty = (wr_ptr == rd_ptr);
    // Полно: адреса совпали, а биты оборота различаются.
    assign full  = (wr_ptr[AW-1:0] == rd_ptr[AW-1:0]) &&
                   (wr_ptr[AW]     != rd_ptr[AW]);

endmodule

`default_nettype wire
