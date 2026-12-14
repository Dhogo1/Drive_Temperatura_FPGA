// -----------------------------------------------------------------------------
// sync_2ff.v
// Sincronizador de dois flip-flops para sinais assincronos (sensor, chaves).
// Segue a recomendacao do roteiro: entrada externa passa por 2 FFs em serie
// antes de ser usada pela FSM, reduzindo o risco de metaestabilidade.
// -----------------------------------------------------------------------------
module sync_2ff #(
    parameter RESET_VAL = 1'b0
)(
    input  wire clk,
    input  wire rst_n,      // reset assincrono, ativo em 0
    input  wire d_async,    // sinal vindo de fora do dominio de clock
    output wire q_sync      // sinal sincronizado
);

    reg ff1, ff2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ff1 <= RESET_VAL;
            ff2 <= RESET_VAL;
        end else begin
            ff1 <= d_async;
            ff2 <= ff1;
        end
    end

    assign q_sync = ff2;

endmodule
