// At the broken window the pulse opens up to 80 bpm. All music is
// additive, including the hammer, the slightly stretched strings, the
// breath of the low ensemble and the long diffuse tail in the nave.
.zerofill __DATA,__bss,_music,TOTAL*8,7
.zerofill __DATA,__bss,_lines,8*4096*4,7
.zerofill __DATA,__bss,_air,8*4,5

// Onset in milliseconds, MIDI pitch, length, velocity, stereo position.
.macro key at,n,len,velocity,pan=0,kind=0
    .long (\at*48),\n,(\len*48),\kind
    .float \velocity,\pan
.endm
.macro choir at,n,len,velocity,pan=0
    key \at,\n,\len,\velocity,\pan,1
.endm
.macro cello at,n,len,velocity,pan=0
    key \at,\n,\len,\velocity,\pan,2
.endm
.macro glass at,n,len,velocity,pan=0
    key \at,\n,\len,\velocity,\pan,3
.endm

.p2align 4
nocturne:
    scope
    pairin x22,xzr
    addr x22,_music
    addr x24,notes
LplayChord:
    ldr w9,[x24,#4]
    cbz w9,Lsustain
    bl resonate
    add x24,x24,#24
    b LplayChord
Lsustain:
    bl room
    pairout x22,xzr
    addr x9,_music
    count w10
    mov w11,#0
    num s7,1.04
    num s6,0.00008333
    fmov s5,1.0
LplayScore:
    ldr d1,[x9,x11,lsl #3]
    ldr d2,[x22,x11,lsl #3]
    sub w12,w10,w11
    scvtf s3,w12
    fmul s3,s3,s6
    fmin s3,s3,s5
    fmla v2.2s,v1.2s,v7.s[0]
    fmul v2.2s,v2.2s,v3.s[0]
    str d2,[x22,x11,lsl #3]
    add w11,w11,#1
    cmp w11,w10
    b.lt LplayScore
    endscope

// Each partial has independent damping, tuning and unison. Sine-table
// phases are integrated in Q0.32 so the release carries no pitch drift.
resonate:
    scope
    ldp w0,w1,[x24]
    ldp w2,w3,[x24,#8]
    ldp s8,s9,[x24,#16]
    ldr w4,[x21,x1,lsl #2]
    ucvtf s10,w4
    add x25,x22,x0,lsl #3
    count w26
    sub w26,w26,w0
    cmp w26,w2
    csel w26,w26,w2,lo
    addr x6,instruments
    add x6,x6,x3,lsl #4
    ldp w7,w8,[x6]
    ldp s11,s12,[x6,#8]
    addr x27,felt
    add x27,x27,x7
    fmov s13,1.0
    fsub s4,s13,s9
    fadd s5,s13,s9
    fmul s14,s4,s8
    fmul s15,s5,s8
Lpartials:
    ldp s0,s1,[x27]
    ldp s2,s3,[x27,#8]
    add x27,x27,#16
    fmul s0,s0,s10
    fmadd s4,s0,s3,s0
    fmsub s5,s0,s3,s0
    fcvtzu w4,s4
    fcvtzu w5,s5
    mov w9,#0
    mov w10,#0
    mov x11,x25
    mov w12,w26
    fmov s6,wzr
    fmov s7,s1
    fmov s16,0.25
    fmov s17,0.75
    fmov s18,s13
    fmov s19,3.0
Lstring:
    lsr w13,w9,#18
    lsr w14,w10,#18
    ldr s20,[x19,x13,lsl #2]
    ldr s21,[x19,x14,lsl #2]
    add w9,w9,w4
    add w10,w10,w5
    fmul s22,s20,s17
    fmul s23,s21,s17
    fmadd s22,s21,s16,s22
    fmadd s23,s20,s16,s23
    fadd s6,s6,s11
    fmin s6,s6,s13
    scvtf s24,w12
    fmul s24,s24,s12
    fmin s24,s24,s6
    fsub s25,s19,s24
    fsub s25,s25,s24
    fmul s24,s24,s24
    fmul s24,s24,s25
    fmul s24,s24,s7
    fmul s22,s22,s24
    fmul s23,s23,s24
    ldp s26,s27,[x11]
    fmadd s26,s22,s14,s26
    fmadd s27,s23,s15,s27
    stp s26,s27,[x11],#8
    fmul s7,s7,s2
    subs w12,w12,#1
    b.gt Lstring
    subs w8,w8,#1
    b.gt Lpartials
    endscope

// Table offsets, partial counts, attack and release slope.
.p2align 4
instruments:
    .long 0,10
    .float 0.00274,0.000042
    .long breath-felt,9
    .float 0.0000357,0.0000271
    .long bowed-felt,8
    .float 0.000164,0.000052
    .long celesta-felt,6
    .float 0.00142,0.000033
felt:
    .float 1.000, 1.00, 0.999981,0.00056
    .float 1.00072,0.29,0.999978,0.00143
    .float 2.00071,0.51,0.999972,0.00067
    .float 3.00245,0.204,0.999958,0.00063
    .float 4.00579,0.143,0.999935,0.00081
    .float 5.01322,0.071,0.999901,0.00093
    .float 6.0215,0.038,0.99988,0.00058
    .float 7.0339,0.061,0.999743,0.00085
    .float 8.0491,0.043,0.999712,0.00127
    .float 11.119,0.028,0.99932,0.00109
breath:
    .float 1.0,0.87,0.999999,0.00113
    .float 1.001,0.52,0.999998,0.00381
    .float 0.997,0.37,0.999999,0.00521
    .float 2.0,0.48,0.999998,0.0031
    .float 3.0,0.32,0.999997,0.00272
    .float 4.0,0.187,0.999996,0.00136
    .float 5.0,0.082,0.999995,0.00271
    .float 6.0,0.03,0.999993,0.00328
    .float 8.0,0.026,0.999996,0.0026
bowed:
    .float 1.0,1.0,0.999993,0.00035
    .float 2.0,0.536,0.999989,0.00177
    .float 3.0,0.284,0.999988,0.00183
    .float 4.0,0.152,0.999988,0.0009
    .float 5.0,0.106,0.999986,0.00178
    .float 6.0,0.087,0.999976,0.00087
    .float 7.0,0.059,0.999989,0.00139
    .float 9.0,0.037,0.999988,0.00144
celesta:
    .float 1.0,1.0,0.999976,0.00087
    .float 1.9986,0.335,0.999964,0.00134
    .float 2.753,0.18,0.999952,0.00173
    .float 4.076,0.116,0.999941,0.00094
    .float 5.448,0.08,0.999838,0.00052
    .float 8.14,0.038,0.999723,0.00081

// Orthogonal mixing in an eight-line room. The low pass in the feedback
// path allows an upper note to fade before the space under it disappears.
.macro lineRead lane,slot,delay
    sub w9,w1,#\delay
    and w9,w9,#4095
    add x9,x2,x9,lsl #2
    ld1 {\lane}[\slot],[x9]
    add x2,x2,#4,lsl #12
.endm
.macro lineWrite lane,slot
    add x9,x2,x3,lsl #2
    st1 {\lane}[\slot],[x9]
    add x2,x2,#4,lsl #12
.endm
room:
    scope
    count w0
    mov w1,#0
    addr x4,_lines
    movi v2.4s,#0
    movi v3.4s,#0
    fmov s4,0.5
    num s5,0.826
    fmov s6,0.25
    num s7,0.158
    num s8,0.355
    ldr q9,sendA
    ldr q10,sendB
    ldr q11,pickA
    ldr q12,pickB
    ldr q13,pickC
    ldr q14,pickD
Lhall:
    mov x2,x4
    lineRead v0.s,0,1531
    lineRead v0.s,1,1871
    lineRead v0.s,2,2129
    lineRead v0.s,3,2401
    lineRead v1.s,0,2663
    lineRead v1.s,1,3089
    lineRead v1.s,2,3461
    lineRead v1.s,3,3943
    fsub v0.4s,v0.4s,v2.4s
    fsub v1.4s,v1.4s,v3.4s
    fmla v2.4s,v0.4s,v4.s[0]
    fmla v3.4s,v1.4s,v4.s[0]
    fadd v16.4s,v2.4s,v3.4s
    faddp v16.4s,v16.4s,v16.4s
    faddp v16.4s,v16.4s,v16.4s
    fmul v16.4s,v16.4s,v6.s[0]
    fsub v17.4s,v2.4s,v16.4s
    fsub v18.4s,v3.4s,v16.4s
    ldr d19,[x22,x1,lsl #3]
    fmul v17.4s,v17.4s,v5.s[0]
    fmul v18.4s,v18.4s,v5.s[0]
    fmul v20.2s,v19.2s,v7.s[0]
    fmla v17.4s,v9.4s,v20.s[0]
    fmla v18.4s,v10.4s,v20.s[1]
    mov x2,x4
    and w3,w1,#4095
    lineWrite v17.s,0
    lineWrite v17.s,1
    lineWrite v17.s,2
    lineWrite v17.s,3
    lineWrite v18.s,0
    lineWrite v18.s,1
    lineWrite v18.s,2
    lineWrite v18.s,3
    fmul v17.4s,v2.4s,v11.4s
    fmla v17.4s,v3.4s,v12.4s
    fmul v18.4s,v2.4s,v13.4s
    fmla v18.4s,v3.4s,v14.4s
    faddp v17.4s,v17.4s,v18.4s
    faddp v17.4s,v17.4s,v17.4s
    fmla v19.2s,v17.2s,v8.s[0]
    str d19,[x22,x1,lsl #3]
    add w1,w1,#1
    cmp w1,w0
    b.lt Lhall
    endscope
.p2align 4
sendA: .float 1,-1,1,1
sendB: .float -1,1,-1,-1
pickA: .float 1,1,-1,1
pickB: .float 1,-1,1,-1
pickC: .float -1,1,1,1
pickD: .float -1,1,1,-1

// A six-note phrase, its reply one octave above the arch, then the
// inverted phrase over the sea. Avoid a hard quantized leading edge.
notes:
    choir 1116,57,1953,0.046,-0.31
    choir 1289,52,1916,0.037,0.32
    key 1448,64,1264,0.074,0.24
    glass 1481,76,1289,0.036,-0.22
    key 1844,65,1367,0.089,-0.13
    key 2208,69,1136,0.102,0.19
    glass 2409,73,1255,0.036,0.28
    cello 2571,38,3274,0.149,-0.01
    key 2588,50,2790,0.132,-0.23
    key 2636,57,2851,0.085,0.17
    key 2687,65,2159,0.075,0.12
    key 2745,69,1991,0.111,-0.11
    glass 2771,81,2266,0.037,0.31
    choir 2585,57,4159,0.063,0.32
    choir 2715,53,2776,0.066,-0.48
    choir 2835,64,3456,0.049,0.11
    key 3324,64,1635,0.091,0.18
    key 3711,65,2051,0.133,-0.09
    cello 4095,33,1608,0.112,0.03
    key 4126,62,2722,0.146,0.07
    key 4498,57,2016,0.072,-0.38
    glass 4822,74,1587,0.046,0.28
    key 5240,65,1427,0.086,-0.14

    cello 5587,34,3034,0.212,0
    key 5586,46,2291,0.117,-0.13
    key 5617,53,2684,0.108,-0.17
    key 5665,60,1824,0.089,0.25
    key 5708,69,2019,0.138,0.11
    choir 5327,53,3468,0.065,-0.31
    choir 5472,62,3719,0.059,0.23
    choir 5528,69,2930,0.049,0.48
    key 6329,72,1870,0.134,0.12
    glass 6366,84,1800,0.046,-0.24
    key 6712,74,2325,0.128,-0.1
    cello 7116,41,1698,0.13,-0.11
    key 7128,53,1731,0.101,-0.28
    key 7166,57,1612,0.057,0.21
    key 7458,69,1279,0.1,0.14
    key 7849,65,1928,0.09,-0.12
    glass 8238,77,1641,0.035,0.34
    // The raven leaves the spire. The solo line opens into a longer,
    // higher phrase while the pedal moves to the third of the chord.
    cello 8587,33,1662,0.184,0
    key 8595,45,1940,0.117,-0.23
    key 8617,53,2238,0.111,-0.11
    key 8648,60,2054,0.089,0.18
    key 8684,64,1820,0.081,0.14
    key 8736,72,2134,0.112,-0.08
    choir 8227,53,3610,0.069,-0.32
    choir 8285,60,3148,0.073,0.28
    choir 8395,69,2199,0.054,0.32
    key 9359,69,1518,0.118,0.082
    key 9742,67,1569,0.083,0.19
    cello 10093,36,1857,0.192,0
    key 10105,48,1780,0.119,-0.25
    key 10142,55,2166,0.09,0.11
    key 10166,62,1623,0.116,0.07
    glass 10205,79,1926,0.042,0.21
    choir 9841,55,2584,0.057,-0.26
    choir 9953,64,2118,0.046,0.33
    key 10853,64,1558,0.105,0.27
    key 11240,67,1605,0.127,-0.08
    cello 11587,31,1908,0.212,-0.03
    key 11594,50,2072,0.107,-0.28
    key 11625,58,2039,0.119,0.12
    key 11659,69,2163,0.115,0.09
    choir 11294,58,1975,0.081,-0.24
    choir 11376,62,2063,0.065,0.37
    choir 11459,65,1912,0.061,-0.17
    glass 11993,81,1737,0.033,0.25
    key 12358,74,1284,0.118,0.12
    key 12717,70,1462,0.093,-0.22
    cello 13092,33,1698,0.196,0.02
    key 13100,45,1583,0.111,-0.09
    key 13118,52,1279,0.073,0.27
    key 13155,61,1630,0.082,-0.18
    key 13191,67,1911,0.108,-0.11
    choir 12823,57,1958,0.064,0.24
    choir 12931,61,1699,0.052,-0.28
    key 13854,64,1525,0.091,0.24
    glass 14221,73,1372,0.037,-0.31

    // At the limb the opening figure returns an octave above the choir.
    cello 14585,38,3227,0.197,-0.01
    key 14593,50,2994,0.139,-0.17
    key 14619,57,2558,0.108,-0.25
    key 14668,65,1916,0.091,0.24
    key 14709,69,2537,0.122,0.11
    glass 14754,81,1735,0.041,-0.28
    choir 14209,53,3354,0.078,-0.36
    choir 14344,57,3414,0.068,0.27
    choir 14375,64,2731,0.05,0.31
    key 15335,76,1572,0.107,0.16
    key 15712,77,2212,0.114,-0.16
    cello 16104,33,1633,0.146,0.06
    key 16096,74,2267,0.127,0.12
    key 16480,69,1819,0.081,-0.34
    glass 16848,86,1993,0.031,0.31
    key 17206,65,1568,0.077,0.13
    // At sunrise the voices broaden into a major seventh and a rising sixth.
    cello 17588,34,1774,0.214,0
    key 17595,46,2068,0.131,-0.18
    key 17624,53,2387,0.121,-0.21
    key 17662,60,1824,0.085,0.19
    key 17705,69,2190,0.142,0.17
    choir 17139,53,3373,0.079,-0.31
    choir 17265,62,3815,0.066,0.17
    choir 17404,69,3120,0.057,0.46
    key 18326,72,1776,0.134,0.09
    glass 18364,84,1715,0.034,-0.27
    key 18703,74,2241,0.113,-0.13
    cello 19099,41,1668,0.159,-0.08
    key 19106,53,1698,0.114,-0.27
    key 19140,57,1594,0.074,0.24
    key 19183,77,1472,0.102,0.05
    glass 19214,89,1586,0.031,-0.23
    key 19470,76,1535,0.104,-0.14
    key 19849,72,1464,0.101,0.13
    key 20219,69,1279,0.075,0.14
    // A broad final ninth. Let the last note release before the end.
    cello 20580,38,3061,0.211,0
    key 20595,50,2755,0.149,-0.18
    key 20638,57,2965,0.115,0.13
    key 20675,65,2577,0.108,-0.13
    key 20722,69,2447,0.106,0.22
    key 20755,74,2531,0.132,-0.04
    choir 20206,53,3021,0.078,-0.27
    choir 20308,57,3288,0.072,0.31
    choir 20429,64,2876,0.052,0.15
    choir 20591,69,2578,0.035,-0.37
    glass 20960,81,2512,0.048,0.31
    key 21342,69,2057,0.071,-0.31
    key 21722,64,1805,0.071,0.29
    key 22103,62,2107,0.098,0
    glass 22159,86,1978,0.041,-0.21
    .long 0,0
