' Title: Banner
' Kind: Fun
' About: Your words in huge letters, running across the screen in six styles.
' Keys: Type words, Enter shows them. Up and Down: style. Left and Right: colors. < and > speed. Esc leaves.
' Touch: Tap to type your words, then press Enter. Tap Style, Colors or Speed to change it. Buttons: keyboard, enter

' TO TRY: change a letter in the DATA at the end, each X is one block of it.
' Or add colours: a name and nine numbers from 0 to 63 make a set.
DEFINT A-Z
CONST BLOCKW = 28, BLOCKH = 20  ' The size of a block of a letter
CONST ACROSS = 23               ' So many blocks fit into the width
CONST TOP = 56                  ' Where the letters begin
CONST SETS = 6, STYLES = 6
CONST LONGEST = 60              ' Letters that you can type
CONST ESC = 27

DIM SHARED glyph(33 TO 95, 5)   ' The columns of each letter: 7 bits, one a row
DIM SHARED wide(33 TO 95)
DIM SHARED strip(900), stripEnd ' The whole text as columns
DIM SHARED stripShade(900)      ' The colour of the letter that a column is from
DIM SHARED bit(6)
DIM SHARED colours(SETS, 9), setName$(SETS), styleName$(STYLES)
DIM SHARED style, colourSet, speed, tick&, position
DIM SHARED before(ACROSS, 6)    ' What the bulbs show now

SCREEN 9, , 1, 0
PEN ON                          ' A tap or a click arrives as the touch of a light pen
LoadFont
LoadColours
style = 1: colourSet = 1: speed = 3
SetColours
MakeStrip "HELLO! TYPE YOUR OWN WORDS AND PRESS ENTER"
position = 12 * BLOCKW          ' So that the first letters are there at once
DrawPanel
ShowInput ""
NewStyle

DO
  t# = TIMER
  k$ = INKEY$
  IF k$ = "" THEN IF PEN(0) THEN k$ = Tapped$
  DO WHILE k$ <> ""
    SELECT CASE k$
      CASE CHR$(0) + "H": style = (style + STYLES - 2) MOD STYLES + 1: NewStyle
      CASE CHR$(0) + "P": style = style MOD STYLES + 1: NewStyle
      CASE CHR$(0) + "K": colourSet = (colourSet + SETS - 2) MOD SETS + 1: SetColours
      CASE CHR$(0) + "M": colourSet = colourSet MOD SETS + 1: SetColours
      CASE "<": IF speed > 1 THEN speed = speed - 1: DrawPanel
      CASE ">": IF speed < 5 THEN speed = speed + 1: DrawPanel
      CASE CHR$(13)
        IF RTRIM$(words$) <> "" THEN
          MakeStrip RTRIM$(words$)
          words$ = ""
          ShowInput words$
          NewStyle
          SOUND 700, 1
        END IF
      CASE CHR$(8)
        IF LEN(words$) > 0 THEN words$ = LEFT$(words$, LEN(words$) - 1): ShowInput words$
      CASE CHR$(ESC): EXIT DO
      CASE " " TO "~"
        IF LEN(k$) = 1 AND LEN(words$) < LONGEST THEN words$ = words$ + UCASE$(k$): ShowInput words$
    END SELECT
    k$ = INKEY$
  LOOP

  tick& = tick& + 1
  SELECT CASE style
    CASE 1: Bulbs
    CASE 2: Rainbow
    CASE 3: Waves
    CASE 4: Solid
    CASE 5: Lake
    CASE 6: Ribbon
  END SELECT
  PCOPY 1, 0

  position = position + speed * 4
  IF position >= stripEnd * BLOCKW THEN position = 0
  DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
LOOP UNTIL k$ = CHR$(ESC)
SCREEN 0: WIDTH 80
PRINT "The banner is rolled up."
END

' ---- The colours: a name and eight numbers. 1, 2 and 4 are blue, green and
' red, and 8, 16 and 32 a bit more of each. The ninth is for the dark parts.
Paints:
DATA "Rainbow", 36, 38, 54, 18, 27, 25, 9, 45, 56
DATA "Fire", 36, 52, 38, 54, 62, 54, 38, 52, 32
DATA "Ice", 63, 59, 27, 11, 25, 11, 27, 59, 24
DATA "Candy", 45, 61, 63, 53, 37, 53, 63, 61, 40
DATA "Gold", 20, 38, 54, 62, 63, 62, 54, 38, 48
DATA "Meadow", 2, 18, 50, 54, 62, 54, 50, 18, 16
DATA "Bulbs", "Rainbow", "Waves", "Solid", "Lake", "Ribbon"

' ---- The font: eight letters side by side, each five blocks wide.
Letters:
DATA "ABCDEFGH"
DATA " XXX  XXXX   XXXX XXXX  XXXXX XXXXX  XXXX X   X"
DATA "X   X X   X X     X   X X     X     X     X   X"
DATA "X   X X   X X     X   X X     X     X     X   X"
DATA "XXXXX XXXX  X     X   X XXXX  XXXX  X  XX XXXXX"
DATA "X   X X   X X     X   X X     X     X   X X   X"
DATA "X   X X   X X     X   X X     X     X   X X   X"
DATA "X   X XXXX   XXXX XXXX  XXXXX X      XXXX X   X"
DATA "IJKLMNOP"
DATA "XXX     XXX X   X X     X   X X   X  XXX  XXXX "
DATA " X       X  X  X  X     XX XX XX  X X   X X   X"
DATA " X       X  X X   X     X X X XX  X X   X X   X"
DATA " X       X  XX    X     X X X X X X X   X XXXX "
DATA " X       X  X X   X     X   X X  XX X   X X    "
DATA " X    X  X  X  X  X     X   X X  XX X   X X    "
DATA "XXX    XX   X   X XXXXX X   X X   X  XXX  X    "
DATA "QRSTUVWX"
DATA " XXX  XXXX   XXXX XXXXX X   X X   X X   X X   X"
DATA "X   X X   X X       X   X   X X   X X   X X   X"
DATA "X   X X   X X       X   X   X X   X X   X  X X "
DATA "X   X XXXX   XXX    X   X   X X   X X X X   X  "
DATA "X X X X X       X   X   X   X  X X  X X X  X X "
DATA "X  X  X  X      X   X   X   X  X X  XX XX X   X"
DATA " XX X X   X XXXX    X    XXX    X   X   X X   X"
DATA "YZ012345"
DATA "X   X XXXXX  XXX    X    XXX   XXX  X   X XXXXX"
DATA "X   X     X X   X  XX   X   X X   X X   X X    "
DATA " X X     X  X  XX   X       X     X X   X XXXX "
DATA "  X     X   X X X   X     XX    XX  XXXXX     X"
DATA "  X    X    XX  X   X    X        X     X     X"
DATA "  X   X     X   X   X   X     X   X     X X   X"
DATA "  X   XXXXX  XXX   XXX  XXXXX  XXX      X  XXX "
DATA "6789!?.,"
DATA " XXX  XXXXX  XXX   XXX  XX     XXX              "
DATA "X         X X   X X   X XX    X   X             "
DATA "X        X  X   X X   X XX        X             "
DATA "XXXX    X    XXX   XXXX XX      XX              "
DATA "X   X   X   X   X     X XX      X               "
DATA "X   X   X   X   X     X               XX    XX  "
DATA " XXX    X    XXX   XXX  XX      X     XX     X  "
DATA ":;-+*/=&"
DATA "                                  X        XX  "
DATA "XX    XX            X   X X X    X        X  X "
DATA "XX    XX            X    XXX     X  XXXX  X X  "
DATA "            XXXX  XXXXX XXXXX   X          X   "
DATA "XX    XX            X    XXX   X    XXXX  X X X"
DATA "XX    XX            X   X X X  X          X  X "
DATA "       X                      X            XX X"
DATA "()'$%#@_"
DATA "  X   X     XX      X   XX  X  X X   XXX       "
DATA " X     X    XX     XXXX XX  X  X X  X   X      "
DATA "X       X    X    X X      X  XXXXX X XXX      "
DATA "X       X          XXX    X    X X  X X X      "
DATA "X       X           X X  X    XXXXX X XXX      "
DATA " X     X          XXXX  X  XX  X X  X          "
DATA "  X   X             X   X  XX  X X   XXXX XXXXX"
DATA ""

SUB Bulbs
  ' A board of lamps. The board stands still and the text jumps from lamp to
  ' lamp, so only those lamps are drawn that change.
  first = position \ BLOCKW
  FOR i = 0 TO ACROSS - 2
    n = (first + i) MOD stripEnd
    x = 12 + i * BLOCKW
    FOR r = 0 TO 6
      shade = 10
      IF strip(n) AND bit(r) THEN shade = r + 1
      IF shade <> before(i, r) THEN
        y = TOP + r * BLOCKH + 8
        IF shade = 10 THEN
          LINE (x + 1, y + 1)-(x + 24, y + 17), 0, BF
          LINE (x + 9, y + 6)-(x + 16, y + 12), 10, BF
        ELSE
          LINE (x + 5, y + 1)-(x + 20, y + 17), shade, BF
          LINE (x + 1, y + 4)-(x + 24, y + 14), shade, BF
          LINE (x + 6, y + 4)-(x + 10, y + 6), 15, BF
        END IF
        before(i, r) = shade
      END IF
    NEXT
  NEXT
END SUB

SUB DrawColumn (n, x, y, shade)
  ' One column of a letter. Blocks that touch are drawn as one long one.
  r = 0
  DO WHILE r < 7
    IF strip(n) AND bit(r) THEN
      from = r
      DO
        r = r + 1
        IF r = 7 THEN EXIT DO
      LOOP WHILE strip(n) AND bit(r)
      LINE (x, y + from * BLOCKH)-(x + BLOCKW - 1, y + r * BLOCKH - 1), shade, BF
    ELSE
      r = r + 1
    END IF
  LOOP
END SUB

SUB DrawPanel
  LOCATE 23, 3: COLOR 13: PRINT "Style: "; : COLOR 14: PRINT styleName$(style); SPACE$(10 - LEN(styleName$(style)));
  COLOR 13: PRINT "Colors: "; : COLOR 14: PRINT setName$(colourSet); SPACE$(10 - LEN(setName$(colourSet)));
  COLOR 13: PRINT "Speed: "; : COLOR 14: PRINT STRING$(speed, 254); SPACE$(5 - speed);
  LOCATE 25, 3
  COLOR 15: PRINT CHR$(24); CHR$(25); : COLOR 13: PRINT " style   ";
  COLOR 15: PRINT CHR$(27); CHR$(26); : COLOR 13: PRINT " colors   ";
  COLOR 15: PRINT "< >"; : COLOR 13: PRINT " speed   ";
  COLOR 15: PRINT "Enter"; : COLOR 13: PRINT " shows your words   ";
  COLOR 15: PRINT "Esc"; : COLOR 13: PRINT " leaves";
END SUB

SUB Lake
  ' The letters stand at a lake, and their picture trembles in the water.
  LINE (0, 0)-(639, 163), 0, BF
  LINE (0, 164)-(639, 271), 11, BF
  first = position \ BLOCKW
  FOR i = 0 TO ACROSS
    n = (first + i) MOD stripEnd
    x = i * BLOCKW - position MOD BLOCKW
    DrawColumn n, x, 22, (first + i) MOD 8 + 1
    IF strip(n) > 0 THEN
      FOR r = 0 TO 6
        IF strip(n) AND bit(r) THEN
          y = 166 + (6 - r) * 13
          sway = SIN((6 - r) * 1.2 + tick& * .25) * (7 - r)
          LINE (x + sway, y)-(x + sway + BLOCKW - 1, y + 9), 10, BF
        END IF
      NEXT
    END IF
  NEXT
  LINE (0, 162)-(639, 163), 13, BF
END SUB

SUB LoadColours
  RESTORE Paints
  FOR i = 1 TO SETS
    READ setName$(i)
    FOR j = 1 TO 9: READ colours(i, j): NEXT
  NEXT
  FOR i = 1 TO STYLES: READ styleName$(i): NEXT
  PALETTE 11, 8: PALETTE 13, 7: PALETTE 12, 56
END SUB

SUB LoadFont
  ' Turns the rows of X into columns, and leaves out the empty ones at the side.
  DIM part$(6)
  FOR i = 0 TO 6: bit(i) = 2 ^ i: NEXT
  RESTORE Letters
  DO
    READ names$
    IF names$ = "" THEN EXIT DO
    FOR r = 0 TO 6: READ part$(r): NEXT
    FOR k = 1 TO LEN(names$)
      a = ASC(MID$(names$, k, 1))
      count = 0
      FOR c = 1 TO 5
        m = 0
        FOR r = 0 TO 6
          IF MID$(part$(r), (k - 1) * 6 + c, 1) = "X" THEN m = m + bit(r)
        NEXT
        IF m > 0 OR count > 0 THEN count = count + 1: glyph(a, count) = m
        IF m > 0 THEN wide(a) = count
      NEXT
    NEXT
  LOOP
END SUB

SUB MakeStrip (t$)
  ' First an empty screen, then letter after letter.
  FOR i = 0 TO ACROSS: strip(i) = 0: NEXT
  stripEnd = ACROSS + 1
  FOR k = 1 TO LEN(t$)
    a = ASC(MID$(t$, k, 1))
    count = 0
    IF a >= 33 AND a <= 95 THEN count = wide(a)
    IF count = 0 THEN
      ' A space, or a letter that the font doesn't have
      FOR c = 1 TO 3: strip(stripEnd) = 0: stripEnd = stripEnd + 1: NEXT
    ELSE
      FOR c = 1 TO count + 1
        strip(stripEnd) = 0
        IF c <= count THEN strip(stripEnd) = glyph(a, c)
        stripShade(stripEnd) = (k - 1) MOD 8 + 1
        stripEnd = stripEnd + 1
      NEXT
    END IF
  NEXT
  position = 0
END SUB

SUB NewStyle
  LINE (0, 0)-(639, 271), 0, BF
  FOR i = 0 TO ACROSS
    FOR r = 0 TO 6: before(i, r) = -1: NEXT
  NEXT
  IF style = 1 THEN LINE (2, TOP - 4)-(637, TOP + 160), 12, B: LINE (4, TOP - 2)-(635, TOP + 158), 12, B
  LINE (0, 272)-(639, 273), 12, BF
  DrawPanel
END SUB

SUB Rainbow
  LINE (0, TOP)-(639, TOP + 150), 0, BF
  first = position \ BLOCKW
  FOR i = 0 TO ACROSS
    DrawColumn (first + i) MOD stripEnd, i * BLOCKW - position MOD BLOCKW, TOP + 6, (first + i + tick& \ 3) MOD 8 + 1
  NEXT
END SUB

SUB Ribbon
  ' The band of letters turns around itself. Its back is dark.
  LINE (0, 44)-(639, 228), 0, BF
  first = position \ BLOCKW
  FOR i = 0 TO ACROSS
    n = (first + i) MOD stripEnd
    x = i * BLOCKW - position MOD BLOCKW
    turn! = COS(x / 150 + tick& * .06)
    r = 0
    DO WHILE r < 7 AND strip(n) > 0
      IF strip(n) AND bit(r) THEN
        y1 = 136 + (r - 3.5) * 24 * turn!
        y2 = 136 + (r - 2.5) * 24 * turn!
        IF turn! > 0 THEN shade = stripShade(n) ELSE shade = 10
        LINE (x, y1)-(x + BLOCKW - 1, y2), shade, BF
      END IF
      r = r + 1
    LOOP
  NEXT
END SUB

SUB SetColours
  FOR i = 1 TO 8: PALETTE i, colours(colourSet, i): NEXT
  PALETTE 10, colours(colourSet, 9)
  DrawPanel
END SUB

SUB ShowInput (t$)
  LOCATE 21, 3: COLOR 15: PRINT "Your words: "; : COLOR 14: PRINT t$; "_"; SPACE$(LONGEST - LEN(t$));
END SUB

SUB Solid
  ' The same columns again and again, one step nearer each time.
  LINE (0, TOP)-(639, TOP + 172), 0, BF
  first = position \ BLOCKW
  FOR deep = 12 TO 0 STEP -3
    FOR i = 0 TO ACROSS
      n = (first + i) MOD stripEnd
      shade = 10
      IF deep = 0 THEN shade = stripShade(n)
      IF strip(n) > 0 THEN DrawColumn n, i * BLOCKW - position MOD BLOCKW + deep, TOP + 14 + deep, shade
    NEXT
  NEXT
END SUB

FUNCTION Tapped$
  ' A tap on the two lines at the bottom is like the key for what stands there.
  row = PEN(6): col = PEN(7)
  IF row < 22 THEN EXIT FUNCTION
  IF row = 25 THEN col = col * 3 \ 2          ' The line with the keys is narrower
  IF col < 19 THEN
    Tapped$ = CHR$(0) + "P"
  ELSEIF col < 37 THEN
    Tapped$ = CHR$(0) + "M"
  ELSEIF col < 54 THEN
    IF speed = 5 THEN speed = 1: DrawPanel ELSE Tapped$ = ">"
  END IF
END FUNCTION

SUB Waves
  LINE (0, 10)-(639, 262), 0, BF
  first = position \ BLOCKW
  FOR i = 0 TO ACROSS
    n = (first + i) MOD stripEnd
    x = i * BLOCKW - position MOD BLOCKW
    y = 66 + SIN((x + tick& * 7) / 75) * 44
    IF strip(n) > 0 THEN
      FOR r = 0 TO 6
        IF strip(n) AND bit(r) THEN LINE (x, y + r * BLOCKH)-(x + BLOCKW - 3, y + r * BLOCKH + BLOCKH - 3), (r + tick& \ 4) MOD 8 + 1, BF
      NEXT
    END IF
  NEXT
END SUB
