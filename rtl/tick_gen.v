// -----------------------------------------------------------------------------
// tick_gen.v
// Gera um pulso de 1 ciclo de clock (enable) a cada 1/TICK_HZ segundos,
// derivado do clock da placa (50 MHz na DE10-Lite).
//
// 'restart' zera o divisor, para que o primeiro segundo da contagem
// regressiva tenha duracao completa (alinhado ao instante em que o
// sensor foi desativado).
// -----------------------------------------------------------------------------
module tick_gen #(
    parameter CLK_HZ  = 50_000_000,
    parameter TICK_HZ = 1
)(
    input  wire clk,
    input  wire rst_n,
    input  wire restart,
    output reg  tick
);

    localparam integer DIV   = CLK_HZ / TICK_HZ;
    localparam integer CNT_W = $clog2(DIV);

    reg [CNT_W-1:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt  <= {CNT_W{1'b0}};
            tick <= 1'b0;
        end else if (restart) begin
            cnt  <= {CNT_W{1'b0}};
            tick <= 1'b0;
        end else if (cnt == DIV - 1) begin
            cnt  <= {CNT_W{1'b0}};
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 1'b1;
            tick <= 1'b0;
        end
    end

endmodule
