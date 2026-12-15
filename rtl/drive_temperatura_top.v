// -----------------------------------------------------------------------------
// drive_temperatura_top.v
// Top-level do Projeto 01 na DE10-Lite (MAX10 10M50DAF484C7G)
//
// Entradas
//   MAX10_CLK1_50 : clock de 50 MHz da placa (o roteiro cita 27 MHz da DE2-115;
//                   aqui a base de tempo e parametrizada por CLK_HZ)
//   KEY[0]        : reset do sistema (ativo em 0) -> display 00, controle 0
//   SW[0]         : Sel_Tempo (1 = 20 s, 0 = 10 s)
//   SW[9]         : modo teste (1 = sensor simulado por SW[8])
//   SW[8]         : sensor manual (so vale com SW[9] = 1)
//   GPIO_SENSOR   : saida digital do comparador LM358 (LM35), 3,3 V
//
// Saidas
//   GPIO_CONTROLE : sinal para a base/gate da chave transistorizada da ventoinha
//   HEX1/HEX0     : contagem regressiva (dezena/unidade)
//   HEX5..HEX2    : apagados
//   LEDR[0]       : controle
//   LEDR[1]       : sensor (apos sincronizacao e filtro)
//   LEDR[2]       : Sel_Tempo
//   LEDR[3]       : modo teste ativo
//   LEDR[4]       : pisca a cada segundo durante a contagem
//   LEDR[9:8]     : estado da FSM (00 IDLE, 01 ATIVO, 10 CONTAGEM, 11 VERIFICA)
// -----------------------------------------------------------------------------
module drive_temperatura_top #(
    parameter CLK_HZ               = 50_000_000,
    parameter TICK_HZ              = 1,
    parameter DEBOUNCE_MS          = 20,
    parameter T_LONGO              = 20,
    parameter T_CURTO              = 10,
    parameter RETRIGGER            = 0,
    parameter SENSOR_ACTIVE_HIGH   = 1,  // 0 se o comparador for ligado invertido
    parameter CONTROLE_ACTIVE_HIGH = 1   // 0 se o drive da ventoinha for ativo em 0
)(
    input  wire       MAX10_CLK1_50,
    input  wire [1:0] KEY,
    input  wire [9:0] SW,
    input  wire       GPIO_SENSOR,
    output wire       GPIO_CONTROLE,
    output wire [9:0] LEDR,
    output wire [7:0] HEX0,
    output wire [7:0] HEX1,
    output wire [7:0] HEX2,
    output wire [7:0] HEX3,
    output wire [7:0] HEX4,
    output wire [7:0] HEX5
);

    wire clk = MAX10_CLK1_50;

    // ------------------------------------------------------------------
    // Reset: assercao assincrona (KEY0 pressionado), liberacao sincrona
    // ------------------------------------------------------------------
    wire rst_n;
    sync_2ff #(.RESET_VAL(1'b0)) u_rst_sync (
        .clk     (clk),
        .rst_n   (KEY[0]),
        .d_async (1'b1),
        .q_sync  (rst_n)
    );

    // ------------------------------------------------------------------
    // Entrada do sensor: polaridade, modo teste, 2 FFs e debounce
    // ------------------------------------------------------------------
    wire sensor_pin  = SENSOR_ACTIVE_HIGH ? GPIO_SENSOR : ~GPIO_SENSOR;
    wire sensor_raw  = SW[9] ? SW[8] : sensor_pin;

    wire sensor_sync, sensor_clean;
    sync_2ff u_sensor_sync (
        .clk     (clk),
        .rst_n   (rst_n),
        .d_async (sensor_raw),
        .q_sync  (sensor_sync)
    );

    debounce #(.CLK_HZ(CLK_HZ), .DEBOUNCE_MS(DEBOUNCE_MS)) u_sensor_db (
        .clk   (clk),
        .rst_n (rst_n),
        .din   (sensor_sync),
        .dout  (sensor_clean)
    );

    // Sel_Tempo (chave deslizante) tambem e sincronizada
    wire sel_tempo;
    sync_2ff u_sel_sync (
        .clk     (clk),
        .rst_n   (rst_n),
        .d_async (SW[0]),
        .q_sync  (sel_tempo)
    );

    // ------------------------------------------------------------------
    // Base de tempo de 1 s
    // ------------------------------------------------------------------
    wire tick_1hz, tick_restart;
    tick_gen #(.CLK_HZ(CLK_HZ), .TICK_HZ(TICK_HZ)) u_tick (
        .clk     (clk),
        .rst_n   (rst_n),
        .restart (tick_restart),
        .tick    (tick_1hz)
    );

    // ------------------------------------------------------------------
    // FSM
    // ------------------------------------------------------------------
    wire       controle;
    wire [6:0] tempo;
    wire [1:0] estado;

    fsm_controle #(
        .T_LONGO   (T_LONGO),
        .T_CURTO   (T_CURTO),
        .RETRIGGER (RETRIGGER)
    ) u_fsm (
        .clk          (clk),
        .rst_n        (rst_n),
        .tick_1hz     (tick_1hz),
        .sensor       (sensor_clean),
        .sel_tempo    (sel_tempo),
        .controle     (controle),
        .tempo        (tempo),
        .tick_restart (tick_restart),
        .estado       (estado)
    );

    assign GPIO_CONTROLE = CONTROLE_ACTIVE_HIGH ? controle : ~controle;

    // ------------------------------------------------------------------
    // Display: binario (0..99) -> BCD -> 7 segmentos
    // ------------------------------------------------------------------
    // tempo <= 99, entao quociente e resto cabem em 4 bits
    wire [6:0] dezena_7  = tempo / 7'd10;
    wire [6:0] unidade_7 = tempo % 7'd10;
    wire [3:0] dezena    = dezena_7[3:0];
    wire [3:0] unidade   = unidade_7[3:0];

    hex7seg u_hex0 (.val(unidade), .blank(1'b0), .seg(HEX0[6:0]));
    hex7seg u_hex1 (.val(dezena),  .blank(1'b0), .seg(HEX1[6:0]));

    assign HEX0[7] = 1'b1;          // ponto decimal apagado (ativo em 0)
    assign HEX1[7] = 1'b1;
    assign HEX2    = 8'hFF;
    assign HEX3    = 8'hFF;
    assign HEX4    = 8'hFF;
    assign HEX5    = 8'hFF;

    // ------------------------------------------------------------------
    // LEDs de depuracao
    // ------------------------------------------------------------------
    reg blink;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)                 blink <= 1'b0;
        else if (estado != 2'd2)    blink <= 1'b0;
        else if (tick_1hz)          blink <= ~blink;
    end

    assign LEDR[0]   = controle;
    assign LEDR[1]   = sensor_clean;
    assign LEDR[2]   = sel_tempo;
    assign LEDR[3]   = SW[9];
    assign LEDR[4]   = blink;
    assign LEDR[7:5] = 3'b000;
    assign LEDR[9:8] = estado;

endmodule
