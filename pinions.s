// A wing has a rotating upper arm and a delayed metacarpus. Project
// the two spans and the spine into the lens before plotting the vanes.
.set AZIM_C,960
.set AZIM_S,964
.set ELEV_C,968
.set ELEV_S,972
.set ARM_A,976
.set ARM_B,980
.set WRIST_X,984
.set WRIST_Y,988
.set HAND_A,992
.set HAND_B,996
.set BILL_DX,1000
.set BILL_DY,1004
// CGAffineTransform is an indirect argument on Darwin ARM64.
plane:
    enter
    sub sp,sp,#48
    quadDouble
    fcvt d4,s4
    fcvt d5,s5
    stp d0,d1,[sp]
    stp d2,d3,[sp,#16]
    stp d4,d5,[sp,#32]
    mov x1,sp
    cg ConcatCTM
    add sp,sp,#48
    leave

// s0..1 centre, s2 projected half span, s3 bank, s4/s5 two phases,
// s6 visibility. Smaller silhouettes use the very same joint positions.
swift:
    scope
    fmov s8,s0
    fmov s9,s1
    fmov s10,s2
    fmov s11,s3
    fmov s12,s4
    fmov s13,s5
    fmov s14,s6
    mov w22,w0
    save
    fmov s0,s8
    fmov s1,s9
    bl shift
    fmov s0,s11
    vary s0,0.789,0
    bl spin
    num s0,0.00864
    fmul s0,s0,s10
    bl uniform
    fmov s0,s14
    bl opacity
    // Heading follows the bank. Compute the chord and both transverse
    // bases in a local right-handed frame tilted towards the viewer.
    fmov s0,s11
    vary s0,-0.149,0
    num s1,0.124
    fmadd s0,s12,s1,s0
    ldr s2,[x20,#ANGLE]
    num s3,0.688
    fmsub s0,s2,s3,s0
    bl ___sincosf_stret
    str s1,[x20,#AZIM_C]
    str s0,[x20,#AZIM_S]
    fmov s0,s11
    vary s0,-0.146,0.649
    num s1,0.123
    fmadd s0,s12,s1,s0
    bl ___sincosf_stret
    str s1,[x20,#ELEV_C]
    str s0,[x20,#ELEV_S]
    ldr s2,[x20,#AZIM_C]
    ldr s3,[x20,#AZIM_S]
    fmul s0,s2,s0
    str s0,[x20,#BILL_DY]
    str s3,[x20,#BILL_DX]
    mov w23,#1
LhalfBird:
    scvtf s15,w23
    fmov s0,s12
    vary s0,0.693,0.078
    num s1,0.107
    fmul s1,s11,s1
    fmadd s0,s1,s15,s0
    bl primariesAxis
    str s0,[x20,#ARM_A]
    str s1,[x20,#ARM_B]
    num s2,51
    fmul s3,s0,s2
    fmul s4,s1,s2
    str s3,[x20,#WRIST_X]
    str s4,[x20,#WRIST_Y]
    fmov s0,s13
    vary s0,0.749,0.163
    num s1,0.13
    fmul s1,s1,s11
    fmadd s0,s1,s15,s0
    bl primariesAxis
    str s0,[x20,#HAND_A]
    str s1,[x20,#HAND_B]
    fmov s0,17
    fcmp s10,s0
    b.le Lfleck
    save
    ldr s0,[x20,#HAND_A]
    ldr s1,[x20,#HAND_B]
    ldr s2,[x20,#BILL_DX]
    ldr s3,[x20,#BILL_DY]
    ldr s4,[x20,#WRIST_X]
    ldr s5,[x20,#WRIST_Y]
    bl plane
    bl fingers
    restore
    save
    ldr s0,[x20,#ARM_A]
    ldr s1,[x20,#ARM_B]
    ldr s2,[x20,#BILL_DX]
    ldr s3,[x20,#BILL_DY]
    fmov s4,wzr
    fmov s5,wzr
    bl plane
    bl forearm
    restore
    b LotherWing
Lfleck:
    bl farWing
LotherWing:
    neg w23,w23
    cmp w23,#0
    b.lt LhalfBird
    save
    ldr s0,[x20,#AZIM_C]
    ldr s1,[x20,#AZIM_S]
    ldr s3,[x20,#ELEV_S]
    fneg s1,s1
    fmul s1,s3,s1
    ldr s2,[x20,#BILL_DX]
    ldr s3,[x20,#BILL_DY]
    fmov s4,wzr
    fmov s5,wzr
    bl plane
    bl flightBody
    restore
    restore
    endscope

primariesAxis:
    fmov s2,1
    num s3,0.958
    fmin s0,s0,s3
    fneg s3,s3
    fmax s0,s0,s3
    fmsub s1,s0,s0,s2
    fsqrt s1,s1
    fmul s1,s1,s15
    ldr s2,[x20,#AZIM_C]
    ldr s3,[x20,#AZIM_S]
    ldr s4,[x20,#ELEV_C]
    ldr s5,[x20,#ELEV_S]
    fmul s3,s3,s5
    fneg s3,s3
    fmul s3,s3,s1
    fmsub s3,s0,s4,s3
    fmul s0,s2,s1
    fmov s1,s3
    ret

.macro nearBone n,y,op
    ldr s0,[x20,#ARM_A]
    ldr s1,[x20,#ARM_B]
    num s2,\n
    fmul s0,s0,s2
    fmul s1,s1,s2
    ldr s3,[x20,#BILL_DX]
    ldr s4,[x20,#BILL_DY]
    num s2,\y
    fmadd s0,s3,s2,s0
    fmadd s1,s4,s2,s1
    bl \op
.endm
.macro farBone n,y
    ldr s0,[x20,#WRIST_X]
    ldr s1,[x20,#WRIST_Y]
    ldr s3,[x20,#HAND_A]
    ldr s4,[x20,#HAND_B]
    num s2,\n
    fmadd s0,s3,s2,s0
    fmadd s1,s4,s2,s1
    ldr s3,[x20,#BILL_DX]
    ldr s4,[x20,#BILL_DY]
    num s2,\y
    fmadd s0,s3,s2,s0
    fmadd s1,s4,s2,s1
    bl lineTo
.endm
farWing:
    enter
    nearBone 0,-12,go
    nearBone 23,-8,lineTo
    nearBone 51,-19,lineTo
    farBone 47,-22
    farBone 66,-28
    farBone 57,-13
    farBone 65,-16
    farBone 56,-4
    farBone 34,11
    farBone 0,23
    nearBone 26,25,lineTo
    nearBone 0,16,lineTo
    mov w0,w22
    bl color_fill
    leave

// The outer fingers are staggered and fan apart at the leading edge.
fingers:
    enter
    mv -4,-16
    qu 10,-25,36,-21
    qu 51,-21,61,-31
    qu 58,-22,43,-17
    qu 60,-17,69,-23
    qu 64,-12,46,-10
    qu 64,-9,70,-12
    qu 67,-4,45,-3
    qu 60,-1,66,-4
    qu 62,3,44,4
    ln 59,6
    qu 55,11,39,11
    ln 49,13
    qu 44,16,30,16
    ln 36,18
    qu 31,21,19,20
    ln 23,22
    qu 14,25,8,22
    ln 12,24
    qu 5,27,-4,23
    cg ClosePath
    tbnz w22,#31,LlightFingers
    grad 32,-21,40,23,0x211428ff,0x040411ff,0x191022ff
    mv -1,-15
    qu 17,-26,39,-20
    qu 49,-20,61,-31
    stroke 0xff965aca,1.56
    mv 4,-6
    qu 36,-16,55,-19
    mv 4,-5
    qu 43,-11,61,-12
    mv 5,-3
    qu 36,-3,54,-2
    mv 2,1
    qu 28,5,50,5
    mv 5,4
    qu 20,11,38,12
    mv 5,7
    qu 19,15,28,17
    mv 3,9
    ln 17,21
    stroke 0x7d586d9d,1.05
    mv 0,-15
    qu 19,-21,46,-20
    ln 30,-17
    ln 35,-15
    ln 25,-10
    ln 29,-9
    ln 15,-6
    ln 21,-4
    ln 9,-1
    ln 14,2
    ln 5,6
    ln 9,8
    ln 0,12
    grad -2,-8,20,13,0x583243e3,0x18132cff,0x060514ff
    b LfingerDone
LlightFingers:
    mov w0,w22
    bl color_fill
LfingerDone:
    leave

forearm:
    enter
    mv 1,-11
    qu 16,-12,24,-8
    cv 34,-8,43,-19,52,-19
    ln 53,24
    qu 47,28,45,24
    qu 41,29,39,25
    qu 33,29,32,25
    qu 26,30,25,25
    qu 20,29,18,25
    qu 13,29,11,22
    ln 1,17
    cg ClosePath
    tbnz w22,#31,LlightArm
    grad 19,-14,31,26,0x3f2536ff,0x080814ff,0x170e20ff
    mv 7,-11
    qu 16,-11,24,-8
    cv 34,-8,43,-19,52,-19
    stroke 0xff8c5cde,1.7
    mv 15,-4
    qu 29,3,47,-10
    mv 14,1
    qu 29,9,47,-5
    mv 14,8
    qu 28,13,46,2
    stroke 0x91617b80,1.37
    mv 13,4
    ln 18,24
    mv 19,5
    ln 25,25
    mv 25,6
    ln 32,26
    mv 30,4
    ln 39,24
    mv 36,2
    ln 45,24
    mv 42,0
    ln 52,22
    stroke 0x675372bc,1.08
    b LarmDone
LlightArm:
    mov w0,w22
    bl color_fill
LarmDone:
    leave
flightBody:
    enter
    mv -6,-22
    qu 0,-32,7,-22
    qu 10,-17,9,-14
    cv 20,1,13,19,7,33
    ln 17,61
    ln 4,68
    ln 0,68
    ln -17,61
    ln -7,33
    cv -13,22,-18,0,-8,-14
    cg ClosePath
    tbnz w22,#31,LlightBody
    fmov s0,17
    fcmp s10,s0
    b.le LlightBody
    grad -12,-7,11,18,0x3f293aff,0x070714ff,0x0e0818ff
    mv -7,-22
    qu 2,-32,8,-20
    stroke 0xff9967df,1.76
    mv -7,33
    ln -13,58
    mv -3,35
    ln -5,66
    mv 2,35
    ln 3,66
    mv 6,34
    ln 13,59
    stroke 0x784c60a4,1.5
    mv -6,-4
    qu -3,5,0,13
    mv -10,3
    ln -4,18
    mv 9,1
    ln 4,15
    stroke 0x8c5977ab,1.3
    b LbodyDone
LlightBody:
    mov w0,w22
    bl color_fill
LbodyDone:
    leave
