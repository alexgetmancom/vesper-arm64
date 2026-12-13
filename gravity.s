// The downstroke at a threshold carries two pitches. The fast sweep
// supplies the attack and the sub glides to the chord root. Keep the low
// band mono, and briefly duck the rest of the mix to open up the transient.
.macro gateHit ms,key,force,body,tail
    .long (\ms*48),(\tail*48)
    .float \key,\force,\body
.endm
impulses:
    gateHit 1468,49,0.429,0.127,278
    gateHit 1839,43.65,0.577,0.194,334
    gateHit 2210,55,0.362,0.083,273
    gateHit 2595,36.71,0.864,0.187,562
    gateHit 4095,36.71,0.421,0.065,546
    gateHit 5595,58.27,0.498,0.082,501
    gateHit 6720,58.27,0.196,0.027,231
    gateHit 7095,43.65,0.439,0.065,562
    gateHit 8595,55.0,0.466,0.093,512
    gateHit 9720,55.0,0.187,0.031,276
    gateHit 10095,65.41,0.435,0.052,578
    gateHit 11595,49.0,0.488,0.093,511
    gateHit 13095,55.0,0.413,0.078,466
    gateHit 14595,36.71,0.532,0.09,527
    gateHit 16095,36.71,0.439,0.064,432
    gateHit 17595,58.27,0.517,0.091,573
    gateHit 19095,43.65,0.426,0.072,433
    gateHit 20595,36.71,0.546,0.074,732
    gateHit 22470,36.71,0.253,0.029,645
    .long 0,0
undertones:
    scope
    addr x24,impulses
Limpulse:
    ldp w0,w1,[x24],#8
    cbz w1,LendImpulses
    ldp s8,s9,[x24],#8
    ldr s10,[x24],#4
    mov w6,w0
    add x0,x22,x0,lsl #3
    mov w2,#0
    fmov s11,wzr
    fmov s12,1
    fmov s13,1
    num s14,0.99787
    num s15,0.999869
    num s16,89478.48533
    num s17,162
    num s18,0.00684
    num s19,0.000249
    num s20,0.446
    imm w5,128000
    cmp w6,w5
    b.lo LhardEdge
    num s17,59
    num s18,0.00189
    num s15,0.999904
LhardEdge:
    num s21,0.99962
    fmov s22,1
    fmov s23,1
    fmov s24,0.5
LimpulseSample:
    lsr w3,w2,#18
    ldr s0,[x19,x3,lsl #2]
    ldr s1,[x20,x3,lsl #2]
    fadd s11,s11,s18
    fmin s11,s11,s23
    scvtf s2,w1
    fmul s2,s2,s19
    fmin s2,s2,s11
    fmul s3,s13,s2
    fmul s4,s9,s3
    fmul s0,s0,s4
    fmul s4,s10,s22
    fmul s4,s4,s2
    fmadd s0,s1,s4,s0
    fmul s3,s3,s20
    fmsub s3,s3,s9,s23
    ldp s5,s6,[x0]
    fmadd s5,s3,s5,s0
    fmadd s6,s3,s6,s0
    stp s5,s6,[x0],#8
    fmadd s0,s12,s17,s8
    fmov s1,7
    fmadd s0,s13,s1,s0
    fmul s0,s0,s16
    fcvtzu w3,s0
    add w2,w2,w3
    fmul s12,s12,s14
    fmul s13,s13,s15
    fmul s22,s22,s21
    subs w1,w1,#1
    b.gt LimpulseSample
    b Limpulse
LendImpulses:
    endscope
