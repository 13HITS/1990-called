' Title: Fifteen
' Kind: Puzzles
' About: Slide the numbered tiles until they are in order.
' Keys: Arrows slide a tile into the gap. Enter deals again. Esc goes back.
' Touch: Tap a tile beside the gap, or further away in its row or column to slide several.
DEFINT A-Z
CONST SLIDESTEPS = 6          ' Try 2 for quick tiles or 20 for slow ones
CONST MIXING = 25             ' Moves per square when mixing. Try 1 for a very easy game
CONST BOARD = 360             ' The board's width in dots: 3, 4 and 5 all divide it
CONST BOARDX = 36, BOARDY = 92

DIM SHARED shape(32 TO 126, 15), bit(8)         ' Letters for BigText
DIM SHARED tile(1 TO 5, 1 TO 5)                 ' tile(row, column); 0 is the gap
DIM SHARED n, side, gapRow, gapCol              ' n squares of side dots each
DIM SHARED moves, seconds, bestMoves(3 TO 5), bestTime(3 TO 5)
DIM SHARED picture(3700)                        ' The tile that slides
DIM SHARED tapX, tapY                           ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
LoadFont
SetColours
n = 4
DO
  ChooseSize
  IF n = 0 THEN EXIT DO
  DO
    PlayRound again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Fifteen."
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours
ColourData:
DATA 3,6,13,  14,28,52,  30,46,63,  6,14,30,  12,38,24,  28,54,38,  5,20,12,  42,47,55
DATA 14,19,30,  1,3,7,  58,40,8,  63,57,28,  34,21,3,  63,30,30,  63,52,16,  63,63,63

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

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB ChooseSize
  ' The title screen. It leaves the choice in n, or 0 to stop.
  CLS
  FOR i = 1 TO 7
    DrawTile 71 + i * 72 - 72, 48, 68, MID$("FIFTEEN", i, 1), (i MOD 2) + 1
  NEXT
  Center 320, 150, "Slide the tiles until they are in order.", 1, 7
  IF n = 0 THEN n = 4
  FOR i = 3 TO 5: DrawChoice i, i = n: NEXT
  Center 320, 430, "Left and Right choose     Enter starts     Esc stops", 1, 7
  DO
    k$ = WaitKey$
    old = n
    SELECT CASE k$
      CASE "left": IF n > 3 THEN n = n - 1
      CASE "right": IF n < 5 THEN n = n + 1
      CASE "3", "4", "5": n = VAL(k$)
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"
        IF tapY >= 190 AND tapY < 400 AND tapX >= 65 AND tapX < 575 THEN
          n = (tapX - 65) \ 170 + 3: RANDOMIZE TIMER: EXIT SUB
        END IF
      CASE "esc": n = 0: EXIT SUB
    END SELECT
    IF n <> old THEN DrawChoice old, 0: DrawChoice n, -1: SOUND 500 + n * 60, .5
  LOOP
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB DrawBoard
  LINE (BOARDX - 12, BOARDY - 12)-STEP(BOARD + 23, BOARD + 23), 8, BF
  LINE (BOARDX - 4, BOARDY - 4)-STEP(BOARD + 7, BOARD + 7), 9, BF
END SUB

SUB DrawChoice (size, chosen)
  ' A little board with the name of its size below.
  x = 80 + (size - 3) * 170
  IF chosen THEN c = 14 ELSE c = 8
  FOR i = 0 TO 2: LINE (x - i, 200 - i)-(x + 139 + i, 389 + i), c, B: NEXT
  cell = 108 \ size
  FOR i = 0 TO size * size - 2
    px = x + 16 + (i MOD size) * cell
    py = 216 + (i \ size) * cell
    LINE (px + 1, py + 1)-STEP(cell - 3, cell - 3), 2 - chosen * 8, BF
  NEXT
  s$ = MID$("Easy   ClassicHard   ", (size - 3) * 7 + 1, 7)
  s$ = RTRIM$(s$)
  LINE (x + 4, 336)-STEP(131, 48), 0, BF
  BigText x + 46, 338, Num$(size) + " x" + STR$(size), 1, 15
  Center x + 70, 360, s$, 1, c + (c = 8)
END SUB

SUB DrawSquare (row, col)
  x = BOARDX + (col - 1) * side
  y = BOARDY + (row - 1) * side
  t = tile(row, col)
  IF t = 0 THEN
    LINE (x, y)-STEP(side - 1, side - 1), 9, BF
  ELSE
    ' A tile that is where it belongs is green.
    DrawTile x, y, side, Num$(t), 1 - (t = (row - 1) * n + col)
  END IF
END SUB

SUB DrawTile (x, y, size, label$, kind)
  ' Kind 1 is blue, 2 is green and 3 is gold: three colours each.
  c = kind * 3 - 2
  IF kind = 3 THEN c = 10
  LINE (x, y)-STEP(size - 1, size - 1), 9, BF
  LINE (x + 2, y + 1)-STEP(size - 5, size - 3), c, BF
  LINE (x + 1, y + 2)-STEP(size - 3, size - 5), c, BF
  LINE (x + 3, y + 1)-STEP(size - 7, 2), c + 1, BF
  LINE (x + 1, y + 3)-STEP(1, size - 8), c + 1, BF
  LINE (x + 3, y + size - 5)-STEP(size - 7, 3), c + 2, BF
  LINE (x + size - 3, y + 3)-STEP(1, size - 8), c + 2, BF
  big = size \ 24
  tx = x + (size - LEN(label$) * 8 * big) \ 2
  ty = y + (size - 14 * big) \ 2
  BigText tx + big, ty + big, label$, big, c + 2
  BigText tx, ty, label$, big, 15
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "FIFTEEN.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "FIFTEEN.DAT" FOR INPUT AS #1
  FOR i = 3 TO 5
    IF NOT EOF(1) THEN INPUT #1, bestMoves(i), bestTime(i)
  NEXT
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

SUB Mix
  ' Makes the moves of a player who isn't looking, so every board can be solved.
  FOR row = 1 TO n
    FOR col = 1 TO n
      tile(row, col) = (row - 1) * n + col
    NEXT
  NEXT
  tile(n, n) = 0: gapRow = n: gapCol = n
  last = -1
  FOR i = 1 TO n * n * MIXING
    DO
      way = INT(RND * 4)                        ' 0 up, 1 right, 2 down, 3 left
      dr = (way = 0) - (way = 2)
      dc = (way = 3) - (way = 1)
      row = gapRow + dr: col = gapCol + dc
    LOOP WHILE (way + 2) MOD 4 = last OR row < 1 OR row > n OR col < 1 OR col > n
    last = way
    tile(gapRow, gapCol) = tile(row, col)
    tile(row, col) = 0: gapRow = row: gapCol = col
  NEXT
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayRound (again)
  side = BOARD \ n
  Mix
  CLS
  BigText BOARDX - 10, 16, "FIFTEEN", 3, 15
  DrawBoard
  FOR row = 1 TO n
    FOR col = 1 TO n
      DrawSquare row, col
      SOUND 300 + 20 * (row * n + col), .3
      Pause .03
    NEXT
  NEXT
  moves = 0: seconds = 0
  ShowNumber 0, "MOVES", "0"
  ShowNumber 1, "TIME", "0:00"
  ShowBest
  COLOR 7
  LOCATE 21, 56: PRINT "Arrows slide a tile";
  LOCATE 22, 56: PRINT "Enter  deals again";
  LOCATE 23, 56: PRINT "Esc    goes back";
  COLOR 5
  LOCATE 25, 56: PRINT "Green tiles are";
  LOCATE 26, 56: PRINT "where they belong.";

  early = PEN(0)                  ' Forget a second tap on the title
  start# = TIMER
  DO
    k$ = PressedKey$
    SELECT CASE k$
      CASE "up": Slide 1, 0
      CASE "down": Slide -1, 0
      CASE "left": Slide 0, 1
      CASE "right": Slide 0, -1
      CASE "tap": SlideTo (tapY - BOARDY + side) \ side, (tapX - BOARDX + side) \ side
      CASE "enter": again = -1: EXIT SUB
      CASE "esc": again = 0: EXIT SUB
    END SELECT
    now# = TIMER
    IF now# < start# THEN start# = start# - 86400       ' Midnight
    IF INT(now# - start#) > seconds AND seconds < 5999 THEN
      seconds = seconds + 1
      ShowNumber 1, "TIME", Clock$(seconds)
    END IF
  LOOP UNTIL Solved
  Win again
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter, and "tap" for a tap or a click.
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
  IF k$ = "" THEN IF PEN(0) THEN k$ = "tap": tapX = PEN(1): tapY = PEN(2)
  PressedKey$ = k$
END FUNCTION

SUB SaveBest
  OPEN "FIFTEEN.DAT" FOR OUTPUT AS #1
  FOR i = 3 TO 5: PRINT #1, bestMoves(i), bestTime(i): NEXT
  CLOSE #1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowBest
  s$ = "-"
  IF bestMoves(n) > 0 THEN s$ = Num$(bestMoves(n)) + " / " + Clock$(bestTime(n))
  ShowNumber 2, "BEST", s$
END SUB

SUB ShowNumber (place, label$, value$)
  y = 80 + place * 78
  LINE (428, y)-STEP(180, 67), 8, BF
  BigText 440, y + 7, label$, 1, 7
  size = 2
  IF LEN(value$) > 10 THEN size = 1
  BigText 440, y + 28, value$, size, 14
END SUB

SUB Slide (dr, dc)
  ' Moves the tile below, above or beside the gap into it.
  row = gapRow + dr: col = gapCol + dc
  IF row < 1 OR row > n OR col < 1 OR col > n THEN SOUND 90, 1: EXIT SUB
  x = BOARDX + (col - 1) * side: y = BOARDY + (row - 1) * side
  GET (x, y)-STEP(side - 1, side - 1), picture
  oldX = x: oldY = y
  FOR i = 1 TO SLIDESTEPS
    newX = x - dc * side * i \ SLIDESTEPS
    newY = y - dr * side * i \ SLIDESTEPS
    PUT (newX, newY), picture, PSET
    ' Clean only the strip that the tile has left.
    IF newX < oldX THEN LINE (newX + side, y)-(oldX + side - 1, y + side - 1), 9, BF
    IF newX > oldX THEN LINE (oldX, y)-(newX - 1, y + side - 1), 9, BF
    IF newY < oldY THEN LINE (x, newY + side)-(x + side - 1, oldY + side - 1), 9, BF
    IF newY > oldY THEN LINE (x, oldY)-(x + side - 1, newY - 1), 9, BF
    oldX = newX: oldY = newY
    Pause .012
  NEXT
  tile(gapRow, gapCol) = tile(row, col)
  tile(row, col) = 0
  DrawSquare gapRow, gapCol
  IF tile(gapRow, gapCol) = (gapRow - 1) * n + gapCol THEN SOUND 700, .7 ELSE SOUND 220, .5
  gapRow = row: gapCol = col
  IF moves < 32000 THEN moves = moves + 1
  ShowNumber 0, "MOVES", Num$(moves)
END SUB

SUB SlideTo (row, col)
  ' The tile that was tapped slides, and with it all those between it and the gap.
  IF row < 1 OR row > n OR col < 1 OR col > n THEN EXIT SUB
  IF row <> gapRow AND col <> gapCol THEN SOUND 90, 1: EXIT SUB
  DO UNTIL row = gapRow AND col = gapCol
    Slide SGN(row - gapRow), SGN(col - gapCol)
  LOOP
END SUB

FUNCTION Solved
  Solved = -1
  FOR i = 1 TO n * n - 1
    IF tile((i - 1) \ n + 1, (i - 1) MOD n + 1) <> i THEN Solved = 0: EXIT FUNCTION
  NEXT
END FUNCTION

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB Win (again)
  ' A wave of gold runs over the board. Then the result, and another round if wanted.
  PLAY "MB T200 L16 O3 C E G > C E G > L8 C"
  FOR i = 0 TO n * n - 2
    row = i \ n + 1: col = i MOD n + 1
    DrawTile BOARDX + (col - 1) * side, BOARDY + (row - 1) * side, side, Num$(i + 1), 3
    Pause .05
  NEXT
  record = bestMoves(n) = 0 OR moves < bestMoves(n)
  IF record THEN bestMoves(n) = moves: bestTime(n) = seconds: SaveBest
  ShowBest
  y = BOARDY + BOARD \ 2 - 66
  LINE (BOARDX + 20, y)-STEP(BOARD - 41, 131), 9, BF
  LINE (BOARDX + 22, y + 2)-STEP(BOARD - 45, 127), 14, B
  middle = BOARDX + BOARD \ 2
  Center middle, y + 12, "SOLVED!", 3, 14
  s$ = Num$(moves) + " moves in " + Clock$(seconds)
  IF record THEN s$ = s$ + ", your best"
  Center middle, y + 68, s$, 1, 15
  Center middle, y + 98, "Enter plays again, Esc goes back", 1, 7
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps during the show
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB
