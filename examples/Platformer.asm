; =================================================================
; محرك منصات متكامل (نظام P-Meter الكلاسيكي الحقيقي - أسلوب Super Mario Bros 3)
; التعديلات: رفع الـ P-Meter إلى 112 لإعطاء مساحة ركض طويلة (نفس توقيت ماريو 3 بضبط)
; النظام: VCPU-v2 | المسجلات: R0-RF
; =================================================================

INIT:
    CLS
    CALL DRAW_FULL_MAP
    MOV R6, 20       ; X للاعب
    MOV R7, 40       ; Y للاعب
    MOV R8, 0        ; سرعة السقوط Y
    MOV RB, 0        ; عداد الـ Coyote Time

MAIN_LOOP:
    ; 1. مسح اللاعب من مكانه القديم
    MOV RE, R6
    MOV RD, R7
    CALL ERASE_OLD_PLAYER
    CALL RESTORE_MAP_AROUND_OLD
    
    MOV RA, R6       ; حفظ X القديم

    ; 2. قراءة الأزرار
    LDI 0xE000
    LD R9, I

    ; --- فحص حالة الأرضية وتخزينها ---
    INC R7
    CALL CHECK_PLAYER_COLLISION
    DEC R7
    LDI IS_ON_GROUND
    ST I, R0           

    ; --- 3. نظام P-Meter الكلاسيكي الموسع (حتى 112) ---
    LDI X_VEL
    LD R5, I           ; R5 = السرعة الأساسية (من 0 إلى 8)
    LDI X_DIR
    LD R3, I           ; R3 = الاتجاه (0=واقف، 1=يسار، 2=يمين)
    LDI P_METER
    LD R4, I           ; R4 = طاقة الـ P-Meter (من 0 إلى 112)

    ; فحص السهم الأيسر
    MOV RC, R9
    AND RC, 4
    CMP RC, 4
    JNE CHK_R_ACCEL
    
    ; --- منطق ضغط السهم الأيسر ---
    CMP R3, 2          ; هل كان يتحرك لليمين؟ (فرملة)
    JNE ACCEL_LEFT
    
    ; [منطق الـ Skid الناعم الموزون على الحد الجديد]
    CMP R4, 56         ; هل تخطى نصف العداد؟
    JGE LONG_SKID_L    
    
    ; انزلاق السرعات البسيطة
    CMP R5, 3
    JLT FORCE_LEFT_TURN
    SUB R5, 2
    MOV R4, 0          
    JMP SAVE_AND_MOVE

LONG_SKID_L:
    ; انزلاق الزخم العالي
    CMP R5, 2
    JLT FORCE_LEFT_TURN
    SUB R5, 1          
    CMP R4, 12         ; تفريغ العداد بنعومة أثناء التفحيط
    JGE SUB_P_L
    MOV R4, 0
    JMP SAVE_AND_MOVE
SUB_P_L:
    SUB R4, 12
    JMP SAVE_AND_MOVE

FORCE_LEFT_TURN:
    MOV R3, 1          
    MOV R5, 2          
    MOV R4, 0
    JMP SAVE_AND_MOVE

ACCEL_LEFT:
    MOV R3, 1          
    CMP R5, 8          ; سرعة المشي القصوى هي 8
    JGE BUILD_P_METER_L
    ADD R5, 1          
    JMP SAVE_AND_MOVE

BUILD_P_METER_L:
    ; فحص زر الركض B
    MOV RC, R9
    AND RC, 32
    CMP RC, 32
    JNE DECAY_P_METER
    
    LDI IS_ON_GROUND
    LD R2, I
    CMP R2, 1
    JNE SAVE_AND_MOVE  ; الحفاظ على العداد في الهواء
    
    CMP R4, 112        ; الحد الأقصى الكلاسيكي الجديد (7 أسهم × 16 فريم)
    JGE SAVE_AND_MOVE  
    INC R4             ; بناء تدريجي طويل ممتع وموزون
    JMP SAVE_AND_MOVE

CHK_R_ACCEL:
    ; فحص السهم الأيمن
    MOV RC, R9
    AND RC, 8
    CMP RC, 8
    JNE APPLY_FRICTION
    
    ; --- منطق ضغط السهم الأيمن ---
    CMP R3, 1          
    JNE ACCEL_RIGHT
    
    ; [منطق الـ Skid الناعم الموزون على الحد الجديد]
    CMP R4, 56         
    JGE LONG_SKID_R
    
    CMP R5, 3
    JLT FORCE_RIGHT_TURN
    SUB R5, 2
    MOV R4, 0
    JMP SAVE_AND_MOVE

LONG_SKID_R:
    MK_SR:
    CMP R5, 2
    JLT FORCE_RIGHT_TURN
    SUB R5, 1          
    CMP R4, 12
    JGE SUB_P_R
    MOV R4, 0
    JMP SAVE_AND_MOVE
SUB_P_R:
    SUB R4, 12
    JMP SAVE_AND_MOVE

FORCE_RIGHT_TURN:
    MOV R3, 2          
    MOV R5, 2          
    MOV R4, 0
    JMP SAVE_AND_MOVE

ACCEL_RIGHT:
    MOV R3, 2          
    CMP R5, 8          
    JGE BUILD_P_METER_R
    ADD R5, 1          
    JMP SAVE_AND_MOVE

BUILD_P_METER_R:
    MOV RC, R9
    AND RC, 32
    CMP RC, 32
    JNE DECAY_P_METER
    
    LDI IS_ON_GROUND
    LD R2, I
    CMP R2, 1
    JNE SAVE_AND_MOVE
    
    CMP R4, 112        
    JGE SAVE_AND_MOVE
    INC R4
    JMP SAVE_AND_MOVE

DECAY_P_METER:
    ; إذا ترك B، يتفريغ العداد ببطء
    LDI IS_ON_GROUND
    LD R2, I
    CMP R2, 1
    JNE SAVE_AND_MOVE  
    CMP R4, 0
    JLE SAVE_AND_MOVE
    DEC R4
    JMP SAVE_AND_MOVE

APPLY_FRICTION:
    ; عند ترك الأزرار تماماً
    LDI IS_ON_GROUND
    LD R2, I
    CMP R2, 1
    JNE FRIC_SPEED     

    ; تفريغ سريع للعداد عند التوقف التام
    CMP R4, 4
    JGE DO_DEC_P
    MOV R4, 0
    JMP FRIC_SPEED
DO_DEC_P:
    SUB R4, 4

FRIC_SPEED:
    CMP R5, 0
    JEQ FORCE_X_ZERO   
    SUB R5, 1          
    JMP SAVE_AND_MOVE

FORCE_X_ZERO:
    MOV R5, 0
    MOV R3, 0          
    MOV R4, 0

SAVE_AND_MOVE:
    LDI X_VEL
    ST I, R5
    LDI X_DIR
    ST I, R3
    LDI P_METER
    ST I, R4

    ; --- [تطبيق الـ P-Meter على الحركة] ---
    CMP R5, 0
    JEQ CHK_JUMP       

    CMP R3, 1
    JNE MOVE_R_LOGIC

    ; تفعيل السرعة القصوى (2 بكسل) فقط عند اكتمال الـ العداد لـ 112
    CMP R4, 112
    JGE M_LEFT_2_PX    
    JMP M_LEFT_1_PX    

M_LEFT_2_PX:
    DEC R6
    CALL DO_X_MOVE
    CMP R6, RA         
    JEQ WALL_STOP
    DEC R6
    CALL DO_X_MOVE
    JMP CHK_JUMP

M_LEFT_1_PX:
    DEC R6
    CALL DO_X_MOVE
    JMP CHK_JUMP

MOVE_R_LOGIC:
    CMP R3, 2
    JNE CHK_JUMP       
    
    ; تفعيل السرعة القصوى (2 بكسل) عند اكتمال الـ 112 لليمين
    CMP R4, 112
    JGE M_RIGHT_2_PX   
    JMP M_RIGHT_1_PX   

M_RIGHT_2_PX:
    INC R6
    CALL DO_X_MOVE
    CMP R6, RA         
    JEQ WALL_STOP
    INC R6
    CALL DO_X_MOVE
    JMP CHK_JUMP

M_RIGHT_1_PX:
    INC R6
    CALL DO_X_MOVE
    JMP CHK_JUMP

WALL_STOP:
    ; الارتطام بجدار يصفر العداد فوراً كالعادة الكلاسيكية
    MOV R5, 0
    MOV R3, 0
    MOV R4, 0
    LDI X_VEL
    ST I, R5
    LDI X_DIR
    ST I, R3
    LDI P_METER
    ST I, R4

; --- 4. محرك القفز الانسيابي ---
CHK_JUMP:
    CMP R8, 0
    JLT DO_JUMP_CHECK   

    LDI IS_ON_GROUND
    LD R0, I
    CMP R0, 1           
    JNE NOT_ON_GROUND   

    MOV R8, 0
    MOV RB, 6           
    JMP DO_JUMP_CHECK

NOT_ON_GROUND:
    CMP RB, 0
    JEQ DO_JUMP_CHECK   
    DEC RB              

DO_JUMP_CHECK:
    MOV RC, R9
    AND RC, 16          
    CMP RC, 16
    JNE HOLD_RELEASED   
    
    CMP R8, 0
    JLT JUMP_SUSTAIN    
    
    CMP RB, 0
    JEQ APPLY_GRAV      
    
    MOV R8, 0           
    SUB R8, 5           
    MOV RB, 5           
    JMP APPLY_GRAV

JUMP_SUSTAIN:
    CMP RB, 0
    JEQ APPLY_GRAV      
    
    DEC RB              
    MOV R8, 0           
    SUB R8, 6           
    JMP APPLY_GRAV

HOLD_RELEASED:
    CMP R8, 0
    JGE APPLY_GRAV      
    MOV RB, 0           

APPLY_GRAV:
    ; --- 5. الجاذبية والحركة العمودية ---
    CMP R8, 0
    JEQ INC_GRAV
    JLT MOVE_UP
    
MOVE_DOWN:
    MOV RC, R8       
MD_LOOP:
    INC R7
    CALL CHECK_PLAYER_COLLISION
    CMP R0, 1           
    JEQ HIT_FLOOR
    DEC RC
    CMP RC, 0
    JGT MD_LOOP
    JMP INC_GRAV

HIT_FLOOR:
    DEC R7           
    MOV R8, 0        
    JMP FINISH_FRAME

MOVE_UP:
    MOV RC, 0
    SUB RC, R8       
MU_LOOP:
    DEC R7
    CALL CHECK_PLAYER_COLLISION
    CMP R0, 1           
    JEQ HIT_CEIL
    DEC RC
    CMP RC, 0
    JGT MU_LOOP
    JMP INC_GRAV

HIT_CEIL:
    INC R7           
    MOV R8, 0        

INC_GRAV:
    CMP R8, 4        
    JGE FINISH_FRAME
    INC R8

FINISH_FRAME:
    ; 6. رسم سبريت اللاعب
    LDI PLAYER_SPRITE
    DRAW R6, R7, 8
    
    ; 7. منظم الإطارات الثابت (60 إطار/ثانية)
    LD_DT 1
WAIT_T:
    LD_R_DT RC
    CMP RC, 0
    JGT WAIT_T
    JMP MAIN_LOOP

; ==========================================
; روتين نظام صعود وهبوط المنحنيات
; ==========================================
DO_X_MOVE:
    CALL CHECK_PLAYER_COLLISION
    CMP R0, 0           
    JEQ DXM_RET      
    
    DEC R7
    CALL CHECK_PLAYER_COLLISION
    CMP R0, 0
    JEQ DXM_RET
    
    DEC R7
    CALL CHECK_PLAYER_COLLISION
    CMP R0, 0
    JEQ DXM_RET
    
    MOV R6, RA       
    INC R7
    INC R7
DXM_RET:
    RET

; ==========================================
; روتين فحص التصادم
; ==========================================
CHECK_PLAYER_COLLISION:
    MOV R0, R6
    MOV R1, R7
    CALL GET_PIXEL_SOLID
    CMP R0, 1
    JEQ CPC_HIT
    
    MOV R0, R6
    ADD R0, 7
    MOV R1, R7
    CALL GET_PIXEL_SOLID
    CMP R0, 1
    JEQ CPC_HIT
    
    MOV R0, R6
    MOV R1, R7
    ADD R1, 7
    CALL GET_PIXEL_SOLID
    CMP R0, 1
    JEQ CPC_HIT
    
    MOV R0, R6
    ADD R0, 7
    MOV R1, R7
    ADD R1, 7
    CALL GET_PIXEL_SOLID
    CMP R0, 1
    JEQ CPC_HIT
    
    MOV R0, R6
    ADD R0, 3
    MOV R1, R7
    ADD R1, 7
    CALL GET_PIXEL_SOLID
    CMP R0, 1
    JEQ CPC_HIT
    
    MOV R0, 0           
    RET
CPC_HIT:
    MOV R0, 1           
    RET

; ==========================================
; الخريطة ونظام البكسل
; ==========================================
GET_PIXEL_SOLID:
    CMP R0, 0
    JLT GPS_SOLID
    CMP R0, 127
    JGT GPS_SOLID
    CMP R1, 0
    JLT GPS_AIR
    CMP R1, 127
    JGT GPS_SOLID
    
    MOV R2, R0
    SHR R2, 3
    MOV R3, R1
    SHR R3, 3
    MOV R4, R3
    SHL R4, 4
    ADD R4, R2
    
    LDI map
    ADD_I R4
    LD R5, I        
    
    CMP R5, 0
    JEQ GPS_AIR
    CMP R5, 4
    JEQ GPS_SLOPE_UP
    CMP R5, 5
    JEQ GPS_SLOPE_DOWN
    
    JMP GPS_SOLID   
    
GPS_SLOPE_UP:
    MOV R2, R0
    AND R2, 7       
    MOV R3, R1
    AND R3, 7       
    MOV R4, 7
    SUB R4, R2      
    CMP R3, R4
    JGE GPS_SOLID
    JMP GPS_AIR
    
GPS_SLOPE_DOWN:
    MOV R2, R0
    AND R2, 7       
    MOV R3, R1
    AND R3, 7       
    CMP R3, R2
    JGE GPS_SOLID
    JMP GPS_AIR

GPS_SOLID:
    MOV R0, 1           
    RET
GPS_AIR:
    MOV R0, 0           
    RET

ERASE_OLD_PLAYER:
    MOV R3, RD
    SHL R3, 5
    MOV R2, RE
    SHR R2, 2
    ADD R3, R2
    LDI 0x8000
    ADD_I R3
    MOV R4, 8
    MOV R5, 0
erase_loop:
    ST I, R5
    ADD_I 1
    ST I, R5
    ADD_I 1
    ST I, R5
    ADD_I 30
    DEC R4
    CMP R4, 0
    JGT erase_loop
    RET

RESTORE_MAP_AROUND_OLD:
    MOV R0, RE
    MOV R1, RD
    CALL DRAW_TILE_AT
    MOV R0, RE
    ADD R0, 8
    MOV R1, RD
    CALL DRAW_TILE_AT
    MOV R0, RE
    SUB R0, 8
    MOV R1, RD
    CALL DRAW_TILE_AT
    MOV R0, RE
    MOV R1, RD
    ADD R1, 8
    CALL DRAW_TILE_AT
    MOV R0, RE
    ADD R0, 8
    MOV R1, RD
    ADD R1, 8
    CALL DRAW_TILE_AT
    MOV R0, RE
    SUB R0, 8
    MOV R1, RD
    ADD R1, 8
    CALL DRAW_TILE_AT
    MOV R0, RE
    MOV R1, RD
    SUB R1, 8
    CALL DRAW_TILE_AT
    MOV R0, RE
    ADD R0, 8
    MOV R1, RD
    SUB R1, 8
    CALL DRAW_TILE_AT
    MOV R0, RE
    SUB R0, 8
    MOV R1, RD
    SUB R1, 8
    CALL DRAW_TILE_AT
    RET

DRAW_TILE_AT:
    CMP R0, 0
    JLT DTA_END
    CMP R1, 0
    JLT DTA_END
    CMP R0, 127
    JGT DTA_END
    CMP R1, 127
    JGT DTA_END
    
    MOV R2, R0
    SHR R2, 3
    MOV R3, R1
    SHR R3, 3
    MOV R4, R3
    SHL R4, 4
    ADD R4, R2
    
    CMP R4, 255
    JGT DTA_END
    LDI map
    ADD_I R4
    LD RC, I
    CMP RC, 0
    JEQ DTA_END
    
    MOV R4, R2
    SHL R4, 3
    MOV R5, R3
    SHL R5, 3
    
    CMP RC, 1
    JEQ DT_1
    CMP RC, 2
    JEQ DT_2
    CMP RC, 3
    JEQ DT_3
    CMP RC, 4
    JEQ DT_4
    CMP RC, 5
    JEQ DT_5
    CMP RC, 6
    JEQ DT_6
    JMP DTA_END
    
DT_1: 
    LDI tile1
    JMP DO_DT
DT_2: 
    LDI tile2
    JMP DO_DT
DT_3: 
    LDI tile2_under_tile3
    JMP DO_DT
DT_4: 
    LDI tile3
    JMP DO_DT
DT_5: 
    LDI REV_tile3
    JMP DO_DT
DT_6: 
    LDI REV_tile2_under_tile3
    JMP DO_DT
DO_DT:
    DRAW R4, R5, 8
DTA_END:
    RET

DRAW_FULL_MAP:
    MOV R8, 0
loop_fm_y:
    MOV R9, 0
loop_fm_x:
    MOV R0, R9
    MOV R1, R8
    CALL DRAW_TILE_AT
    ADD R9, 8
    CMP R9, 128
    JNE loop_fm_x
    ADD R8, 8
    CMP R8, 128
    JNE loop_fm_y
    RET

; ==========================================
; الذاكرة الثابتة والمتغيرات
; ==========================================
X_VEL:
  DB 0             
X_DIR:
  DB 0             
P_METER:
  DB 0             ; العداد الكلاسيكي المطور (من 0 إلى 112 لمساحة ركض حقيقية)
IS_ON_GROUND:
  DB 0

PLAYER_SPRITE:
  DB 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
  DB 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF

tile1:
  DB 0xBB, 0xBB, 0xEE, 0xEE, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA
tile2:
  DB 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA
tile2_under_tile3:
  DB 0xB5, 0x55, 0xEA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA
tile3:
  DB 0x00, 0x03, 0x00, 0x0E, 0x00, 0x3B, 0x00, 0xEE, 0x03, 0xB5, 0x0E, 0xEA, 0x3B, 0x55, 0xEE, 0xAA
REV_tile3:
  DB 0xC0, 0x00, 0xB0, 0x00, 0xEC, 0x00, 0xBB, 0x00, 0x5E, 0xC0, 0xAB, 0xB0, 0x55, 0xEC, 0xAA, 0xBB
REV_tile2_under_tile3:
  DB 0x55, 0x5E, 0xAA, 0xAB, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA, 0x55, 0x55, 0xAA, 0xAA

map:
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 0, 4, 1, 1, 1, 1, 5, 0, 0, 0, 0, 0
  DB 0, 0, 0, 0, 4, 3, 2, 2, 2, 2, 6, 5, 0, 0, 0, 0
  DB 0, 0, 0, 4, 3, 2, 2, 2, 2, 2, 2, 6, 1, 1, 1, 1
  DB 1, 1, 1, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
  DB 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
  DB 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2