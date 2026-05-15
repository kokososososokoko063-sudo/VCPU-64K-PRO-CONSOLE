JMP MAIN

X_STARS:
	DB 0
Y_STARS:
	DB 0

INT:
	MOV R0, 0
	LDI X_STARS
	ST I, R0
	LDI Y_STARS
	ST I, R0
	
MAIN:
	CLS
	LDI X_STARS
	LD R0, I
	LDI Y_STARS
	LD R1, I
	CMP RD, 10
	JNE CMP_tile
RD_0:
	MOV RD, 0
	
CMP_tile:
    CMP RD, 0        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE1_A
	CMP RD, 1        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE1_B
	CMP RD, 3        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE2_A
	CMP RD, 4        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE2_B
	CMP RD, 5        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE3_A
	CMP RD, 6        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE3_B
	CMP RD, 7        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE2_C
	CMP RD, 8        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE2_D
	CMP RD, 9        ; تحميل شكل البلاطة
    JEQ DRAW_STAR_TILE1_C

DRAW_STAR_TILE1_A:
DRAW_STAR_TILE1_B:
DRAW_STAR_TILE1_C:
	LDI STAR_TILE1
	JMP STAR1
	
DRAW_STAR_TILE2_A:
DRAW_STAR_TILE2_B:
DRAW_STAR_TILE2_C:
DRAW_STAR_TILE2_D:
	LDI STAR_TILE2
	JMP STAR1
	
DRAW_STAR_TILE3_A:
DRAW_STAR_TILE3_B:
DRAW_STAR_TILE3_C:
DRAW_STAR_TILE3_D:
	LDI STAR_TILE3

STAR1:	
	DRAW R0, R1, 8
STAR2:	
	ADD R0, 120 	
	DRAW R0, R1, 8
STAR3:
	SUB R0, 80		
	ADD R1, 8		
	DRAW R0, R1, 8
STAR4:
	ADD R0, 56		
	ADD R1, 16		
	DRAW R0, R1, 8	
STAR5:
	SUB R0, 96		
	ADD R1, 16		
	DRAW R0, R1, 8	
STAR6:
	ADD R0, 40		
	ADD R1, 24		
	DRAW R0, R1, 8	
STAR7:
	ADD R0, 72		
	ADD R1, 8		
	DRAW R0, R1, 8
STAR8:
	SUB R0, 112		
	ADD R1, 8		
	DRAW R0, R1, 8
STAR9:
	ADD R0, 72		
	ADD R1, 24		
	DRAW R0, R1, 8
STAR10:
	ADD R0, 112			
	ADD R1, 16
	DRAW R0, R1, 8
	
WAIT_TIMER_STEP:
    LD_R_DT R0
    CMP R0, 0
    JGT WAIT_TIMER_STEP
    LD_DT 1
	
	LDI X_STARS
	LD R0, I
	LDI Y_STARS
	LD R1, I
	
	LDI Y_STARS
	LD R1, I
	INC R1
	ST I, R1
	INC RD
	JMP MAIN

STAR_TILE1:
	DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
STAR_TILE2:
	DB 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x0B, 0x80, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
STAR_TILE3:
	DB 0x00, 0x00, 0x01, 0x00, 0x06, 0x40, 0x1B, 0x90, 0x06, 0x40, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00