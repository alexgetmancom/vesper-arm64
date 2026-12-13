// "Отзвук" — the spaces between the gestures are as important as the hits.
// All pitches, transients, sweeps and the stereo tail originate here.
.zerofill __DATA,__bss,_sine,16384*4,7
.zerofill __DATA,__bss,_bright,16384*4,7
.zerofill __DATA,__bss,_pitch,128*4,6
.zerofill __DATA,__bss,_echo,TOTAL*8,7
.macro count reg
    imm \reg,TOTAL
.endm
.p2align 4
compose:
    enter
    pairin x19,x20
    pairin x21,x22
    pairin x23,x24
    pairin x25,x26
    pairin x27,x28
    pairin d8,d9
    addr x19,_sine
    addr x20,_bright
    addr x21,_pitch
    addr x22,_song
    mov w23,#0
    num s8,0.00038349519697141
Lsine:
    ucvtf s0,w23
    fmul s0,s0,s8
    bl _sinf
    str s0,[x19,x23,lsl #2]
    add w23,w23,#1
    cmp w23,#16384
    b.lt Lsine
    // Sum a short Fourier series once. The top partial stays below Nyquist
    // even on the highest glass notes. A separate envelope opens this filter.
    mov w23,#0
Lrich:
    mov w9,#2
    add w10,w23,w23
    fmov s0,wzr
Lpartial:
    and w11,w10,#16383
    ldr s1,[x19,x11,lsl #2]
    scvtf s2,w9
    fdiv s1,s1,s2
    fadd s0,s0,s1
    add w10,w10,w23
    add w9,w9,#1
    cmp w9,#13
    b.lt Lpartial
    str s0,[x20,x23,lsl #2]
    add w23,w23,#1
    cmp w23,#16384
    b.lt Lrich
    mov w23,#0
    num s8,39370533.54666667
    fmov s9,12.0
Lpitch:
    sub w9,w23,#69
    scvtf s0,w9
    fdiv s0,s0,s9
    bl _exp2f
    fmul s0,s0,s8
    fcvtzu w9,s0
    str w9,[x21,x23,lsl #2]
    add w23,w23,#1
    cmp w23,#128
    b.lt Lpitch
    mov w28,#43513
    addr x25,gestures
Lphrasing:
    ldr w9,[x25,#4]
    cbz w9,LendPhrases
    bl gesture
    add x25,x25,#64
    b Lphrasing
LendPhrases:
    bl ambience
    addr x25,drums
LsubTrack:
    ldr w9,[x25,#4]
    cbz w9,LendSub
    bl gesture
    add x25,x25,#64
    b LsubTrack
LendSub:
    bl nocturne
    bl undertones
    bl master
    pairout d8,d9
    pairout x27,x28
    pairout x25,x26
    pairout x23,x24
    pairout x21,x22
    pairout x19,x20
    leave

// Parameters are in milliseconds. Pitch follows a quadratic arc, and the
// two resonators move independently of the fundamental.
.macro fx start,len,attack,decay,f0,fm,f1,mid,sub,air,buzz,lo,hi,q,pan,drift
    .long ((\start)*48),(\len*48),(\attack*48),(\decay*48)
    .float \f0,\fm,\f1,\mid,\sub,\air,\buzz,\lo
    .float \hi,\q,\pan,\drift
.endm
.macro thud start,main=0.76
    fx \start,418,2,386,102,76,71,0.193,\main,0.067,0.33,0.149,0.023,0.86,0,0.001
    fx \start,89,1,86,213,51,48,0.551,0.44,0.157,0.2,0.38,0.07,0.71,0,0.002
    fx \start,26,1,24,396,212,96,0.138,0,0.665,0.34,0.95,0.35,0.79,0,0.003
.endm
.macro swish start,tint
    fx \start,369,280,89,40,89,149,0.011,0.082,0.213,0.31,0.083,0.72,0.63,\tint,0.024
.endm
.macro shatter start
    fx \start,580,1,558,1478,1109,870,0.043,0,0.238,0.3,1.14,0.08,0.43,0.34,0.038
    fx \start+13,420,1,408,2211,2133,1995,0.078,0,0.114,0.21,0.92,0.15,0.61,-0.6,0.011
    fx \start+40,330,3,308,1482,1167,925,0.041,0,0.17,0.21,1.07,0.32,0.67,0.52,0.014
.endm
.p2align 4
gestures:
    // The opening pitch fall and the delayed, round low hit.
    fx 0,574,63,375,213,211,89,0.211,0.149,0.128,0.735,0.64,0.042,0.39,-0.08,0.019
    fx 0,529,80,265,441,187,94,0.078,0,0.166,0.39,1.11,0.069,0.38,0.26,0.028
    fx 0,779,180,395,118,92,69,0.057,0.147,0.043,0.44,0.21,0.028,0.61,0,0.011
    fx 796,272,155,117,43,105,73,0.048,0.12,0.267,0.77,0.013,0.4,0.58,0.12,0.019
    fx 944,1011,11,913,98,63,50,0.092,0.175,0.168,0.59,0.44,0.031,0.66,-0.08,0.011
    fx 953,476,21,405,95,96,65,0.041,0,0.337,0.87,0.31,0.041,0.6,0.08,0.03
    // The wake whispers in from the left. Two glass notes anticipate
    // the minor third that returns when the rhythm section enters.
    fx 1121,1030,286,712,226,152,144,0.016,0,0.154,0.55,0.077,0.22,0.81,-0.43,0.023
    fx 1348,720,8,689,442,440,440,0.048,0,0.011,0.38,0.48,0.058,0.61,0.4,0.006
    fx 1751,649,7,621,353,349,349,0.063,0.029,0.025,0.31,0.51,0.091,0.75,-0.32,0.002
    // Let the first note decay over the water. Three fine high ticks
    // anticipate the mechanical break travelling across the glass.
    fx 1226,383,193,174,88,182,154,0.065,0.103,0.206,0.83,0.064,0.396,0.44,0.42,0.021
    fx 1445,396,21,342,153,148,146,0.09,0.119,0.041,0.43,0.27,0.072,0.5,-0.23,0.011
    fx 1480,492,268,211,91,173,225,0.113,0.132,0.16,0.76,0.081,0.411,0.49,-0.35,0.018
    fx 1839,288,9,257,93,76,68,0.146,0.163,0.15,0.68,0.4,0.042,0.46,0.19,0.016
    fx 2167,348,34,297,224,220,220,0.093,0.078,0.039,0.39,0.23,0.042,0.63,0.17,0.004
    fx 1924,628,554,69,105,138,178,0.138,0.08,0.161,0.61,0.09,0.34,0.55,-0.29,0.009
    fx 2389,193,2,172,2678,2491,2277,0.013,0,0.142,0.31,1.04,0.32,0.74,0.57,0.021
    fx 2448,169,1,152,1469,1364,1249,0.021,0,0.106,0.22,0.86,0.28,0.72,-0.36,0.013
    fx 2512,189,1,172,2374,2091,1789,0.017,0,0.173,0.33,1.07,0.34,0.69,0.23,0.011
    swish 2254,0.21
    shatter 2595
    fx 2616,669,14,622,3166,3011,2989,0.024,0,0.141,0.233,0.87,0.116,0.721,-0.49,0.019
    fx 2738,551,3,510,2457,2346,2316,0.018,0,0.094,0.15,0.992,0.13,0.58,0.57,0.021
    fx 2832,335,1,321,1533,1479,1437,0.022,0,0.082,0.212,0.85,0.148,0.493,-0.29,0.02
    fx 2571,1134,16,957,149,146.83,146.83,0.087,0.101,0.037,0.52,0.44,0.041,0.63,-0.15,0.011
    fx 2608,917,83,813,443,440,440,0.048,0.019,0.039,0.34,0.36,0.081,0.68,0.25,0.005
    // Air in the shaft, a pair of flaps on the approach and a soft
    // wake through the cornea. Leave the low middle clear for the cello.
    fx 4237,1703,1138,542,73,139,220,0.012,0.038,0.091,0.33,0.03,0.219,0.91,-0.24,0.013
    fx 5683,1827,1241,568,110,147,220,0.016,0.018,0.097,0.31,0.045,0.318,0.9,0.32,0.009
    fx 6827,1463,234,1195,441,440,440,0.026,0,0.085,0.17,0.33,0.018,0.96,0.1,0.008
    fx 7672,415,156,246,142,91,55,0.011,0.022,0.179,0.36,0.139,0.024,0.84,-0.41,0.029
    fx 8292,406,135,238,156,86,45,0.011,0.038,0.168,0.32,0.179,0.021,0.83,0.39,0.053
    fx 9296,1055,678,347,109,227,329,0.018,0.041,0.119,0.36,0.046,0.366,0.921,0.11,0.014
    fx 10045,959,26,878,183,137,104,0.009,0.052,0.134,0.31,0.188,0.019,0.944,-0.22,0.063
    fx 10604,686,169,438,153,132,81,0.009,0.015,0.125,0.26,0.203,0.022,0.831,0.62,0.058
    fx 11006,829,233,524,172,137,113,0.012,0.019,0.117,0.13,0.213,0.046,0.864,-0.56,0.051
    fx 12427,1214,521,615,84,149,106,0.012,0.017,0.096,0.131,0.041,0.196,0.802,0.34,0.027
    fx 13471,1707,1037,638,110,165,294,0.013,0.028,0.099,0.25,0.041,0.283,0.962,-0.32,0.015
    fx 15051,2998,2090,889,220,293,349,0.015,0.017,0.104,0.25,0.018,0.341,0.896,0.15,0.004
    fx 17112,1378,411,941,207,168,113,0.012,0.049,0.143,0.24,0.194,0.022,0.954,0.11,0.031
    fx 18212,910,459,413,136,149,132,0.013,0.019,0.142,0.29,0.196,0.023,0.929,0.52,0.027
    fx 18573,791,343,419,143,161,121,0.011,0.013,0.134,0.33,0.17,0.037,0.98,-0.49,0.053
    fx 19398,1521,1024,483,220,330,440,0.013,0.017,0.133,0.17,0.023,0.416,0.855,-0.14,0.006
    fx 20597,1751,24,1651,886,882,880,0.023,0,0.084,0.245,0.447,0.041,0.893,0.29,0.004
    fx 20621,1984,33,1910,442,440,440,0.032,0,0.037,0.164,0.38,0.038,0.849,-0.23,0.006
    .long 0,0
drums:
    thud 940,0.738
    // A soft final rush matches the departing flock. This bus
    // bypasses the circular echo, keeping the opening attack untouched.
    fx 21860,1370,636,685,147,220,117,0.013,0.024,0.121,0.163,0.034,0.265,0.889,-0.32,0.047
    fx 22337,887,216,622,196,147,73,0.014,0.047,0.151,0.22,0.128,0.047,0.899,0.48,0.016
    fx 22583,948,172,751,118,147,94,0.011,0.017,0.142,0.21,0.119,0.021,0.899,-0.59,0.037
    fx 23062,915,367,518,123,176,112,0.009,0.014,0.098,0.22,0.068,0.287,0.938,0.37,0.029
    fx 1782,177,1,153,283,162,94,0.065,0.022,0.448,0.6,0.714,0.071,0.68,0.22,0.027
    .long 0,0
.p2align 4
gesture:
    scope
    ldp w0,w1,[x25]
    ldp w2,w3,[x25,#8]
    ldp s7,s8,[x25,#16]
    ldp s9,s10,[x25,#24]
    ldp s11,s12,[x25,#32]
    ldp s13,s14,[x25,#40]
    ldp s15,s21,[x25,#48]
    ldp s22,s23,[x25,#56]
    fmov s0,1.0
    fmov s1,wzr
    scvtf s2,w1
    fdiv s2,s0,s2
    fmov s3,wzr
    scvtf s4,w2
    fdiv s4,s0,s4
    scvtf s5,w3
    fdiv s5,s0,s5
    fmov s6,wzr
    movi v16.2s,#0
    movi v17.2s,#0
    movi v18.2s,#0
    num s20,89478.4853
    fsub s19,s0,s22
    fadd s22,s0,s22
    ins v19.s[1],v22.s[0]
    fadd s23,s0,s23
    count w2
    mov w5,#0
    mov w6,#0
    mov w7,#0
Lgesture:
    // The bend is quadratic, but the air filter sweeps linearly.
    fsub s24,s8,s7
    fsub s25,s9,s8
    fmadd s24,s24,s3,s7
    fmadd s25,s25,s3,s8
    fsub s25,s25,s24
    fmadd s24,s25,s3,s24
    fmul s24,s24,s20
    fmul s25,s24,s23
    fcvtzu w8,s24
    fcvtzu w9,s25
    lsr w10,w5,#18
    lsr w11,w6,#18
    lsr w12,w7,#18
    add w5,w5,w8
    add w6,w6,w9
    add w7,w7,w8,lsr #1
    ldr s24,[x19,x10,lsl #2]
    ldr s25,[x19,x11,lsl #2]
    ldr s26,[x20,x10,lsl #2]
    ldr s27,[x20,x11,lsl #2]
    ins v24.s[1],v25.s[0]
    ins v26.s[1],v27.s[0]
    fmla v24.2s,v26.2s,v13.s[0]
    fmul v24.2s,v24.2s,v10.s[0]
    eor w28,w28,w28,lsl #13
    eor w28,w28,w28,lsr #17
    eor w28,w28,w28,lsl #5
    scvtf s26,w28,#31
    eor w28,w28,w28,lsl #13
    eor w28,w28,w28,lsr #17
    eor w28,w28,w28,lsl #5
    scvtf s27,w28,#31
    ins v26.s[1],v27.s[0]
    fmla v24.2s,v26.2s,v12.s[0]
    fsub s25,s15,s14
    fmadd s25,s25,s3,s14
    fmla v16.2s,v17.2s,v25.s[0]
    fsub v26.2s,v24.2s,v16.2s
    fmls v26.2s,v17.2s,v21.s[0]
    fmla v17.2s,v26.2s,v25.s[0]
    fmov s25,0.4375
    fmul v26.2s,v17.2s,v25.s[0]
    fadd v26.2s,v26.2s,v16.2s
    fmul v26.2s,v26.2s,v19.2s
    ldr s24,[x19,x12,lsl #2]
    dup v24.2s,v24.s[0]
    fmla v26.2s,v24.2s,v11.s[0]
    fadd s6,s6,s4
    fmin s6,s6,s0
    ucvtf s24,w1
    fmul s24,s24,s5
    fmin s24,s24,s6
    fmul s25,s24,s24
    fmov s27,3
    fsub s27,s27,s24
    fsub s27,s27,s24
    fmul s25,s25,s27
    ldr d24,[x22,x0,lsl #3]
    fmla v24.2s,v26.2s,v25.s[0]
    str d24,[x22,x0,lsl #3]
    fadd s3,s3,s2
    add w0,w0,#1
    cmp w0,w2
    csel w0,wzr,w0,eq
    subs w1,w1,#1
    b.gt Lgesture
    endscope

// Cross-fed tape taps on a circular track. Read a dry copy, so even the tail
// that lands at the very beginning is independent of the order of summation.
ambience:
    count w0
    addr x1,_echo
    mov x2,x22
    mov w3,w0
LsaveTape:
    ldp q0,q1,[x2],#32
    stp q0,q1,[x1],#32
    subs w3,w3,#4
    b.gt LsaveTape
    addr x1,_echo
    addr x2,taps
    mov w3,#7
LtapStart:
    ldr w4,[x2],#4
    ldr s0,[x2],#4
    ldr s1,[x2],#4
    mov w5,#0
    movi v2.2s,#0
Ldelay:
    ldr d3,[x1,x5,lsl #3]
    rev64 v3.2s,v3.2s
    fsub v3.2s,v3.2s,v2.2s
    fmla v2.2s,v3.2s,v1.s[0]
    ldr d4,[x22,x4,lsl #3]
    fmla v4.2s,v2.2s,v0.s[0]
    str d4,[x22,x4,lsl #3]
    add w4,w4,#1
    cmp w4,w0
    csel w4,wzr,w4,eq
    add w5,w5,#1
    cmp w5,w0
    b.lt Ldelay
    subs w3,w3,#1
    b.gt LtapStart
    ret
taps:
    .long 2609
    .float 0.117,0.24
    .long 4101
    .float 0.103,0.17
    .long 5703
    .float 0.080,0.12
    .long 13500
    .float 0.136,0.44
    .long 27000
    .float 0.087,0.36
    .long 40500
    .float 0.066,0.26
    .long 54000
    .float 0.028,0.2
.p2align 4
master:
    count w0
    mov x1,x22
    num s0,1.32
    fmov s1,1.0
    dup v1.2s,v1.s[0]
Lmaster:
    ldr d2,[x1]
    fmul v2.2s,v2.2s,v0.s[0]
    mov v3.8b,v1.8b
    fmla v3.2s,v2.2s,v2.2s
    fsqrt v3.2s,v3.2s
    fdiv v2.2s,v2.2s,v3.2s
    str d2,[x1],#8
    subs w0,w0,#1
    b.gt Lmaster
    ret

.include "nocturne.s"
.include "gravity.s"
