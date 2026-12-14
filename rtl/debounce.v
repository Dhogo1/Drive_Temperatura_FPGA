// -----------------------------------------------------------------------------
// debounce.v
// Filtro digital: a saida so muda depois que a entrada (ja sincronizada)
// permanece estavel no novo valor por DEBOUNCE_MS milissegundos.
//
// Por que usar com o LM35 + LM358 (comparador)?
// Perto do limiar de temperatura o comparador pode oscilar (chattering).
// A histerese do circuito analogico resolve a maior parte; este filtro
// garante que a FSM nao veja pulsos espurios.
// -----------------------------------------------------------------------------
module debounce #(
    parameter CLK_HZ      = 50_000_000,
    parameter DEBOUNCE_MS = 20
)(
    input  wire clk,
    input  wire rst_n,
    input  wire din,        // entrada sincronizada
    output reg  dout        // entrada filtrada
);

    localparam integer N_CYCLES = (CLK_HZ / 1000) * DEBOUNCE_MS;
    localparam integer CNT_W    = (N_CYCLES > 1) ? $clog2(N_CYCLES + 1) : 1;

    reg [CNT_W-1:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt  <= {CNT_W{1'b0}};
            dout <= 1'b0;
        end else if (din == dout) begin
            cnt  <= {CNT_W{1'b0}};          // estavel: zera contador
        end else if (cnt >= N_CYCLES - 1) begin
            cnt  <= {CNT_W{1'b0}};
            dout <= din;                    // ficou estavel o tempo todo
        end else begin
            cnt  <= cnt + 1'b1;
        end
    end

endmodule
