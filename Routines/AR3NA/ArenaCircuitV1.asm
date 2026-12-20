; AR3NA Circuit. NESmaker 4.5.9 project base target, assembled with ASM6.
; One NROM-128 bank, original exported CHR, software room collision grid.
 .db "NES",$1a,1,1,1,0,0,0,0,0,0,0,0,0
 .org $c000
mode=$00
ring=$01
joy=$02
edges=$03
tick=$04
ready=$05
hearts=$06
pulse=$07
foes=$08
reload=$09
guard=$0a
delay=$0b
flash=$0c
seed=$0d
p=$10
idx=$12
row=$13
col=$14
tile=$15
tmp=$16
xx=$17
yy=$18
oam=$19
baseTile=$1a
attr=$1b
flip=$1c
slot=$1d
phase=$1e
snd=$1f
mx=$20
my=$21
hits=$a0
saveX=$23
saveY=$24
perfect=$25
travel=$26
walking=$27
expert=$28
posX=$40
posY=$50
dir=$60
life=$70
timer=$80
cool=$90
grid=$0400
reset:
 sei
 cld
 ldx #$ff
 txs
 inx
 stx $2000
 stx $2001
 stx $4010
 lda #$40
 sta $4017
 jsr vblank
 lda #0
 tax
clearRam:
 sta $00,x
 sta $0200,x
 sta $0400,x
 inx
 bne clearRam
 jsr vblank
 lda #3
 sta $4015
 lda #$41
 sta seed
 jsr title
main:
 lda ready
 beq main
 lda #0
 sta ready
 sta $2003
 lda #2
 sta $4014
 lda mode
 beq noHud
 cmp #4
 bcs noHud
 jsr hud
noHud:
 jsr scroll
 jsr input
 jsr soundTick
 lda mode
 cmp #1
 beq play
 cmp #2
 beq pause
 cmp #3
 beq victory
 lda edges
 and #$20
 beq checkStart
 lda mode
 bne leaveRing
 lda expert
 eor #1
 sta expert
 lda #$72
 jsr fx
leaveRing:
 jsr title
 jmp main
checkStart:
 lda edges
 and #$10
 beq main
 lda mode
 cmp #5
 bne retry
 jsr title
 jmp main
retry:
 jsr beginRing
 jmp main
pause:
 lda edges
 and #$10
 beq main
 lda #1
 sta mode
 jmp main
victory:
 dec delay
 bne main
 inc ring
 lda ring
 cmp #16
 bcc retry
 lda #5
 sta mode
 lda #<WinText
 ldy #>WinText
 jsr card
 jmp main
play:
 lda edges
 and #$10
 beq run
 lda #2
 sta mode
 jmp main
run:
 inc tick
 jsr player
 jsr enemies
 jsr bullets
 jsr draw
 lda foes
 bne notClear
 lda hearts
 cmp #4
 bne noAward
 inc perfect
noAward:
 lda #3
 sta mode
 lda #80
 sta delay
 lda #$68
 jsr fx
 jmp main
notClear:
 lda hearts
 bne next
 lda #4
 sta mode
 lda #<LostText
 ldy #>LostText
 jsr card
next:
 jmp main
nmi:
 inc ready
 rti
irq:
 rti
vblank:
 bit $2002
 bpl vblank
 rts
scroll:
 lda #0
 sta $2005
 sta $2005
 rts
input:
 lda joy
 eor #$ff
 sta edges
 lda #1
 sta $4016
 sta joy
 lsr a
 sta $4016
readPad:
 lda $4016
 lsr a
 rol joy
 bcc readPad
 lda joy
 and edges
 sta edges
 rts
title:
 lda #0
 sta mode
 sta ring
 sta perfect
 lda #<TitleText
 ldy #>TitleText
card:
 sta p
 sty p+1
 jsr black
 jsr print
 lda mode
 bne finalCheck
 lda #$23
 sta $2006
 lda #$09
 sta $2006
 ldx #0
selectMode:
 lda expert
 beq normalMode
 lda ExpertText,x
 jmp nextLetter
normalMode:
 lda NormalText,x
nextLetter:
 sta $2007
 inx
 cpx #14
 bcc selectMode
 jmp cardDone
finalCheck:
 cmp #5
 bne cardDone
 lda #$22
 sta $2006
 lda #$96
 sta $2006
 lda perfect
 cmp #10
 bcc oneDigit
 sbc #10
 ldx #$d1
 bne scoreTens
oneDigit:
 ldx #$d0
scoreTens:
 stx $2007
 ora #$d0
 sta $2007
cardDone:
 jmp display
black:
 lda #0
 sta $2000
 sta $2001
 sta ready
 jsr hide
 bit $2002
 lda #$20
 sta $2006
 lda #0
 sta $2006
 ldx #3
 ldy #0
 lda #$c0
fillPage:
 sta $2007
 iny
 bne fillPage
 dex
 bne fillPage
fillTail:
 sta $2007
 iny
 cpy #192
 bne fillTail
 lda #0
fillAttr:
 sta $2007
 iny
 bne fillAttr
 lda #$3f
 sta $2006
 lda #0
 sta $2006
 ldx #0
palLoop:
 lda palette,x
 sta $2007
 inx
 cpx #32
 bne palLoop
 lda #$23
 sta $2006
 lda #$c0
 sta $2006
 lda mode
 cmp #1
 beq arenaZone
 ldx #0
loadCardAttr:
 lda CardAttr,x
 sta $2007
 inx
 cpx #64
 bne loadCardAttr
 rts
arenaZone:
 ldx ring
 lda ArtLo,x
 sta p
 lda ArtHi,x
 sta p+1
 ldy #176
zoneAttr:
 lda (p),y
 sta $2007
 iny
 cpy #240
 bne zoneAttr
 lda #$3f
 sta $2006
 lda #0
 sta $2006
 lda ring
 and #$0c
 asl a
 asl a
 tax
 ldy #16
zoneColor:
 lda ZoneColors,x
 sta $2007
 inx
 dey
 bne zoneColor
blackDone:
 rts
display:
 jsr vblank
 lda #0
 sta $2003
 sta ready
 lda #2
 sta $4014
 jsr scroll
 lda #$88
 sta $2000
 lda #$1e
 sta $2001
 rts
print:
 ldy #0
printRun:
 lda (p),y
 beq printed
 sta $2006
 iny
 lda (p),y
 sta $2006
 iny
 lda (p),y
 tax
 iny
printChar:
 lda (p),y
 sta $2007
 iny
 dex
 bne printChar
 tya
 clc
 adc p
 sta p
 bcc samePage
 inc p+1
samePage:
 ldy #0
 jmp printRun
printed:
 rts
beginRing:
 lda #1
 sta mode
 jsr black
 ldx ring
 lda GridLo,x
 sta p
 lda GridHi,x
 sta p+1
 ldy #0
loadGrid:
 lda (p),y
 sta grid+$30,y
 iny
 cpy #176
 bne loadGrid
 lda ArtLo,x
 sta p
 lda ArtHi,x
 sta p+1
 lda #$20
 sta $2006
 lda #$c0
 sta $2006
 lda #0
 sta row
line:
 lda row
 lsr a
 asl a
 asl a
 asl a
 asl a
 tay
 lda #16
 sta col
meta:
 lda (p),y
 sta tile
 lda row
 and #1
 beq topTile
 inc tile
 inc tile
topTile:
 lda tile
 sta $2007
 clc
 adc #1
 sta $2007
 iny
 dec col
 bne meta
 inc row
 lda row
 cmp #22
 bcc line
 lda #<HudText
 sta p
 lda #>HudText
 sta p+1
 jsr print
 ldx #$65
 lda #0
wipe:
 sta posX,x
 dex
 bpl wipe
 sta tick
 sta reload
 sta walking
 sta flash
 lda #65
 sta guard
 lda #4
 sta hearts
 lda #2
 sta pulse
 lda ring
 cmp #8
 bcc basePulse
 inc pulse
basePulse:
 lda expert
 beq fullCharge
 dec pulse
fullCharge:
 lda #120
 sta posX
 lda #200
 sta posY
 lda #1
 sta dir
 ldy ring
 ldx roster,y
 stx foes
spawn:
 lda originsX-1,x
 sta posX,x
 lda originsY-1,x
 sta posY,x
 lda #2
 cpy #8
 bcc normal
 lda #3
normal:
 clc
 adc expert
 sta life,x
 txa
 asl a
 asl a
 asl a
 adc #24
 sta timer,x
 asl a
 sta cool,x
 dex
 bne spawn
 tya
 and #3
 cmp #3
 bne noBoss
 tya
 lsr a
 lsr a
 clc
 adc #7
 adc expert
 adc expert
 sta life+1
noBoss:
 jsr hud
 jsr draw
 jmp display
hud:
 bit $2002
 lda #$20
 sta $2006
 lda #$47
 sta $2006
 lda ring
 clc
 adc #1
 cmp #10
 bcc ones
 sbc #10
 ldx #$d1
 bne tens
ones:
 ldx #$d0
tens:
 stx $2007
 ora #$d0
 sta $2007
 lda #$20
 sta $2006
 lda #$4f
 sta $2006
 ldx #0
hpBar:
 lda #$cb
 cpx hearts
 bcc heartWrite
 lda #$cc
heartWrite:
 sta $2007
 inx
 cpx #4
 bcc hpBar
 lda #$20
 sta $2006
 lda #$5c
 sta $2006
 lda pulse
 ora #$d0
 sta $2007
 lda #$20
 sta $2006
 lda #$87
 sta $2006
 lda foes
 ora #$d0
 sta $2007
 lda #$20
 sta $2006
 lda #$90
 sta $2006
 lda mode
 cmp #2
 beq isPaused
 cmp #3
 beq isClear
 lda ring
 and #3
 cmp #3
 bne named
 lda tick
 and #$80
 beq named
 lda #<BossText
 ldy #>BossText
 jsr writeStatus
 lda #$20
 sta $2006
 lda #$99
 sta $2006
 ldx #$d0
 lda life+1
 cmp #10
 bcc bossDigit
 sbc #10
 inx
bossDigit:
 stx $2007
 ora #$d0
 sta $2007
 rts
named:
 lda ring
 asl a
 asl a
 sta tmp
 asl a
 clc
 adc tmp
 tax
 ldy #12
nameLoop:
 lda Names,x
 sta $2007
 inx
 dey
 bne nameLoop
 rts
isPaused:
 lda #<Paused
 ldy #>Paused
 jmp writeStatus
isClear:
 lda hearts
 cmp #4
 bne plainClear
 lda #<PerfectText
 ldy #>PerfectText
 jmp writeStatus
plainClear:
 lda #<ClearText
 ldy #>ClearText
writeStatus:
 sta p
 sty p+1
 ldy #0
statusLoop:
 lda (p),y
 sta $2007
 iny
 cpy #12
 bne statusLoop
 rts
player:
 lda guard
 beq protected
 dec guard
protected:
 lda reload
 beq loaded
 dec reload
loaded:
 lda flash
 beq noFlash
 dec flash
noFlash:
 ldx #0
 stx walking
 lda joy
 and #3
 beq verticalPad
 cmp #3
 beq verticalPad
 clc
 adc #1
 sta dir
 inc walking
 jsr step
verticalPad:
 lda joy
 and #12
 beq speedCheck
 cmp #12
 beq speedCheck
 lsr a
 lsr a
 sec
 sbc #1
 sta dir
 inc walking
 jsr step
speedCheck:
 lda walking
 cmp #1
 bne shoot
 lda tick
 and #1
 beq shoot
 jsr step
shoot:
 lda joy
 bpl special
 lda reload
 bne special
 ldx #6
freeBolt:
 lda life,x
 beq fire
 inx
 cpx #10
 bne freeBolt
 jmp special
fire:
 lda ring
 lsr a
 lsr a
 eor #$ff
 clc
 adc #11
 sta reload
 lda #$34
 jsr fx
 ldy #0
 jsr launch
special:
 lda edges
 and #$40
 beq playerDone
 lda pulse
 beq playerDone
 dec pulse
 lda #$f2
 jsr fx
 lda #18
 sta flash
 lda #40
 sta guard
 lda #0
 ldx #14
erase:
 sta life,x
 dex
 cpx #9
 bne erase
 ldx #5
sweep:
 lda life,x
 beq skipSweep
 lda posX,x
 sec
 sbc posX
 jsr absval
 cmp #73
 bcs skipSweep
 lda posY,x
 sec
 sbc posY
 jsr absval
 cmp #73
 bcs skipSweep
 jsr damage
skipSweep:
 dex
 bne sweep
playerDone:
 rts
launch:
 lda posX,y
 sta posX,x
 lda posY,y
 sta posY,x
 lda dir,y
 sta dir,x
 lda #1
 sta life,x
 rts
damage:
 dec life,x
 bne survived
 dec foes
survived:
 rts
; Object coordinates track the center of the collision box.
step:
 ldy dir,x
 lda posX,x
 clc
 adc dx,y
 sta mx
 lda posY,x
 clc
 adc dy,y
 sta my
 cpx #6
 bcs point
 lda mx
 sec
 sbc #5
 sta xx
 lda my
 sec
 sbc #5
 sta yy
 jsr blocked
 bne stop
 lda mx
 clc
 adc #5
 sta xx
 jsr blocked
 bne stop
 lda my
 clc
 adc #5
 sta yy
 jsr blocked
 bne stop
 lda mx
 sec
 sbc #5
 sta xx
 jmp check
point:
 lda mx
 sta xx
 lda my
 sta yy
check:
 jsr blocked
 bne stop
 lda mx
 sta posX,x
 lda my
 sta posY,x
 clc
 rts
stop:
 sec
 rts
blocked:
 lda xx
 lsr a
 lsr a
 lsr a
 lsr a
 sta tmp
 lda yy
 and #$f0
 ora tmp
 tay
 lda grid,y
 rts
random:
 lda seed
 asl a
 bcc keepSeed
 eor #$1d
keepSeed:
 sta seed
 rts
enemies:
 ldx #1
enemyLoop:
 lda life,x
 beq passive
 lda flash
 beq pursue
passive:
 jmp enemyNext
pursue:
 dec timer,x
 bne cruising
 jsr random
 and #31
 adc #20
 sta timer,x
 jsr random
 and #7
 cmp #4
 bcc chooseDir
 jsr aim
chooseDir:
 sta dir,x
cruising:
 lda tick
 and #1
 beq patrol
 lda ring
 cmp #8
 bcc contact
 lda tick
 and #2
 bne contact
patrol:
 jsr step
 bcc contact
 lda #1
 sta timer,x
contact:
 ldy #0
 jsr overlap
 bcs keepFiring
 jsr hurt
keepFiring:
 dec cool,x
 bne enemyNext
 txa
 tay
 clc
 adc #9
 tax
 lda life,x
 bne busy
 jsr launch
 tya
 tax
 jsr aim
 sta dir+9,x
 jmp resetShot
busy:
 tya
 tax
resetShot:
 ldy ring
 lda rates,y
 sec
 sbc expert
 sta cool,x
 lda expert
 beq rateDone
 lda cool,x
 sec
 sbc #10
 sta cool,x
rateDone:
 cpx #1
 bne enemyNext
 tya
 and #3
 cmp #3
 bne enemyNext
 lsr cool,x
enemyNext:
 inx
 cpx #6
 bcs allEnemies
 jmp enemyLoop
allEnemies:
 rts
aim:
 lda posX,x
 sec
 sbc posX
 jsr absval
 sta tmp
 lda posY,x
 sec
 sbc posY
 jsr absval
 cmp tmp
 bcs vertical
 lda posX,x
 cmp posX
 lda #2
 adc #0
 rts
vertical:
 lda posY,x
 cmp posY
 lda #0
 adc #0
 rts
absval:
 bcs positive
 eor #$ff
 clc
 adc #1
positive:
 rts
overlap:
 lda posX,x
 sec
 sbc posX,y
 clc
 adc #10
 cmp #21
 bcs miss
 lda posY,x
 sec
 sbc posY,y
 clc
 adc #11
 cmp #23
miss:
 rts
hurt:
 lda guard
 bne immune
 dec hearts
 lda #82
 sta guard
 lda #$ed
 jsr fx
immune:
 rts
bullets:
 ldx #6
bulletLoop:
 lda life,x
 beq bulletNext
 jsr step
 bcs vanish
 cpx #10
 bcs hostile
 jsr step
 bcs vanish
 jsr step
 bcs vanish
 ldy #1
targetLoop:
 lda life,y
 beq targetNext
 jsr overlap
 bcs targetNext
 stx slot
 tya
 tax
 jsr damage
 lda #$88
 jsr fx
 lda #5
 sta hits,x
 ldx slot
 jmp vanish
targetNext:
 iny
 cpy #6
 bcc targetLoop
 jmp bulletNext
hostile:
 lda ring
 cmp #4
 bcc testPlayer
 lda tick
 and #1
 bne testPlayer
 jsr step
 bcs vanish
testPlayer:
 ldy #0
 jsr overlap
 bcs bulletNext
 jsr hurt
vanish:
 lda #0
 sta life,x
bulletNext:
 inx
 cpx #15
 bcc bulletLoop
 rts
hide:
 lda #$ff
 ldy #0
hideLoop:
 sta $0200,y
 iny
 iny
 iny
 iny
 bne hideLoop
 rts
draw:
 jsr hide
 lda #0
 sta oam
 tax
 jsr drawActor
skipPlayer:
 ; Rotate enemy priority so a crowded scanline never hides one actor indefinitely.
 lda tick
 and #3
 tax
 inx
 lda #5
 sta travel
drawMonkeys:
 lda life,x
 beq skipMonkey
 jsr drawActor
skipMonkey:
 inx
 cpx #6
 bcc wrapIndex
 ldx #1
wrapIndex:
 dec travel
 bne drawMonkeys
 ldx #6
 ldy oam
drawBolts:
 lda life,x
 beq skipBolt
 lda posY,x
 sec
 sbc #5
 sta $0200,y
 lda posX,x
 sec
 sbc #4
 sta $0203,y
 lda #12
 cpx #10
 adc #0
 sta $0201,y
 lda #0
 cpx #10
 adc #0
 sta $0202,y
 iny
 iny
 iny
 iny
skipBolt:
 inx
 cpx #15
 bcc drawBolts
 rts
drawActor:
 stx idx
 lda posX,x
 sec
 sbc #8
 sta xx
 lda posY,x
 sec
 sbc #16
 sta yy
 ldy dir,x
 lda facings,y
 sta baseTile
 lda flips,y
 sta flip
 sta attr
 cpx #0
 bne monsterPal
 lda guard
 and #4
 beq playerLit
 lda attr
 ora #3
 sta attr
playerLit:
 lda walking
 bne chooseFrame
 ldy #0
 jmp pose
monsterPal:
 lda baseTile
 ora #$80
 sta baseTile
 lda #1
 cpx #1
 bne setPal
 lda ring
 and #3
 cmp #3
 bne minion
 lda #2
 bne setPal
minion:
 lda #1
setPal:
 ldy flash
 beq lit
 lda #3
lit:
 ldy hits,x
 beq notHit
 dec hits,x
 lda #3
notHit:
 ora flip
 sta attr
chooseFrame:
 lda tick
 and #$18
 lsr a
 lsr a
 tay
pose:
 lda steps,y
 clc
 adc baseTile
 sta baseTile
 lda #3
 sta row
 ldy oam
parts:
 lda yy
 sta $0200,y
 sta $0204,y
 clc
 adc #8
 sta yy
 lda attr
 sta $0202,y
 sta $0206,y
 lda xx
 sta $0203,y
 clc
 adc #8
 sta $0207,y
 lda flip
 beq forward
 lda baseTile
 sta $0205,y
 clc
 adc #1
 sta $0201,y
 jmp pairDone
forward:
 lda baseTile
 sta $0201,y
 clc
 adc #1
 sta $0205,y
pairDone:
 lda baseTile
 clc
 adc #16
 sta baseTile
 tya
 clc
 adc #8
 tay
 dec row
 bne parts
 sty oam
 ldx idx
 rts
fx:
 sta $4002
 lda #$98
 sta $4000
 lda #0
 sta $4001
 lda #$09
 sta $4003
 lda #6
 sta snd
 rts
soundTick:
 lda snd
 beq music
 dec snd
 bne music
 lda #$90
 sta $4000
music:
 lda mode
 cmp #2
 beq silent
 inc phase
 lda phase
 and #$0f
 bne soundEnd
 lda phase
 lsr a
 lsr a
 lsr a
 lsr a
 tax
 lda melody,x
 sta $4006
 lda #$82
 sta $4004
 lda #0
 sta $4005
 lda #$11
 sta $4007
 rts
silent:
 lda #$90
 sta $4004
soundEnd:
 rts
palette:
 .db $0f,$11,$0c,$30,$0f,$2c,$11,$30,$0f,$06,$27,$30,$0f,$26,$16,$38
 .db $0f,$01,$21,$30,$0f,$06,$16,$37,$0f,$07,$27,$30,$0f,$00,$10,$30
dx: .db 0,0,1,$ff
dy: .db 1,$ff,0,0
facings: .db 0,48,6,6
flips: .db 0,0,0,$40
steps: .db 0,0,2,0,4,0,2,0
originsX: .db 120,40,216,24,232
originsY: .db 72,72,72,136,136
roster: .db 1,2,3,2,3,3,4,3,4,4,4,4,4,5,5,5
rates: .db 112,105,98,84,90,85,76,71,78,72,68,62,64,60,56,49
melody: .db $ab,$52,$1c,$52,$ab,$52,$00,$1c,$fd,$7c,$3f,$7c,$fd,$7c,$52,$3f
 .include "Routines\AR3NA\Rings.asm"
 .pad $fffa,$ff
 .dw nmi,reset,irq
 .incbin "Graphics\Backgrounds\BckCHR_00.chr"
 .include "Routines\AR3NA\Pattern.asm"
 .incbin "Graphics\Backgrounds\CHR_HudTiles.chr"
 .incbin "Graphics\Sprites\CHR_GameObjectTiles.chr"
 .incbin "Graphics\Sprites\Monster_0_00.chr"
