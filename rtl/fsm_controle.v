// -----------------------------------------------------------------------------
// fsm_controle.v
// FSM do Projeto 01 (Roteiro Lab 02 - THR 2026/2)
//
//  - SENSOR = 1           -> CONTROLE = 1
//  - SENSOR passa para 0  -> CONTROLE continua em 1 por 20 s (Sel_Tempo = 1)
//                            ou 10 s (Sel_Tempo = 0), com contagem
//                            decrescente no display
//  - Fim do tempo         -> FSM verifica o sensor novamente e o ciclo se repete
//  - KEY0 (rst_n = 0)     -> display 00 e CONTROLE = 0
//
// Estados (Moore, saidas registradas):
//   S_IDLE     : controle = 0, display 00, aguarda sensor = 1
//   S_ATIVO    : controle = 1, display mostra o tempo selecionado, aguarda sensor = 0
//   S_CONTAGEM : controle = 1, decrementa 1 a cada segundo ate 0
//   S_VERIFICA : fim do tempo; sensor = 1 -> S_ATIVO, senao -> S_IDLE
//
// RETRIGGER = 0 (padrao): durante a contagem o sensor e ignorado, como diz o
//                         roteiro ("ao termino do tempo, a FSM verifica novamente").
// RETRIGGER = 1         : se o sensor voltar a 1 durante a contagem, volta para
//                         S_ATIVO imediatamente (comportamento de rearme).
// -----------------------------------------------------------------------------
module fsm_controle #(
    parameter T_LONGO   = 20,   // segundos com Sel_Tempo = 1
    parameter T_CURTO   = 10,   // segundos com Sel_Tempo = 0
    parameter RETRIGGER = 0
)(
    input  wire       clk,
    input  wire       rst_n,        // KEY0, ativo em 0
    input  wire       tick_1hz,     // pulso de 1 ciclo a cada segundo
    input  wire       sensor,       // ja sincronizado e filtrado, ativo em 1
    input  wire       sel_tempo,    // ja sincronizado
    output reg        controle,
    output reg  [6:0] tempo,        // valor mostrado no display (0..99)
    output reg        tick_restart, // realinha o divisor de 1 Hz
    output reg  [1:0] estado
);

    localparam [1:0] S_IDLE     = 2'd0,
                     S_ATIVO    = 2'd1,
                     S_CONTAGEM = 2'd2,
                     S_VERIFICA = 2'd3;

    wire [6:0] t_sel = sel_tempo ? T_LONGO[6:0] : T_CURTO[6:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            estado       <= S_IDLE;
            controle     <= 1'b0;
            tempo        <= 7'd0;
            tick_restart <= 1'b0;
        end else begin
            tick_restart <= 1'b0;

            case (estado)
                // ---------------------------------------------------------
                S_IDLE: begin
                    controle <= 1'b0;
                    tempo    <= 7'd0;
                    if (sensor) begin
                        estado   <= S_ATIVO;
                        controle <= 1'b1;
                        tempo    <= t_sel;
                    end
                end
                // ---------------------------------------------------------
                S_ATIVO: begin
                    controle <= 1'b1;
                    tempo    <= t_sel;          // mostra o tempo que sera contado
                    if (!sensor) begin
                        estado       <= S_CONTAGEM;
                        tempo        <= t_sel;  // trava o valor de Sel_Tempo aqui
                        tick_restart <= 1'b1;
                    end
                end
                // ---------------------------------------------------------
                S_CONTAGEM: begin
                    controle <= 1'b1;
                    if (RETRIGGER && sensor) begin
                        estado <= S_ATIVO;
                        tempo  <= t_sel;
                    end else if (tick_1hz) begin
                        if (tempo <= 7'd1) begin
                            tempo  <= 7'd0;
                            estado <= S_VERIFICA;
                        end else begin
                            tempo  <= tempo - 7'd1;
                        end
                    end
                end
                // ---------------------------------------------------------
                S_VERIFICA: begin
                    tempo <= 7'd0;
                    if (sensor) begin
                        estado   <= S_ATIVO;
                        controle <= 1'b1;
                        tempo    <= t_sel;
                    end else begin
                        estado   <= S_IDLE;
                        controle <= 1'b0;
                    end
                end
                // ---------------------------------------------------------
                default: begin
                    estado   <= S_IDLE;
                    controle <= 1'b0;
                    tempo    <= 7'd0;
                end
            endcase
        end
    end

endmodule
