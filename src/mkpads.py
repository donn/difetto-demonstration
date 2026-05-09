for i in reversed(range(46)):
    str = f"""
            gf180mcu_fd_io__bi_24t \\bidir[{i}].pad (
                `ifdef USE_POWER_PINS
                .DVDD   (VDD),
                .DVSS   (VSS),
                .VDD    (VDD),
                .VSS    (VSS),
                `endif
            
                .A      (bidir_CORE2PAD[{i}]),
                .OE     (bidir_CORE2PAD_OE[{i}]),
                .Y      (bidir_PAD2CORE[{i}]),
                .PAD    (\\bidir_PAD[{i}] ),
                
                .CS     (bidir_CORE2PAD_CS[{i}]),
                .SL     (bidir_CORE2PAD_SL[{i}]),
                .IE     (bidir_CORE2PAD_IE[{i}]),

                .PU     (bidir_CORE2PAD_PU[{i}]),
                .PD     (bidir_CORE2PAD_PD[{i}])
            );
    """
    print(str)
