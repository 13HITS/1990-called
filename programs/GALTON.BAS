' Title: Galton Board
' Kind: Science
' About: Balls fall through pegs, left or right by chance, and make a bell.
' Keys: Up/Down pick a setting, Left/Right change it, Space stops, Enter starts again, Esc ends.
' Touch: Tap a setting, and change it with the arrows. Tap the board to stop, and again to go on. Buttons: left, right, enter
'
' Francis Galton built such a board in the 1870s. A ball that meets 12 pegs goes
' left or right 12 times. The bin that it ends in is the number of times that it
' went right.
'
' Things to try: a coin that isn't fair (Chance), more balls at a time (BALLS),
' or pegs that remember: send a ball the way that the last one didn't go.
DEFINT A-Z
CONST BALLS = 40                ' In the air at a time
CONST PITCH = 26                ' Pixels from one bin to the next
CONST MIDX = 214, FIRSTPEG = 46, FLOOR = 300, ROOM = 104
CONST MOSTROWS = 14
CONST FRAME = .033              ' Seconds for each picture
CONST SETTINGS = 3
CONST BALL = 12, BAR = 9, PEG = 7, LINES = 8, FRAMES = 10, SOFT = 13

DIM SHARED rows, chance, pour, picked
DIM SHARED ballRow(BALLS), ballRights(BALLS), ballNext(BALLS)   ' Row 0: not in use
DIM SHARED way!(BALLS), oldX(BALLS), oldY(BALLS)
DIM SHARED bin&(MOSTROWS), poured&, landed&, gap
DIM SHARED share#(MOSTROWS)     ' The part of all balls that the sums expect in a bin
DIM perSecond!(4)
perSecond!(1) = 1.5: perSecond!(2) = 8: perSecond!(3) = 30: perSecond!(4) = 1500

rows = 12
chance = 50                     ' Percent of the pegs that send a ball right
pour = 2
picked = 1
RANDOMIZE TIMER
SCREEN 9, , 1, 0                ' Draw on page 1 and look at page 0
PEN ON                          ' A tap or a click comes as the touch of a light pen
PALETTE 12, 38: PALETTE 9, 11: PALETTE 8, 56: PALETTE 10, 17: PALETTE 13, 7
StartAgain
ShowSettings
stopped = 0

DO
  t# = TIMER
  IF NOT stopped AND poured& < 1000000 THEN
    due! = due! + perSecond!(pour) * FRAME
    DO WHILE due! >= 1
      due! = due! - 1
      DropBall
    LOOP
  END IF
  MoveBalls
  DrawBins
  ShowCounts
  PCOPY 1, 0
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      k$ = " "
      IF PEN(1) > 430 AND PEN(2) < 105 THEN     ' The nearest setting
        k$ = "TAP"
        picked = PEN(6) - 3
        IF picked < 1 THEN picked = 1
        IF picked > SETTINGS THEN picked = SETTINGS
      END IF
    END IF
  LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= FRAME

  change = 0
  SELECT CASE k$
    CASE CHR$(0) + "H": picked = picked - 1: IF picked < 1 THEN picked = SETTINGS
    CASE CHR$(0) + "P": picked = picked + 1: IF picked > SETTINGS THEN picked = 1
    CASE CHR$(0) + "K": change = -1
    CASE CHR$(0) + "M": change = 1
    CASE " ": stopped = NOT stopped
    CASE CHR$(13): StartAgain: stopped = 0
  END SELECT
  IF change <> 0 THEN
    SELECT CASE picked
      CASE 1
        rows = rows + change
        IF rows < 2 THEN rows = 2
        IF rows > MOSTROWS THEN rows = MOSTROWS
        StartAgain
      CASE 2
        chance = chance + change * 5
        IF chance < 5 THEN chance = 5
        IF chance > 95 THEN chance = 95
        StartAgain
      CASE 3
        pour = pour + change
        IF pour < 1 THEN pour = 1
        IF pour > 4 THEN pour = 4
    END SELECT
  END IF
  IF k$ <> "" THEN ShowSettings
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT landed&; "balls found their way down."
END

SUB DrawBins
  ' The bins get lower steps when one is full. The line shows what to expect.
  most& = 0
  FOR i = 0 TO rows
    IF bin&(i) > most& THEN most& = bin&(i)
    IF landed& * share#(i) > most& THEN most& = landed& * share#(i)
  NEXT
  high! = 4                     ' Pixels for a ball
  DO WHILE most& * high! > ROOM - 6: high! = high! / 2: LOOP
  FOR i = 0 TO rows
    x = BinX(i)
    top = FLOOR - bin&(i) * high!
    LINE (x - 12, FLOOR - ROOM + 1)-(x + 12, top), 0, BF
    LINE (x + 13, FLOOR - ROOM + 1)-(x + 13, FLOOR), LINES
    IF bin&(i) > 0 THEN LINE (x - 12, top)-(x + 12, FLOOR - 1), BAR, BF
    IF bin&(i) > 0 AND high! = 4 THEN
      FOR y = FLOOR - 4 TO top + 1 STEP -4: LINE (x - 12, y)-(x + 12, y), 0: NEXT
    END IF
  NEXT
  FOR i = 0 TO rows
    y = FLOOR - 1 - landed& * share#(i) * high!
    IF i = 0 THEN PSET (BinX(i), y), 14 ELSE LINE -(BinX(i), y), 14
    LINE (BinX(i) - 2, y - 1)-(BinX(i) + 2, y + 1), 14, BF
    PSET (BinX(i), y), 14
  NEXT
END SUB

SUB DropBall
  poured& = poured& + 1
  ' At the greatest pace most balls take no time to fall
  IF pour = 4 AND RND > .02 THEN
    rights = 0
    FOR i = 1 TO rows
      IF RND * 100 < chance THEN rights = rights + 1
    NEXT
    bin&(rights) = bin&(rights) + 1
    landed& = landed& + 1
    EXIT SUB
  END IF
  FOR i = 1 TO BALLS
    IF ballRow(i) = 0 THEN
      ballRow(i) = 1
      ballRights(i) = 0
      ballNext(i) = 0
      way!(i) = 0
      oldY(i) = 0
      EXIT SUB
    END IF
  NEXT
  poured& = poured& - 1         ' No ball was free
END SUB

SUB MoveBalls
  ' Rub them all out, move them, and draw them again
  FOR i = 1 TO BALLS
    IF ballRow(i) > 0 AND oldY(i) > 0 THEN
      LINE (oldX(i) - 3, oldY(i) - 2)-(oldX(i) + 3, oldY(i) + 2), 0, BF
    END IF
  NEXT
  IF pour = 1 THEN stride! = .14 ELSE stride! = .25
  FOR i = 1 TO BALLS
    IF ballRow(i) > 0 THEN
      way!(i) = way!(i) + stride!
      r = ballRow(i)
      IF way!(i) >= 1 AND r <= rows + 1 THEN    ' It meets a peg
        ballRights(i) = ballRights(i) + ballNext(i)
        way!(i) = way!(i) - 1
        IF r <= rows THEN
          ballNext(i) = 0
          IF RND * 100 < chance THEN ballNext(i) = 1
        END IF
        r = r + 1
        ballRow(i) = r
      END IF
      IF r = 1 THEN             ' Out of the funnel
        x! = MIDX
        y! = 24 + way!(i) * (FIRSTPEG - 5 - 24)
      ELSEIF r <= rows + 1 THEN ' From one peg to the next, with a little hop
        x! = MIDX + (ballRights(i) - (r - 2) / 2) * PITCH + (ballNext(i) - .5) * PITCH * way!(i)
        y! = FIRSTPEG - 5 + (r - 2 + way!(i)) * gap - (gap + 6) * way!(i) * (1 - way!(i))
      ELSE                      ' Down into the bin
        x! = BinX(ballRights(i))
        y! = FIRSTPEG - 5 + rows * gap + way!(i) * 14 + way!(i) * way!(i) * 2
      END IF
      IF r > rows + 1 AND y! > FLOOR - ROOM THEN
        bin&(ballRights(i)) = bin&(ballRights(i)) + 1
        landed& = landed& + 1
        ballRow(i) = 0
        IF pour = 1 THEN SOUND 260 + 40 * ballRights(i), .5
      ELSE
        oldX(i) = x!: oldY(i) = y!
        LINE (oldX(i) - 3, oldY(i) - 1)-(oldX(i) + 3, oldY(i) + 1), BALL, BF
        LINE (oldX(i) - 2, oldY(i) - 2)-(oldX(i) + 2, oldY(i) + 2), BALL, BF
      END IF
    END IF
  NEXT
  ' The bins begin here, and balls don't rub out their edge
  LINE (BinX(0) - 13, FLOOR - ROOM)-(BinX(rows) + 13, FLOOR - ROOM), 0
END SUB

SUB ShowCounts
  ' The average bin and the spread around it, found and expected
  FOR i = 0 TO rows
    sum# = sum# + i * 1# * bin&(i)
    squares# = squares# + i * 1# * i * bin&(i)
  NEXT
  COLOR 15
  LOCATE 9, 57: PRINT USING "Balls   #######"; landed&;
  IF landed& > 0 THEN
    mean# = sum# / landed&
    wide# = SQR(ABS(squares# / landed& - mean# * mean#))
  END IF
  p! = chance / 100
  COLOR SOFT: LOCATE 11, 57: PRINT "        found  by sums";
  COLOR 15
  LOCATE 12, 57: PRINT USING "Average ##.##   ##.##"; mean#; rows * p!;
  LOCATE 13, 57: PRINT USING "Spread  ##.##   ##.##"; wide#; SQR(rows * p! * (1 - p!));
END SUB

SUB ShowSettings
  FOR i = 1 TO SETTINGS
    IF i = picked THEN COLOR 14 ELSE COLOR SOFT
    LOCATE 3 + i, 56
    IF i = picked THEN PRINT CHR$(16);  ELSE PRINT " ";
    SELECT CASE i
      CASE 1: PRINT USING "Rows of pegs  ##"; rows;
      CASE 2: PRINT USING "To the right  ## %"; chance;
      CASE 3
        PRINT "Pour          ";
        SELECT CASE pour
          CASE 1: PRINT "slowly ";
          CASE 2: PRINT "faster ";
          CASE 3: PRINT "fast   ";
          CASE 4: PRINT "a flood";
        END SELECT
    END SELECT
  NEXT
END SUB

SUB StartAgain
  ' An empty board with the pegs in place
  gap = 146 \ rows
  IF gap > 24 THEN gap = 24
  LINE (0, 14)-(428, 306), FRAMES, B
  LINE (432, 14)-(639, 306), FRAMES, B
  LINE (1, 15)-(427, 305), 0, BF
  COLOR 14: LOCATE 1, 2: PRINT "GALTON BOARD";
  LINE (MIDX - 40, 16)-(MIDX - 6, 28), LINES
  LINE (MIDX + 40, 16)-(MIDX + 6, 28), LINES
  FOR r = 0 TO rows - 1
    FOR i = 0 TO r
      x = MIDX + (i - r / 2) * PITCH
      LINE (x - 1, FIRSTPEG + r * gap - 1)-(x + 1, FIRSTPEG + r * gap + 1), PEG, BF
    NEXT
  NEXT
  LINE (BinX(0) - 13, FLOOR - ROOM + 1)-(BinX(0) - 13, FLOOR), LINES
  LINE (BinX(0) - 13, FLOOR)-(BinX(rows) + 13, FLOOR), LINES

  FOR i = 1 TO BALLS: ballRow(i) = 0: NEXT
  poured& = 0: landed& = 0
  ' How many ways lead to each bin: Pascal's triangle
  ways& = 1
  p# = chance / 100
  FOR i = 0 TO rows
    bin&(i) = 0
    share#(i) = ways& * p# ^ i * (1 - p#) ^ (rows - i)
    IF i = rows \ 2 THEN middle& = ways&
    ways& = ways& * (rows - i) \ (i + 1)
  NEXT

  COLOR 11
  LOCATE 15, 57: PRINT "Each peg sends a ball";
  LOCATE 16, 57: PRINT "left or right. Nobody";
  LOCATE 17, 57: PRINT "aims, and yet the pile";
  LOCATE 18, 57: PRINT "gets the same shape";
  LOCATE 19, 57: PRINT "again and again.";
  COLOR 14: LOCATE 21, 57: PRINT "Yellow: as expected";
  COLOR 11: LOCATE 23, 2: PRINT SPACE$(78);
  LOCATE 23, 2
  PRINT "Of"; 2& ^ rows; "ways down,"; middle&; "lead to ";
  IF rows MOD 2 = 0 THEN PRINT "the middle";  ELSE PRINT "each middle bin";
  PRINT ", and only 1 to each end.";
  LOCATE 24, 2: PRINT SPACE$(78);
  IF chance <> 50 THEN LOCATE 24, 2: PRINT "The pegs aren't fair now, so the ways down don't all get the same share.";
  COLOR SOFT: LOCATE 25, 2
  PRINT CHR$(24); CHR$(25); " pick  "; CHR$(27); CHR$(26);
  PRINT " change  Space stop  Enter start again  Esc end";
END SUB

FUNCTION BinX (i)
  BinX = MIDX + (i - rows / 2) * PITCH
END FUNCTION
