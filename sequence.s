.set JOLT_X,248
.set JOLT_Y,252
.set ROLL,256
.set RUSH,260
.set GLINT,264
.set PORTAL,268
.set HEAT,272
.set FAN,276
.set WHIRL,280

prepare_scene:
    b fractureMesh

// Store wall-clock time for the score, and integrate the paths on a second
// clock. Hermite interpolation preserves velocity on both sides of a cut.
// End of the shot, scene time there, scene seconds per real second.
.p2align 4
retiming:
    .float 0.946,0.946,1.0
    .float 1.382,1.353,0.784
    .float 1.765,1.636,0.651
    .float 2.122,1.872,0.794
    .float 2.595,2.196,0.476
    .float 3.296,2.581,0.516
    .float 5.595,3.669,0.474
    .float 7.095,3.800,0.077
    .float 10.095,3.994,0.094
    .float 12.325,4.274,0.205
    .float 13.095,4.590,0.457
    .float 14.595,5.220,0.618
    .float 17.595,6.720,0.650
    .float 20.595,8.220,0.530
    .float 24.000,9.720,0.63
retime:
    addr x9,retiming
    ldp s1,s2,[x9]
    ldr s3,[x9,#8]
    fcmp s0,s1
    b.le Lretimed
Lsegment:
    add x9,x9,#12
    ldp s4,s5,[x9]
    ldr s6,[x9,#8]
    fcmp s0,s4
    b.le LsolveTime
    fmov s1,s4
    fmov s2,s5
    fmov s3,s6
    b Lsegment
LsolveTime:
    fsub s4,s4,s1
    fsub s0,s0,s1
    fdiv s0,s0,s4
    fsub s5,s5,s2
    fmul s3,s3,s4
    fmul s6,s6,s4
    fmov s7,1.0
    fsub s7,s7,s0
    fmul s1,s0,s0
    fmov s4,3
    fsub s4,s4,s0
    fsub s4,s4,s0
    fmul s4,s1,s4
    fmadd s2,s4,s5,s2
    fmul s0,s0,s7
    fmul s3,s3,s7
    fmadd s2,s0,s3,s2
    fmul s1,s1,s7
    fmsub s0,s1,s6,s2
Lretimed:
    ret

// Position, inverse width in seconds and energy of the musical accents.
// A pair of overlapping Gaussians gives both the impact and its aftershock.
.p2align 4
accents:
    .float 0.015,21,0.64
    .float 0.94,12,1.48
    .float 1.41,12,0.386
    .float 1.685,13,0.766
    .float 1.939,11,0.461
    .float 2.196,13,0.79
    .float 3.789,8.0,0.44
    .float 4.538,8.1,0.19
    .float 5.22,8.6,0.58
    .float 5.97,7.9,0.31
    .float 6.72,7.3,0.48
    .float 7.47,6.0,0.21
    .float 8.22,7.4,0.51
    .float 8.97,6.4,0.28
    .float 9.72,7.7,0.46
    .float 10.47,5.1,0.26
    .float 11.22,8.3,0.59
    .float 11.97,7.2,0.26
    .float 12.72,6.9,0.46
    .float 13.47,7.8,0.29
    .float 14.22,8.1,0.52
    .float 15.015,21,0.64
    .float -1,0,0
animate:
    scope
    ldr s0,[x20,#T]
    num s1,0.41887902
    fmul s1,s0,s1
    str s1,[x20,#PHASE]
    addr x9,accents
    fmov s8,wzr
    fmov s9,wzr
    fmov s7,1
Laccent:
    ldp s1,s2,[x9],#8
    ldr s3,[x9],#4
    fcmp s1,#0.0
    b.lt Lshutter
    fsub s1,s0,s1
    fmul s1,s1,s2
    fmadd s2,s1,s1,s7
    fdiv s2,s3,s2
    fmax s8,s8,s2
    fmov s4,1.25
    fsub s1,s1,s4
    fmov s4,0.625
    fmul s1,s1,s4
    fmadd s1,s1,s1,s7
    fdiv s1,s3,s1
    fmax s9,s1,s9
    b Laccent
Lshutter:
    str s8,[x20,#IMPACT]
    fmov s1,0.375
    fmadd s9,s8,s1,s9
    // The handheld impulse dies away as soon as the glass gives way.
    ease 0.919,1.091
    num s1,0.986
    fmov s2,1
    fmsub s1,s0,s1,s2
    fmul s9,s9,s1
    wave 173,1.7
    fmov s10,s0
    wave 102,0.1
    vary s0,4.7,0
    fmov s1,7.5
    fmadd s0,s10,s1,s0
    fmul s0,s0,s9
    str s0,[x20,#JOLT_X]
    wave 127,-0.4
    fmov s10,s0
    wave 201,0.72
    vary s0,5.45,0
    fmov s1,11.0
    fmadd s0,s10,s1,s0
    fmul s0,s0,s9
    str s0,[x20,#JOLT_Y]
    wave 83,-0.1
    vary s0,0.0145,0
    fmul s0,s0,s9
    str s0,[x20,#ROLL]
    wave 5,0.3
    str s0,[x20,#WIND]
    bl worldTime
    ease 0.757,1.057
    str s0,[x20,#PORTAL]
    ease 0.277,0.79
    str s0,[x20,#HEAT]
    fmov s1,1.875
    fmadd s0,s0,s1,s8
    str s0,[x20,#PULSE]
    testafter 1.058,Llater
    // A rapid saccade, dilation and rack focus. Eyelids stay open.
    ease 0,0.268
    fmov s9,s0
    ease 0.147,0.254
    fmov s10,s0
    ease 0.319,0.675
    fmov s11,s0
    ease 0.475,1.064
    fmov s12,s0
    fmul s13,s12,s12
    fmul s13,s13,s13
    fmul s13,s13,s12
    fmov s0,s10
    vary s0,-13,10
    str s0,[x20,#76]
    fmov s0,s10
    vary s0,-3.8,0.2
    str s0,[x20,#80]
    fmov s0,s9
    vary s0,3.8,7
    fmov s1,4.5
    fmsub s0,s11,s1,s0
    fmov s1,4
    fmadd s0,s13,s1,s0
    str s0,[x20,#84]
    fmov s0,s9
    vary s0,0.34,0.716
    fmov s1,0.1875
    fmsub s0,s11,s1,s0
    str s0,[x20,#BLINK]
    ease 0,0.41
    fmov s14,s0
    vary s0,-2.91,8.0
    num s1,89
    fmadd s0,s13,s1,s0
    fmov s1,1.0
    num s2,0.052
    fmadd s1,s8,s2,s1
    fmul s15,s0,s1
    str s15,[x20,#ZOOM]
    fmov s0,s14
    vary s0,-0.36,0.19
    fmov s1,0.75
    fmadd s0,s12,s1,s0
    ldr s1,[x20,#ROLL]
    fadd s0,s0,s1
    str s0,[x20,#72]
    fmov s0,s14
    vary s0,-17.5,129
    fmov s1,3.5
    fmadd s0,s12,s1,s0
    ldr s1,[x20,#JOLT_X]
    fdiv s1,s1,s15
    fadd s0,s0,s1
    str s0,[x20,#XFOCUS]
    fmov s0,s14
    vary s0,16,-7
    num s1,12.6
    fmsub s0,s11,s1,s0
    ldr s1,[x20,#JOLT_Y]
    fdiv s1,s1,s15
    fadd s0,s0,s1
    str s0,[x20,#YFOCUS]
    ldr s0,[x20,#72]
    bl ___sincosf_stret
    ldr s2,[x20,#ZOOM]
    fdiv s0,s0,s2
    fdiv s1,s1,s2
    stp s1,s0,[x20,#64]
Llater:
    ease 2.119,2.407
    str s0,[x20,#348]
    bl velocity
    endscope

faceCamera:
    enter
    move 540,960
    ldr s0,[x20,#72]
    bl spin
    ldr s0,[x20,#ZOOM]
    bl uniform
    ldp s1,s0,[x20,#YFOCUS]
    fneg s0,s0
    fneg s1,s1
    bl shift
    leave

.set BURST,348

// Hold a live view of the outgoing scene only inside each overlap.
freezeView:
    enter
    cg Flush
    addr x0,_world
    addr x1,_pixels
    imm w2,W*H*4
    bl _memcpy
    leave

stage:
    scope
    testbefore 0.757,LfaceFrame
    testafter 2.593,LnewWorld
    bl world
    bl cathedralGlass
    bl skim
    testafter 2.057,LdoorFrame
    testafter 1.057,LstageDone
    bl freezeView
LfaceFrame:
    rect 0,0,1080,1920
    grad 0,100,0,1840,0x151022ff,0x81405aff,0x150b1fff
    save
    bl faceCamera
    bl behindFace
    cg Flush
    parallel H,faceRow
    bl faceInk
    bl illuminateHair
    restore
    cg Flush
    parallel H,thresholdRow
    b LstageDone
LdoorFrame:
    bl freezeView
LnewWorld:
    bl passage
    testafter 2.593,LglassPass
    cg Flush
    bl breakRose
LglassPass:
    b LstageDone
LstageDone:
    bl embers
    endscope
