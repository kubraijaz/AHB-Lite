// MASTER
module ahb_master (

    input clk,
    input rst,

    // AHB Address Channel
    output reg [31:0] HADDR,

    // AHB Control Signals
    output reg HWRITE,
    output reg [1:0] HTRANS,
    output reg [2:0] HSIZE,

    // Write Data
    output reg [31:0] HWDATA,

    // Read Data
    input [31:0] HRDATA,

    // Slave Ready
    input HREADY

);


parameter IDLE  = 3'b000,
          WRITE = 3'b001,
          READ  = 3'b010,
          DONE  = 3'b011;


reg [2:0] state;


always @(posedge clk or posedge rst)
begin

    if(rst)
    begin

        state  <= IDLE;

        HADDR  <= 32'd0;
        HWRITE <= 1'b0;
        HTRANS <= 2'b00;
        HSIZE  <= 3'b000;
        HWDATA <= 32'd0;

    end

    else
    begin

        case(state)


        IDLE:
        begin

            HADDR  <= 32'h00000004;
            HWDATA <= 32'h12345678;

            HWRITE <= 1'b1;
            HTRANS <= 2'b10;     // NONSEQ transfer
            HSIZE  <= 3'b010;    // Word transfer (32-bit)

            state <= WRITE;

        end


        WRITE:
        begin

            if(HREADY)
            begin

                HWRITE <= 1'b0;
                HTRANS <= 2'b10;

                HADDR <= 32'h00000004;

                state <= READ;

            end

        end


        READ:
        begin

            if(HREADY)
            begin

                $display("AHB Read Data = %h",HRDATA);

                HTRANS <= 2'b00;

                state <= DONE;

            end

        end


        DONE:
        begin

            HWRITE <= 1'b0;
            HTRANS <= 2'b00;

        end


        default:
        begin

            state <= IDLE;

        end


        endcase

    end

end


endmodule

// SLAVE
module ahb_slave (

    input clk,
    input rst,

    input [31:0] HADDR,
    input HWRITE,
    input [1:0] HTRANS,
    input [2:0] HSIZE,

    input [31:0] HWDATA,

    output reg [31:0] HRDATA,
    output reg HREADY

);

reg [31:0] mem [0:255];


always @(posedge clk)
begin

    if(rst)
    begin
        HRDATA <= 32'd0;
        HREADY <= 1'b0;
    end

    else
    begin

        HREADY <= 1'b1;


        if(HTRANS == 2'b10)
        begin

            if(HWRITE)
            begin
                mem[HADDR[7:2]] <= HWDATA;
            end

            else
            begin
                HRDATA <= mem[HADDR[7:2]];
            end

        end

    end

end

endmodule

// TOP MODULE
module ahb_top (

    input clk,
    input rst

);


wire [31:0] HADDR;

wire HWRITE;

wire [1:0] HTRANS;

wire [2:0] HSIZE;

wire [31:0] HWDATA;

wire [31:0] HRDATA;

wire HREADY;



ahb_master master (

    .clk(clk),
    .rst(rst),

    .HADDR(HADDR),

    .HWRITE(HWRITE),

    .HTRANS(HTRANS),

    .HSIZE(HSIZE),

    .HWDATA(HWDATA),

    .HRDATA(HRDATA),

    .HREADY(HREADY)

);



ahb_slave slave (

    .clk(clk),
    .rst(rst),

    .HADDR(HADDR),

    .HWRITE(HWRITE),

    .HTRANS(HTRANS),

    .HSIZE(HSIZE),

    .HWDATA(HWDATA),

    .HRDATA(HRDATA),

    .HREADY(HREADY)

);



endmodule