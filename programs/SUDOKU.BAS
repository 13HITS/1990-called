' Title: Sudoku
' Kind: Puzzles
' About: A new number puzzle each time, with exactly one solution.
' Keys: Arrows and 1 to 9. Space is the pencil, 0 rubs out, H helps, Enter opens the pad, Esc goes back.
' Touch: Tap a square, and then a number beside the board. The pencil is for small notes.
DEFINT A-Z
CONST MAXWRONG = 5            ' Mistakes until the game is lost. Try 99
CONST SQUARE = 44             ' The size of a square in dots
CONST BOARDX = 22, BOARDY = 52

' The levels: name, and how many numbers are there at the start.
' With fewer than 24 it takes very long to find a puzzle.
LevelData:
DATA "Easy", 42
DATA "Normal", 34
DATA "Hard", 27

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED value(81), answer(81), given(81), notes(81)
DIM SHARED rowOf(81), colOf(81), boxOf(81)    ' Where each of the 81 squares is
DIM SHARED level, givens, at, pencil, seconds, wrongs, hints
DIM SHARED padAt, padOpen, said               ' said is -1 if there is a message to wipe out
' For the solver: a bit for each number that is used in a row, a column or a box
DIM SHARED inRow(9), inCol(9), inBox(9), power(9), bitsIn(511)
DIM SHARED blank(81), tries(81), choice(81), putThere(81)
DIM SHARED tapX, tapY                         ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadFont
SetColours
Prepare
level = 1
DO
  TitleScreen
  IF level = 0 THEN EXIT DO
  DO
    PlayPuzzle again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Sudoku."
END

' Red, green and blue, from 0 to 63, for each of the sixteen colours
ColourData:
DATA 8,10,19,  61,61,59,  54,57,60,  24,30,44,  34,42,54,  8,24,58,  60,10,12,  34,39,50
DATA 63,55,24,  38,53,63,  6,42,24,  15,19,32,  20,26,44,  38,46,58,  63,55,24,  63,63,63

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

SUB ChooseSquare (depth, count, best)
  ' Finds the empty square with the fewest numbers that still fit. This keeps the solver quick.
  fewest = 10
  FOR i = 1 TO count
    s = blank(i)
    IF value(s) = 0 THEN
      free = 511 AND NOT (inRow(rowOf(s)) OR inCol(colOf(s)) OR inBox(boxOf(s)))
      IF bitsIn(free) < fewest THEN
        fewest = bitsIn(free): best = s: tries(depth) = free
        IF fewest < 2 THEN EXIT FOR
      END IF
    END IF
  NEXT
  choice(depth) = best
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB CountSolutions (limit, found)
  ' Fills the empty squares of value() in every way, until limit solutions are found.
  ' The first one goes to answer(). In the end value() is as it was.
  FOR i = 1 TO 9: inRow(i) = 0: inCol(i) = 0: inBox(i) = 0: NEXT
  count = 0: found = 0
  FOR s = 1 TO 81
    IF value(s) = 0 THEN
      count = count + 1: blank(count) = s
    ELSE
      Flip s, value(s)
    END IF
  NEXT
  depth = 1
  ChooseSquare depth, count, s
  DO WHILE depth > 0
    s = choice(depth)
    IF value(s) > 0 THEN Flip s, value(s): value(s) = 0       ' Take back what was tried
    IF tries(depth) = 0 OR found = limit THEN
      depth = depth - 1
    ELSE
      DO                                                      ' One of the numbers that fit
        n = INT(RND * 9) + 1
      LOOP UNTIL tries(depth) AND power(n)
      tries(depth) = tries(depth) - power(n)
      value(s) = n
      Flip s, n
      IF depth = count THEN
        found = found + 1
        IF found = 1 THEN
          FOR i = 1 TO 81: answer(i) = value(i): NEXT
        END IF
      ELSE
        depth = depth + 1
        ChooseSquare depth, count, s
      END IF
    END IF
  LOOP
END SUB

SUB DrawBoard
  LINE (BOARDX - 3, BOARDY - 3)-STEP(SQUARE * 9 + 8, SQUARE * 9 + 8), 3, BF
  FOR s = 1 TO 81: DrawSquare s: NEXT
END SUB

SUB DrawButton (i)
  ' 1 to 9 are numbers, with how many are still missing. Then come the three tools.
  x = 444 + ((i - 1) MOD 3) * 60: y = 118 + ((i - 1) \ 3) * 58
  c = 12: ink = 15
  IF i = 11 AND pencil THEN c = 14: ink = 0
  edge = 0
  IF padOpen AND i = padAt THEN edge = 14
  LINE (x, y)-STEP(54, 52), edge, BF
  LINE (x + 3, y + 3)-STEP(48, 46), c, BF
  IF i <= 9 THEN
    missing = 9
    FOR s = 1 TO 81
      IF value(s) = i AND answer(s) = i THEN missing = missing - 1
    NEXT
    IF missing = 0 THEN LINE (x + 3, y + 3)-STEP(48, 46), 11, BF: ink = 4
    BigText x + 10, y + 11, Num$(i), 2, ink
    IF missing > 0 THEN BigText x + 38, y + 28, Num$(missing), 1, 13
  ELSE
    s$ = "Rub"
    IF i = 11 THEN s$ = "Pencil"
    IF i = 12 THEN s$ = "Hint"
    Center x + 28, y + 18, s$, 1, ink
  END IF
END SUB

SUB DrawPad
  FOR i = 1 TO 12: DrawButton i: NEXT
END SUB

SUB DrawSquare (s)
  x = BOARDX + (colOf(s) - 1) * SQUARE + (colOf(s) - 1) \ 3
  y = BOARDY + (rowOf(s) - 1) * SQUARE + (rowOf(s) - 1) \ 3
  c = 1 + boxOf(s) MOD 2                      ' Two shades for the boxes
  IF at > 0 THEN
    IF value(at) > 0 AND value(s) = value(at) THEN c = 9
  END IF
  LINE (x, y)-STEP(SQUARE - 1, SQUARE - 1), 4, BF
  LINE (x + 1, y + 1)-STEP(SQUARE - 3, SQUARE - 3), c, BF
  IF s = at THEN
    LINE (x, y)-STEP(SQUARE - 1, SQUARE - 1), 0, BF
    LINE (x + 1, y + 1)-STEP(SQUARE - 3, SQUARE - 3), 8, BF
    LINE (x + 4, y + 4)-STEP(SQUARE - 9, SQUARE - 9), c, BF
  END IF
  IF value(s) > 0 THEN
    ink = 5
    IF given(s) = 1 THEN ink = 0
    IF given(s) = 2 THEN ink = 10             ' A hint
    IF value(s) <> answer(s) THEN ink = 6
    BigText x + 14, y + 8, Num$(value(s)), 2, ink
  ELSE
    FOR n = 1 TO 9
      IF notes(s) AND power(n) THEN
        BigText x + 5 + ((n - 1) MOD 3) * 13, y + 2 + ((n - 1) \ 3) * 13, Num$(n), 1, 7
      END IF
    NEXT
  END IF
END SUB

SUB Flip (s, n)
  ' Marks a number as used in the row, the column and the box of a square, or as free again.
  inRow(rowOf(s)) = inRow(rowOf(s)) XOR power(n)
  inCol(colOf(s)) = inCol(colOf(s)) XOR power(n)
  inBox(boxOf(s)) = inBox(boxOf(s)) XOR power(n)
END SUB

SUB GiveHint
  IF value(at) = answer(at) THEN
    Say "This square is right already. Go to another one.", 13
    EXIT SUB
  END IF
  value(at) = answer(at)
  given(at) = 2
  DrawButton value(at)
  hints = hints + 1
  SOUND 700, 1: SOUND 900, 1
  RubNotes
  ShowSame value(at)
  ShowStatus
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

SUB MakePuzzle
  ' First a full board: three boxes get numbers by chance, and the solver does the rest.
  DIM order(81), deck(9)
  FOR s = 1 TO 81: value(s) = 0: given(s) = 0: notes(s) = 0: NEXT
  FOR box = 0 TO 2
    FOR i = 1 TO 9: deck(i) = i: NEXT
    FOR i = 1 TO 9
      SWAP deck(i), deck(INT(RND * 9) + 1)
    NEXT
    FOR i = 0 TO 8
      value(box * 30 + (i \ 3) * 9 + i MOD 3 + 1) = deck(i + 1)
    NEXT
  NEXT
  CountSolutions 1, found
  FOR s = 1 TO 81: value(s) = answer(s): order(s) = s: NEXT
  FOR i = 1 TO 81: SWAP order(i), order(INT(RND * 81) + 1): NEXT

  ' Then numbers go away in pairs, as long as there is only one solution.
  remaining = 81
  FOR i = 1 TO 81
    s = order(i): t = 82 - s
    IF value(s) > 0 AND remaining > givens THEN
      keep1 = value(s): keep2 = value(t)
      value(s) = 0: value(t) = 0
      CountSolutions 2, found
      IF found > 1 THEN
        value(s) = keep1: value(t) = keep2
      ELSE
        remaining = remaining - 2 - (s = t)
      END IF
    END IF
    LINE (220, 250)-STEP(i * 200 \ 81, 9), 14, BF
  NEXT
  CountSolutions 1, found                     ' This fills in answer()
  FOR s = 1 TO 81
    IF value(s) > 0 THEN given(s) = 1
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

SUB PlayPuzzle (again)
  RESTORE LevelData
  FOR i = 1 TO level: READ s$, givens: NEXT
  CLS
  Center 320, 206, "A new puzzle for you", 2, 15
  LINE (217, 247)-(423, 262), 13, B
  MakePuzzle
  at = 41: pencil = 0: padAt = 5: padOpen = 0
  seconds = 0: wrongs = 0: hints = 0
  CLS
  BigText 23, 11, "SUDOKU", 2, 12
  BigText 20, 8, "SUDOKU", 2, 14
  BigText 130, 18, s$, 1, 13
  DrawBoard
  DrawPad
  ShowStatus
  ShowTime
  Say "", 0
  start# = TIMER
  early = PEN(0)                              ' Forget a second tap on the title

  DO
    k$ = PressedKey$
    IF k$ = "tap" THEN k$ = Tapped$
    IF k$ <> "" THEN
      IF padOpen THEN UsePad k$ ELSE UseBoard k$
      IF k$ = "leave" THEN again = 0: EXIT SUB
    END IF
    now# = TIMER
    IF now# < start# THEN start# = start# - 86400     ' Midnight
    IF INT(now# - start#) > seconds AND seconds < 5999 THEN seconds = seconds + 1: ShowTime
    solved = -1
    IF k$ <> "" THEN
      FOR s = 1 TO 81
        IF value(s) <> answer(s) THEN solved = 0: EXIT FOR
      NEXT
    ELSE
      solved = 0
    END IF
  LOOP UNTIL solved OR wrongs >= MAXWRONG
  ShowEnd solved, again
END SUB

SUB Prepare
  ' Tables that save the solver a lot of time.
  FOR s = 1 TO 81
    rowOf(s) = (s - 1) \ 9 + 1
    colOf(s) = (s - 1) MOD 9 + 1
    boxOf(s) = ((s - 1) \ 27) * 3 + (colOf(s) - 1) \ 3 + 1
  NEXT
  FOR n = 1 TO 9: power(n) = 2 ^ (n - 1): NEXT
  FOR i = 0 TO 511
    FOR n = 1 TO 9
      IF i AND power(n) THEN bitsIn(i) = bitsIn(i) + 1
    NEXT
  NEXT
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

SUB RubNotes
  ' A new number makes the same note useless in its row, column and box.
  FOR s = 1 TO 81
    IF rowOf(s) = rowOf(at) OR colOf(s) = colOf(at) OR boxOf(s) = boxOf(at) THEN
      IF notes(s) AND power(value(at)) THEN notes(s) = notes(s) - power(value(at)): DrawSquare s
    END IF
  NEXT
END SUB

SUB Say (s$, c)
  ' A message in the bottom line, or the keys if there is none.
  LINE (0, 458)-(639, 479), 0, BF
  said = (s$ <> "")
  IF s$ = "" THEN
    Center 320, 461, "1-9 write   0 rub out   Space pencil   H hint   Enter pad   Esc go back", 1, 13
  ELSE
    Center 320, 461, s$, 1, c
  END IF
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowEnd (solved, again)
  at = 0
  IF solved THEN
    PLAY "MB T180 L16 O3 C E G > C E G > C8 < G8 > L4 C"
    FOR i = 1 TO 81                           ' The numbers turn green, one after the other
      given(i) = 2
      DrawSquare i
      Pause .015
    NEXT
    big$ = "SOLVED!": c = 14
  ELSE
    PLAY "MB T120 L8 O2 G E C < L4 G"
    FOR i = 1 TO 81
      IF value(i) <> answer(i) THEN value(i) = answer(i): given(i) = 2: Pause .02
      DrawSquare i
    NEXT
    big$ = "TOO BAD": c = 6
  END IF
  LINE (434, 104)-(639, 352), 0, BF
  LINE (438, 118)-(622, 340), 13, B
  Center 530, 134, big$, 2, c
  IF solved THEN
    Center 530, 182, "Time " + Clock$(seconds), 1, 15
    Center 530, 204, "Mistakes" + STR$(wrongs), 1, 15
    Center 530, 226, "Hints" + STR$(hints), 1, 15
  ELSE
    Center 530, 182, "Those were" + STR$(MAXWRONG), 1, 15
    Center 530, 204, "mistakes. The", 1, 15
    Center 530, 226, "answer is green.", 1, 15
  END IF
  BigText 460, 276, "Enter  a new one", 1, 13
  BigText 460, 298, "Esc    go back", 1, 13
  LINE (0, 458)-(639, 479), 0, BF
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc")
END SUB

SUB ShowSame (n)
  ' Draws all squares with this number again, because their colour has changed.
  FOR s = 1 TO 81
    IF value(s) = n AND n > 0 THEN DrawSquare s
  NEXT
  DrawSquare at
END SUB

SUB ShowStatus
  LINE (440, 366)-(639, 420), 0, BF
  BigText 446, 366, "Mistakes" + STR$(wrongs) + " of" + STR$(MAXWRONG), 1, 13
  BigText 446, 388, "Hints" + STR$(hints), 1, 13
END SUB

SUB ShowTime
  LINE (440, 60)-(639, 96), 0, BF
  BigText 446, 60, Clock$(seconds), 2, 15
END SUB

FUNCTION Tapped$
  ' A tap on the pad is the same as the key for it, and "tap" is left for the board.
  IF padOpen THEN padOpen = 0: DrawButton padAt: Say "", 0
  IF tapX >= 441 AND tapX < 621 AND tapY >= 115 AND tapY < 347 THEN
    i = ((tapY - 115) \ 58) * 3 + (tapX - 441) \ 60 + 1
    Tapped$ = MID$("1234567890 h", i, 1)
    IF i = 11 THEN Tapped$ = "space"
  ELSEIF tapX >= BOARDX AND tapX < BOARDX + SQUARE * 9 AND tapY >= BOARDY AND tapY < BOARDY + SQUARE * 9 THEN
    Tapped$ = "tap"
  END IF
END FUNCTION

SUB TitleScreen
  ' Leaves the chosen level, or 0 to stop.
  CLS
  LINE (56, 116)-(290, 350), 3, BF
  FOR i = 0 TO 8                              ' One big box
    x = 60 + (i MOD 3) * 76: y = 120 + (i \ 3) * 76
    c = 1: IF i > 5 THEN c = 2
    LINE (x, y)-STEP(73, 73), c, BF
    ink = 5: IF i > 5 THEN ink = 7
    BigText x + 21, y + 9, MID$("SUDOKU123", i + 1, 1), 4, ink
  NEXT
  BigText 346, 116, "Every row, column and", 1, 13
  BigText 346, 134, "box needs the numbers", 1, 13
  BigText 346, 152, "from 1 to 9 once.", 1, 13
  Center 320, 430, "Up and Down choose     Enter starts     Esc stops", 1, 13
  IF level = 0 THEN level = 1
  DO
    RESTORE LevelData
    FOR i = 1 TO 3
      READ s$, count
      y = 184 + (i - 1) * 58
      c = 13: IF i = level THEN c = 14
      LINE (346, y)-(590, y + 48), 0, BF
      LINE (346, y)-(590, y + 48), c, B
      IF i = level THEN LINE (347, y + 1)-(589, y + 47), c, B
      BigText 362, y + 9, s$, 2, c
      BigText 482, y + 17, STR$(count) + " or so", 1, 15
    NEXT
    k$ = WaitKey$
    SELECT CASE k$
      CASE "up", "left": IF level > 1 THEN level = level - 1: SOUND 500, .4
      CASE "down", "right": IF level < 3 THEN level = level + 1: SOUND 600, .4
      CASE "1", "2", "3": level = VAL(k$)
      CASE "enter", "space": RANDOMIZE TIMER: EXIT SUB
      CASE "tap"
        i = (tapY - 121) \ 58                 ' The nearest of the three signs
        IF tapX >= 330 AND i >= 1 AND i <= 3 THEN level = i: RANDOMIZE TIMER: EXIT SUB
      CASE "esc": level = 0: EXIT SUB
    END SELECT
  LOOP
END SUB

SUB UseBoard (k$)
  IF said THEN Say "", 0
  old = at
  SELECT CASE k$
    CASE "left": at = at - 1 - 9 * (colOf(at) = 1)
    CASE "right": at = at + 1 + 9 * (colOf(at) = 9)
    CASE "up": at = at - 9 - 81 * (at < 10)
    CASE "down": at = at + 9 + 81 * (at > 72)
    CASE "tap": at = ((tapY - BOARDY) \ SQUARE) * 9 + (tapX - BOARDX) \ SQUARE + 1
    CASE "space": pencil = NOT pencil: SOUND 600, .4: DrawButton 11
    CASE "enter"
      padOpen = -1
      DrawButton padAt
      Say "Arrows and Enter choose from the pad. Esc leaves it.", 13
    CASE "0", CHR$(8), CHR$(0) + "s": WriteNumber 0
    CASE "h": GiveHint
    CASE "esc": k$ = "leave"
    CASE "1" TO "9": IF LEN(k$) = 1 THEN WriteNumber VAL(k$)
  END SELECT
  IF at <> old THEN
    newAt = at
    IF value(old) <> value(newAt) THEN        ' Other numbers light up now
      ShowSame value(old)
    END IF
    DrawSquare old
    ShowSame value(at)
    SOUND 400, .1
  END IF
END SUB

SUB UsePad (k$)
  old = padAt
  SELECT CASE k$
    CASE "left": padAt = padAt - 1: IF padAt < 1 THEN padAt = 12
    CASE "right": padAt = padAt MOD 12 + 1
    CASE "up": padAt = padAt - 3: IF padAt < 1 THEN padAt = padAt + 12
    CASE "down": padAt = padAt + 3: IF padAt > 12 THEN padAt = padAt - 12
    CASE "enter", "space"
      padOpen = 0
      Say "", 0
      SELECT CASE padAt
        CASE 10: WriteNumber 0
        CASE 11: pencil = NOT pencil
        CASE 12: GiveHint
        CASE ELSE: WriteNumber padAt
      END SELECT
    CASE "1" TO "9": IF LEN(k$) = 1 THEN padOpen = 0: Say "", 0: WriteNumber VAL(k$)
    CASE "esc": padOpen = 0: Say "", 0
  END SELECT
  DrawButton old
  DrawButton padAt
  DrawButton 11
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB WriteNumber (n)
  ' Writes a number or a note in the square of the cursor. 0 rubs out.
  IF given(at) > 0 OR value(at) = answer(at) THEN
    SOUND 110, 1
    EXIT SUB
  END IF
  before = value(at)
  IF n = 0 THEN
    value(at) = 0: notes(at) = 0
  ELSEIF pencil THEN
    value(at) = 0
    notes(at) = notes(at) XOR power(n)
    SOUND 900, .3
  ELSE
    value(at) = n
    IF n = answer(at) THEN
      SOUND 500 + n * 40, .8
      RubNotes
    ELSEIF n <> before THEN
      wrongs = wrongs + 1
      SOUND 120, 4
      ShowStatus
    END IF
  END IF
  after = value(at)
  IF before <> after THEN ShowSame before
  ShowSame after
  IF before > 0 THEN DrawButton before
  IF after > 0 THEN DrawButton after
END SUB
