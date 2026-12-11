`timescale 1ns / 1ps

module apb_gpi(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    output logic        PREADY,
    output logic [31:0] PRDATA,
    input  logic [ 7:0] gpi_in
    );

    logic [31:0] ctrl_register;
    logic [ 7:0] sync_ff1;
    logic [ 7:0] sync_ff2;
    logic [ 7:0] filtered_gpi;

    assign PREADY = (PENABLE & PSEL) ? 1'b1 : 1'b0;

    generate
        for(genvar i=0;i<8;i++)
            assign filtered_gpi[i] = (ctrl_register[i]) ? sync_ff2[i] : 1'bz;
    endgenerate

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff1 <= 8'd0;
            sync_ff2 <= 8'd0;
        end else begin
            sync_ff1 <= gpi_in;
            sync_ff2 <= sync_ff1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ctrl_register <= 32'd0;
        end else begin
            if (PSEL && PENABLE && PWRITE) begin
                case (PADDR[7:0])
                    8'h00 : ctrl_register <= PWDATA;

                    default: ;
                endcase
            end
        end
    end

    always_comb begin
        PRDATA = 32'd0;
        if (PSEL && !PWRITE) begin
            case (PADDR[7:0])
                8'h00 : PRDATA = ctrl_register;
                8'h04 : PRDATA = {24'd0, filtered_gpi};
                default: PRDATA = 32'd0;
            endcase
        end
    end

endmodule
