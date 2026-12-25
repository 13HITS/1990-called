' Title: Sketch
' Kind: Tools
' About: Draw pictures with lines, circles, fills and text, and save them.
' Keys: Arrows move. Space draws. Enter: menu with all tools. , and . change the color. Z: undo. Esc ends.
' Touch: Draw with your finger, and tap a color to take it. Enter shows all tools, and Z takes a step back. Buttons: enter, Z
DEFINT A-Z

' Things to try: a tool of your own. It needs a name in the DATA, a CONST here,
' and its shape in SUB DrawShape.
CONST PENCIL = 1, BRUSH = 2, SPRAY = 3, STRAIGHT = 4, FRAMES = 5, BLOCK = 6
CONST RING = 7, DISC = 8, FILL = 9, LETTERS = 10
CONST TOOLS = 10, ITEMS = 15
CONST TOPY = 8, BOTTOMY = 175              ' The part of the screen for the picture
CONST UNDOS = 5                            ' SCREEN 7 has no pages for more
CONST CELLS = 13441                        ' What GET needs for the picture

' SCREEN 7 has eight pages. Page 0 is what people see, 1 is the picture, 2 to 6
' are its earlier states, and on page 7 the next view is put together.
DIM SHARED item$(ITEMS), letter$(ITEMS)
DIM SHARED tool, tint, x, y                ' The tool, its colour, the cursor
DIM SHARED down, anchored, ax, ay          ' The pen; the first point of a shape
DIM SHARED undoable, changed, file$
DIM SHARED message$, typing$
DIM SHARED problem
DIM SHARED picture(CELLS)
DIM SHARED stackX(400), stackY(400)        ' For filling

FOR i = 1 TO ITEMS: READ item$(i), letter$(i): NEXT
DATA Pencil, P, Brush, R, Spray can, Y, Line, L, Box, B, Filled box, X
DATA Circle, C, Disc, D, Fill, F, Text, T
DATA Undo, Z, Save, S, Open, O, New picture, N, End, Q

ON ERROR GOTO Trouble
RANDOMIZE TIMER
SCREEN 7, , 1, 0
PEN ON                                     ' A finger or the mouse, as a light pen
OnPicture
DrawExample
tool = PENCIL: tint = 15: x = 160: y = 70
message$ = "N: a new picture"
fresh = -1
DO
  IF fresh THEN ShowPicture
  k$ = INKEY$
  fresh = (k$ <> "")
  IF fresh THEN message$ = ""
  IF PEN(0) THEN message$ = "": Touch k$: fresh = -1
  IF tool = SPRAY AND down AND TIMER > sprayed# + .03 THEN
    sprayed# = TIMER
    DrawShape x, y, x, y: fresh = -1
  END IF

  k$ = UCASE$(k$)
  IF k$ = CHR$(13) THEN k$ = Menu$
  SELECT CASE k$
  CASE CHR$(0) + "K": Move -1, 0, k$
  CASE CHR$(0) + "M": Move 1, 0, k$
  CASE CHR$(0) + "H": Move 0, -1, k$
  CASE CHR$(0) + "P": Move 0, 1, k$
  CASE CHR$(0) + "G": Move -1, -1, k$      ' The corners of the number keys
  CASE CHR$(0) + "I": Move 1, -1, k$
  CASE CHR$(0) + "O": Move -1, 1, k$
  CASE CHR$(0) + "Q": Move 1, 1, k$
  CASE " ": UseTool
  CASE ",", "<": tint = (tint + 15) MOD 16
  CASE ".", ">": tint = (tint + 1) MOD 16
  CASE "0" TO "9": tint = VAL(k$)
  CASE "Z", "U", CHR$(8): Undo
  CASE "S": SaveFile
  CASE "O": OpenFile
  CASE "N"
    IF MayGo THEN
      Remember
      LINE (0, TOPY)-(319, BOTTOMY), 0, BF
      file$ = "": changed = 0
    END IF
  CASE CHR$(27), "Q"
    IF anchored OR down THEN               ' First out of what has begun
      IF anchored THEN message$ = "Never mind."
      anchored = 0: down = 0
    ELSEIF MayGo THEN
      EXIT DO
    END IF
  CASE ELSE
    FOR i = 1 TO TOOLS
      IF k$ = letter$(i) THEN tool = i: down = 0: anchored = 0
    NEXT
  END SELECT
LOOP
SCREEN 0: WIDTH 80, 25
PRINT "Goodbye."
END

Trouble:
  problem = ERR
  RESUME NEXT

' Asks for a line of text at the bottom. Empty after Esc. SHOWN puts what is
' typed into the picture at once. It waits with INPUT$, as phones show their
' keyboard for that.
FUNCTION Ask$ (prompt$, longest, shown)
  t$ = ""
  DO
    typing$ = ""
    IF shown THEN typing$ = t$
    ShowPicture
    SCREEN 7, , 0, 0: VIEW
    COLOR 14: LOCATE 25, 1: PRINT SPACE$(40);
    LOCATE 25, 1: PRINT prompt$; " ";
    COLOR 15: PRINT t$; CHR$(219);
    COLOR 7: IF t$ = "" AND PEN(1) > 0 THEN PRINT " (tap to type)";
    OnPicture
    k$ = INPUT$(1)
    IF k$ = CHR$(27) THEN t$ = "": EXIT DO
    IF k$ = CHR$(8) AND t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
    IF LEN(k$) = 1 AND k$ >= " " AND LEN(t$) < longest THEN t$ = t$ + k$
  LOOP UNTIL k$ = CHR$(13)
  i = PEN(0)                               ' That was only for the keyboard
  typing$ = ""
  Ask$ = t$
END FUNCTION

' A question with yes or no. Gives Y, N or CHR$(27).
FUNCTION AskKey$ (question$)
  SCREEN 7, , 0, 0: VIEW
  COLOR 14: LOCATE 25, 1: PRINT LEFT$(question$ + SPACE$(40), 40);
  OnPicture
  DO
    k$ = UCASE$(INKEY$)
    IF PEN(0) THEN                         ' A tap on one of the answers
      IF PEN(2) > BOTTOMY - 10 THEN
        FOR i = 1 TO PEN(7) + 1
          IF MID$(question$, i, 2) = "Y:" THEN k$ = "Y"
          IF MID$(question$, i, 2) = "N:" THEN k$ = "N"
          IF MID$(question$, i, 4) = "Esc:" THEN k$ = CHR$(27)
        NEXT
      END IF
    END IF
  LOOP UNTIL k$ = "Y" OR k$ = "N" OR k$ = CHR$(27)
  AskKey$ = k$
END FUNCTION

' An evening by the sea, made with the same statements that the tools use
SUB DrawExample
  FOR i = 0 TO 91                          ' The sky: five colours that mix
    c = VAL(MID$("0109051214", (i \ 23) * 2 + 1, 2))
    c2 = VAL(MID$("0109051214", (i \ 23) * 2 + 3, 2))
    LINE (0, TOPY + i)-(319, TOPY + i), c
    part = (i MOD 23) \ 6
    style = VAL(MID$("&H0000&H1111&H5555&H7777", part * 6 + 1, 6))
    IF i MOD 2 THEN style = VAL(MID$("&H0000&H4444&HAAAA&HDDDD", part * 6 + 1, 6))
    IF part > 0 THEN LINE (0, TOPY + i)-(319, TOPY + i), c2, , style
  NEXT
  FOR i = 1 TO 25: PSET (RND * 319, TOPY + RND * 30), 15: NEXT
  tool = DISC: tint = 14: DrawShape 215, 98, 241, 98
  LINE (0, 100)-(319, BOTTOMY), 1, BF      ' The sea, and the sun in it
  FOR i = 101 TO 140 STEP 2
    LINE (215 - RND * 30, i)-(215 + RND * 30, i), 12 + 2 * (i MOD 4 \ 2)
    a = RND * 300: LINE (a, i)-(a + RND * 25, i), 9
  NEXT
  CIRCLE (70, 190), 170, 2, , , .33: PAINT (70, 170), 2, 2     ' The hill
  LINE (46, 104)-(98, 138), 7, BF          ' The house
  LINE (46, 104)-(98, 138), 8, B
  LINE (40, 104)-(72, 84), 4: LINE -(104, 104), 4: LINE -(40, 104), 4
  PAINT (72, 96), 4, 4
  LINE (86, 84)-(92, 94), 4, BF
  LINE (54, 112)-(63, 121), 14, BF: LINE (81, 112)-(90, 121), 14, BF
  LINE (54, 112)-(63, 121), 6, B: LINE (81, 112)-(90, 121), 6, B
  LINE (68, 120)-(76, 138), 6, BF
  LINE (128, 112)-(133, 144), 6, BF        ' The tree
  CIRCLE (130, 100), 20, 10: PAINT (130, 100), 10, 10
  CIRCLE (124, 94), 9, 2, 1, 3: CIRCLE (138, 104), 8, 2, 4, 6
  LINE (262, 118)-(290, 118), 15: LINE -(284, 124), 15          ' The boat
  LINE -(268, 124), 15: LINE -(262, 118), 15: PAINT (275, 121), 15, 15
  LINE (275, 92)-(275, 117), 15: LINE (277, 94)-(290, 114), 15
  LINE -(277, 114), 15: LINE -(277, 94), 15: PAINT (280, 110), 15, 15
  FOR i = 0 TO 2                           ' Three gulls
    a = 150 + i * 24: b = 40 + (i MOD 2) * 9
    CIRCLE (a, b), 5, 0, .6, 2.6: CIRCLE (a + 9, b), 5, 0, .6, 2.6
  NEXT
END SUB

' Draws with the tool from one point to the other
SUB DrawShape (x1, y1, x2, y2)
  SELECT CASE tool
  CASE PENCIL, STRAIGHT: LINE (x1, y1)-(x2, y2), tint
  CASE BRUSH
    FOR i = -1 TO 1
      FOR j = -1 TO 1: LINE (x1 + i, y1 + j)-(x2 + i, y2 + j), tint: NEXT
    NEXT
  CASE SPRAY
    FOR i = 1 TO 8
      a! = RND * 6.283: r! = SQR(RND) * 10
      PSET (x2 + COS(a!) * r!, y2 + SIN(a!) * r! * .83), tint
    NEXT
  CASE FRAMES: LINE (x1, y1)-(x2, y2), tint, B
  CASE BLOCK: LINE (x1, y1)-(x2, y2), tint, BF
  CASE RING, DISC
    r! = SQR(CSNG(x2 - x1) ^ 2 + (CSNG(y2 - y1) * 1.2) ^ 2)     ' Dots are higher than wide
    IF r! < 1 THEN r! = 1
    IF tool = RING THEN
      CIRCLE (x1, y1), r!, tint
    ELSE                                   ' Line by line, whatever is below it
      h = r! / 1.2
      FOR i = -h TO h
        w! = r! * SQR(ABS(1 - (i / (h + .5)) ^ 2))
        LINE (x1 - w!, y1 + i)-(x1 + w!, y1 + i), tint
      NEXT
    END IF
  END SELECT
END SUB

' Fills everything of one colour around a point. PAINT can't do that: it runs on
' until it meets one certain colour.
SUB FillFrom (fx, fy)
  old = POINT(fx, fy)
  IF old = tint THEN EXIT SUB
  stackX(1) = fx: stackY(1) = fy: height = 1
  DO WHILE height > 0
    px = stackX(height): py = stackY(height): height = height - 1
    IF POINT(px, py) = old THEN
      a = px: b = px                       ' The whole line from A to B...
      DO WHILE POINT(a - 1, py) = old: a = a - 1: LOOP
      DO WHILE POINT(b + 1, py) = old: b = b + 1: LOOP
      LINE (a, py)-(b, py), tint
      FOR side = -1 TO 1 STEP 2            ' ...and what touches it above and below
        inside = 0
        FOR i = a TO b
          IF POINT(i, py + side) = old THEN
            IF NOT inside AND height < 400 THEN
              height = height + 1: stackX(height) = i: stackY(height) = py + side
            END IF
            inside = -1
          ELSE
            inside = 0
          END IF
        NEXT
      NEXT
    END IF
  LOOP
END SUB

' Asks before a picture is lost. True if it may go.
FUNCTION MayGo
  MayGo = -1
  IF NOT changed THEN EXIT FUNCTION
  SELECT CASE AskKey$("Save it first? Y: yes N: no Esc: back")
  CASE "Y": SaveFile: MayGo = NOT changed
  CASE CHR$(27): MayGo = 0
  END SELECT
END FUNCTION

' The menu behind Enter. Gives the letter of what was chosen, or nothing.
FUNCTION Menu$
  chosen = tool
  ShowPicture
  DO
    SCREEN 7, , 7, 0: VIEW
    LINE (84, 16)-(236, 168), 0, BF
    LINE (86, 18)-(234, 166), 7, B
    FOR i = 1 TO ITEMS
      IF i = chosen THEN
        COLOR 14: t$ = CHR$(16) + " "
      ELSEIF i <= TOOLS THEN
        COLOR 15: t$ = "  "
      ELSE
        COLOR 11: t$ = "  "
      END IF
      LOCATE 4 + i, 12: PRINT t$; item$(i);
      LOCATE 4 + i, 28: PRINT letter$(i);
    NEXT
    COLOR 7: LOCATE 20, 13: PRINT CHR$(27); " "; CHR$(26); " color";
    LINE (200, 151)-(226, 160), tint, BF: LINE (200, 151)-(226, 160), 7, B
    PCOPY 7, 0
    OnPicture
    k$ = ""
    IF NOT sliding THEN
      DO: k$ = INKEY$: sliding = PEN(0): LOOP WHILE k$ = "" AND NOT sliding
    END IF
    IF sliding THEN                        ' The finger slides along the list, and
      sliding = PEN(3)                     ' chooses when it leaves the screen
      inside = PEN(9) > 10 AND PEN(9) < 31
      IF inside AND PEN(8) < 20 THEN chosen = Within(PEN(8) - 4, 1, ITEMS)
      IF NOT sliding THEN
        k$ = CHR$(13)
        IF PEN(8) > 19 THEN k$ = "."
        IF NOT inside THEN k$ = CHR$(27)
      END IF
    END IF
    k$ = UCASE$(k$)
    SELECT CASE k$
    CASE CHR$(0) + "H": chosen = (chosen + ITEMS - 2) MOD ITEMS + 1
    CASE CHR$(0) + "P": chosen = chosen MOD ITEMS + 1
    CASE CHR$(0) + "K", ",": tint = (tint + 15) MOD 16
    CASE CHR$(0) + "M", ".": tint = (tint + 1) MOD 16
    CASE CHR$(13), " ": Menu$ = letter$(chosen): EXIT DO
    CASE CHR$(27): EXIT DO
    CASE "A" TO "Z": Menu$ = k$: EXIT DO
    END SELECT
  LOOP
END FUNCTION

' The name of a picture in the list on the screen, where somebody has tapped
FUNCTION NameAt$ (row, col)
  FOR i = 1 TO 3                           ' In this row, or in one beside it
    r = row + VAL(MID$(" 0-1 1", i * 2 - 1, 2))
    IF r > 4 AND r < 22 THEN
      c = col
      DO WHILE c > 1 AND SCREEN(r, c) = 32: c = c - 1: LOOP
      DO WHILE c > 1 AND SCREEN(r, c) <> 32: c = c - 1: LOOP
      n$ = ""
      FOR j = c TO c + 12
        IF j < 41 THEN n$ = n$ + CHR$(SCREEN(r, j))
      NEXT
      IF INSTR(n$, ".PIC") > 0 THEN NameAt$ = LTRIM$(LEFT$(n$, INSTR(n$, ".PIC") + 3)): EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

' Moves the cursor. The longer a key is held, the larger are its steps.
SUB Move (dx, dy, k$) STATIC
  IF k$ = before$ AND TIMER - last# < .15 AND TIMER >= last# THEN
    speed! = speed! + .35
    IF speed! > 8 THEN speed! = 8
    IF down AND speed! > 4 THEN speed! = 4
  ELSE
    speed! = 1
  END IF
  before$ = k$: last# = TIMER
  MoveTo Within(x + dx * INT(speed!), 0, 319), Within(y + dy * INT(speed!), TOPY, BOTTOMY)
END SUB

SUB MoveTo (newX, newY)
  oldX = x: oldY = y
  x = newX: y = newY
  IF down AND tool <> SPRAY THEN DrawShape oldX, oldY, x, y
END SUB

' From here on, drawing goes to the picture and can't leave its part of the screen
SUB OnPicture
  SCREEN 7, , 1, 0
  VIEW SCREEN (0, TOPY)-(319, BOTTOMY)
END SUB

SUB OpenFile
  IF NOT MayGo THEN EXIT SUB
  SCREEN 7, , 0, 0: VIEW
  LINE (0, TOPY)-(319, BOTTOMY), 0, BF
  COLOR 7: VIEW PRINT 3 TO 21
  PRINT "Pictures on the disk:": PRINT
  problem = 0
  FILES "*.PIC"
  IF problem > 0 THEN PRINT "None yet."
  VIEW PRINT
  PCOPY 0, 7
  t$ = ""
  DO
    LOCATE 25, 1: COLOR 14: PRINT "Open: "; : COLOR 15: PRINT t$; CHR$(219); SPACE$(33 - LEN(t$));
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        n$ = NameAt$(PEN(6), PEN(7))
        IF n$ <> "" THEN t$ = n$: k$ = CHR$(13)
      END IF
    LOOP WHILE k$ = ""
    IF k$ = CHR$(27) THEN t$ = "": EXIT DO
    IF k$ = CHR$(8) AND t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
    IF LEN(k$) = 1 AND k$ > " " AND LEN(t$) < 12 THEN t$ = t$ + UCASE$(k$)
  LOOP UNTIL k$ = CHR$(13)
  OnPicture
  IF t$ = "" THEN EXIT SUB
  IF INSTR(t$, ".") = 0 THEN t$ = t$ + ".PIC"
  problem = 0
  OPEN t$ FOR INPUT AS #1                  ' BINARY would make a new file
  CLOSE #1
  IF problem = 0 THEN
    OPEN t$ FOR BINARY AS #1
    IF LOF(1) <> 2& * (CELLS + 1) THEN problem = 1
    IF problem = 0 THEN
      FOR i = 0 TO CELLS: GET #1, , picture(i): NEXT
      IF picture(0) <> 320 OR picture(1) <> BOTTOMY - TOPY + 1 THEN problem = 1
    END IF
    CLOSE #1
    IF problem > 0 THEN message$ = "That isn't a picture.": SOUND 200, 2: EXIT SUB
    Remember
    PUT (0, TOPY), picture, PSET
    file$ = t$: changed = 0
    message$ = "Opened " + t$
  ELSE
    message$ = "There is no " + t$
    SOUND 200, 2
  END IF
END SUB

' Keeps the picture as it is now, for Undo
SUB Remember
  FOR i = UNDOS + 1 TO 3 STEP -1: PCOPY i - 1, i: NEXT
  PCOPY 1, 2
  IF undoable < UNDOS THEN undoable = undoable + 1
  changed = -1
END SUB

SUB SaveFile
  t$ = UCASE$(LTRIM$(RTRIM$(Ask$("Save as:", 8, 0))))
  IF t$ = "" THEN EXIT SUB
  i = INSTR(t$, ".")
  IF i > 0 THEN t$ = LEFT$(t$, i - 1)
  FOR i = 1 TO LEN(t$)                     ' DOS wants no spaces in names
    IF MID$(t$, i, 1) = " " THEN MID$(t$, i, 1) = "_"
  NEXT
  t$ = t$ + ".PIC"
  problem = 0
  OPEN t$ FOR INPUT AS #1
  exists = (problem = 0)
  CLOSE #1
  IF exists AND t$ <> file$ THEN
    IF AskKey$("Write over " + t$ + "? Y: yes N: no") <> "Y" THEN EXIT SUB
  END IF
  problem = 0
  GET (0, TOPY)-(319, BOTTOMY), picture
  OPEN t$ FOR BINARY AS #1
  IF problem = 0 THEN
    FOR i = 0 TO CELLS: PUT #1, , picture(i): NEXT
    CLOSE #1
  END IF
  IF problem = 0 THEN
    file$ = t$: changed = 0
    message$ = "Saved " + t$
    SOUND 1200, .5
  ELSE
    message$ = "That name won't do."
    SOUND 200, 2
  END IF
END SUB

' Puts the view together on page 7 and shows it: the picture, a shape that isn't
' finished, the cursor, and the bars
SUB ShowPicture
  PCOPY 1, 7
  SCREEN 7, , 7, 0
  VIEW
  COLOR 11: LOCATE 1, 1: PRINT LEFT$(item$(tool) + SPACE$(12), 12);
  t$ = message$
  IF t$ = "" AND down THEN t$ = "The pen is down"
  IF t$ = "" AND anchored THEN t$ = "Space: finish it"
  COLOR 14: PRINT LEFT$(t$ + SPACE$(21), 21);
  COLOR 7: PRINT USING "### ###"; x; y - TOPY;
  LINE (0, 176)-(319, 199), 0, BF
  FOR i = 0 TO 15
    IF i = tint THEN LINE (14 + i * 18, 177)-(32 + i * 18, 190), 15, B
    LINE (16 + i * 18, 179)-(30 + i * 18, 188), i, BF
    IF i = 0 THEN LINE (16, 179)-(30, 188), 8, B
  NEXT
  COLOR 14: LOCATE 23, 1: PRINT "<";
  LOCATE 23, 40: PRINT ">";
  IF typing$ <> "" THEN StampText typing$
  COLOR 7: LOCATE 25, 1
  PRINT "Space draw  Enter menu  Z undo  Esc end ";

  VIEW SCREEN (0, TOPY)-(319, BOTTOMY)
  IF anchored THEN DrawShape ax, ay, x, y
  FOR i = 0 TO 1                           ' A cross, dark and then bright
    IF i = 0 THEN c = 0 ELSE c = 15
    LINE (x - 7 + i, y - 1 + i)-(x - 2 - i, y + 1 - i), c, BF
    LINE (x + 2 + i, y - 1 + i)-(x + 7 - i, y + 1 - i), c, BF
    LINE (x - 1 + i, y - 7 + i)-(x + 1 - i, y - 2 - i), c, BF
    LINE (x - 1 + i, y + 2 + i)-(x + 1 - i, y + 7 - i), c, BF
  NEXT
  PCOPY 7, 0
  OnPicture
END SUB

' Puts a text on the page in use, with its middle left at the cursor. It is
' printed at the bottom of page 7 first, and then read from there dot by dot.
SUB StampText (t$)
  DIM dots(319)
  COLOR 15: LOCATE 25, 1: PRINT t$;
  FOR i = 0 TO LEN(t$) * 8 - 1
    FOR j = 0 TO 7
      IF POINT(i, 192 + j) > 0 THEN dots(i) = dots(i) + 2 ^ j
    NEXT
  NEXT
  IF typing$ = "" THEN OnPicture           ' For good
  FOR i = 0 TO LEN(t$) * 8 - 1
    FOR j = 0 TO 7
      IF x + i < 320 AND y + j - 4 >= TOPY AND y + j - 4 <= BOTTOMY THEN
        IF dots(i) AND 2 ^ j THEN PSET (x + i, y + j - 4), tint
      END IF
    NEXT
  NEXT
END SUB

' The finger draws. Meanwhile page 1 shows itself, which is quicker than ShowPicture.
SUB Stroke
  PCOPY 1, 7                               ' How it was before, for Undo
  SCREEN 7, , 0, 0: VIEW                   ' The bars belong on page 1 now, too
  GET (0, 0)-(319, TOPY - 1), picture(0): GET (0, BOTTOMY + 1)-(319, 199), picture(1000)
  SCREEN 7, , 1, 0
  PUT (0, 0), picture(0), PSET: PUT (0, BOTTOMY + 1), picture(1000), PSET
  SCREEN 7, , 1, 1
  VIEW SCREEN (0, TOPY)-(319, BOTTOMY)
  down = -1
  DrawShape x, y, x, y
  DO
    held = PEN(3)
    IF PEN(4) <> x OR PEN(5) <> y THEN MoveTo PEN(4), PEN(5)
    IF tool = SPRAY AND TIMER > sprayed# + .03 THEN sprayed# = TIMER: DrawShape x, y, x, y
  LOOP WHILE held
  down = 0
  PCOPY 1, 0
  OnPicture
  Remember
  PCOPY 7, 2
END SUB

' A finger on the screen: it draws on the picture, and chooses on the bars.
' What stands for a key comes back in K$.
SUB Touch (k$)
  col = PEN(7)
  IF PEN(2) < TOPY OR (PEN(2) > 190 AND col > 12 AND col < 23) THEN
    k$ = CHR$(13)                          ' The tool's name, or "Enter menu"
  ELSEIF PEN(2) > 190 AND col > 24 AND col < 31 THEN
    k$ = "Z"
  ELSEIF PEN(2) > BOTTOMY THEN
    tint = Within((PEN(1) - 14) \ 18, 0, 15)
  ELSE
    down = 0
    IF NOT anchored THEN x = PEN(1): y = PEN(2)
    SELECT CASE tool
    CASE PENCIL, BRUSH, SPRAY: Stroke
    CASE FILL, LETTERS: UseTool
    CASE ELSE                              ' The other end goes with the finger
      IF NOT anchored THEN UseTool
      message$ = "Let go to finish"
      DO
        held = PEN(3)
        IF PEN(4) <> x OR PEN(5) <> y THEN MoveTo PEN(4), PEN(5): ShowPicture
      LOOP WHILE held
      message$ = "Tap the other end"       ' After a tap that didn't move
      IF ABS(x - ax) + ABS(y - ay) > 5 THEN UseTool: message$ = ""
    END SELECT
    x = Within(x, 0, 319): y = Within(y, TOPY, BOTTOMY)
  END IF
END SUB

SUB Undo
  down = 0: anchored = 0
  IF undoable = 0 THEN message$ = "Nothing to undo": BEEP: EXIT SUB
  FOR i = 1 TO UNDOS: PCOPY i + 1, i: NEXT
  undoable = undoable - 1
  message$ = "Undone"
END SUB

' Space: what it does depends on the tool
SUB UseTool
  SELECT CASE tool
  CASE PENCIL, BRUSH, SPRAY
    down = NOT down
    IF down THEN Remember: DrawShape x, y, x, y
  CASE FILL
    Remember
    FillFrom x, y
  CASE LETTERS
    t$ = Ask$("Text:", 33, -1)
    IF t$ <> "" THEN
      Remember
      SCREEN 7, , 7, 0: VIEW
      LINE (0, 192)-(319, 199), 0, BF
      StampText t$
    END IF
  CASE ELSE                                ' Two points: the first and the last
    IF anchored THEN
      Remember
      DrawShape ax, ay, x, y
      anchored = 0
    ELSE
      ax = x: ay = y: anchored = -1
    END IF
  END SELECT
END SUB

FUNCTION Within (n, least, most)
  Within = n
  IF n < least THEN Within = least
  IF n > most THEN Within = most
END FUNCTION
