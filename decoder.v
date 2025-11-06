module decoder (
    output wire [3:0] control,
    input r, l, c
);
    //alu_op[0]
    wire rn, and_rn_l, and_r_xor_lc, xor_lc;
    
    not (rn, r);
    and(and_rn_l, rn, l);

    xor(xor_lc, l, c);
    and(and_r_xor_lc, r, xor_lc);

    or(control[0], and_r_xor_lc, and_rn_l);

    //alu_op[1]
    wire and_r_l, ln, cn, and_ln_cn;
    
    and(and_r_l, r, l);
    not(ln, l);
    not(cn, c);
    and(and_ln_cn, ln, cn);
    or(control[1], and_r_l, and_ln_cn);

    //alu_op[2]
    wire xor_r_l, or_and_xor, and_or_notc;
    xor(xor_r_l, r, l);
    or(or_and_xor, and_r_l, xor_r_l);
    and(control[2], or_and_xor, cn);

    //alu_op[3]
    wire and_rn_c, xnor0, or_and_xnor;
    and(and_rn_c, rn, c);
    xnor(xnor0, r, c);
    or(or_and_xnor, and_rn_c, xnor0);
    and(control[3], or_and_xnor, l);

endmodule