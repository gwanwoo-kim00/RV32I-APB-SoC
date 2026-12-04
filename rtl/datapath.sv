`timescale 1ns / 1ps

module datapath (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        rf_we,
    input  logic        alusrc_sel,
    input  logic [ 3:0] alu_control,
    input  logic [31:0] instr_code,
    input  logic [31:0] bus_rdata,
    input  logic [ 2:0] rf_srcsel,
    input  logic        branch,
    input  logic        jal,
    input  logic        jalr,
    input  logic        pc_en,
    output logic [31:0] instr_addr,
    output logic [31:0] bus_addr,
    output logic [31:0] bus_wdata
);

    logic [31:0] alu_result;
    logic [31:0] rf_rd1, rf_rd2, rf_rd1_reg, rf_rd2_reg;
    logic [31:0] pc_jmp, pc_4, pc_next;
    logic [31:0] imm_extend, imm_extend_reg;
    logic [31:0] alusrc_muxout, wb_muxout;
    logic        b_taken;
    logic [31:0] drdata_reg;

    reg_file U0_REG_FILE (
        .clk  (clk),
        .rst_n(rst_n),
        .ra1  (instr_code[19:15]),
        .ra2  (instr_code[24:20]),
        .wa   (instr_code[11:7]),
        .wd   (wb_muxout),
        .we   (rf_we),
        .rd1  (rf_rd1),
        .rd2  (rf_rd2)
    );

    imm_extend U1_IMM_EXTENDER (
        .instr_code(instr_code),
        .imm_extend(imm_extend)
    );

    mux_2x1 U2_ALUSRC_MUX (
        .sel    (alusrc_sel),
        .in0    (rf_rd2_reg),
        .in1    (imm_extend_reg),
        .mux_out(alusrc_muxout)
    );
    alu U3_ALU (
        .rs1        (rf_rd1_reg),
        .rs2        (alusrc_muxout),
        .alu_control(alu_control),
        .alu_result (alu_result),
        .b_taken    (b_taken)
    );

    program_counter U4_PC (
        .clk       (clk),
        .rst_n     (rst_n),
        .branch    (branch),
        .b_taken   (b_taken),
        .jal       (jal),
        .jalr      (jalr),
        .rs1       (rf_rd1_reg),
        .current_pc(instr_addr),
        .imm_extend(imm_extend_reg),
        .pc_jmp    (pc_jmp),
        .pc_4      (pc_4),
        .pc        (pc_next)
    );

    mux_wb U5_RFSRC_SEL (
        .sel    (rf_srcsel),
        .in0    (alu_result),
        .in1    (drdata_reg),
        .in2    (imm_extend_reg),
        .in3    (pc_jmp),
        .in4    (pc_4),
        .mux_out(wb_muxout)
    );

    register_en U6_PC_2_ROM (
        .clk    (clk),
        .rst_n  (rst_n),
        .en     (pc_en),
        .reg_in (pc_next),
        .reg_out(instr_addr)
    );

    register U7_RS1_2_ALU_RS1 (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (rf_rd1),
        .reg_out(rf_rd1_reg)
    );

    register U8_RS2_2_ALUSRC_MUX (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (rf_rd2),
        .reg_out(rf_rd2_reg)
    );

    register U9_IMM_2_ALUSRC_MUX (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (imm_extend),
        .reg_out(imm_extend_reg)
    );

    register U10_ALU_2_RAM (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (alu_result),
        .reg_out(bus_addr)
    );

    register U11_RS2_2_RAM (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (rf_rd2_reg),
        .reg_out(bus_wdata)
    );

    register U12_RAM_2_RFSRC_MUX (
        .clk    (clk),
        .rst_n  (rst_n),
        .reg_in (bus_rdata),
        .reg_out(drdata_reg)
    );

endmodule

module reg_file (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [ 4:0] ra1,
    input  logic [ 4:0] ra2,
    input  logic [ 4:0] wa,
    input  logic [31:0] wd,
    input  logic        we,
    output logic [31:0] rd1,
    output logic [31:0] rd2
);

    logic [31:0] ram_file[1:31];

    always_ff @(posedge clk) begin
        if (we && wa != 0) begin
            ram_file[wa] <= wd;
        end
    end

    assign rd1 = (ra1 != 0) ? ram_file[ra1] : 32'd0;
    assign rd2 = (ra2 != 0) ? ram_file[ra2] : 32'd0;

endmodule

module alu (
    input  logic [31:0] rs1,
    input  logic [31:0] rs2,
    input  logic [ 3:0] alu_control,
    output logic [31:0] alu_result,
    output logic        b_taken
);

    always_comb begin
        b_taken = 1'b0;
        alu_result = 32'h0000_0000;
        case (alu_control)

            4'b0_000: alu_result = rs1 + rs2;
            4'b1_000: alu_result = rs1 - rs2;
            4'b0_100: alu_result = rs1 ^ rs2;
            4'b0_110: alu_result = rs1 | rs2;
            4'b0_111: alu_result = rs1 & rs2;
            4'b0_001: alu_result = rs1 << rs2[4:0];
            4'b0_101: alu_result = rs1 >> rs2[4:0];
            4'b1_101:
            alu_result = $signed(rs1) >>>
                rs2[4:0];
            4'b0_010:
            alu_result = ($signed(rs1) < $signed(rs2)) ? 32'd1 :
                0;
            4'b0_011:
            alu_result = (rs1 < rs2) ? 32'd1 : 0;
        endcase
        case (alu_control[2:0])
            3'b000:  b_taken = (rs1 == rs2) ? 1 : 0;
            3'b001:  b_taken = (rs1 != rs2) ? 1 : 0;
            3'b100:  b_taken = ($signed(rs1) < $signed(rs2)) ? 1 : 0;
            3'b101:  b_taken = ($signed(rs1) >= $signed(rs2)) ? 1 : 0;
            3'b110:  b_taken = (rs1 < rs2) ? 1 : 0;
            3'b111:  b_taken = (rs1 >= rs2) ? 1 : 0;
            default: b_taken = 1'b0;
        endcase
    end

endmodule

module mux_wb (
    input  logic [ 2:0] sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [31:0] in3,
    input  logic [31:0] in4,
    output logic [31:0] mux_out
);

    always_comb begin
        case (sel)
            3'b000:  mux_out = in0;
            3'b001:  mux_out = in1;
            3'b010:  mux_out = in2;
            3'b011:  mux_out = in3;
            3'b100:  mux_out = in4;
            default: mux_out = in0;
        endcase
    end
endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);

    assign mux_out = (sel) ? in1 : in0;

endmodule

module imm_extend
    import rv32_pkg::*;
(
    input  logic [31:0] instr_code,
    output logic [31:0] imm_extend
);

    opcode_e opcode;

    assign opcode = opcode_e'(instr_code[6:0]);

    always_comb begin
        case (opcode)
            OP_STYPE:
            imm_extend = {
                {20{instr_code[31]}}, instr_code[31:25], instr_code[11:7]
            };
            OP_ITYPE, OP_ILTYPE:
            imm_extend = {{20{instr_code[31]}}, instr_code[31:20]};
            OP_BTYPE:
            imm_extend = {
                {20{instr_code[31]}},
                instr_code[7],
                instr_code[30:25],
                instr_code[11:8],
                1'b0
            };

            OP_UTYPE_LUI, OP_UTYPE_AUIPC:
            imm_extend = {instr_code[31:12], 12'b0};
            OP_JTYPE_JAL:
            imm_extend = {
                {12{instr_code[31]}},
                instr_code[19:12],
                instr_code[20],
                instr_code[30:21],
                1'd0
            };
            OP_JTYPE_JALR:
            imm_extend = {{20{instr_code[31]}}, instr_code[31:20]};
            default: imm_extend = 32'h0000_0000;
        endcase
    end

endmodule

module program_counter (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        branch,
    input  logic        b_taken,
    input  logic [31:0] imm_extend,
    input  logic        jal,
    input  logic        jalr,
    input  logic [31:0] rs1,
    input  logic [31:0] current_pc,
    output logic [31:0] pc_jmp,
    output logic [31:0] pc_4,
    output logic [31:0] pc
);
    logic [31:0] register_pc;
    logic [31:0] pc_next;
    logic [31:0] pc_rs1;
    logic pc_srcsel;

    assign pc = register_pc;
    assign pc_srcsel = (b_taken & branch) | jal | jalr;
    assign pc_4 = current_pc + 4;
    assign pc_jmp = pc_rs1 + imm_extend;

    always_ff @(posedge clk) begin
        if (!rst_n) register_pc <= 32'd0;
        else register_pc <= pc_next;
    end

    mux_2x1 U0_PC_IMM_MUX (
        .sel(pc_srcsel),
        .in0(pc_4),
        .in1(pc_jmp),
        .mux_out(pc_next)
    );

    mux_2x1 U1_PC_RS1_MUX (
        .sel(jalr),
        .in0(current_pc),
        .in1(rs1),
        .mux_out(pc_rs1)
    );

endmodule

module register (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] reg_in,
    output logic [31:0] reg_out
);

    logic [31:0] reg_i;

    assign reg_out = reg_i;

    always_ff @(posedge clk) begin
        if (!rst_n) reg_i <= 32'd0;
        else begin
            reg_i <= reg_in;
        end
    end

endmodule

module register_en (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        en,
    input  logic [31:0] reg_in,
    output logic [31:0] reg_out
);

    logic [31:0] reg_i;

    assign reg_out = reg_i;

    always_ff @(posedge clk) begin
        if (!rst_n) reg_i <= 32'd0;
        else begin
            if (en) reg_i <= reg_in;
            else reg_i <= reg_i;
        end
    end

endmodule
