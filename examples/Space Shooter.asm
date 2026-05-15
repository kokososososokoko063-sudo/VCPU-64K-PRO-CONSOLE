; =========================================
; لعبة: حرب الفضاء (نسخة مصححة ومحسنة)
; =========================================

JMP MAIN

; --- بيانات المتغيرات في الذاكرة ---
P_X:
    DB 60
P_Y:
    DB 110
B_X:
    DB 0
B_Y:
    DB 0
B_S:
    DB 0
E_X:
    DB 60
E_Y:
    DB 0
SCORE:
    DB 0
TAGE_X:
	DB 55
TAGE_Y:
	DB 50
LIVES:
	DB 3
DAMAGE_TIMER:
	DB 0
FLAG_HARD:
	DB 0
LOOP_DRAW_TILES:
	DB 0
X_STARS:
	DB 0
Y_STARS:
	DB 0
STARS_AN:
	DB 0
; --- بيانات الرسوميات ---
SHIP_SPRITE:
    DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03, 0xC0, 0x0F, 0xF0, 0x3F, 0xFC, 0xAF, 0xFA, 0x3E, 0xBC
ENEMY_SPRITE:
    DB 0x0E, 0xB0, 0x3F, 0xFC, 0xAF, 0xFA, 0x0F, 0xF0, 0x03, 0xC0, 0x03, 0xC0, 0x00, 0x00, 0x00, 0x00
BULLET_SPRITE:
    DB 0x02, 0x80, 0x02, 0x80, 0x02, 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
TAGE_WIN:
	DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xCC, 0xCC, 0xCC, 0xCC, 0xFF, 0xFC, 0xFF, 0xFF
TAGE_LOSE:
	DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xCC, 0x30, 0xCC, 0x33, 0xFC, 0xFF, 0xF3
MOTHER_SHIP_TILE1:
	DB 0x00, 0x0F, 0x00, 0xFD, 0x03, 0x5D, 0x0F, 0xFF, 0x3A, 0xAE, 0x3F, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
MOTHER_SHIP_TILE1_REV:
	DB 0xF0, 0x00, 0x7F, 0x00, 0x75, 0xC0, 0xFF, 0xF0, 0xBA, 0xAC, 0xFF, 0xFC, 0xFF, 0xFF, 0xFF, 0xFF
MOTHER_SHIP_TILE2:
	DB 0xFF, 0xFF, 0x55, 0xD5, 0x55, 0xD5, 0xFF, 0xFF, 0xAA, 0xEA, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
MOTHER_SHIP_TILE1_DAMAGE:
	DB 0x00, 0x0A, 0x00, 0xA8, 0x02, 0x08, 0x0A, 0xAA, 0x2F, 0xFB, 0x2A, 0xAA, 0xAA, 0xAA, 0xAA, 0xAA
MOTHER_SHIP_TILE1_REV_DAMAGE:
	DB 0xA0, 0x00, 0x2A, 0x00, 0x20, 0x80, 0xAA, 0xA0, 0xEF, 0xF8, 0xAA, 0xA8, 0xAA, 0xAA, 0xAA, 0xAA
MOTHER_SHIP_TILE2_DAMAGE:
	DB 0xAA, 0xAA, 0x00, 0x80, 0x00, 0x80, 0xAA, 0xAA, 0xFF, 0xBF, 0xAA, 0xAA, 0xAA, 0xAA, 0xAA, 0xAA
STAR_TILE1:
	DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
STAR_TILE2:
	DB 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x0B, 0x80, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
STAR_TILE3:
	DB 0x00, 0x00, 0x01, 0x00, 0x06, 0x40, 0x1B, 0x90, 0x06, 0x40, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00
MAIN:
    MOV R0, 60
	LDI P_X
	ST I, R0
	LDI E_X
	ST I, R0
	
    MOV R0, 110
	LDI P_Y
	ST I, R0	
	
	MOV R0, 0
	LDI E_Y
	ST I, R0
	LDI SCORE
	ST I, R0		
	LDI B_X
	ST I, R0
	LDI B_Y
	ST I, R0
	LDI B_S
	ST I, R0
	LDI DAMAGE_TIMER
	ST I, R0
	LDI FLAG_HARD
	ST I, R0
	LDI LOOP_DRAW_TILES
	ST I, R0
	LDI X_STARS
	ST I, R0
	LDI Y_STARS
	ST I, R0
	LDI STARS_AN
	ST I, R0

	MOV R0, 3
	LDI LIVES
	ST I, R0
	LD_DT 10 

GAME_LOOP:
    CLS
	CALL DRAW_BACKGROUND
	CALL DRAW_MOTHER_SHIP_ENTRY
    LDI LOOP_DRAW_TILES
	LD R3, I
	MOV R3, 0
	ST I, R3
; =====================================================
; 1. تحديث فيزياء الرصاصة (Bullet Physics)
; =====================================================
    LDI B_S
    LD  R0, I
    CMP R0, 1
    JNE MOVE_ENEMY      ; إذا لم تكن الرصاصة مفعلة، انتقل للعدو مباشرة

    LDI B_Y
    LD  R1, I
    SUB R1, 4           ; تحريك الرصاصة للأعلى
    ST  R1, I
    
    CMP R1, 0           ; هل وصلت لنهاية الشاشة؟
    JGT MOVE_ENEMY      ; إذا لا تزال داخل الشاشة، أكمل للعدو
    
    MOV R0, 0           ; إذا خرجت، تعطيل الرصاصة
    LDI B_S
    ST  R0, I

; =====================================================
; 2. تحديث حركة العدو (Enemy Movement & Speed)
; =====================================================
MOVE_ENEMY:
    LDI E_Y
    LD  R1, I
    INC R1              ; الحركة الأساسية (خطوة واحدة)

    ; التحقق من زيادة السرعة (إذا كان RA=1 أو السكور > 10)
    LDI FLAG_HARD
	LD R0, I
	CMP R0, 1
    JEQ APPLY_BOOST     ; إذا تم تفعيل العلم مسبقاً، زد السرعة
    
    LDI SCORE
    LD  R3, I
    CMP R3, 10
    JLE UPDATE_POS      ; إذا السكور <= 10، لا تزد السرعة

APPLY_BOOST:
    INC R1              ; زيادة السرعة (خطوة ثانية)
    LDI FLAG_HARD
	MOV R0, 1           ; تفعيل علم السرعة الدائمة
	ST I, R0
	
UPDATE_POS:
    LDI E_Y
    ST  R1, I

; =====================================================
; 3. فحص الحدود والجزاءات (Boundary & Penalty)
; =====================================================
    CMP R1, 120
    JNE DRAW_SECTION    ; إذا لم يصل العدو للقاع، اذهب للرسم

    ; --- إعادة تعيين موقع العدو ---
    MOV R0, 0
    ST  R0, I           ; E_Y = 0 (مؤشر I لا يزال يشير لـ E_Y)
    
    RAND R0, 120
    LDI E_X
    ST  R0, I

    ; --- منطق خصم النقاط أو الأرواح ---
    LDI SCORE
    LD  R3, I
    CMP R3, 0
    JEQ HANDLE_LIVES    ; إذا السكور صفر، اخصم من الأرواح

    DEC R3              ; خصم نقطة من السكور
    ST  I, R3
    JMP SET_DAMAGE_TIMER

HANDLE_LIVES:
    LDI LIVES
    LD  R0, I
    CMP R0, 0
    JEQ END_SCREEN            ; إذا الأرواح صفر، خسارة
    DEC R0              ; خصم روح
    ST  I, R0

SET_DAMAGE_TIMER:
    LDI DAMAGE_TIMER
    MOV R4, 8
    ST  I, R4

DRAW_SECTION:
    ; 2. الرسم لفحص التصادم
    ; ---------------------------------
    
    ; أ: رسم الرصاصة أولاً (إذا كانت نشطة)
    LDI B_S
    LD R0, I
    CMP R0, 1
    JNE DRAW_ENEMY_STEP
    LDI B_X
    LD R0, I
    LDI B_Y
    LD R1, I
    LDI BULLET_SPRITE
    DRAW R0, R1, 3

DRAW_ENEMY_STEP:
    ; 1. رسم العدو أولاً
    LDI E_X
    LD R0, I
    LDI E_Y
    LD R1, I
    LDI ENEMY_SPRITE
    DRAW R0, R1, 6
    
    ; 2. بدء فحص التصادم بنظام الصندوق (Bounding Box)
    ; نتأكد أولاً أن الرصاصة نشطة
    LDI B_S
    LD R0, I
    CMP R0, 1
    JNE DRAW_PLAYER_STEP  ; إذا لم تكن هناك رصاصة، انتقل لرسم اللاعب

    ; تحميل الإحداثيات للمقارنة
    LDI B_X
    LD R0, I    ; R0 = B_X (الرصاصة)
    LDI B_Y
    LD R1, I    ; R1 = B_Y
    LDI E_X
    LD R2, I    ; R2 = E_X (العدو)
    LDI E_Y
    LD R6, I    ; R6 = E_Y

    ; --- فحص المحور الأفقي X ---
    ; هل (B_X + عرض الرصاصة 2) < E_X ؟
    MOV R4, R0
    ADD R4, 2      ; عرض افتراضي للرصاصة
    CMP R4, R2
    JLT DRAW_PLAYER_STEP ; لا يوجد تصادم (الرصاصة يسار العدو)

    ; هل B_X > (E_X + عرض العدو 8) ؟
    MOV R4, R2
    ADD R4, 8      ; عرض افتراضي للعدو
    CMP R0, R4
    JGT DRAW_PLAYER_STEP ; لا يوجد تصادم (الرصاصة يمين العدو)

    ; --- فحص المحور الرأسي Y ---
    ; هل (B_Y + ارتفاع الرصاصة 3) < E_Y ؟
    MOV R4, R1
    ADD R4, 3
    CMP R4, R6
    JLT DRAW_PLAYER_STEP ; لا يوجد تصادم (الرصاصة فوق العدو)

    ; هل B_Y > (E_Y + ارتفاع العدو 6) ؟
    MOV R4, R6
    ADD R4, 6
    CMP R1, R4
    JGT DRAW_PLAYER_STEP ; لا يوجد تصادم (الرصاصة تحت العدو)

    ; إذا وصلنا هنا، يعني أن جميع الشروط تحققت -> حدث تصادم!
    
HANDLE_COLLISION:
    MOV R0, 0
    LDI B_S
    ST R0, I       ; إخفاء الرصاصة
    LDI E_Y
    ST R0, I       ; إعادة العدو للأعلى
    RAND R0, 120
    LDI E_X
    ST R0, I
    LDI SCORE
    LD R3, I
    CMP R3, 20
    JEQ END_SCREEN
    INC R3
    ST I, R3

DRAW_PLAYER_STEP:
    ; د: رسم اللاعب
    LDI P_X
    LD R0, I
    LDI P_Y
    LD R1, I
    LDI SHIP_SPRITE
    DRAW R0, R1, 8

    ; 3. التحكم والمدخلات
    ; ---------------------------------
INPUT_LOGIC:
    LDI 0xE000
    LD R2, I       ; حالة الأزرار

CHECK_LEFT:
    MOV R0, R2
    AND R0, 0x04
    CMP R0, 0
    JEQ CHECK_RIGHT
    LDI P_X
    LD R1, I
    SUB R1, 2
    ST R1, I

CHECK_RIGHT:
    MOV R0, R2
    AND R0, 0x08
    CMP R0, 0
    JEQ CHECK_SHOOT
    LDI P_X
    LD R1, I
    ADD R1, 2
    ST R1, I

CHECK_SHOOT:
    MOV R0, R2
    AND R0, 0x10
    CMP R0, 0
    JEQ WAIT_TIMER_STEP
    LDI B_S
    LD R1, I
    CMP R1, 1
    JEQ WAIT_TIMER_STEP
    ; إطلاق
    MOV R1, 1
    ST R1, I
    LDI P_X
    LD R0, I
    ADD R0, 2
    LDI B_X
    ST R0, I
    LDI P_Y
    LD R0, I
    LDI B_Y
    ST R0, I

WAIT_TIMER_STEP:
    LD_R_DT R0
    CMP R0, 0
    JGT WAIT_TIMER_STEP
    LD_DT 1

    ; فحص التوقف (زر B - البت 5 هو 0x20)
    MOV R0, R2
    AND R0, 0x20
    CMP R0, 0
    JEQ LOOP_BACK
    
    ; إذا ضغط المستخدم B، نذهب للدالة
    CALL PAUSE_GAME

LOOP_BACK:
    JMP GAME_LOOP

; =====================================================
; رسم السفينة الأم - منطق محسن
; =====================================================
DRAW_MOTHER_SHIP_ENTRY:
    MOV R0, 0           ; الإحداثي X الابتدائي
    MOV R1, 120         ; الإحداثي Y الثابت
    LDI DAMAGE_TIMER
    LD  R4, I           ; تحميل مؤقت الضرر في R4 للاستخدام المتكرر

; --- 1. رسم الحافة الأولى (Edge 1) ---
    CMP R4, 1
    JLT .NORMAL_E1      ; إذا لم يوجد ضرر، ارسم العادي
    LDI MOTHER_SHIP_TILE1_DAMAGE
    JMP .DO_DRAW_E1
.NORMAL_E1:
    LDI MOTHER_SHIP_TILE1
.DO_DRAW_E1:
    CALL DRAW_MOTHER_SHIP

; --- 2. حلقة رسم جسم السفينة (Body Loop) ---
DRAW_BODY_LOOP:
    ADD R0, 8           ; الانتقال للخانة التالية
    
    ; اختيار التايل المناسب (ضرر أو عادي)
    CMP R4, 1
    JLT .NORMAL_BODY
    LDI MOTHER_SHIP_TILE2_DAMAGE
    JMP .DO_DRAW_BODY
.NORMAL_BODY:
    LDI MOTHER_SHIP_TILE2
.DO_DRAW_BODY:
    CALL DRAW_MOTHER_SHIP

    ; منطق العداد (مدمج بدلاً من التكرار)
    LDI LOOP_DRAW_TILES
    LD  R3, I
    CMP R3, 13
    JEQ DRAW_EDGE2_PREP ; إذا وصلنا لـ 13، ننتقل للحافة الأخيرة
    INC R3
    ST  I, R3
    JMP DRAW_BODY_LOOP

; --- 3. رسم الحافة الأخيرة (Edge 2) ---
DRAW_EDGE2_PREP:
    ADD R0, 8
    CMP R4, 1
    JLT .NORMAL_E2
    
    ; حالة الضرر في الحافة الأخيرة
    LDI MOTHER_SHIP_TILE1_REV_DAMAGE
    CALL DRAW_MOTHER_SHIP
    
    ; تحديث مؤقت الضرر (نقص القيمة)
    LDI DAMAGE_TIMER
    DEC R4
    ST  I, R4
    RET

.NORMAL_E2:
    LDI MOTHER_SHIP_TILE1_REV
    CALL DRAW_MOTHER_SHIP
    RET

; --- الدالة المساعدة للرسم ---
DRAW_MOTHER_SHIP:
    DRAW R0, R1, 8
    RET
	
DRAW_BACKGROUND:
    ; --- 1. التحقق من العداد RD وتصفيره إذا وصل لـ 10 ---
    LDI STARS_AN
	LD R2, I
	CMP R2, 10
    JLT  START_LOGIC    ; إذا كان أقل من 10 أكمل
    MOV R2, 0          ; إذا وصل لـ 10 أو أكثر، صفّره
	ST I, R2
START_LOGIC:
    ; --- 2. تحميل الإحداثيات مرة واحدة فقط ---
    LDI X_STARS
    LD  R0, I
    LDI Y_STARS
    LD  R1, I

    ; --- 3. اختيار التايل (منطق مدمج لتقليل الـ CMP) ---
    ; سنبحث عن الحالات الخاصة لـ Tile 2 و Tile 3 أولاً، والباقي سيذهب لـ Tile 1
    
    ; فحص Tile 2 (الحالات: 3, 4, 7, 8)
    LDI STARS_AN
	LD R2, I
	CMP R2, 3
    JEQ SET_TILE2
    CMP R2, 4
    JEQ SET_TILE2
    CMP R2, 7
    JEQ SET_TILE2
    CMP R2, 8
    JEQ SET_TILE2

    ; فحص Tile 3 (الحالات: 5, 6)
    CMP R2, 5
    JEQ SET_TILE3
    CMP R2, 6
    JEQ SET_TILE3

    ; الافتراضي (Default) هو Tile 1 (الحالات: 0, 1, 2, 9)
    LDI STAR_TILE1
    JMP DRAW_SEQUENCE

SET_TILE2:
    LDI STAR_TILE2
    JMP DRAW_SEQUENCE

SET_TILE3:
    LDI STAR_TILE3

; --- 4. مرحلة الرسم (التدفق المباشر) ---
DRAW_SEQUENCE:
    CALL DRAW_STAR      ; Star 1
    ADD  R0, 120    
    CALL DRAW_STAR      ; Star 2
    SUB  R0, 80     
    ADD  R1, 8      
    CALL DRAW_STAR      ; Star 3
    ADD  R0, 56     
    ADD  R1, 16     
    CALL DRAW_STAR      ; Star 4
    SUB  R0, 96     
    ADD  R1, 16     
    CALL DRAW_STAR      ; Star 5
    ADD  R0, 40     
    ADD  R1, 24     
    CALL DRAW_STAR     ; Star 6
    ADD  R0, 72     
    ADD  R1, 8      
    CALL DRAW_STAR      ; Star 7
    SUB  R0, 112        
    ADD  R1, 8      
    CALL DRAW_STAR      ; Star 8
    ADD  R0, 72     
    ADD  R1, 24     
    CALL DRAW_STAR      ; Star 9
    ADD  R0, 112            
    ADD  R1, 16
    CALL DRAW_STAR      ; Star 10
; --- 6. التحديث النهائي (بدون إعادة تحميل العناوين) ---
    ; R1 يحتوي حالياً على آخر قيمة لـ Y بعد الإضافات، 
    ; لكننا نحتاج لزيادة الأصلية المخزنة في الذاكرة.
    LDI Y_STARS
    LD  R1, I
    INC R1
    ST  I, R1      ; تحديث Y_STARS
    
	; التحقق من زيادة السرعة (إذا كان RA=1 أو السكور > 10)
    LDI FLAG_HARD
	LD R0, I
	CMP R0, 1
    JEQ APPLY_SPEED_STARS   ; إذا تم تفعيل العلم مسبقاً، زد السرعة
    
    LDI SCORE
    LD  R3, I
    CMP R3, 10
    JLE SKIP_SPEED_STARS    ; إذا السكور <= 10، لا تزد السرعة

APPLY_SPEED_STARS:
	LDI Y_STARS
    LD  R1, I
    INC R1
    ST  I, R1      ; تحديث Y_STARS

SKIP_SPEED_STARS:
	LDI STARS_AN
	LD R2, I 
	INC R2         ; تحديث العداد
    ST I, R2
	RET

DRAW_STAR:
	DRAW R0, R1, 8
	RET

; =====================================================
; منطق شاشات النهاية (الفوز والخسارة)
; =====================================================

; --- دالة موحدة لعرض الشاشة النهائية ---
END_SCREEN:
    CLS
    LD_DT 30
    CALL DALY
	
    ; رسم التاج (TAGE)
    LDI TAGE_X
    LD  R0, I
    LDI TAGE_Y
    LD  R1, I
    
	LDI LIVES
	LD R2, I
	CMP R2, 0
	JEQ LOSE           ; استعادة شكل التاج المختار (فوز أو خسارة)
	
	LDI SCORE
	LD R2, I
	CMP R2, 20
	JEQ WIN           ; استعادة شكل التاج المختار (فوز أو خسارة)
DRAW_END_SCREEN:
    DRAW R0, R1, 8

    LD_DT 20
    CALL DALY

    ; طباعة الرسالة المختارة (الموجودة في R4)
    CALL PRINT_MESSAGE_COMMON

; --- حلقة انتظار الضغط على مفتاح (موحدة) ---
WAIT_FOR_INPUT:
    LDI 0xE000
    LD  R2, I
    CMP R2, 0
    JEQ WAIT_FOR_INPUT  ; استمرار الحلقة حتى يتم الضغط على مفتاح

    LD_DT 40
    CALL DALY
    JMP MAIN            ; العودة للقائمة الرئيسية

WIN:
	LDI TAGE_WIN       ; تحميل شكل التاج الخاص بالخسارة
    JMP DRAW_END_SCREEN
LOSE:
    LDI TAGE_LOSE       ; تحميل شكل التاج الخاص بالخسارة
    JMP DRAW_END_SCREEN

; =====================================================
; دالة طباعة الرسائل الموحدة (Print Message Common)
; =====================================================
PRINT_MESSAGE_COMMON:
    MOV R6, 166         ; إعدادات الرسم الثابتة
    MOV R2, 160
    MOV R3, 60
    MOV R1, 0           ; العداد (Index)

.PRINT_LOOP:
    LDI LIVES
	LD R4, I
	CMP R4, 0
	JEQ YOULOSE          ; استعادة شكل التاج المختار (فوز أو خسارة)
	
	LDI SCORE
	LD R4, I
	CMP R4, 20
	JEQ YOUWIN           ; استعادة شكل التاج المختار (فوز أو خسارة)
    
YOUWIN:
	LDI msg_YOUWIN
	JMP continue
YOULOSE:
	LDI msg_YOULOSE
	
continue:	
	ADD_I, R1           ; الانتقال للحرف المطلوب
    LD  R0, [I]         ; تحميل قيمة الحرف

    CMP R0, 0           ; هل وصلنا لنهاية النص؟
    JEQ .DONE
    
    CALL draw_logic
    LD_DT 3
    CALL DALY
    INC R1              ; زيادة العداد
    JMP .PRINT_LOOP

.DONE:
    RET

; ---------------------------------
; دالة التوقف PAUSE_GAME المصححة
; ---------------------------------
PAUSE_GAME:
    ; 1. انتظر حتى يرفع اللاعب إصبعه عن زر B أولاً (منع الخروج الفوري)
RELEASE_WAIT_1:
    LDI 0xE000
    LD R0, I
    AND R0, 0x20
    CMP R0, 0x20
    JEQ RELEASE_WAIT_1

    ; 2. حلقة التوقف (تظل هنا حتى يضغط B مرة أخرى)
PAUSE_WAIT_FOR_PRESS:
    LDI 0xE000
    LD R0, I
    AND R0, 0x20
    CMP R0, 0x20
    JNE PAUSE_WAIT_FOR_PRESS

    ; 3. انتظر حتى يرفع اللاعب إصبعه مرة ثانية قبل العودة للعب
RELEASE_WAIT_2:
    LDI 0xE000
    LD R0, I
    AND R0, 0x20
    CMP R0, 0x20
    JEQ RELEASE_WAIT_2

    RET

DALY:
	LD_R_DT R8
	CMP R8, 0
	JGT DALY
	RET
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
; --- محرك الرسم التكستي الذكي ---
draw_logic:
	MOV R4, 10
	CMP R0, R4
	JNE chk_space
	JMP do_newline
chk_space:
	CMP R0, 0x20
	JNE chk_numeric
	ADD R2, 4
	JMP check_wrap
chk_numeric:
	MOV R4, 0x30
	CMP R0, R4
	JLT chk_symbol
	MOV R4, 0x3A
	CMP R0, R4
	JLT draw_num
	JMP chk_upper
draw_num:
	MOV R5, R0
	SUB R5, 0x30
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	LDI font_num
	ADD_I R5
	DRAW R2, R3, 8
	ADD R2, 9
	JMP check_wrap
chk_upper:
	MOV R4, 0x41
	CMP R0, R4
	JLT chk_symbol
	MOV R4, 0x5B
	CMP R0, R4
	JLT draw_upper
	JMP chk_lower
draw_upper:
	MOV R5, R0
	SUB R5, 0x41
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	LDI font_upper
	ADD_I R5
	DRAW R2, R3, 8
	ADD R2, 9
	JMP check_wrap
chk_lower:
	MOV R4, 0x61
	CMP R0, R4
	JLT chk_symbol
	MOV R4, 0x7B
	CMP R0, R4
	JLT draw_lower
	RET
draw_lower:
	MOV R5, R0
	SUB R5, 0x41
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	ADD R5, R5
	LDI font_lower
	ADD_I R5
	DRAW R2, R3, 8
	ADD R2, 9
	JMP check_wrap
chk_symbol:
	MOV R4, 0x2C
	CMP R0, R4
	JEQ draw_comma
	MOV R4, 0x2E
	CMP R0, R4
	JEQ draw_dot
	MOV R4, 0x21
	CMP R0, R4
	JEQ draw_excl
	MOV R4, 0x3F
	CMP R0, R4
	JEQ draw_q
draw_comma:
	LDI spr_comma
	JMP render_4x4
draw_dot:
	LDI spr_dot
	JMP render_4x4
draw_excl:
	LDI spr_excl
	JMP render_8x8_fixed
draw_q:
	LDI spr_q
	JMP render_8x8_fixed
render_8x8_fixed:
	DRAW R2, R3, 8
	ADD R2, 9
	JMP check_wrap
render_4x4:
	MOV R4, R3
	ADD R4, 4
	DRAW R2, R4, 4
check_wrap:
	MOV R4, 58
	CMP R2, R4
	JLT do_newline
	RET
do_newline:
	MOV R2, R6
	ADD R3, 10
	RET

; --- رسائل النص والخطوط الداتا ---
msg_YOUWIN:  
 DB 0x59, 0x4F, 0x55, 0x20, 0x57, 0x49, 0x4E, 0x00
msg_YOULOSE:
 DB 0x59, 0x4F, 0x55, 0x20, 0x4C, 0x4F, 0x53, 0x45
spr_comma:
 DB 0x00, 0x00, 0x00, 0x00, 0x0C, 0x00, 0x30, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
spr_dot:  
 DB 0x00, 0x00, 0x00, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
spr_excl: 
 DB 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x00, 0x00, 0x03, 0xC0, 0x03, 0xC0
spr_q:    
 DB 0x0F, 0xF0, 0x3C, 0x3C, 0x00, 0x3C, 0x00, 0xF0, 0x03, 0xC0, 0x00, 0x00, 0x03, 0xC0, 0x03, 0xC0

font_num:
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0xFC, 0x3F, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0 ; 0
DB 0x03, 0xC0, 0x0F, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x3F, 0xFC ; 1
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x00, 0x3C, 0x00, 0xF0, 0x03, 0xC0, 0x0F, 0x00, 0x3C, 0x00, 0x3F, 0xFC ; 2
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x00, 0x3C, 0x03, 0xF0, 0x00, 0x3C, 0x00, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0 ; 3
DB 0x00, 0xF0, 0x03, 0xF0, 0x0F, 0xF0, 0x3C, 0xF0, 0xF0, 0xF0, 0x3F, 0xFC, 0x00, 0xF0, 0x00, 0xF0 ; 4
DB 0x3F, 0xFC, 0x3C, 0x00, 0x3C, 0x00, 0x3F, 0xF0, 0x00, 0x3C, 0x00, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0 ; 5
DB 0x03, 0xF0, 0x0F, 0x00, 0x3C, 0x00, 0x3F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0 ; 6
DB 0x3F, 0xFC, 0x00, 0x3C, 0x00, 0xF0, 0x03, 0xC0, 0x0F, 0x00, 0x0F, 0x00, 0x0F, 0x00, 0x0F, 0x00 ; 7
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0 ; 8
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xFC, 0x00, 0x3C, 0x00, 0xF0, 0x0F, 0xC0 ; 9

font_upper:
DB 0x03, 0xC0, 0x0F, 0xF0, 0x3C, 0x3C, 0x3F, 0xFC, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00 ; A
DB 0x3F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3F, 0xF0, 0x00, 0x00 ; B
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x3C, 0x0F, 0xF0, 0x00, 0x00 ; C
DB 0x3F, 0xC0, 0x3C, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0xF0, 0x3F, 0xC0, 0x00, 0x00 ; D
DB 0x3F, 0xFC, 0x3C, 0x00, 0x3C, 0x00, 0x3F, 0xF0, 0x3C, 0x00, 0x3C, 0x00, 0x3F, 0xFC, 0x00, 0x00 ; E
DB 0x3F, 0xFC, 0x3C, 0x00, 0x3C, 0x00, 0x3F, 0xF0, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x00, 0x00 ; F
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x00, 0x3C, 0xFC, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x00, 0x00 ; G
DB 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3F, 0xFC, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00 ; H
DB 0x0F, 0xF0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x0F, 0xF0, 0x00, 0x00 ; I
DB 0x03, 0xFC, 0x00, 0xF0, 0x00, 0xF0, 0x00, 0xF0, 0x00, 0xF0, 0xF0, 0xF0, 0x3F, 0xC0, 0x00, 0x00 ; J
DB 0x3C, 0x3C, 0x3C, 0xF0, 0x3F, 0xC0, 0x3F, 0x00, 0x3F, 0xC0, 0x3C, 0xF0, 0x3C, 0x3C, 0x00, 0x00 ; K
DB 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x3F, 0xFC, 0x00, 0x00 ; L
DB 0xF0, 0x0F, 0xFC, 0x3F, 0xFF, 0xFF, 0xF3, 0xCF, 0xF0, 0x0F, 0xF0, 0x0F, 0xF0, 0x0F, 0x00, 0x00 ; M
DB 0x3C, 0x3C, 0x3F, 0x3C, 0x3F, 0xFC, 0x3F, 0xFC, 0x3C, 0xFC, 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00 ; N
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x00, 0x00 ; O
DB 0x3F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3F, 0xF0, 0x3C, 0x00, 0x3C, 0x00, 0x3C, 0x00, 0x00, 0x00 ; P
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0xF0, 0x0F, 0x3C, 0x00, 0x00 ; Q
DB 0x3F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x3F, 0xF0, 0x3F, 0xC0, 0x3C, 0xF0, 0x3C, 0x3C, 0x00, 0x00 ; R
DB 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x00, 0x0F, 0xF0, 0x00, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x00, 0x00 ; S
DB 0x3F, 0xFC, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x00, 0x00 ; T
DB 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x00, 0x00 ; U
DB 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x03, 0xC0, 0x00, 0x00 ; V
DB 0xF0, 0x0F, 0xF0, 0x0F, 0xF0, 0x0F, 0xF0, 0x0F, 0xF3, 0xCF, 0xFF, 0xFF, 0xFC, 0x3F, 0xF0, 0x0F ; W
DB 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x03, 0xC0, 0x0F, 0xF0, 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00 ; X
DB 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x3C, 0x0F, 0xF0, 0x03, 0xC0, 0x03, 0xC0, 0x03, 0xC0, 0x00, 0x00 ; Y
DB 0x3F, 0xFC, 0x00, 0x3C, 0x00, 0xF0, 0x03, 0xC0, 0x0F, 0x00, 0x3C, 0x00, 0x3F, 0xFC, 0x00, 0x00 ; Z