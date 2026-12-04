`timescale 1ns/1ps

module instruction_rom(
    input  logic [31:0] instr_addr,
    output logic [31:0] instr_code
);

    logic [31:0] instr_rom [0:127];

    `ifdef SIMULATION_TEST
    initial
    begin

        instr_rom[0] = 32'h0041_82b3;
        instr_rom[1] = 32'h0053_2323;
        instr_rom[2] = 32'h0023_8413;
        instr_rom[3] = 32'h0063_2503;

    end

    `endif

    initial
    begin
        $readmemh("rom_code.mem", instr_rom);
    end

    assign instr_code = instr_rom[instr_addr[31:2]];

endmodule
