module versa_core_sim;

	// Inputs
    reg clk;
    reg rstn;
    reg weight_load;
    reg mode_select;
    
    reg [7:0] act_r0, act_r1, act_r2, act_r3;
    reg [31:0] weight_in_top;
	 wire [127:0] psum_out_top;
    wire [127:0] psum_out_bot;

   

    // Sliced for easy reading in the console
    wire [31:0] top_c0 = psum_out_top[31:0];
    wire [31:0] top_c1 = psum_out_top[63:32];
    
    wire [31:0] bot_c0 = psum_out_bot[31:0];
    wire [31:0] bot_c1 = psum_out_bot[63:32];
	 // Instantiate the Unit Under Test (UUT)
    versa_core uut (
        .clk(clk),
        .rstn(rstn),
        .weight_load(weight_load),
        .activation_row0(act_r0),
        .activation_row1(act_r1),
        .activation_row2(act_r2),
        .activation_row3(act_r3),
        .weight_in_top(weight_in_top),
        .mode_select(mode_select),
        .psum_out_top(psum_out_top),
        .psum_out_bot(psum_out_bot)
    );
	 // Clock Generation (10ns period)
    always #5 clk = ~clk;

    initial begin
        // ------------------------------------------------
        // INITIALIZATION & ACTIVE-LOW RESET
        // ------------------------------------------------
        clk = 0;
        weight_load = 0;
        act_r0 = 0; act_r1 = 0; act_r2 = 0; act_r3 = 0;
        weight_in_top = 0;
		  // ==========================================
        // ENABLE SPARSE MODE
        // ==========================================
        mode_select = 1;

        // rstn = 0 means RESET IS ACTIVE. Registers are cleared to 0.
        rstn = 0; 
        $display("[%0t] Applying Reset (rstn = 0)...", $time);
		  #15;
        
        // rstn = 1 means RESET IS OFF. Normal operations begin.
        rstn = 1; 
        $display("[%0t] Releasing Reset (rstn = 1). Hardware is now active.", $time);

        // Always change inputs on the falling edge of the clock 
        // so the hardware safely samples it on the rising edge.
        @(negedge clk);
		  // ==========================================
        // PHASE 1: PRELOAD WEIGHTS 
        // ==========================================
        weight_load = 1;
        // Bottom Array Weights (Rows 3 and 2)
        weight_in_top = {8'd4, 8'd4, 8'd4, 8'd4}; @(negedge clk); 
        weight_in_top = {8'd3, 8'd3, 8'd3, 8'd3}; @(negedge clk);
		  // Top Array Weights (Rows 1 and 0)
        weight_in_top = {8'd2, 8'd2, 8'd2, 8'd2}; @(negedge clk); 
        weight_in_top = {8'd1, 8'd1, 8'd1, 8'd1}; @(negedge clk); 

        weight_load = 0;
        weight_in_top = 0;
        $display("--- Sparse Mode: Weights Loaded ---");
		  

        // ==========================================
        // PHASE 2: INDEPENDENT MATH EXECUTION
        // Notice we feed Top (r0) and Bottom (r2) 
        // at the EXACT SAME TIME.
        // ==========================================

        // Cycle 1
        act_r0 = 5; act_r1 = 0; 
        act_r2 = 5; act_r3 = 0; 
        @(negedge clk);

        // Cycle 2
        act_r0 = 10; act_r1 = 5; 
        act_r2 = 10; act_r3 = 5; 
        @(negedge clk);
        $display("Cycle 2 End - Top[0]: %0d | Bot[0]: %0d", top_c0, bot_c0);
		  
        // Cycle 3
        act_r0 = 0; act_r1 = 10; 
        act_r2 = 0; act_r3 = 10; 
        @(negedge clk);
		  $display("Cycle 3 End - Top[0]: %0d, Top[1]: %0d | Bot[0]: %0d, Bot[1]: %0d", top_c0, top_c1, bot_c0, bot_c1);        
        // Cycle 4
        act_r0 = 0; act_r1 = 0; 
        act_r2 = 0; act_r3 = 0; 
        @(negedge clk);
        $display("Cycle 4 End - Top[1]: %0d | Bot[1]: %0d", top_c1, bot_c1);

        #50;
        $finish;
    end

endmodule