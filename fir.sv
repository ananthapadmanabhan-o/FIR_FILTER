module fir #(
	parameter int INPUT_WIDTH = 8,
	parameter int COEFF_WIDTH = 8,
	
	parameter int OUTPUT_WIDTH = INPUT_WIDTH + COEFF_WIDTH + 2,
	parameter logic signed [COEFF_WIDTH-1:0] COEFF0 = -1, 
	parameter logic signed [COEFF_WIDTH-1:0] COEFF1 = 2,
	parameter logic signed [COEFF_WIDTH-1:0] COEFF2 = -1, 
	parameter logic signed [COEFF_WIDTH-1:0] COEFF3 = 0
)(
	input logic clk,
	input logic rst,
	input logic signed [INPUT_WIDTH-1:0] i_data,
	
	output logic signed [OUTPUT_WIDTH-1:0] o_data
);


logic signed [INPUT_WIDTH-1:0] sample_reg [0:3];
logic signed [INPUT_WIDTH + COEFF_WIDTH -1:0] product_stage [0:3];

logic signed [INPUT_WIDTH + COEFF_WIDTH:0] sum_stage [0:1];



always_ff @(posedge clk) begin
	if (rst) begin
		for (int i=0; i<4; i++) begin
			sample_reg[i] <= '0;
		end
	end else begin
		for (int i=3; i>0; i--) begin
			sample_reg[i] <= sample_reg[i-1];
		end
		sample_reg[0] <= i_data;
	end
end

assign product_stage[0] = sample_reg[0] * COEFF0;
assign product_stage[1] = sample_reg[1] * COEFF1;
assign product_stage[2] = sample_reg[2] * COEFF2;
assign product_stage[3] = sample_reg[3] * COEFF3;


assign sum_stage[0] = product_stage[0] + product_stage[1];
assign sum_stage[1] = product_stage[2] + product_stage[3];

assign o_data = sum_stage[0] + sum_stage[1];

endmodule
