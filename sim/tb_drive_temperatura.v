// -----------------------------------------------------------------------------
// tb_drive_temperatura.v
// Testbench autoverificavel do top-level, com constantes reduzidas
// (como pede o roteiro): CLK_HZ = 1000 -> "1 segundo" = 1000 ciclos.
//
// Casos testados
//   1. KEY0 pressionado: display 00 e controle 0
//   2. Repouso com sensor = 0: controle continua 0
//   3. Pulso curto no sensor (< debounce) e ignorado
//   4. Sensor = 1 -> controle = 1, display mostra o tempo selecionado
//   5. Sel_Tempo = 1: contagem 20..0, controle cai ao fim de ~20 s
//   6. Sel_Tempo = 0: contagem 10..0
//   7. Sensor volta a 1 durante a contagem e continua em 1 no fim:
//      controle nao cai e a FSM volta para ATIVO
//   8. KEY0 no meio da contagem: zera tudo na hora
//   9. Modo teste (SW9 = 1, SW8 = sensor manual)
// -----------------------------------------------------------------------------
`timescale 1ns/1ps

module tb_drive_temperatura;

    localparam integer CLK_HZ      = 1000;
    localparam integer DEBOUNCE_MS = 10;          // 10 ciclos
    localparam integer SEG         = CLK_HZ;      // ciclos por "segundo"
    localparam integer LAT         = 2 + 2 + DEBOUNCE_MS + 4; // sync+db+fsm (folga)

    reg        clk = 1'b0;
    reg  [1:0] KEY = 2'b11;
    reg  [9:0] SW  = 10'b0;
    reg        sensor = 1'b0;

    wire       controle;
    wire [9:0] LEDR;
    wire [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    always #5 clk = ~clk;   // periodo arbitrario em simulacao

    drive_temperatura_top #(
        .CLK_HZ      (CLK_HZ),
        .DEBOUNCE_MS (DEBOUNCE_MS)
    ) dut (
        .MAX10_CLK1_50 (clk),
        .KEY           (KEY),
        .SW            (SW),
        .GPIO_SENSOR   (sensor),
        .GPIO_CONTROLE (controle),
        .LEDR          (LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2),
        .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5)
    );

    // ------------------------------------------------------------------
    // Utilitarios
    // ------------------------------------------------------------------
    integer erros = 0;
    integer testes = 0;

    function integer seg2dig(input [6:0] s);
        case (s)
            7'b100_0000: seg2dig = 0;
            7'b111_1001: seg2dig = 1;
            7'b010_0100: seg2dig = 2;
            7'b011_0000: seg2dig = 3;
            7'b001_1001: seg2dig = 4;
            7'b001_0010: seg2dig = 5;
            7'b000_0010: seg2dig = 6;
            7'b111_1000: seg2dig = 7;
            7'b000_0000: seg2dig = 8;
            7'b001_0000: seg2dig = 9;
            default:     seg2dig = -1;
        endcase
    endfunction

    function integer display;
        input dummy;
        display = seg2dig(HEX1[6:0]) * 10 + seg2dig(HEX0[6:0]);
    endfunction

    // registra o instante da ultima borda de descida de 'controle'
    integer t_queda = 0;
    always @(negedge controle) t_queda = $time;

    task espera(input integer n);
        repeat (n) @(posedge clk);
    endtask

    task checa(input [8*48-1:0] nome, input integer exp_ctrl, input integer exp_disp);
        begin
            testes = testes + 1;
            if (controle !== exp_ctrl[0] || display(0) != exp_disp) begin
                erros = erros + 1;
                $display("[FALHOU] %0s : controle=%b (esp %0d) display=%0d (esp %0d) t=%0t",
                         nome, controle, exp_ctrl, display(0), exp_disp, $time);
            end else begin
                $display("[ OK  ] %0s : controle=%b display=%02d", nome, controle, display(0));
            end
        end
    endtask

    // Mede o ciclo completo: sensor 1 -> 0 -> contagem -> controle 0
    task ciclo_completo(input integer t_seg, input [8*48-1:0] nome);
        integer k, t0, t1, dur;
        reg ok;
        begin
            sensor = 1'b1;
            espera(LAT);
            checa({nome, " ativo"}, 1, t_seg);

            espera(3 * SEG);                // sensor fica um tempo em 1
            checa({nome, " ainda ativo"}, 1, t_seg);

            sensor = 1'b0;
            t0 = $time;
            espera(LAT + SEG/2);            // meio do primeiro segundo
            ok = 1'b1;
            for (k = t_seg; k >= 1; k = k - 1) begin
                if (display(0) != k || controle !== 1'b1) begin
                    ok = 1'b0;
                    $display("    contagem errada: esperado %0d, display %0d, controle %b",
                             k, display(0), controle);
                end
                espera(SEG);
            end
            testes = testes + 1;
            if (ok) $display("[ OK  ] %0s contagem %0d..1 com controle=1", nome, t_seg);
            else begin erros = erros + 1; $display("[FALHOU] %0s contagem", nome); end

            // aguarda a queda do controle e mede a duracao
            wait (controle == 1'b0);
            t1  = t_queda;                  // instante exato da borda de descida
            dur = (t1 - t0) / 10;           // em ciclos de clock
            testes = testes + 1;
            if (dur >= t_seg*SEG && dur <= t_seg*SEG + LAT + 5) begin
                $display("[ OK  ] %0s duracao = %0d ciclos (~%0d s)", nome, dur, t_seg);
            end else begin
                erros = erros + 1;
                $display("[FALHOU] %0s duracao = %0d ciclos, esperado ~%0d", nome, dur, t_seg*SEG);
            end
            espera(5);
            checa({nome, " fim -> IDLE"}, 0, 0);
        end
    endtask

    // ------------------------------------------------------------------
    // Sequencia de testes
    // ------------------------------------------------------------------
    initial begin
        $dumpfile("tb_drive_temperatura.vcd");
        $dumpvars(0, tb_drive_temperatura);

        // 1. Reset
        KEY[0] = 1'b0;
        espera(10);
        checa("1. KEY0 pressionado", 0, 0);
        KEY[0] = 1'b1;
        espera(5);

        // 2. Repouso
        espera(2 * SEG);
        checa("2. repouso sensor=0", 0, 0);

        // 3. Glitch menor que o debounce
        sensor = 1'b1; espera(DEBOUNCE_MS / 2); sensor = 1'b0;
        espera(LAT * 2);
        checa("3. pulso curto ignorado", 0, 0);

        // 4/5. Sel_Tempo = 1 (20 s)
        SW[0] = 1'b1; espera(5);
        ciclo_completo(20, "5. Sel=1 (20 s)");

        // 6. Sel_Tempo = 0 (10 s)
        SW[0] = 1'b0; espera(5);
        ciclo_completo(10, "6. Sel=0 (10 s)");

        // 7. Sensor volta durante a contagem e permanece no fim
        sensor = 1'b1; espera(LAT);
        sensor = 1'b0; espera(LAT + 2*SEG);
        checa("7. contagem em andamento", 1, 8);
        sensor = 1'b1;                       // RETRIGGER=0: contagem continua
        espera(SEG);
        checa("7. sensor ignorado na contagem", 1, 7);
        espera(8 * SEG);
        checa("7. fim com sensor=1 -> ATIVO", 1, 10);
        testes = testes + 1;
        if (LEDR[9:8] == 2'd1) $display("[ OK  ] 7. estado = ATIVO");
        else begin erros = erros + 1; $display("[FALHOU] 7. estado = %0d", LEDR[9:8]); end

        // 8. Reset no meio da contagem
        sensor = 1'b0; espera(LAT + 3*SEG);
        checa("8. antes do reset", 1, 7);
        KEY[0] = 1'b0; espera(3);
        checa("8. KEY0 na contagem", 0, 0);
        KEY[0] = 1'b1; espera(2 * SEG);
        checa("8. apos soltar KEY0", 0, 0);

        // 9. Modo teste
        SW[9] = 1'b1; SW[8] = 1'b1; espera(LAT);
        checa("9. modo teste SW8=1", 1, 10);
        SW[8] = 1'b0; espera(LAT + SEG/2);
        checa("9. modo teste contando", 1, 10);
        SW[9] = 1'b0;

        // Resultado
        $display("--------------------------------------------------");
        if (erros == 0) $display("RESULTADO: PASSOU (%0d verificacoes)", testes);
        else            $display("RESULTADO: %0d FALHA(S) em %0d verificacoes", erros, testes);
        $display("--------------------------------------------------");
        $finish;
    end

endmodule
