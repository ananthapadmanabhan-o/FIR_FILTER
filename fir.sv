module fir_filter #(
	parameter int INPUT_WIDTH = 8,
	parameter int COEFF_WIDTH = 8,
	parameter int NUM_TAPS	= 6,
	
	parameter logic signed 
	[COEFF_WIDTH-1:0] COEFF_ARRAY [0:NUM_TAPS-1] = '{-1,2,4,2,-1,3},
	
	parameter int OUTPUT_WIDTH = INPUT_WIDTH + COEFF_WIDTH + $clog2(NUM_TAPS)
)(
	input logic clk,
	input logic rst,
	
	input logic signed [INPUT_WIDTH-1:0] i_data,
	
	output logic signed [OUTPUT_WIDTH-1:0] o_data
);

/////////////////////////////////////////////////////////////////////
// sampling process
/////////////////////////////////////////////////////////////////////
logic signed [INPUT_WIDTH-1:0] sample_reg [0:NUM_TAPS-1];


always_ff @(posedge clk) begin
	if (rst) begin
		for (int i = 0; i < NUM_TAPS; i++) begin
			sample_reg[i] <= '0;
		end
	end else begin
		for (int i = NUM_TAPS -1; i > 0; i--) begin
			sample_reg[i] <= sample_reg[i-1];
		end
		sample_reg[0] <= i_data;
	end
end

/////////////////////////////////////////////////////////////////////
// Multiply process
/////////////////////////////////////////////////////////////////////

localparam int PRODUCT_WIDTH = INPUT_WIDTH + COEFF_WIDTH;

logic signed [PRODUCT_WIDTH-1:0] product_stage [0:NUM_TAPS-1];

always_comb begin
	for (int i = 0; i < NUM_TAPS; i++) begin
		product_stage[i] = sample_reg[i] * COEFF_ARRAY[i];
	end
end

/////////////////////////////////////////////////////////////////////
// ADDER stage
/////////////////////////////////////////////////////////////////////
logic signed [OUTPUT_WIDTH-1:0] final_sum;

always_comb begin
	final_sum = '0;
	for (int i = 0; i < NUM_TAPS; i++) begin 
		final_sum +=  product_stage[i];
	end
end

assign o_data = final_sum;

endmodule
