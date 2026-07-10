// traffic_light.v — светофор как конечный автомат (FSM, модель Мура).
// Демонстрирует классическую методологию описания FSM в виде отдельных блоков:
//   (1) длительность текущего состояния,
//   (2) комбинационная логика следующего состояния,
//   (3) синхронный регистр состояния и таймер,
//   (4) комбинационная логика выходов (зависят только от состояния — это Мур).
`timescale 1ns / 1ps
`default_nettype none

module traffic_light #(
    parameter integer T_GREEN  = 5,      // длительность зелёного, тактов
    parameter integer T_YELLOW = 2,      // длительность жёлтого, тактов
    parameter integer T_RED    = 5       // длительность красного, тактов
) (
    input  wire clk,
    input  wire rst,                     // синхронный сброс -> состояние RED
    output reg  red,
    output reg  yellow,
    output reg  green
);

    // Кодирование состояний
    localparam [1:0] S_GREEN  = 2'd0,
                     S_YELLOW = 2'd1,
                     S_RED    = 2'd2;

    localparam integer TW = 8;           // разрядность таймера

    reg [1:0]    state, next_state;
    reg [TW-1:0] timer;
    reg [TW-1:0] duration;

    // (1) Длительность пребывания в текущем состоянии.
    always @(*) begin
        case (state)
            S_GREEN:  duration = T_GREEN[TW-1:0];
            S_YELLOW: duration = T_YELLOW[TW-1:0];
            default:  duration = T_RED[TW-1:0];   // S_RED
        endcase
    end

    // (2) Логика следующего состояния: переход, когда таймер досчитал.
    always @(*) begin
        next_state = state;
        if (timer == duration - 1'b1) begin
            case (state)
                S_GREEN:  next_state = S_YELLOW;
                S_YELLOW: next_state = S_RED;
                default:  next_state = S_GREEN;    // S_RED -> GREEN
            endcase
        end
    end

    // (3) Регистр состояния и таймер.
    always @(posedge clk) begin
        if (rst) begin
            state <= S_RED;
            timer <= {TW{1'b0}};
        end else if (timer == duration - 1'b1) begin
            state <= next_state;
            timer <= {TW{1'b0}};
        end else begin
            timer <= timer + 1'b1;
        end
    end

    // (4) Выходы (Мур): зависят только от состояния.
    always @(*) begin
        red    = (state == S_RED);
        yellow = (state == S_YELLOW);
        green  = (state == S_GREEN);
    end

endmodule

`default_nettype wire
