' Title: Mines
' Kind: Puzzles
' About: Find all the mines in the meadow. The numbers tell where they are.
' Keys: Arrows move. Space opens a square, Enter puts a flag on it. Esc goes back.
' Touch: Tap a square to open it. Hold your finger on a square to put a flag there.
DEFINT A-Z
' The three meadows: columns, rows, mines and the size of a square in dots.
' More mines make it harder. It all fits if columns * dots is at most 624 and rows * dots 380.
MeadowData:
DATA "Small", 9, 9, 10, 41
DATA "Middle", 16, 11, 27, 34
DATA "Large", 24, 15, 66, 25

CONST CLOSED = 0, OPENED = 1, FLAGGED = 2     ' What a square can be

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED meadow$(3), columns(3), rows(3), mines(3), dots(3), best(3)
DIM SHARED size, w, h, side, boardX, boardY   ' The meadow that is played
DIM SHARED mine(0 TO 20, 0 TO 40)             ' 1 if there is a mine. One square more on each side
DIM SHARED near(0 TO 20, 0 TO 40)             ' How many mines are around a square
DIM SHARED state(0 TO 20, 0 TO 40)
DIM SHARED atX, atY, flags, toOpen, seconds
DIM SHARED queueX(800), queueY(800)
DIM SHARED tapX, tapY                         ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
LoadFont
SetColours
RESTORE MeadowData
FOR i = 1 TO 3
  READ meadow$(i), columns(i), rows(i), mines(i), dots(i)
NEXT
size = 1
DO
  TitleScreen
  IF size = 0 THEN EXIT DO
  DO
    PlayGame again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Mines."
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' Numbers 1 to 8 are the numbers on the squares.
ColourData:
DATA 5,13,11,  8,24,58,  6,34,10,  58,10,8,  34,10,46,  38,16,4,  2,36,42,  8,8,12,  32,30,34
DATA 34,52,20,  30,48,17,  59,51,40,  56,47,35,  34,48,40,  63,54,16,  63,63,63

SUB Announce (big$, c, small$)
  ' The line above the meadow and the one below it.
  LINE (200, 4)-(440, 50), 0, BF
  Center 320, 4, big$, 3, c
  LINE (0, 456)-(639, 479), 0, BF
  Center 320, 460, small$, 1, 13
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

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB DrawCursor
  x = SquareX(atX): y = SquareY(atY)
  LINE (x, y)-STEP(side - 1, side - 1), 15, B
  LINE (x + 1, y + 1)-STEP(side - 3, side - 3), 15, B
  LINE (x + 2, y + 2)-STEP(side - 5, side - 5), 7, B
END SUB

SUB DrawFlag (x, y, s, pole)
  LINE (x + s * 3 \ 8, y + s \ 6)-(x + s * 3 \ 8 + s \ 16, y + s * 5 \ 6), pole, BF
  FOR i = 0 TO s \ 3
    LINE (x + s * 3 \ 8, y + s \ 6 + i)-STEP(s \ 2 - ABS(i * 2 - s \ 3) * 3 \ 2 + s \ 12, 0), 3
  NEXT
  LINE (x + s \ 4, y + s * 5 \ 6)-(x + s * 5 \ 8, y + s * 5 \ 6 + s \ 20), pole, BF
END SUB

SUB DrawMine (x, y, s)
  mx = x + s \ 2: my = y + s \ 2: r = s \ 4
  FOR i = -r TO r                             ' A ball, line by line
    half = SQR(r * r - i * i) + .4
    LINE (mx - half, my + i)-(mx + half, my + i), 7
  NEXT
  FOR i = 0 TO s \ 24                         ' Its spikes
    LINE (mx - r - s \ 9, my + i)-(mx + r + s \ 9, my + i), 7
    LINE (mx + i, my - r - s \ 9)-(mx + i, my + r + s \ 9), 7
    LINE (mx - r + i, my - r)-(mx + r + i, my + r), 7
    LINE (mx - r + i, my + r)-(mx + r + i, my - r), 7
  NEXT
  LINE (mx - r \ 2, my - r \ 2)-STEP(s \ 14, s \ 14), 15, BF
END SUB

SUB DrawSquare (c, r)
  x = SquareX(c): y = SquareY(r)
  shade = (r + c) MOD 2                       ' Light and dark squares take turns
  IF state(r, c) = OPENED THEN
    LINE (x, y)-STEP(side - 1, side - 1), 11 + shade, BF
    IF mine(r, c) THEN
      DrawMine x, y, side
    ELSEIF near(r, c) > 0 THEN
      big = 1: IF side > 30 THEN big = 2
      Center x + side \ 2, y + side \ 2 - 7 * big, Num$(near(r, c)), big, near(r, c)
    END IF
  ELSE
    LINE (x, y)-STEP(side - 1, side - 1), 9 + shade, BF
    IF state(r, c) = FLAGGED THEN DrawFlag x, y, side, 7
  END IF
END SUB

SUB Explode
  ' Shows every mine, and crosses out the flags that were wrong.
  x = SquareX(atX) + side \ 2: y = SquareY(atY) + side \ 2
  FOR i = 1 TO 12
    SOUND 60 + INT(RND * 90), .6
    CIRCLE (x, y), i * side \ 8, 14 - 11 * (i MOD 2)
    CIRCLE (x, y), i * side \ 8 + 1, 3
    Pause .03
  NEXT
  FOR r = 1 TO h: FOR c = 1 TO w: DrawSquare c, r: NEXT c, r
  state(atY, atX) = OPENED
  LINE (SquareX(atX), SquareY(atY))-STEP(side - 1, side - 1), 3, BF
  DrawMine SquareX(atX), SquareY(atY), side
  FOR r = 1 TO h
    FOR c = 1 TO w
      IF mine(r, c) AND state(r, c) = CLOSED THEN
        state(r, c) = OPENED
        DrawSquare c, r
        SOUND 100 + INT(RND * 40), .3
        Pause .03
      ELSEIF state(r, c) = FLAGGED AND mine(r, c) = 0 THEN
        x = SquareX(c): y = SquareY(r)
        FOR i = 0 TO 2
          LINE (x + 4 + i, y + 4)-(x + side - 7 + i, y + side - 5), 7
          LINE (x + side - 7 + i, y + 4)-(x + 4 + i, y + side - 5), 7
        NEXT
      END IF
    NEXT
  NEXT
END SUB

FUNCTION FlagsAround (c, r)
  count = 0
  FOR y = r - 1 TO r + 1
    FOR x = c - 1 TO c + 1
      IF state(y, x) = FLAGGED THEN count = count + 1
    NEXT
  NEXT
  FlagsAround = count
END FUNCTION

SUB HideMines
  ' After the first square is opened, so that it and those around it are safe.
  todo = mines(size)
  DO WHILE todo > 0
    c = INT(RND * w) + 1: r = INT(RND * h) + 1
    IF mine(r, c) = 0 AND (ABS(c - atX) > 1 OR ABS(r - atY) > 1) THEN
      mine(r, c) = 1
      todo = todo - 1
      FOR y = r - 1 TO r + 1
        FOR x = c - 1 TO c + 1
          near(y, x) = near(y, x) + 1
        NEXT
      NEXT
    END IF
  LOOP
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "MINES.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "MINES.DAT" FOR INPUT AS #1
  FOR i = 1 TO 3
    IF NOT EOF(1) THEN INPUT #1, best(i)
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

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB OpenRest (hit)
  ' On a number with all its flags, Space opens the other squares around it.
  c = atX: r = atY
  IF near(r, c) = 0 OR FlagsAround(c, r) <> near(r, c) THEN SOUND 90, 1: EXIT SUB
  FOR y = r - 1 TO r + 1
    FOR x = c - 1 TO c + 1
      IF x > 0 AND y > 0 AND x <= w AND y <= h AND hit = 0 THEN OpenSquare x, y, hit
    NEXT
  NEXT
END SUB

SUB OpenSquare (c, r, hit)
  ' Opens a square. One without mines around it opens its neighbours too, and they
  ' theirs: all these wait in a queue. hit tells if there was a mine.
  IF state(r, c) <> CLOSED THEN EXIT SUB
  IF mine(r, c) THEN hit = -1: atX = c: atY = r: EXIT SUB
  first = 1: last = 1
  queueX(1) = c: queueY(1) = r
  state(r, c) = OPENED
  DO WHILE first <= last
    qx = queueX(first): qy = queueY(first)
    first = first + 1
    toOpen = toOpen - 1
    DrawSquare qx, qy
    IF near(qy, qx) = 0 THEN
      FOR y = qy - 1 TO qy + 1
        FOR x = qx - 1 TO qx + 1
          IF x > 0 AND y > 0 AND x <= w AND y <= h THEN
            IF state(y, x) = CLOSED THEN
              state(y, x) = OPENED
              last = last + 1
              queueX(last) = x: queueY(last) = y
            END IF
          END IF
        NEXT
      NEXT
    END IF
  LOOP
  IF last > 8 THEN SOUND 500, .5: SOUND 700, .5 ELSE SOUND 500, .4
END SUB

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayGame (again)
  w = columns(size): h = rows(size): side = dots(size)
  boardX = 320 - w * side \ 2
  boardY = 254 - h * side \ 2
  FOR r = 0 TO h + 1
    FOR c = 0 TO w + 1
      mine(r, c) = 0: near(r, c) = 0: state(r, c) = CLOSED
    NEXT
  NEXT
  CLS
  LINE (boardX - 4, boardY - 4)-(boardX + w * side + 3, boardY + h * side + 3), 13, B
  LINE (boardX - 3, boardY - 3)-(boardX + w * side + 2, boardY + h * side + 2), 13, B
  FOR r = 1 TO h: FOR c = 1 TO w: DrawSquare c, r: NEXT c, r
  Announce "MINES", 14, "Arrows  move       Space  open       Enter  flag       Esc  go back"
  DrawFlag boardX, 8, 36, 13
  atX = (w + 1) \ 2: atY = (h + 1) \ 2
  flags = 0: seconds = 0
  toOpen = w * h - mines(size)
  started = 0: hit = 0
  ShowFlags
  ShowTime
  DrawCursor
  DO
    k$ = PressedKey$
    IF k$ = "tap" THEN k$ = Tapped$
    IF k$ <> "" THEN
      DrawSquare atX, atY
      SELECT CASE k$
        CASE "left": atX = atX - 1: IF atX < 1 THEN atX = w
        CASE "right": atX = atX + 1: IF atX > w THEN atX = 1
        CASE "up": atY = atY - 1: IF atY < 1 THEN atY = h
        CASE "down": atY = atY + 1: IF atY > h THEN atY = 1
        CASE "enter", "f"
          IF state(atY, atX) = OPENED THEN
            SOUND 90, 1
          ELSE
            state(atY, atX) = FLAGGED - state(atY, atX)
            flags = flags + state(atY, atX) - 1
            ShowFlags
            SOUND 800, .4
          END IF
        CASE "space"
          IF started = 0 AND state(atY, atX) = CLOSED THEN
            HideMines
            started = -1
            start# = TIMER
          END IF
          IF state(atY, atX) = OPENED THEN
            OpenRest hit
          ELSE
            OpenSquare atX, atY, hit
          END IF
        CASE "esc": again = 0: EXIT SUB
      END SELECT
      IF hit = 0 AND toOpen > 0 THEN
        DrawSquare atX, atY
        DrawCursor
      END IF
    END IF
    IF started THEN
      now# = TIMER
      IF now# < start# THEN start# = start# - 86400     ' Midnight
      IF INT(now# - start#) > seconds AND seconds < 5999 THEN seconds = seconds + 1: ShowTime
    END IF
  LOOP UNTIL hit OR toOpen = 0

  IF hit THEN
    Explode
    Announce "BOOM!", 3, "That was a mine.     Enter  try again     Esc  go back"
  ELSE
    FOR r = 1 TO h
      FOR c = 1 TO w
        IF mine(r, c) THEN state(r, c) = FLAGGED: DrawSquare c, r
      NEXT
    NEXT
    flags = mines(size)
    ShowFlags
    PLAY "MB T180 L16 O3 C E G > C8 < G > L4 C"
    s$ = "Every mine found in " + Clock$(seconds) + "."
    IF best(size) = 0 OR seconds < best(size) THEN best(size) = seconds: SaveBest: s$ = s$ + " Your best time!"
    Announce "CLEAR!", 14, s$ + "    Enter  play again    Esc  back"
  END IF
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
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
  OPEN "MINES.DAT" FOR OUTPUT AS #1
  FOR i = 1 TO 3: PRINT #1, best(i): NEXT
  CLOSE #1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowFlags
  LINE (boardX + 36, 8)-(boardX + 110, 44), 0, BF
  BigText boardX + 38, 12, LTRIM$(STR$(mines(size) - flags)), 2, 15
END SUB

SUB ShowTime
  s$ = Clock$(seconds)
  LINE (boardX + w * side - 82, 8)-(boardX + w * side + 3, 44), 0, BF
  BigText boardX + w * side - LEN(s$) * 16, 12, s$, 2, 15
END SUB

FUNCTION SquareX (c)
  SquareX = boardX + (c - 1) * side
END FUNCTION

FUNCTION SquareY (r)
  SquareY = boardY + (r - 1) * side
END FUNCTION

FUNCTION Tapped$
  ' The cursor goes along with the finger. Where it leaves, a square opens, and where it rests, there comes a flag.
  t# = TIMER
  DO
    c = (PEN(4) - boardX + side) \ side: r = (PEN(5) - boardY + side) \ side
    inside = c >= 1 AND c <= w AND r >= 1 AND r <= h
    IF inside AND (c <> atX OR r <> atY) THEN
      DrawSquare atX, atY
      atX = c: atY = r
      DrawCursor
      t# = TIMER
    END IF
    IF inside AND TIMER > t# + .45 THEN Tapped$ = "enter": EXIT FUNCTION
  LOOP WHILE PEN(3)
  IF inside THEN Tapped$ = "space"
END FUNCTION

SUB TitleScreen
  ' Leaves the chosen meadow in size, or 0 to stop.
  CLS
  Center 325, 27, "MINES", 6, 7
  Center 320, 22, "MINES", 6, 14
  ' A piece of meadow, as an example
  w = 16: h = 2: side = 38: boardX = 16: boardY = 140
  FOR c = 1 TO w
    FOR r = 1 TO h
      s$ = MID$(".F1  1F..1 1F2....1  11.*1 112F1", (r - 1) * w + c, 1)
      state(r, c) = OPENED: near(r, c) = VAL(s$): mine(r, c) = 0
      IF s$ = "." THEN state(r, c) = CLOSED
      IF s$ = "F" THEN state(r, c) = FLAGGED
      IF s$ = "*" THEN mine(r, c) = 1
      DrawSquare c, r
    NEXT
  NEXT
  Center 320, 238, "A number says how many mines are in the eight squares around it.", 1, 13
  Center 320, 444, "Up and Down choose     Enter starts     Esc stops", 1, 13
  IF size = 0 THEN size = 1
  DO
    FOR i = 1 TO 3
      y = 274 + (i - 1) * 52
      IF i = size THEN c = 14 ELSE c = 13
      LINE (130, y)-(510, y + 42), 0, BF
      LINE (130, y)-(510, y + 42), c, B
      IF i = size THEN LINE (131, y + 1)-(509, y + 41), c, B
      BigText 146, y + 6, meadow$(i), 2, c
      s$ = Num$(columns(i)) + " x" + STR$(rows(i)) + "," + STR$(mines(i)) + " mines"
      BigText 262, y + 14, s$, 1, 15
      IF best(i) > 0 THEN BigText 422, y + 14, "Best " + Clock$(best(i)), 1, 14
    NEXT
    k$ = WaitKey$
    SELECT CASE k$
      CASE "up", "left": IF size > 1 THEN size = size - 1: SOUND 500, .4
      CASE "down", "right": IF size < 3 THEN size = size + 1: SOUND 600, .4
      CASE "1", "2", "3": size = VAL(k$)
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"
        i = (tapY - 217) \ 52                 ' The nearest of the three signs
        IF i >= 1 AND i <= 3 THEN size = i: RANDOMIZE TIMER: EXIT SUB
      CASE "esc": size = 0: EXIT SUB
    END SELECT
  LOOP
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION
