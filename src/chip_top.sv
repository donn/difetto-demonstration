// SPDX-FileCopyrightText: © 2025 gf180mcu Project Template Contributors
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

`include "slot_defines.svh"

module chip_top #(
    // Power/ground pads for core and I/O
    parameter NUM_DVDD_PADS = `NUM_DVDD_PADS,
    parameter NUM_DVSS_PADS = `NUM_DVSS_PADS,

    // Signal pads
    parameter NUM_INPUT_PADS = `NUM_INPUT_PADS,
    parameter NUM_BIDIR_PADS = `NUM_BIDIR_PADS,
    parameter NUM_ANALOG_PADS = `NUM_ANALOG_PADS
    )(
    `ifdef USE_POWER_PINS
    inout  wire VDD,
    inout  wire VSS,
    `endif

    inout  wire clk_PAD,
    inout  wire rst_n_PAD,
    
    inout  wire [NUM_INPUT_PADS-1:0] input_PAD,
inout  wire \bidir_PAD[0] , 
inout  wire \bidir_PAD[1] , 
inout  wire \bidir_PAD[2] , 
inout  wire \bidir_PAD[3] , 
inout  wire \bidir_PAD[4] , 
inout  wire \bidir_PAD[5] , 
inout  wire \bidir_PAD[6] , 
inout  wire \bidir_PAD[7] , 
inout  wire \bidir_PAD[8] , 
inout  wire \bidir_PAD[9] , 
inout  wire \bidir_PAD[10] , 
inout  wire \bidir_PAD[11] , 
inout  wire \bidir_PAD[12] , 
inout  wire \bidir_PAD[13] , 
inout  wire \bidir_PAD[14] , 
inout  wire \bidir_PAD[15] , 
inout  wire \bidir_PAD[16] , 
inout  wire \bidir_PAD[17] , 
inout  wire \bidir_PAD[18] , 
inout  wire \bidir_PAD[19] , 
inout  wire \bidir_PAD[20] , 
inout  wire \bidir_PAD[21] , 
inout  wire \bidir_PAD[22] , 
inout  wire \bidir_PAD[23] , 
inout  wire \bidir_PAD[24] , 
inout  wire \bidir_PAD[25] , 
inout  wire \bidir_PAD[26] , 
inout  wire \bidir_PAD[27] , 
inout  wire \bidir_PAD[28] , 
inout  wire \bidir_PAD[29] , 
inout  wire \bidir_PAD[30] , 
inout  wire \bidir_PAD[31] , 
inout  wire \bidir_PAD[32] , 
inout  wire \bidir_PAD[33] , 
inout  wire \bidir_PAD[34] , 
inout  wire \bidir_PAD[35] , 
inout  wire \bidir_PAD[36] , 
inout  wire \bidir_PAD[37] , 
inout  wire \bidir_PAD[38] , 
inout  wire \bidir_PAD[39] , 
inout  wire \bidir_PAD[40] , 
inout  wire \bidir_PAD[41] , 
inout  wire \bidir_PAD[42] , 
inout  wire \bidir_PAD[43] , 
inout  wire \bidir_PAD[44] , 
inout  wire \bidir_PAD[45] ,
    
    inout  wire [NUM_ANALOG_PADS-1:0] analog_PAD
);

    wire clk_PAD2CORE;
    wire rst_n_PAD2CORE;
    
    wire [NUM_INPUT_PADS-1:0] input_PAD2CORE;
    wire [NUM_INPUT_PADS-1:0] input_CORE2PAD_PU;
    wire [NUM_INPUT_PADS-1:0] input_CORE2PAD_PD;

    wire [NUM_BIDIR_PADS-1:0] bidir_PAD2CORE;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_OE;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_CS;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_SL;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_IE;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_PU;
    wire [NUM_BIDIR_PADS-1:0] bidir_CORE2PAD_PD;
    

    // Power/ground pad instances
    generate
    for (genvar i=0; i<NUM_DVDD_PADS; i++) begin : dvdd_pads
        (* keep *)
        gf180mcu_ws_io__dvdd pad (
            `ifdef USE_POWER_PINS
            .DVDD   (VDD),
            .DVSS   (VSS),
            .VSS    (VSS)
            `endif
        );
    end
    
    for (genvar i=0; i<NUM_DVSS_PADS; i++) begin : dvss_pads
        (* keep *)
        gf180mcu_ws_io__dvss pad (
            `ifdef USE_POWER_PINS
            .DVDD   (VDD),
            .DVSS   (VSS),
            .VDD    (VDD)
            `endif
        );
    end
    endgenerate

    // Signal IO pad instances

    // Schmitt trigger
    gf180mcu_fd_io__in_s clk_pad (
        `ifdef USE_POWER_PINS
        .DVDD   (VDD),
        .DVSS   (VSS),
        .VDD    (VDD),
        .VSS    (VSS),
        `endif
    
        .Y      (clk_PAD2CORE),
        .PAD    (clk_PAD),
        
        .PU     (1'b0),
        .PD     (1'b0)
    );
    
    // Normal input
    gf180mcu_fd_io__in_c rst_n_pad (
        `ifdef USE_POWER_PINS
        .DVDD   (VDD),
        .DVSS   (VSS),
        .VDD    (VDD),
        .VSS    (VSS),
        `endif
    
        .Y      (rst_n_PAD2CORE),
        .PAD    (rst_n_PAD),
        
        .PU     (1'b0),
        .PD     (1'b0)
    );

    generate
    for (genvar i=0; i<NUM_INPUT_PADS; i++) begin : inputs
        (* keep *)
        gf180mcu_fd_io__in_c pad (
            `ifdef USE_POWER_PINS
            .DVDD   (VDD),
            .DVSS   (VSS),
            .VDD    (VDD),
            .VSS    (VSS),
            `endif
        
            .Y      (input_PAD2CORE[i]),
            .PAD    (input_PAD[i]),
            
            .PU     (input_CORE2PAD_PU[i]),
            .PD     (input_CORE2PAD_PD[i])
        );
    end
    endgenerate


            gf180mcu_fd_io__bi_24t \bidir[45].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[45]),
                .OE     (bidir_CORE2PAD_OE[45]),
                .Y      (bidir_PAD2CORE[45]),
                .PAD    (\bidir_PAD[45] ),
                
                .CS     (bidir_CORE2PAD_CS[45]),
                .SL     (bidir_CORE2PAD_SL[45]),
                .IE     (bidir_CORE2PAD_IE[45]),

                .PU     (bidir_CORE2PAD_PU[45]),
                .PD     (bidir_CORE2PAD_PD[45])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[44].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[44]),
                .OE     (bidir_CORE2PAD_OE[44]),
                .Y      (bidir_PAD2CORE[44]),
                .PAD    (\bidir_PAD[44] ),
                
                .CS     (bidir_CORE2PAD_CS[44]),
                .SL     (bidir_CORE2PAD_SL[44]),
                .IE     (bidir_CORE2PAD_IE[44]),

                .PU     (bidir_CORE2PAD_PU[44]),
                .PD     (bidir_CORE2PAD_PD[44])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[43].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[43]),
                .OE     (bidir_CORE2PAD_OE[43]),
                .Y      (bidir_PAD2CORE[43]),
                .PAD    (\bidir_PAD[43] ),
                
                .CS     (bidir_CORE2PAD_CS[43]),
                .SL     (bidir_CORE2PAD_SL[43]),
                .IE     (bidir_CORE2PAD_IE[43]),

                .PU     (bidir_CORE2PAD_PU[43]),
                .PD     (bidir_CORE2PAD_PD[43])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[42].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[42]),
                .OE     (bidir_CORE2PAD_OE[42]),
                .Y      (bidir_PAD2CORE[42]),
                .PAD    (\bidir_PAD[42] ),
                
                .CS     (bidir_CORE2PAD_CS[42]),
                .SL     (bidir_CORE2PAD_SL[42]),
                .IE     (bidir_CORE2PAD_IE[42]),

                .PU     (bidir_CORE2PAD_PU[42]),
                .PD     (bidir_CORE2PAD_PD[42])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[41].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[41]),
                .OE     (bidir_CORE2PAD_OE[41]),
                .Y      (bidir_PAD2CORE[41]),
                .PAD    (\bidir_PAD[41] ),
                
                .CS     (bidir_CORE2PAD_CS[41]),
                .SL     (bidir_CORE2PAD_SL[41]),
                .IE     (bidir_CORE2PAD_IE[41]),

                .PU     (bidir_CORE2PAD_PU[41]),
                .PD     (bidir_CORE2PAD_PD[41])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[40].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[40]),
                .OE     (bidir_CORE2PAD_OE[40]),
                .Y      (bidir_PAD2CORE[40]),
                .PAD    (\bidir_PAD[40] ),
                
                .CS     (bidir_CORE2PAD_CS[40]),
                .SL     (bidir_CORE2PAD_SL[40]),
                .IE     (bidir_CORE2PAD_IE[40]),

                .PU     (bidir_CORE2PAD_PU[40]),
                .PD     (bidir_CORE2PAD_PD[40])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[39].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[39]),
                .OE     (bidir_CORE2PAD_OE[39]),
                .Y      (bidir_PAD2CORE[39]),
                .PAD    (\bidir_PAD[39] ),
                
                .CS     (bidir_CORE2PAD_CS[39]),
                .SL     (bidir_CORE2PAD_SL[39]),
                .IE     (bidir_CORE2PAD_IE[39]),

                .PU     (bidir_CORE2PAD_PU[39]),
                .PD     (bidir_CORE2PAD_PD[39])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[38].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[38]),
                .OE     (bidir_CORE2PAD_OE[38]),
                .Y      (bidir_PAD2CORE[38]),
                .PAD    (\bidir_PAD[38] ),
                
                .CS     (bidir_CORE2PAD_CS[38]),
                .SL     (bidir_CORE2PAD_SL[38]),
                .IE     (bidir_CORE2PAD_IE[38]),

                .PU     (bidir_CORE2PAD_PU[38]),
                .PD     (bidir_CORE2PAD_PD[38])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[37].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[37]),
                .OE     (bidir_CORE2PAD_OE[37]),
                .Y      (bidir_PAD2CORE[37]),
                .PAD    (\bidir_PAD[37] ),
                
                .CS     (bidir_CORE2PAD_CS[37]),
                .SL     (bidir_CORE2PAD_SL[37]),
                .IE     (bidir_CORE2PAD_IE[37]),

                .PU     (bidir_CORE2PAD_PU[37]),
                .PD     (bidir_CORE2PAD_PD[37])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[36].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[36]),
                .OE     (bidir_CORE2PAD_OE[36]),
                .Y      (bidir_PAD2CORE[36]),
                .PAD    (\bidir_PAD[36] ),
                
                .CS     (bidir_CORE2PAD_CS[36]),
                .SL     (bidir_CORE2PAD_SL[36]),
                .IE     (bidir_CORE2PAD_IE[36]),

                .PU     (bidir_CORE2PAD_PU[36]),
                .PD     (bidir_CORE2PAD_PD[36])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[35].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[35]),
                .OE     (bidir_CORE2PAD_OE[35]),
                .Y      (bidir_PAD2CORE[35]),
                .PAD    (\bidir_PAD[35] ),
                
                .CS     (bidir_CORE2PAD_CS[35]),
                .SL     (bidir_CORE2PAD_SL[35]),
                .IE     (bidir_CORE2PAD_IE[35]),

                .PU     (bidir_CORE2PAD_PU[35]),
                .PD     (bidir_CORE2PAD_PD[35])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[34].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[34]),
                .OE     (bidir_CORE2PAD_OE[34]),
                .Y      (bidir_PAD2CORE[34]),
                .PAD    (\bidir_PAD[34] ),
                
                .CS     (bidir_CORE2PAD_CS[34]),
                .SL     (bidir_CORE2PAD_SL[34]),
                .IE     (bidir_CORE2PAD_IE[34]),

                .PU     (bidir_CORE2PAD_PU[34]),
                .PD     (bidir_CORE2PAD_PD[34])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[33].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[33]),
                .OE     (bidir_CORE2PAD_OE[33]),
                .Y      (bidir_PAD2CORE[33]),
                .PAD    (\bidir_PAD[33] ),
                
                .CS     (bidir_CORE2PAD_CS[33]),
                .SL     (bidir_CORE2PAD_SL[33]),
                .IE     (bidir_CORE2PAD_IE[33]),

                .PU     (bidir_CORE2PAD_PU[33]),
                .PD     (bidir_CORE2PAD_PD[33])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[32].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[32]),
                .OE     (bidir_CORE2PAD_OE[32]),
                .Y      (bidir_PAD2CORE[32]),
                .PAD    (\bidir_PAD[32] ),
                
                .CS     (bidir_CORE2PAD_CS[32]),
                .SL     (bidir_CORE2PAD_SL[32]),
                .IE     (bidir_CORE2PAD_IE[32]),

                .PU     (bidir_CORE2PAD_PU[32]),
                .PD     (bidir_CORE2PAD_PD[32])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[31].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[31]),
                .OE     (bidir_CORE2PAD_OE[31]),
                .Y      (bidir_PAD2CORE[31]),
                .PAD    (\bidir_PAD[31] ),
                
                .CS     (bidir_CORE2PAD_CS[31]),
                .SL     (bidir_CORE2PAD_SL[31]),
                .IE     (bidir_CORE2PAD_IE[31]),

                .PU     (bidir_CORE2PAD_PU[31]),
                .PD     (bidir_CORE2PAD_PD[31])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[30].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[30]),
                .OE     (bidir_CORE2PAD_OE[30]),
                .Y      (bidir_PAD2CORE[30]),
                .PAD    (\bidir_PAD[30] ),
                
                .CS     (bidir_CORE2PAD_CS[30]),
                .SL     (bidir_CORE2PAD_SL[30]),
                .IE     (bidir_CORE2PAD_IE[30]),

                .PU     (bidir_CORE2PAD_PU[30]),
                .PD     (bidir_CORE2PAD_PD[30])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[29].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[29]),
                .OE     (bidir_CORE2PAD_OE[29]),
                .Y      (bidir_PAD2CORE[29]),
                .PAD    (\bidir_PAD[29] ),
                
                .CS     (bidir_CORE2PAD_CS[29]),
                .SL     (bidir_CORE2PAD_SL[29]),
                .IE     (bidir_CORE2PAD_IE[29]),

                .PU     (bidir_CORE2PAD_PU[29]),
                .PD     (bidir_CORE2PAD_PD[29])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[28].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[28]),
                .OE     (bidir_CORE2PAD_OE[28]),
                .Y      (bidir_PAD2CORE[28]),
                .PAD    (\bidir_PAD[28] ),
                
                .CS     (bidir_CORE2PAD_CS[28]),
                .SL     (bidir_CORE2PAD_SL[28]),
                .IE     (bidir_CORE2PAD_IE[28]),

                .PU     (bidir_CORE2PAD_PU[28]),
                .PD     (bidir_CORE2PAD_PD[28])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[27].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[27]),
                .OE     (bidir_CORE2PAD_OE[27]),
                .Y      (bidir_PAD2CORE[27]),
                .PAD    (\bidir_PAD[27] ),
                
                .CS     (bidir_CORE2PAD_CS[27]),
                .SL     (bidir_CORE2PAD_SL[27]),
                .IE     (bidir_CORE2PAD_IE[27]),

                .PU     (bidir_CORE2PAD_PU[27]),
                .PD     (bidir_CORE2PAD_PD[27])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[26].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[26]),
                .OE     (bidir_CORE2PAD_OE[26]),
                .Y      (bidir_PAD2CORE[26]),
                .PAD    (\bidir_PAD[26] ),
                
                .CS     (bidir_CORE2PAD_CS[26]),
                .SL     (bidir_CORE2PAD_SL[26]),
                .IE     (bidir_CORE2PAD_IE[26]),

                .PU     (bidir_CORE2PAD_PU[26]),
                .PD     (bidir_CORE2PAD_PD[26])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[25].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[25]),
                .OE     (bidir_CORE2PAD_OE[25]),
                .Y      (bidir_PAD2CORE[25]),
                .PAD    (\bidir_PAD[25] ),
                
                .CS     (bidir_CORE2PAD_CS[25]),
                .SL     (bidir_CORE2PAD_SL[25]),
                .IE     (bidir_CORE2PAD_IE[25]),

                .PU     (bidir_CORE2PAD_PU[25]),
                .PD     (bidir_CORE2PAD_PD[25])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[24].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[24]),
                .OE     (bidir_CORE2PAD_OE[24]),
                .Y      (bidir_PAD2CORE[24]),
                .PAD    (\bidir_PAD[24] ),
                
                .CS     (bidir_CORE2PAD_CS[24]),
                .SL     (bidir_CORE2PAD_SL[24]),
                .IE     (bidir_CORE2PAD_IE[24]),

                .PU     (bidir_CORE2PAD_PU[24]),
                .PD     (bidir_CORE2PAD_PD[24])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[23].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[23]),
                .OE     (bidir_CORE2PAD_OE[23]),
                .Y      (bidir_PAD2CORE[23]),
                .PAD    (\bidir_PAD[23] ),
                
                .CS     (bidir_CORE2PAD_CS[23]),
                .SL     (bidir_CORE2PAD_SL[23]),
                .IE     (bidir_CORE2PAD_IE[23]),

                .PU     (bidir_CORE2PAD_PU[23]),
                .PD     (bidir_CORE2PAD_PD[23])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[22].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[22]),
                .OE     (bidir_CORE2PAD_OE[22]),
                .Y      (bidir_PAD2CORE[22]),
                .PAD    (\bidir_PAD[22] ),
                
                .CS     (bidir_CORE2PAD_CS[22]),
                .SL     (bidir_CORE2PAD_SL[22]),
                .IE     (bidir_CORE2PAD_IE[22]),

                .PU     (bidir_CORE2PAD_PU[22]),
                .PD     (bidir_CORE2PAD_PD[22])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[21].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[21]),
                .OE     (bidir_CORE2PAD_OE[21]),
                .Y      (bidir_PAD2CORE[21]),
                .PAD    (\bidir_PAD[21] ),
                
                .CS     (bidir_CORE2PAD_CS[21]),
                .SL     (bidir_CORE2PAD_SL[21]),
                .IE     (bidir_CORE2PAD_IE[21]),

                .PU     (bidir_CORE2PAD_PU[21]),
                .PD     (bidir_CORE2PAD_PD[21])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[20].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[20]),
                .OE     (bidir_CORE2PAD_OE[20]),
                .Y      (bidir_PAD2CORE[20]),
                .PAD    (\bidir_PAD[20] ),
                
                .CS     (bidir_CORE2PAD_CS[20]),
                .SL     (bidir_CORE2PAD_SL[20]),
                .IE     (bidir_CORE2PAD_IE[20]),

                .PU     (bidir_CORE2PAD_PU[20]),
                .PD     (bidir_CORE2PAD_PD[20])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[19].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[19]),
                .OE     (bidir_CORE2PAD_OE[19]),
                .Y      (bidir_PAD2CORE[19]),
                .PAD    (\bidir_PAD[19] ),
                
                .CS     (bidir_CORE2PAD_CS[19]),
                .SL     (bidir_CORE2PAD_SL[19]),
                .IE     (bidir_CORE2PAD_IE[19]),

                .PU     (bidir_CORE2PAD_PU[19]),
                .PD     (bidir_CORE2PAD_PD[19])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[18].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[18]),
                .OE     (bidir_CORE2PAD_OE[18]),
                .Y      (bidir_PAD2CORE[18]),
                .PAD    (\bidir_PAD[18] ),
                
                .CS     (bidir_CORE2PAD_CS[18]),
                .SL     (bidir_CORE2PAD_SL[18]),
                .IE     (bidir_CORE2PAD_IE[18]),

                .PU     (bidir_CORE2PAD_PU[18]),
                .PD     (bidir_CORE2PAD_PD[18])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[17].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[17]),
                .OE     (bidir_CORE2PAD_OE[17]),
                .Y      (bidir_PAD2CORE[17]),
                .PAD    (\bidir_PAD[17] ),
                
                .CS     (bidir_CORE2PAD_CS[17]),
                .SL     (bidir_CORE2PAD_SL[17]),
                .IE     (bidir_CORE2PAD_IE[17]),

                .PU     (bidir_CORE2PAD_PU[17]),
                .PD     (bidir_CORE2PAD_PD[17])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[16].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[16]),
                .OE     (bidir_CORE2PAD_OE[16]),
                .Y      (bidir_PAD2CORE[16]),
                .PAD    (\bidir_PAD[16] ),
                
                .CS     (bidir_CORE2PAD_CS[16]),
                .SL     (bidir_CORE2PAD_SL[16]),
                .IE     (bidir_CORE2PAD_IE[16]),

                .PU     (bidir_CORE2PAD_PU[16]),
                .PD     (bidir_CORE2PAD_PD[16])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[15].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[15]),
                .OE     (bidir_CORE2PAD_OE[15]),
                .Y      (bidir_PAD2CORE[15]),
                .PAD    (\bidir_PAD[15] ),
                
                .CS     (bidir_CORE2PAD_CS[15]),
                .SL     (bidir_CORE2PAD_SL[15]),
                .IE     (bidir_CORE2PAD_IE[15]),

                .PU     (bidir_CORE2PAD_PU[15]),
                .PD     (bidir_CORE2PAD_PD[15])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[14].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[14]),
                .OE     (bidir_CORE2PAD_OE[14]),
                .Y      (bidir_PAD2CORE[14]),
                .PAD    (\bidir_PAD[14] ),
                
                .CS     (bidir_CORE2PAD_CS[14]),
                .SL     (bidir_CORE2PAD_SL[14]),
                .IE     (bidir_CORE2PAD_IE[14]),

                .PU     (bidir_CORE2PAD_PU[14]),
                .PD     (bidir_CORE2PAD_PD[14])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[13].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[13]),
                .OE     (bidir_CORE2PAD_OE[13]),
                .Y      (bidir_PAD2CORE[13]),
                .PAD    (\bidir_PAD[13] ),
                
                .CS     (bidir_CORE2PAD_CS[13]),
                .SL     (bidir_CORE2PAD_SL[13]),
                .IE     (bidir_CORE2PAD_IE[13]),

                .PU     (bidir_CORE2PAD_PU[13]),
                .PD     (bidir_CORE2PAD_PD[13])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[12].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[12]),
                .OE     (bidir_CORE2PAD_OE[12]),
                .Y      (bidir_PAD2CORE[12]),
                .PAD    (\bidir_PAD[12] ),
                
                .CS     (bidir_CORE2PAD_CS[12]),
                .SL     (bidir_CORE2PAD_SL[12]),
                .IE     (bidir_CORE2PAD_IE[12]),

                .PU     (bidir_CORE2PAD_PU[12]),
                .PD     (bidir_CORE2PAD_PD[12])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[11].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[11]),
                .OE     (bidir_CORE2PAD_OE[11]),
                .Y      (bidir_PAD2CORE[11]),
                .PAD    (\bidir_PAD[11] ),
                
                .CS     (bidir_CORE2PAD_CS[11]),
                .SL     (bidir_CORE2PAD_SL[11]),
                .IE     (bidir_CORE2PAD_IE[11]),

                .PU     (bidir_CORE2PAD_PU[11]),
                .PD     (bidir_CORE2PAD_PD[11])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[10].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[10]),
                .OE     (bidir_CORE2PAD_OE[10]),
                .Y      (bidir_PAD2CORE[10]),
                .PAD    (\bidir_PAD[10] ),
                
                .CS     (bidir_CORE2PAD_CS[10]),
                .SL     (bidir_CORE2PAD_SL[10]),
                .IE     (bidir_CORE2PAD_IE[10]),

                .PU     (bidir_CORE2PAD_PU[10]),
                .PD     (bidir_CORE2PAD_PD[10])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[9].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[9]),
                .OE     (bidir_CORE2PAD_OE[9]),
                .Y      (bidir_PAD2CORE[9]),
                .PAD    (\bidir_PAD[9] ),
                
                .CS     (bidir_CORE2PAD_CS[9]),
                .SL     (bidir_CORE2PAD_SL[9]),
                .IE     (bidir_CORE2PAD_IE[9]),

                .PU     (bidir_CORE2PAD_PU[9]),
                .PD     (bidir_CORE2PAD_PD[9])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[8].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[8]),
                .OE     (bidir_CORE2PAD_OE[8]),
                .Y      (bidir_PAD2CORE[8]),
                .PAD    (\bidir_PAD[8] ),
                
                .CS     (bidir_CORE2PAD_CS[8]),
                .SL     (bidir_CORE2PAD_SL[8]),
                .IE     (bidir_CORE2PAD_IE[8]),

                .PU     (bidir_CORE2PAD_PU[8]),
                .PD     (bidir_CORE2PAD_PD[8])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[7].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[7]),
                .OE     (bidir_CORE2PAD_OE[7]),
                .Y      (bidir_PAD2CORE[7]),
                .PAD    (\bidir_PAD[7] ),
                
                .CS     (bidir_CORE2PAD_CS[7]),
                .SL     (bidir_CORE2PAD_SL[7]),
                .IE     (bidir_CORE2PAD_IE[7]),

                .PU     (bidir_CORE2PAD_PU[7]),
                .PD     (bidir_CORE2PAD_PD[7])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[6].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[6]),
                .OE     (bidir_CORE2PAD_OE[6]),
                .Y      (bidir_PAD2CORE[6]),
                .PAD    (\bidir_PAD[6] ),
                
                .CS     (bidir_CORE2PAD_CS[6]),
                .SL     (bidir_CORE2PAD_SL[6]),
                .IE     (bidir_CORE2PAD_IE[6]),

                .PU     (bidir_CORE2PAD_PU[6]),
                .PD     (bidir_CORE2PAD_PD[6])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[5].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[5]),
                .OE     (bidir_CORE2PAD_OE[5]),
                .Y      (bidir_PAD2CORE[5]),
                .PAD    (\bidir_PAD[5] ),
                
                .CS     (bidir_CORE2PAD_CS[5]),
                .SL     (bidir_CORE2PAD_SL[5]),
                .IE     (bidir_CORE2PAD_IE[5]),

                .PU     (bidir_CORE2PAD_PU[5]),
                .PD     (bidir_CORE2PAD_PD[5])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[4].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[4]),
                .OE     (bidir_CORE2PAD_OE[4]),
                .Y      (bidir_PAD2CORE[4]),
                .PAD    (\bidir_PAD[4] ),
                
                .CS     (bidir_CORE2PAD_CS[4]),
                .SL     (bidir_CORE2PAD_SL[4]),
                .IE     (bidir_CORE2PAD_IE[4]),

                .PU     (bidir_CORE2PAD_PU[4]),
                .PD     (bidir_CORE2PAD_PD[4])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[3].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[3]),
                .OE     (bidir_CORE2PAD_OE[3]),
                .Y      (bidir_PAD2CORE[3]),
                .PAD    (\bidir_PAD[3] ),
                
                .CS     (bidir_CORE2PAD_CS[3]),
                .SL     (bidir_CORE2PAD_SL[3]),
                .IE     (bidir_CORE2PAD_IE[3]),

                .PU     (bidir_CORE2PAD_PU[3]),
                .PD     (bidir_CORE2PAD_PD[3])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[2].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[2]),
                .OE     (bidir_CORE2PAD_OE[2]),
                .Y      (bidir_PAD2CORE[2]),
                .PAD    (\bidir_PAD[2] ),
                
                .CS     (bidir_CORE2PAD_CS[2]),
                .SL     (bidir_CORE2PAD_SL[2]),
                .IE     (bidir_CORE2PAD_IE[2]),

                .PU     (bidir_CORE2PAD_PU[2]),
                .PD     (bidir_CORE2PAD_PD[2])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[1].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[1]),
                .OE     (bidir_CORE2PAD_OE[1]),
                .Y      (bidir_PAD2CORE[1]),
                .PAD    (\bidir_PAD[1] ),
                
                .CS     (bidir_CORE2PAD_CS[1]),
                .SL     (bidir_CORE2PAD_SL[1]),
                .IE     (bidir_CORE2PAD_IE[1]),

                .PU     (bidir_CORE2PAD_PU[1]),
                .PD     (bidir_CORE2PAD_PD[1])
            );
    

            gf180mcu_fd_io__bi_24t \bidir[0].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[0]),
                .OE     (bidir_CORE2PAD_OE[0]),
                .Y      (bidir_PAD2CORE[0]),
                .PAD    (\bidir_PAD[0] ),
                
                .CS     (bidir_CORE2PAD_CS[0]),
                .SL     (bidir_CORE2PAD_SL[0]),
                .IE     (bidir_CORE2PAD_IE[0]),

                .PU     (bidir_CORE2PAD_PU[0]),
                .PD     (bidir_CORE2PAD_PD[0])
            );
    


    generate
    for (genvar i=0; i<NUM_ANALOG_PADS; i++) begin : analog
        (* keep *)
        gf180mcu_fd_io__asig_5p0 pad (
            `ifdef USE_POWER_PINS
            .DVDD   (VDD),
            .DVSS   (VSS),
            .VDD    (VDD),
            .VSS    (VSS),
            `endif
            .ASIG5V (analog_PAD[i])
        );
    end
    endgenerate

    // Core design

    chip_core #(
        .NUM_INPUT_PADS  (NUM_INPUT_PADS),
        .NUM_BIDIR_PADS  (NUM_BIDIR_PADS),
        .NUM_ANALOG_PADS (NUM_ANALOG_PADS)
    ) i_chip_core (
        `ifdef USE_POWER_PINS
        .VDD        (VDD),
        .VSS        (VSS),
        `endif
    
        .clk        (clk_PAD2CORE),
        .rst_n      (rst_n_PAD2CORE),
    
        .input_in   (input_PAD2CORE),
        .input_pu   (input_CORE2PAD_PU),
        .input_pd   (input_CORE2PAD_PD),

        .bidir_in   (bidir_PAD2CORE),
        .bidir_out  (bidir_CORE2PAD),
        .bidir_oe   (bidir_CORE2PAD_OE),
        .bidir_cs   (bidir_CORE2PAD_CS),
        .bidir_sl   (bidir_CORE2PAD_SL),
        .bidir_ie   (bidir_CORE2PAD_IE),
        .bidir_pu   (bidir_CORE2PAD_PU),
        .bidir_pd   (bidir_CORE2PAD_PD),
        
        .analog     (analog_PAD)
    );
    
    // Chip ID - do not remove, necessary for tapeout
    (* keep *)
    gf180mcu_ws_ip__id chip_id ();
    
    // wafer.space logo - can be removed
    (* keep *)
    gf180mcu_ws_ip__logo wafer_space_logo ();

endmodule

`default_nettype wire
