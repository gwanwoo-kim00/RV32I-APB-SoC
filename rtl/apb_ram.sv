`timescale 1ns/1ps

module apb_ram(
    input  logic        clk,
    input  logic [2:0]  itype,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    output logic        PREADY,
    output logic [31:0] PRDATA
);

    logic [31:0] dmem [0:127];
    logic [31:0] word_read;

    assign PREADY = (PENABLE & PSEL) ? 1'b1 : 1'b0;

    always_ff @(posedge clk)
    begin
        if(PWRITE&&PSEL&&PENABLE)
        begin
            case(itype)
                3'b000 :
                    case(PADDR[1:0])
                        2'b00 : dmem[PADDR[31:2]][ 7: 0] <= PWDATA[7:0];
                        2'b01 : dmem[PADDR[31:2]][15: 8] <= PWDATA[7:0];
                        2'b10 : dmem[PADDR[31:2]][23:16] <= PWDATA[7:0];
                        2'b11 : dmem[PADDR[31:2]][31:24] <= PWDATA[7:0];
                    endcase
                3'b001 :
                    case(PADDR[1])
                        1'b0 : dmem[PADDR[31:2]][15: 0] <= PWDATA[15:0];
                        1'b1 : dmem[PADDR[31:2]][31:16] <= PWDATA[15:0];
                    endcase
                3'b010 :
                begin
                    dmem[PADDR[31:2]] <= PWDATA;
                end

                default : dmem[PADDR[31:2]] <= dmem[PADDR[31:2]];
            endcase
        end
        else if(PSEL && !PWRITE)
        begin
            word_read <= dmem[PADDR[31:2]];
        end
    end

    always_comb
    begin
        PRDATA = 32'hz;
        if(!PWRITE && PSEL && PENABLE)
        begin
            case(itype)
                3'b000 :
                    case(PADDR[1:0])
                        2'b00 : PRDATA = {{24{word_read[7]}},  word_read[7:0]};
                        2'b01 : PRDATA = {{24{word_read[15]}}, word_read[15:8]};
                        2'b10 : PRDATA = {{24{word_read[23]}}, word_read[23:16]};
                        2'b11 : PRDATA = {{24{word_read[31]}}, word_read[31:24]};
                    endcase
                3'b001 :
                    case(PADDR[1])
                        1'b0 : PRDATA = {{16{word_read[15]}}, word_read[15:0]};
                        1'b1 : PRDATA = {{16{word_read[31]}}, word_read[31:16]};
                    endcase
                3'b010 :
                    PRDATA = word_read;
                3'b100 :
                    case(PADDR[1:0])
                        2'b00 : PRDATA = {24'd0, word_read[7:0]};
                        2'b01 : PRDATA = {24'd0, word_read[15:8]};
                        2'b10 : PRDATA = {24'd0, word_read[23:16]};
                        2'b11 : PRDATA = {24'd0, word_read[31:24]};
                    endcase
                3'b101 :
                    case(PADDR[1])
                        1'b0 : PRDATA = {16'd0, word_read[15:0]};
                        1'b1 : PRDATA = {16'd0, word_read[31:16]};
                    endcase
            endcase
        end
    end

endmodule
