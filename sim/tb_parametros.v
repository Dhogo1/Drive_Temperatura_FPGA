// -----------------------------------------------------------------------------
// tb_parametros.v
// Testa as variacoes de parametro do top-level que o tb principal nao cobre:
//   - RETRIGGER = 1            : sensor voltando a 1 interrompe a contagem
//   - SENSOR_ACTIVE_HIGH = 0   : comparador invertido (0 = quente)
//   - CONTROLE_ACTIVE_HIGH = 0 : drive da ventoinha ativo em 0
// Constantes reduzidas: CLK_HZ = 1000 -> "1 segundo" = 1000 ciclos.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

module tb_parametros;

    localparam integer CLK_HZ      = 1000;
    localparam integer DEBOUNCE_MS = 10;
    localparam integer SEG         = CLK_HZ;
    localparam integer LAT         = 2 + 2 + DEBOUNCE_MS + 4;

    reg        clk = 1'b0;
    reg  [1:0] KEY = 2'b11;
    reg  [9:0] SW  = 10'b0;
    reg        pino_sensor = 1'b1;      // ativo em 0: 1 = repouso

    wire       pino_controle;
    wire [9:0] LEDR;
    wire [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    always #5 clk = ~clk;

    drive_temperatura_top #(
        .CLK_HZ               (CLK_HZ),
        .DEBOUNCE_MS          (DEBOUNCE_MS),
        .RETRIGGER            (1),
        .SENSOR_ACTIVE_HIGH   (0),
        .CONTROLE_ACTIVE_HIGH (0)
    ) dut (
        .MAX10_CLK1_50 (clk),
        .KEY           (KEY),
        .SW            (SW),
        .GPIO_SENSOR   (pino_sensor),
        .GPIO_CONTROLE (pino_controle),
        .LEDR          (LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2),
        .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5)
    );

    integer erros = 0, testes = 0;

    task espera(input integer n);
        repeat (n) @(posedge clk);
    endtask

    // controle logico = LEDR[0]; pino fisico = invertido
    task checa(input [8*40-1:0] nome, input exp_ctrl, input [1:0] exp_estado);
        begin
            testes = testes + 1;
            if (LEDR[0] !== exp_ctrl || pino_controle !== ~exp_ctrl || LEDR[9:8] !== exp_estado) begin
                erros = erros + 1;
                $display("[FALHOU] %0s : controle=%b pino=%b estado=%0d (esp %b/%b/%0d)",
                         nome, LEDR[0], pino_controle, LEDR[9:8], exp_ctrl, ~exp_ctrl, exp_estado);
            end else begin
                $display("[ OK  ] %0s : controle=%b pino=%b estado=%0d",
                         nome, LEDR[0], pino_controle, LEDR[9:8]);
            end
        end
    endtask

    initial begin
        KEY[0] = 1'b0; espera(10);
        checa("reset: pino de controle em 1 (desligado)", 1'b0, 2'd0);
        KEY[0] = 1'b1; espera(SEG);
        checa("repouso com pino do sensor em 1", 1'b0, 2'd0);

        // sensor ativo em 0
        pino_sensor = 1'b0; espera(LAT);
        checa("pino sensor = 0 liga a ventoinha", 1'b1, 2'd1);

        // inicia contagem (Sel_Tempo = 0 -> 10 s)
        pino_sensor = 1'b1; espera(LAT + 3*SEG);
        checa("contagem em andamento", 1'b1, 2'd2);

        // RETRIGGER = 1: sensor volta e interrompe a contagem
        pino_sensor = 1'b0; espera(LAT);
        checa("RETRIGGER volta para ATIVO", 1'b1, 2'd1);

        // contagem completa ate desligar
        pino_sensor = 1'b1; espera(LAT + 10*SEG + 10);
        checa("fim da contagem desliga", 1'b0, 2'd0);

        $display("--------------------------------------------------");
        if (erros == 0) $display("RESULTADO: PASSOU (%0d verificacoes)", testes);
        else            $display("RESULTADO: %0d FALHA(S) em %0d verificacoes", erros, testes);
        $display("--------------------------------------------------");
        $finish;
    end

endmodule
