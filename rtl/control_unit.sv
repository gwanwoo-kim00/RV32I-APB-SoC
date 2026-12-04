`timescale 1ns / 1ps

module control_unit
    import rv32_pkg::*;
(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] instr_code,
    input  logic        ready,
    output logic [ 3:0] alu_control,
    output logic        rf_we,
    output logic        alusrc_sel,
    output logic        bus_we,
    output logic [ 2:0] itype,
    output logic [ 2:0] rf_srcsel,
    output logic        branch,
    output logic        jal,
    output logic        jalr,
    output logic        pc_en,
    output logic        transfer
);

    logic [2:0] funct3;

    opcode_e opcode;
    instr_btype_e instr_btype;
    instr_rtype_e instr_rtype;

    assign opcode = opcode_e'(instr_code[6:0]);
    assign funct3 = instr_code[14:12];
    assign instr_btype = instr_btype_e'(alu_control);
    assign instr_rtype = instr_rtype_e'(funct3);

    parameter [2:0] FETCH = 0, DECODE = 1, EXCUTE = 2, MEM = 3, WB = 4;
    logic [2:0] c_state, n_state;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            c_state <= FETCH;
        end else begin
            c_state <= n_state;
        end
    end

    always_comb begin
        rf_we       = 1'b0;
        bus_we      = 1'b0;
        itype       = 3'b111;
        branch      = 1'b0;
        jal         = 1'b0;
        jalr        = 1'b0;
        pc_en       = 1'b0;
        transfer    = 1'b0;
        alu_control = 4'd0;
        alusrc_sel  = 1'b0;
        rf_srcsel   = 3'b000;
        pc_en       = 1'b0;
        n_state     = c_state;
        case (c_state)
            FETCH: begin
                alusrc_sel  = 1'b0;
                alu_control = 4'b0_000;
                rf_srcsel   = 3'b000;
                pc_en       = 1'b1;
                n_state     = DECODE;
            end
            DECODE: begin
                alusrc_sel  = 1'b0;
                alu_control = 4'b0_000;
                rf_srcsel   = 3'b000;
                n_state     = EXCUTE;
            end
            EXCUTE: begin
                case (opcode)
                    OP_RTYPE: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b0;
                        alu_control = {instr_code[30], funct3};
                        rf_srcsel   = 3'b000;
                        n_state     = FETCH;
                    end
                    OP_STYPE: begin
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        itype       = funct3;
                        rf_srcsel   = 3'b000;
                        n_state     = MEM;
                    end
                    OP_ITYPE: begin
                        rf_we      = 1'b1;
                        alusrc_sel = 1'b1;
                        if (funct3 == 3'b101)
                            alu_control = {instr_code[30], funct3};
                        else alu_control = {1'b0, funct3};
                        rf_srcsel = 3'b000;
                        n_state   = FETCH;
                    end
                    OP_ILTYPE: begin
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        itype       = funct3;
                        rf_srcsel   = 3'b001;
                        n_state     = MEM;
                    end
                    OP_BTYPE: begin
                        alusrc_sel  = 1'b0;
                        alu_control = {1'b0, funct3};
                        rf_srcsel   = 3'b000;
                        branch      = 1'b1;
                        n_state     = FETCH;
                    end
                    OP_UTYPE_LUI: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b0;
                        alu_control = 4'b0_000;
                        rf_srcsel   = 3'b010;
                        n_state     = FETCH;
                    end
                    OP_UTYPE_AUIPC: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b0;
                        alu_control = 4'b0_000;
                        rf_srcsel   = 3'b011;
                        n_state     = FETCH;
                    end
                    OP_JTYPE_JALR: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        rf_srcsel   = 3'b100;
                        jalr        = 1'b1;
                        n_state     = FETCH;
                    end
                    OP_JTYPE_JAL: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b0;
                        alu_control = 4'b0_000;
                        rf_srcsel   = 3'b100;
                        jal         = 1'b1;
                        n_state     = FETCH;
                    end
                endcase
            end
            MEM: begin
                case (opcode)
                    OP_STYPE: begin
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        bus_we      = 1'b1;
                        itype       = funct3;
                        rf_srcsel   = 3'b000;
                        transfer    = 1'b1;
                        if (ready) n_state = FETCH;
                        else n_state = MEM;

                    end
                    OP_ILTYPE: begin
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        itype       = funct3;
                        rf_srcsel   = 3'b000;
                        transfer    = 1'b1;
                        if (ready) n_state = WB;
                        else n_state = MEM;
                    end
                endcase
            end
            WB: begin
                case (opcode)
                    OP_ILTYPE: begin
                        rf_we       = 1'b1;
                        alusrc_sel  = 1'b1;
                        alu_control = 4'b0_000;
                        itype       = funct3;
                        rf_srcsel   = 3'b001;
                        n_state     = FETCH;
                    end
                endcase
            end
        endcase
    end
endmodule
