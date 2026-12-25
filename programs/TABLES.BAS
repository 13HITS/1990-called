' Title: Times Tables
' Kind: Learning
' About: Fill in the grid as you learn your times tables.
' Keys: Up, Down and Enter choose. Type the answers, or use the arrows and Enter. Esc goes back.
' Touch: Tap the digits, and then the sum. A tap below the digits rubs one out. Tap the grid to look at a square.
DEFINT A-Z
CONST TOP = 10               ' The biggest number in the grid. Try 12.
CONST SECONDS = 60            ' How long the test takes
CONST PASS = 15               ' Right answers that pass the test
CONST QUICK = 4               ' An answer within so many seconds makes a square gold
CONST HIDDEN = 1              ' A colour that looks like the background
CONST GX = 14, GY = 38        ' Where the grid starts
CONST NONE = 0, RED = 1, GREEN = 2, GOLD = 3

DIM SHARED know(TOP, TOP)   ' How well you know each square: NONE to GOLD
DIM SHARED cell, pick, best, table
DIM SHARED startA, startB     ' The square that was tapped to look around
DIM SHARED finish#            ' When the test ends, or 0 outside a test

cell = 396 \ (TOP + 1)
table = 2
RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
Colours
Title
DO
  DrawGrid
  choice = Menu(choice)
  SELECT CASE choice
    CASE 1: LookAround
    CASE 2: Practise
    CASE 3: Test
  END SELECT
LOOP UNTIL choice = 0
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 24: PRINT "Goodbye. See you at the next table!"
END

FUNCTION Answer (x, y)
  ' Lets you type a number at x, y. Gives -1 for Esc and -2 when the test's time is up.
  shown$ = "*": early = PEN(0)
  DrawDigits
  DO
    IF t$ <> shown$ THEN
      LINE (x, y)-(x + 119, y + 47), 0, BF
      TextAt x, y, t$ + "_", 3, 14
      shown$ = t$
    END IF
    k$ = INKEY$
    IF PEN(0) AND PEN(1) > 420 THEN          ' On the sum: Enter. On the digits: one of them. Below: rubs out.
      IF PEN(2) < 290 THEN k$ = CHR$(13) ELSE IF PEN(2) < 385 THEN sliding = 1 ELSE k$ = CHR$(8)
    END IF
    IF sliding THEN                          ' The frame follows the finger, and the digit counts when it goes up
      d = (PEN(4) - 430) \ 20
      IF d < 0 THEN d = 0
      IF d > 9 THEN d = 9
      IF d <> pick THEN pick = d: DrawDigits
      IF PEN(3) = 0 THEN sliding = 0: k$ = " "
    END IF
    d$ = ""
    SELECT CASE k$
      CASE CHR$(27): Answer = -1: EXIT FUNCTION
      CASE CHR$(0) + "K": pick = (pick + 9) MOD 10: DrawDigits
      CASE CHR$(0) + "M": pick = (pick + 1) MOD 10: DrawDigits
      CASE CHR$(0) + "H", " ": d$ = CHR$(48 + pick)
      CASE CHR$(0) + "P", CHR$(8): IF t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
      CASE "0" TO "9": IF LEN(k$) = 1 THEN d$ = k$
    END SELECT
    IF LEN(t$) < 3 THEN t$ = t$ + d$
    IF finish# > 0 THEN
      IF TimeLeft! <= 0 THEN Answer = -2: EXIT FUNCTION
    END IF
  LOOP UNTIL k$ = CHR$(13) AND t$ <> ""
  LINE (x, y)-(x + 119, y + 47), 0, BF
  Answer = VAL(t$)
END FUNCTION

SUB AskOne (a, b, answered, quickly)
  ' Shows one sum and reads the answer.
  ClearSide 60, 300
  DrawCell a, b, 1
  q$ = LTRIM$(STR$(a)) + " x" + STR$(b)
  Side 84, q$, 3, 15
  TextAt 452, 140, "=", 3, 15
  start# = TIMER
  answered = Answer(492, 140)
  quickly = (TIMER - start# < QUICK)
END SUB

SUB ClearSide (y1, y2)
  LINE (424, y1)-(639, y2), 0, BF
END SUB

SUB Colours
  Ink 0, 3, 14, 11: Ink HIDDEN, 3, 14, 11    ' The blackboard
  Ink 8, 13, 28, 23: Ink 7, 40, 50, 46       ' Lines, and quiet texts
  Ink 2, 10, 42, 20: Ink 6, 56, 41, 8        ' Known, and known well
  Ink 4, 42, 14, 16: Ink 5, 8, 22, 18        ' Missed, and an empty square
END SUB

SUB Dots (a, b, y)
  ' a rows of b dots show what a x b means. They are as big as they can be in the space.
  s = 26
  IF s * b > 196 THEN s = 196 \ b
  IF s * a > 150 THEN s = 150 \ a
  xs = 530 - b * s \ 2
  FOR i = 0 TO a - 1
    FOR j = 0 TO b - 1
      LINE (xs + j * s + 2, y + i * s + 2)-STEP(s - 5, s - 5), 9 + (i AND 1) * 2, BF
    NEXT
  NEXT
END SUB

SUB DrawCell (a, b, lit)
  x = GX + b * cell: y = GY + a * cell
  SELECT CASE know(a, b)
    CASE NONE: c = 5: t$ = ""
    CASE RED: c = 4: t$ = "?"
    CASE GREEN: c = 2: t$ = LTRIM$(STR$(a * b))
    CASE GOLD: c = 6: t$ = LTRIM$(STR$(a * b))
  END SELECT
  LINE (x + 1, y + 1)-(x + cell - 2, y + cell - 2), c, BF
  IF lit THEN LINE (x, y)-(x + cell - 1, y + cell - 1), 14, B ELSE LINE (x, y)-(x + cell - 1, y + cell - 1), 0, B
  TextAt x + cell \ 2 - LEN(t$) * 4, y + cell \ 2 - 8, t$, 1, 15
END SUB

SUB DrawDigits
  ' The row of digits, for those who have only the arrow keys.
  FOR d = 0 TO 9
    x = 432 + d * 20
    LINE (x - 2, 308)-(x + 17, 342), 0, BF
    IF d = pick THEN LINE (x - 2, 308)-(x + 17, 342), 11, B
    TextAt x, 309, CHR$(48 + d), 2, 7 - 4 * (d = pick)
  NEXT
END SUB

SUB DrawGrid
  CLS
  TextAt GX + 4, 8, "TIMES TABLES", 1, 14
  FOR i = 1 TO TOP
    t$ = LTRIM$(STR$(i))
    TextAt GX + i * cell + cell \ 2 - LEN(t$) * 4, GY + cell \ 2 - 8, t$, 1, 11
    TextAt GX + cell \ 2 - LEN(t$) * 4, GY + i * cell + cell \ 2 - 8, t$, 1, 11
  NEXT
  TextAt GX + cell \ 2 - 4, GY + cell \ 2 - 8, "x", 1, 11
  FOR a = 1 TO TOP
    FOR b = 1 TO TOP: DrawCell a, b, 0: NEXT
  NEXT
  ShowKnown
END SUB

FUNCTION Enough
  ' Waits for Enter or Space, or gives true for Esc.
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  Enough = (k$ = CHR$(27))
END FUNCTION

FUNCTION Hard (a, b)
  ' 1 for the easy sums, 3 for the hard ones.
  Hard = 3
  IF a = 3 OR a = 4 OR a = 11 OR b = 3 OR b = 4 OR b = 11 THEN Hard = 2
  IF a < 3 OR a = 5 OR a = 10 OR b < 3 OR b = 5 OR b = 10 THEN Hard = 1
END FUNCTION

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

FUNCTION Known
  FOR a = 1 TO TOP
    FOR b = 1 TO TOP
      IF know(a, b) >= GREEN THEN n = n + 1
    NEXT
  NEXT
  Known = n
END FUNCTION

SUB Learnt (a, b, how)
  ' Fills in a square and the one that it is the mirror of, since 3 x 7 is 7 x 3.
  know(a, b) = how: know(b, a) = how
  DrawCell a, b, 0
  IF a <> b THEN DrawCell b, a, 0
  ShowKnown
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "TABLES.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "TABLES.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best
  CLOSE #1
END SUB

SUB LookAround
  a = 6: b = 7
  IF startA THEN a = startA: b = startB: startA = 0
  DO
    ClearSide 0, 479
    DrawCell a, b, 1
    t$ = LTRIM$(STR$(a * b))
    TextAt GX + b * cell + cell \ 2 - LEN(t$) * 4, GY + a * cell + cell \ 2 - 8, t$, 1, 15
    q$ = LTRIM$(STR$(a)) + " x" + STR$(b)
    Side 60, q$, 3, 15
    Side 112, "=" + STR$(a * b), 3, 14
    Dots a, b, 190
    IF a = 1 THEN t$ = " row of" ELSE t$ = " rows of"
    Side 350, LTRIM$(STR$(a)) + t$ + STR$(b), 1, 11
    IF a <> b THEN Side 370, "The same as" + STR$(b) + " x" + STR$(a), 1, 7
    Side 430, "Arrows move, Esc back", 1, 11
    DO: k$ = INKEY$: tapped = PEN(0): LOOP WHILE k$ = "" AND NOT tapped
    DrawCell a, b, 0
    IF tapped THEN
      TapCell a, b
      IF PEN(1) > 424 AND PEN(2) > 410 THEN k$ = CHR$(27)      ' It says so there
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H": IF a > 1 THEN a = a - 1
      CASE CHR$(0) + "P": IF a < TOP THEN a = a + 1
      CASE CHR$(0) + "K": IF b > 1 THEN b = b - 1
      CASE CHR$(0) + "M": IF b < TOP THEN b = b + 1
    END SELECT
  LOOP UNTIL k$ = CHR$(27) OR k$ = CHR$(13)
END SUB

FUNCTION Menu (choice)
  now = choice
  IF now = 0 THEN now = 1
  ClearSide 0, 479
  Side 40, "Choose", 2, 14
  Side 330, "gold: known and quick", 1, 6
  Side 350, "green: known", 1, 10
  Side 370, "red: try it again", 1, 12
  Side 430, "Up, Down and Enter", 1, 11
  Side 450, "Esc ends", 1, 11
  DO
    FOR i = 1 TO 3
      y = 60 + i * 44
      LINE (432, y - 8)-(627, y + 24), -(i = now) * 11, B
      SELECT CASE i
        CASE 1: t$ = "Look at the grid"
        CASE 2
          IF table = 1 THEN t$ = "< Practice all >" ELSE t$ = "< Practice x" + STR$(table) + " >"
        CASE 3: t$ = "Test against the clock"
      END SELECT
      LINE (434, y - 6)-(625, y + 22), 0, BF
      Side y, t$, 1, 7 - 8 * (i = now)
    NEXT
    ClearSide 256, 300
    IF now = 2 THEN Side 262, "Left and Right choose", 1, 11: Side 280, "the table", 1, 11
    IF now = 3 AND best > 0 THEN Side 270, "Your best so far:" + STR$(best), 1, 11
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        TapCell startA, startB
        IF startA THEN now = 1: k$ = CHR$(13)
        IF PEN(1) > 424 AND PEN(2) > 89 AND PEN(2) < 222 THEN
          now = (PEN(2) - 46) \ 44: k$ = CHR$(13)
          IF now = 2 AND PEN(1) < 490 THEN k$ = CHR$(0) + "K"  ' The arrows beside the table
          IF now = 2 AND PEN(1) > 570 THEN k$ = CHR$(0) + "M"
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": now = (now + 1) MOD 3 + 1
      CASE CHR$(0) + "P": now = now MOD 3 + 1
      CASE CHR$(0) + "K": IF now = 2 THEN table = (table + TOP - 2) MOD TOP + 1
      CASE CHR$(0) + "M": IF now = 2 THEN table = table MOD TOP + 1
      CASE CHR$(27): now = 0
    END SELECT
  LOOP UNTIL now = 0 OR k$ = CHR$(13) OR k$ = " "
  ClearSide 0, 479
  Menu = now
END FUNCTION

SUB NextSum (stage, a, b)
  ' Finds a sum of a stage, 1 to 3, and rather one that you don't know well.
  olda = a: oldb = b
  FOR try = 1 TO 200
    a = 2 + INT(RND * (TOP - 1)): b = 2 + INT(RND * (TOP - 1))
    IF Hard(a, b) = stage AND (a <> olda OR b <> oldb) THEN
      IF know(a, b) < GOLD OR try > 60 THEN EXIT FOR
    END IF
  NEXT
END SUB

SUB Practise
  ' Ten sums. One that goes wrong comes back until it goes right.
  DIM qa(60), qb(60)
  n = 10
  IF table = 1 THEN
    FOR i = 1 TO n
      NextSum 1 + (i + 1) \ 5, a, b
      qa(i) = a: qb(i) = b
    NEXT
  ELSE
    n = TOP
    FOR i = 1 TO n: qa(i) = table: qb(i) = i: NEXT
    FOR i = n TO 2 STEP -1: SWAP qb(i), qb(1 + INT(RND * i)): NEXT
  END IF
  last = n
  i = 1
  DO WHILE i <= last
    ClearSide 0, 479
    Side 20, "Sum" + STR$(i) + " of" + STR$(last), 1, 11
    Side 356, "Type it and press Enter,", 1, 7
    Side 374, "or Left and Right choose", 1, 7
    Side 392, "a digit, Up takes it,", 1, 7
    Side 410, "Down rubs it out.", 1, 7
    a = qa(i): b = qb(i)
    AskOne a, b, answered, quickly
    IF answered = -1 THEN DrawCell a, b, 0: EXIT SUB
    TextAt 492, 140, LTRIM$(STR$(a * b)), 3, 10
    IF answered = a * b THEN
      IF i <= n THEN good = good + 1
      Learnt a, b, GREEN - quickly
      SOUND 660, 1: SOUND 990, 2
      Side 216, MID$("Yes!     Right!   Well done", 1 + 9 * INT(RND * 3), 9), 2, 10
      Rest .8
    ELSE
      SOUND 140, 4
      Learnt a, b, RED
      ClearSide 196, 479
      Side 200, "Not" + STR$(answered) + ", but" + STR$(a * b) + ".", 1, 12
      Dots a, b, 236
      Side 400, LTRIM$(STR$(a)) + " times" + STR$(b) + " dots", 1, 7
      Side 440, "Enter goes on", 1, 11
      IF last < 60 THEN
        ' It comes back after two others.
        last = last + 1
        place = i + 3
        IF place > last THEN place = last
        FOR j = last TO place + 1 STEP -1: qa(j) = qa(j - 1): qb(j) = qb(j - 1): NEXT
        qa(place) = a: qb(place) = b
      END IF
      IF Enough THEN EXIT SUB
    END IF
    i = i + 1
  LOOP
  ClearSide 0, 479
  IF good = n THEN PLAY "MB T200 O4 L8 C E G > C L4 E" ELSE PLAY "MB T200 O4 L8 C E L4 G"
  Side 60, "Done!", 3, 14
  Side 130, STR$(good) + " of" + STR$(n), 2, 15
  Side 166, "right at the first go", 1, 15
  IF good = n THEN
    Side 220, "Perfect.", 1, 10
    Side 240, "Now try the test.", 1, 10
  ELSE
    Side 220, "and all of them right", 1, 10
    Side 240, "in the end.", 1, 10
  END IF
  IF Known = TOP * TOP THEN Side 300, "The whole grid", 1, 14: Side 320, "is full!", 1, 14
  Side 440, "Press Enter", 1, 11
  x = Enough
END SUB

SUB Rest (secs!)
  start# = TIMER
  DO: LOOP UNTIL TIMER > start# + secs! OR TIMER < start#
END SUB

SUB SaveBest
  OPEN "TABLES.DAT" FOR OUTPUT AS #1
  PRINT #1, best
  CLOSE #1
END SUB

SUB ShowKnown
  LINE (GX + 160, 8)-(GX + 396, 24), 0, BF
  t$ = STR$(Known) + " of" + STR$(TOP * TOP) + " squares known"
  TextAt GX + 396 - LEN(t$) * 8, 8, t$, 1, 7
END SUB

SUB Side (y, t$, size, c)
  ' Writes in the middle of the part beside the grid.
  s$ = LTRIM$(RTRIM$(t$))
  TextAt 530 - LEN(s$) * 4 * size, y, s$, size, c
END SUB

SUB TapCell (a, b)
  ' If the last tap was on a square of the grid, a and b become that square.
  row = (PEN(2) - GY) \ cell: col = (PEN(1) - GX) \ cell
  IF row >= 1 AND row <= TOP AND col >= 1 AND col <= TOP THEN a = row: b = col
END SUB

SUB Test
  ' As many sums as you can in a minute. They get harder.
  ClearSide 0, 479
  Side 60, "Get ready", 2, 14
  Side 120, STR$(SECONDS) + " seconds,", 1, 15
  Side 140, STR$(PASS) + " right answers pass.", 1, 15
  Side 180, "They get harder.", 1, 15
  FOR i = 3 TO 1 STEP -1
    ClearSide 230, 300
    Side 230, STR$(i), 3, 11
    SOUND 440, 2
    Rest .7
  NEXT
  SOUND 880, 4
  ClearSide 0, 479
  Side 356, "Type the answer", 1, 7
  Side 374, "and press Enter.", 1, 7
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  finish# = TIMER + SECONDS
  DO
    LINE (424, 396)-(639, 430), 0, BF
    Side 400, "Right:" + STR$(good), 2, 14
    stage = 1 + good \ 7
    IF stage > 3 THEN stage = 3
    NextSum stage, a, b
    AskOne a, b, answered, quickly
    IF answered < 0 THEN DrawCell a, b, 0: EXIT DO
    TextAt 492, 140, LTRIM$(STR$(a * b)), 3, 10
    IF answered = a * b THEN
      good = good + 1
      Learnt a, b, GREEN - quickly
      SOUND 660, 1: SOUND 990, 1
      Rest .25
    ELSE
      SOUND 140, 4
      Learnt a, b, RED
      wrong = wrong + 1
      Side 216, "Not" + STR$(answered), 2, 12
      pause# = TIMER
      Rest 1.6
      finish# = finish# + TIMER - pause#        ' The clock waited, too
      DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
    END IF
  LOOP
  finish# = 0
  ClearSide 0, 479
  IF answered = -1 THEN EXIT SUB
  IF good > best THEN best = good: SaveBest: record = 1
  IF good >= PASS THEN
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
    Side 50, "PASSED!", 3, 14
  ELSE
    PLAY "MB T140 O3 L8 G E L4 C"
    Side 50, "TIME'S UP", 2, 12
  END IF
  Side 120, STR$(good) + " right", 2, 15
  Side 160, STR$(wrong) + " wrong", 2, 15
  IF record THEN Side 210, "Your best so far!", 1, 10 ELSE Side 210, "Your best:" + STR$(best), 1, 11
  IF good < PASS THEN
    Side 250, STR$(PASS - good) + " more and you pass.", 1, 7
    Side 270, "Practice the red ones", 1, 7
    Side 290, "and try again.", 1, 7
  ELSEIF good < PASS * 2 THEN
    Side 250, "Can you do" + STR$(PASS * 2) + "?", 1, 7
  ELSE
    Side 250, "You're a champion.", 1, 7
  END IF
  Side 440, "Press Enter", 1, 11
  x = Enough
END SUB

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      from = -1
      FOR dx = 0 TO 8
        IF dx < 8 THEN dot = (POINT(dx, 464 + dy) = HIDDEN) ELSE dot = 0
        IF dot THEN
          IF from < 0 THEN from = dx
        ELSEIF from >= 0 THEN
          LINE (xs + from * size, y + dy * size)-(xs + dx * size - 1, y + dy * size + size - 1), c, BF
          from = -1
        END IF
      NEXT
    NEXT
  NEXT
END SUB

FUNCTION TimeLeft!
  ' Also draws the bar that shows it, when a dot of it has gone.
  STATIC old
  secs! = finish# - TIMER
  IF secs! < 0 OR secs! > SECONDS THEN secs! = 0
  w = secs! / SECONDS * 196
  IF w <> old THEN
    LINE (432, 24)-(630, 40), 7, B
    LINE (433, 25)-(433 + w, 39), 10 - 2 * (w < 40), BF
    IF w < 196 THEN LINE (434 + w, 25)-(629, 39), 0, BF
    old = w
  END IF
  TimeLeft! = secs!
END FUNCTION

SUB Title
  CLS
  FOR i = 1 TO 12
    a = INT(RND * 8) + 2: b = INT(RND * 8) + 2
    t$ = LTRIM$(STR$(a)) + " x" + STR$(b) + " =" + STR$(a * b)
    TextAt 40 + ((i - 1) MOD 3) * 200, 40 + ((i - 1) \ 3) * 36 - 220 * (i > 6), t$, 2, 8
  NEXT
  TextAt 80, 160, "TIMES TABLES", 5, 14
  t$ = "Fill in the grid, one square after the other."
  TextAt 320 - LEN(t$) * 4, 256, t$, 1, 15
  t$ = "Press Enter"
  TextAt 320 - LEN(t$) * 4, 430, t$, 1, 11
  x = Enough
END SUB
