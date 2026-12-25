' Title: Double
' Kind: Puzzles
' About: Slide equal numbers together until one of them is 2048.
' Keys: Arrows slide all the tiles. Space takes the last move back. Esc ends the game.
' Touch: Swipe to slide all the tiles. Space takes the last move back. Buttons: space
DEFINT A-Z
CONST N = 4                   ' Squares in a row. Try 5 for an easier game
CONST GOAL = 11               ' 2 to the power of 11 is 2048. Try 8 for a short game
CONST FRAMES = 5              ' Pictures in one slide. Try 2 or 12
CONST FOURS = 10              ' How many new tiles in a hundred are a 4
CONST GAP = 10
CONST BOARD = 386             ' The board's width in dots
CONST TILE = (BOARD - GAP * (N + 1)) \ N
CONST BOARDX = 32, BOARDY = 78

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED cell(1 TO N, 1 TO N)               ' 0 is empty, 1 is a 2, 2 is a 4, 3 is an 8...
DIM SHARED before(1 TO N, 1 TO N)             ' The board before the last move
DIM SHARED score&, scoreBefore&, best&, bestBefore&, highest
DIM SHARED kept&                              ' The best score as it is on the disk
DIM SHARED picture(1850, 1 TO 17)             ' A picture of each tile, for PUT

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
FOR i = 1 TO 15: PALETTE i, 0: NEXT           ' Nobody has to see the preparations
LoadFont
FOR i = 1 TO 17
  DrawTile 0, 0, TILE, i
  GET (0, 0)-(TILE - 1, TILE - 1), picture(0, i)
NEXT
CLS
SetColours
DO
  TitleScreen go
  IF go = 0 THEN EXIT DO
  DO
    PlayGame again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Double. Your best score is"; best&
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' Numbers 3 to 13 are the tiles from 2 to 2048.
ColourData:
DATA 9,8,12,  24,22,28,  16,15,20,  58,56,50,  58,50,34,  62,45,24,  62,36,16,  60,25,17
DATA 54,13,14,  50,18,42,  32,20,54,  14,32,60,  8,44,42,  62,48,6,  63,60,34,  63,63,63

SUB AddTile
  ' Puts a 2, or sometimes a 4, on a square that is free.
  DO
    r = INT(RND * N) + 1: c = INT(RND * N) + 1
  LOOP UNTIL cell(r, c) = 0
  cell(r, c) = 1
  IF RND * 100 < FOURS THEN cell(r, c) = 2
  x = SquareX(c): y = SquareY(r)
  FOR i = 1 TO 3                              ' It grows from the middle
    half = TILE * i \ 8
    LINE (x + TILE \ 2 - half, y + TILE \ 2 - half)-STEP(half * 2, half * 2), cell(r, c) + 2, BF
    Pause .015
  NEXT
  DrawSquare r, c
END SUB

SUB BigText (x, y, s$, scale, c)
  ' Draws text of any scale over whatever is there. PRINT can't do either.
  FOR i = 1 TO LEN(s$)
    char = ASC(MID$(s$, i, 1))
    charX = x + (i - 1) * 8 * scale
    FOR down = 0 TO 15
      bits = shape(char, down)
      IF bits > 0 THEN
        dots = 0
        FOR across = 0 TO 8
          IF bits AND bit(across) THEN
            dots = dots + 1
          ELSEIF dots > 0 THEN
            px = charX + (across - dots) * scale
            LINE (px, y + down * scale)-STEP(dots * scale - 1, scale - 1), c, BF
            dots = 0
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB CellAt (way$, lane, place, r, c)
  ' The square in that place of a lane, counted from the wall that the tiles slide to.
  SELECT CASE way$
    CASE "left": r = lane: c = place
    CASE "right": r = lane: c = N + 1 - place
    CASE "up": r = place: c = lane
    CASE "down": r = N + 1 - place: c = lane
  END SELECT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB DrawBoard
  LINE (BOARDX, BOARDY)-STEP(BOARD - 1, BOARD - 1), 1, BF
  FOR r = 1 TO N
    FOR c = 1 TO N
      DrawSquare r, c
    NEXT
  NEXT
END SUB

SUB DrawSquare (r, c)
  IF cell(r, c) = 0 THEN
    LINE (SquareX(c), SquareY(r))-STEP(TILE - 1, TILE - 1), 2, BF
  ELSE
    PUT (SquareX(c), SquareY(r)), picture(0, cell(r, c)), PSET
  END IF
END SUB

SUB DrawTile (x, y, size, value)
  c = value + 2
  IF c > 13 THEN c = 13
  LINE (x, y)-STEP(size - 1, size - 1), 2, BF
  LINE (x + 2, y)-STEP(size - 5, size - 1), c, BF
  LINE (x, y + 2)-STEP(size - 1, size - 5), c, BF
  LINE (x + 1, y + 1)-STEP(size - 3, size - 3), c, BF
  s$ = LTRIM$(STR$(2& ^ value))
  big = size \ 28
  IF LEN(s$) > 3 AND big > 2 THEN big = 2
  IF LEN(s$) * 8 * big > size THEN big = big - 1
  ink = 15
  IF value < 3 THEN ink = 1
  Center x + size \ 2, y + size \ 2 - 7 * big, s$, big, ink
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "DOUBLE.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "DOUBLE.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  kept& = best&
  CLOSE #1
END SUB

SUB LoadFont
  ' Reads the shapes of the letters from the screen, for BigText.
  FOR across = 0 TO 7: bit(across) = 2 ^ (7 - across): NEXT
  PALETTE 8, 0                    ' Nobody sees this: black on black
  COLOR 8
  FOR char = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(char);
    FOR down = 0 TO 15
      FOR across = 0 TO 7
        IF POINT(across, down) > 0 THEN shape(char, down) = shape(char, down) + bit(across)
      NEXT
    NEXT
  NEXT
  LOCATE 1, 1: PRINT " ";
END SUB

FUNCTION MovesLeft
  MovesLeft = -1
  FOR r = 1 TO N
    FOR c = 1 TO N
      IF cell(r, c) = 0 THEN EXIT FUNCTION
      IF r < N THEN IF cell(r, c) = cell(r + 1, c) THEN EXIT FUNCTION
      IF c < N THEN IF cell(r, c) = cell(r, c + 1) THEN EXIT FUNCTION
    NEXT
  NEXT
  MovesLeft = 0
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayGame (again)
  CLS
  BigText BOARDX + 3, 19, "DOUBLE", 3, 1
  BigText BOARDX, 16, "DOUBLE", 3, 13
  FOR r = 1 TO N: FOR c = 1 TO N: cell(r, c) = 0: NEXT c, r
  DrawBoard
  score& = 0: highest = 0: canUndo = 0: won = 0
  BigText 442, 372, "Arrows  slide", 1, 3
  BigText 442, 392, "Space   take back", 1, 3
  BigText 442, 412, "Esc     end", 1, 3
  AddTile
  AddTile
  ShowScore
  DO
    k$ = WaitKey$
    SELECT CASE k$
      CASE "left", "right", "up", "down"
        FOR r = 1 TO N: FOR c = 1 TO N: before(r, c) = cell(r, c): NEXT c, r
        scoreBefore& = score&: bestBefore& = best&
        Slide k$, moved
        IF moved THEN
          AddTile
          ShowScore
          canUndo = -1
        ELSE
          SOUND 90, 1
          canUndo = 0
        END IF
      CASE "space"
        IF canUndo THEN
          FOR r = 1 TO N: FOR c = 1 TO N: cell(r, c) = before(r, c): NEXT c, r
          score& = scoreBefore&: best& = bestBefore&
          DrawBoard
          ShowScore
          canUndo = 0
          SOUND 300, 1: SOUND 200, 1
        ELSE
          SOUND 90, 1
        END IF
      CASE "esc"
        again = 0
        EXIT SUB
    END SELECT
    IF highest >= GOAL AND won = 0 THEN
      won = -1
      PLAY "MB T180 L16 O3 C E G > C E G > C8 < G8 > L4 C"
      ShowPanel LTRIM$(STR$(2& ^ GOAL)) + "!", "You did it. Enter goes on, Esc ends.", again
      IF again = 0 THEN EXIT SUB
      DrawBoard
    END IF
  LOOP WHILE MovesLeft
  PLAY "MB T120 L8 O2 G E C <L4 G"
  Pause .6
  ShowPanel "NO MOVES LEFT", "Enter plays again, Esc goes back", again
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter. A swipe is the same as an arrow, and a tap gives "tap".
  k$ = INKEY$
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  IF k$ = "" THEN
    IF PEN(0) THEN
      k$ = "tap"
      DO: LOOP WHILE PEN(3)                   ' Until the finger goes up
      dx = PEN(4) - PEN(1): dy = PEN(5) - PEN(2)
      IF ABS(dx) > 24 OR ABS(dy) > 24 THEN
        IF ABS(dx) > ABS(dy) THEN
          IF dx < 0 THEN k$ = "left" ELSE k$ = "right"
        ELSE
          IF dy < 0 THEN k$ = "up" ELSE k$ = "down"
        END IF
      END IF
    END IF
  END IF
  PressedKey$ = k$
END FUNCTION

SUB SaveBest
  OPEN "DOUBLE.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  kept& = best&
  CLOSE #1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowPanel (big$, small$, again)
  y = BOARDY + BOARD \ 2 - 50
  LINE (BOARDX + 14, y)-STEP(BOARD - 29, 99), 0, BF
  LINE (BOARDX + 16, y + 2)-STEP(BOARD - 33, 95), 13, B
  Center BOARDX + BOARD \ 2, y + 14, big$, 3, 14
  Center BOARDX + BOARD \ 2, y + 70, small$, 1, 15
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

SUB ShowScore
  IF score& > best& THEN best& = score&
  IF best& <> kept& THEN SaveBest
  FOR i = 0 TO 1
    LINE (442, 78 + i * 74)-STEP(168, 63), 1, BF
    IF i = 0 THEN s$ = "SCORE" ELSE s$ = "BEST"
    BigText 452, 84 + i * 74, s$, 1, 3
    IF i = 0 THEN s$ = LTRIM$(STR$(score&)) ELSE s$ = LTRIM$(STR$(best&))
    BigText 452, 104 + i * 74, s$, 2, 15
  NEXT
  ' The tiles that you have made so far
  highest = 0
  FOR r = 1 TO N
    FOR c = 1 TO N
      IF cell(r, c) > highest THEN highest = cell(r, c)
    NEXT
  NEXT
  FOR i = 1 TO 11
    x = 442 + ((i - 1) MOD 3) * 58: y = 236 + ((i - 1) \ 3) * 30
    IF i <= highest THEN shade = i + 2 ELSE shade = 2
    LINE (x, y)-STEP(52, 24), shade, BF
    ink = 15
    IF i < 3 THEN ink = 1
    IF i > highest THEN ink = 1
    Center x + 27, y + 5, LTRIM$(STR$(2& ^ i)), 1, ink
  NEXT
END SUB

SUB Slide (way$, moved)
  ' Works out where each tile goes, shows all of them on their way, and adds the pairs.
  DIM fromX(N * N), fromY(N * N), toX(N * N), toY(N * N), value(N * N), after(N, N)
  count = 0: moved = 0: joined = 0
  FOR lane = 1 TO N
    free = 1                                  ' The first free place, seen from the wall
    last = 0                                  ' The tile before it, if it may still be joined
    FOR place = 1 TO N
      CellAt way$, lane, place, r, c
      v = cell(r, c)
      IF v > 0 THEN
        IF v = last AND v < 17 THEN
          CellAt way$, lane, free - 1, r2, c2
          after(r2, c2) = v + 1
          score& = score& + 2& ^ (v + 1)
          last = 0
          IF v + 1 > joined THEN joined = v + 1
        ELSE
          CellAt way$, lane, free, r2, c2
          after(r2, c2) = v
          free = free + 1
          last = v
        END IF
        count = count + 1
        value(count) = v
        fromX(count) = SquareX(c): fromY(count) = SquareY(r)
        toX(count) = SquareX(c2): toY(count) = SquareY(r2)
        IF r <> r2 OR c <> c2 THEN moved = -1
      END IF
    NEXT
  NEXT
  IF moved = 0 THEN EXIT SUB

  FOR frame = 1 TO FRAMES
    FOR i = 1 TO count
      oldX = fromX(i) + (toX(i) - fromX(i)) * (frame - 1) \ FRAMES
      oldY = fromY(i) + (toY(i) - fromY(i)) * (frame - 1) \ FRAMES
      x = fromX(i) + (toX(i) - fromX(i)) * frame \ FRAMES
      y = fromY(i) + (toY(i) - fromY(i)) * frame \ FRAMES
      IF x < oldX THEN Uncover x + TILE, y, oldX + TILE - 1, y + TILE - 1
      IF x > oldX THEN Uncover oldX, y, x - 1, y + TILE - 1
      IF y < oldY THEN Uncover x, y + TILE, x + TILE - 1, oldY + TILE - 1
      IF y > oldY THEN Uncover x, oldY, x + TILE - 1, y - 1
      IF x <> oldX OR y <> oldY THEN PUT (x, y), picture(0, value(i)), PSET
    NEXT
    Pause .012
  NEXT
  FOR r = 1 TO N
    FOR c = 1 TO N
      cell(r, c) = after(r, c)
      DrawSquare r, c
    NEXT
  NEXT
  IF joined > 0 THEN SOUND 200 + joined * 70, .8 ELSE SOUND 160, .3
END SUB

FUNCTION SquareX (c)
  SquareX = BOARDX + GAP + (c - 1) * (TILE + GAP)
END FUNCTION

FUNCTION SquareY (r)
  SquareY = BOARDY + GAP + (r - 1) * (TILE + GAP)
END FUNCTION

SUB TitleScreen (go)
  CLS
  Center 325, 45, "DOUBLE", 5, 1
  Center 320, 40, "DOUBLE", 5, 13
  FOR i = 1 TO GOAL
    r = (i - 1) \ 6
    x = 320 - 6 * 47 + ((i - 1) MOD 6) * 94 + 5
    IF r = (GOAL - 1) \ 6 THEN x = x + (5 - (GOAL - 1) MOD 6) * 47
    DrawTile x, 146 + r * 94, 84, i
    SOUND 250 + i * 60, .4
    Pause .04
  NEXT
  Center 320, 356, "Two equal tiles that meet become one with twice the number.", 1, 3
  Center 320, 378, "How far do you get before the board is full?", 1, 3
  Center 320, 428, "Enter  play          Esc  stop", 1, 15
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "space" OR k$ = "esc" OR k$ = "tap"
  RANDOMIZE TIMER
  go = (k$ <> "esc")
END SUB

SUB Uncover (x1, y1, x2, y2)
  ' Draws a strip of the empty board, where a tile has just been.
  LINE (x1, y1)-(x2, y2), 1, BF
  FOR i = 1 TO N
    a = SquareX(i): b = a + TILE - 1
    IF y2 - y1 = TILE - 1 THEN                ' The strip of a tile that goes sideways
      IF a < x1 THEN a = x1
      IF b > x2 THEN b = x2
      IF a <= b THEN LINE (a, y1)-(b, y2), 2, BF
    ELSE
      a = SquareY(i): b = a + TILE - 1
      IF a < y1 THEN a = y1
      IF b > y2 THEN b = y2
      IF a <= b THEN LINE (x1, a)-(x2, b), 2, BF
    END IF
  NEXT
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION
