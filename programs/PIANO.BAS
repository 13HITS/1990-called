' Title: Piano
' Kind: Music
' About: A small piano on the keyboard, with a tune to hear.
' Keys: A to K play the white keys, W E T Y U the black ones. 1 plays a tune. Esc stops.
' Touch: Play the keys, or slide a finger over them. 1 plays a tune. Buttons: 1
DEFINT A-Z
DIM SHARED pitch!(12)
white$ = "ASDFGHJK"
black$ = "WE TYU"
order$ = "AWSEDFTGYHUJK"

FOR i = 0 TO 12
  pitch!(i) = 261.63 * 2 ^ (i / 12)
NEXT

SCREEN 9: PEN ON
LOCATE 3, 28: PRINT "Play with A S D F G H J K"
FOR i = 0 TO 7
  LINE (160 + i * 40, 90)-(196 + i * 40, 260), 15, BF
  COLOR 7: LOCATE 20, 23 + i * 5: PRINT MID$(white$, i + 1, 1)
NEXT
FOR i = 0 TO 5
  IF i <> 2 THEN LINE (186 + i * 40, 90)-(210 + i * 40, 190), 8, BF
NEXT

DO
  k$ = UCASE$(INKEY$)
  hit = PEN(0)                ' A finger plays where it comes down, and each key that it slides to
  IF hit OR PEN(3) = 0 THEN last$ = ""
  IF (hit OR PEN(3)) AND PEN(5) > 80 AND PEN(5) < 280 THEN
    now$ = MID$(SPACE$(4) + white$, PEN(4) \ 40 + 1, 1)
    IF POINT(PEN(4), PEN(5)) = 8 THEN now$ = MID$(black$, (PEN(4) - 186) \ 40 + 1, 1)
    IF now$ <> last$ THEN k$ = now$: last$ = now$: SOUND 100, 0
  END IF
  n = 0
  IF LEN(k$) = 1 THEN n = INSTR(order$, k$)
  IF n > 0 THEN
    SOUND pitch!(n - 1), 4
    LINE (160, 283)-(476, 293), 0, BF
    LINE (160 + (n - 1) * 24, 283)-(180 + (n - 1) * 24, 293), n + 1, BF
  END IF
  IF k$ = "1" THEN PLAY "MB T140 O3 L4 E E F G G F E D C C D E E. L8 D L2 D"
LOOP UNTIL k$ = CHR$(27)
