' Title: Lights
' Kind: Puzzles
' About: Put out every light in the house, so that all can sleep.
' Keys: Arrows choose a window, Space presses it, Enter gives a hint, R starts again, Esc goes back.
' Touch: Tap a window to press its switch. Enter gives a hint, R starts again. Buttons: enter, R
DEFINT A-Z
CONST SURPRISE = 6            ' Presses that a surprise level is made of. Try 3 or 12
CONST HOUSEX = 440            ' The middle of the house
CONST GROUND = 432            ' Where it stands

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED n, cell, houseLeft, houseTop       ' n x n windows of cell dots each
DIM SHARED lit(1 TO 6, 1 TO 6)                ' -1 if the window is lit
DIM SHARED todo(1 TO 6, 1 TO 6)               ' -1 if pressing it once more helps
DIM SHARED level, levels, title$, fewest      ' The level, and how many there are
DIM SHARED stars(1 TO 25)                     ' Moons won in each level
DIM SHARED row, col, presses, hints
DIM SHARED tapRow, tapCol                     ' The window that was tapped

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadFont
SetColours
CountLevels
row = 1: col = 1
DO
  ChooseLevel
  IF level = 0 THEN EXIT DO
  DO
    PlayLevel
  LOOP UNTIL level = 0
LOOP
SCREEN 0
PRINT "Good night. Thanks for playing Lights."
END

' Each level has a name, a size, and its solution: # is a window to press.
' The lights that these presses change are lit at the start, so every level
' that you write here can be solved. Up to 24 fit, from 3 to 6 windows wide.
LevelData:
DATA "Just one", 3, "...", ".#.", "..."
DATA "Two of them", 3, "#..", "...", "..#"
DATA "Corners", 3, "#.#", "...", "#.#"
DATA "Everybody up", 3, "#.#", ".#.", "#.#"
DATA "Crossing", 4, "....", "#..#", "#..#", "...."
DATA "The frame", 4, "#..#", "....", "....", "#..#"
DATA "Party", 4, ".#..", "...#", "#...", "..#."
DATA "Corner rooms", 5, "#...#", ".....", ".....", ".....", "#...#"
DATA "The fir tree", 5, ".....", "..#..", ".....", ".#.#.", "..#.."
DATA "In the middle", 4, "....", "....", ".##.", "####"
DATA "Three floors", 5, "#..#.", ".....", "#..#.", ".....", "#..#."
DATA "Night watch", 5, ".....", "#...#", "##.##", "#...#", "....."
DATA "The ring", 3, "###", "#.#", "###"
DATA "Nine lamps", 5, ".....", "#.#.#", "#.#.#", "#.#.#", "....."
DATA "Chessboard", 5, "###..", ".....", ".#..#", "#.#.#", ".#..#"
DATA "Picture frame", 5, "###..", "#.#.#", "##...", ".....", ".#..#"
DATA "Great frame", 6, "#....#", "..##..", ".#..#.", ".#..#.", "..##..", "#....#"
DATA "First aid", 6, "......", "..##..", ".####.", ".####.", "..##..", "......"
DATA "New moon", 6, "##.#..", "..#...", "##....", "##....", "..#...", "##.#.."
DATA "Little house", 5, "#..#.", "##.##", "###..", ".###.", "...##"
DATA "Nobody sleeps", 5, "##...", "##.##", "..###", ".###.", ".##.#"
DATA "Christmas", 6, "######", ".#..#.", ".####.", "......", ".#..#.", "##..##"
DATA "Sweetheart", 6, "#.##.#", "##..##", ".####.", "#....#", "##..##", "#....#"
DATA "Big smile", 6, "#.##.#", "##..##", "##..##", "######", "..##..", "##..##"
DATA "", 0

' Red, green and blue, from 0 to 63, for each of the sixteen colours
ColourData:
DATA 3,5,17,  25,15,21,  19,11,17,  44,17,15,  31,11,12,  6,9,20,  11,17,33,  42,46,57
DATA 50,46,44,  5,18,14,  22,61,40,  63,45,14,  26,29,48,  33,16,10,  63,58,28,  63,63,63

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

SUB ChooseLevel
  ' The title screen is a house too: one window for each level, dark when it is solved.
  n = 5
  DrawNight
  BigText 27, 27, "LIGHTS", 4, 4
  BigText 24, 24, "LIGHTS", 4, 14
  BigText 24, 104, "Everyone wants to sleep,", 1, 7
  BigText 24, 122, "but the switches are odd:", 1, 7
  BigText 24, 140, "each one also changes the", 1, 7
  BigText 24, 158, "windows beside it, above", 1, 7
  BigText 24, 176, "it and below it.", 1, 7
  BigText 24, 340, "Arrows  choose a level", 1, 7
  BigText 24, 360, "Enter   go in", 1, 7
  BigText 24, 380, "Esc     stop", 1, 7
  FOR r = 1 TO 5
    FOR c = 1 TO 5
      DrawDoor r, c
    NEXT
  NEXT
  asleep = 0
  FOR i = 1 TO levels: asleep = asleep - (stars(i) > 0): NEXT
  s$ = Num$(asleep) + " of" + STR$(levels) + " levels asleep"
  IF asleep = levels THEN s$ = "The whole house sleeps!"
  BigText 24, 316, s$, 1, 10
  DO
    DrawCursor 10
    level = row * 5 - 5 + col
    IF level <= levels THEN
      RESTORE LevelData
      FOR i = 1 TO level
        READ title$, size
        FOR j = 1 TO size: READ s$: NEXT
      NEXT
      t$ = "Level" + STR$(level)
    ELSEIF level = 25 THEN
      t$ = "Surprise": title$ = "A new one each time"
    ELSE
      t$ = "": title$ = "Nobody lives here"
    END IF
    LINE (24, 220)-(250, 312), 0, BF
    BigText 24, 220, t$, 2, 15
    BigText 24, 260, title$, 1, 14
    IF stars(level) > 0 THEN DrawMoons 24, 286, stars(level)
    k$ = WaitKey$
    DrawCursor 1
    MoveCursor k$
    IF k$ = "esc" THEN level = 0: EXIT SUB
    IF k$ = "tap" THEN
      row = tapRow: col = tapCol
      level = row * 5 - 5 + col
      IF level <= levels OR level = 25 THEN RANDOMIZE TIMER: EXIT SUB
    END IF
    IF (k$ = "enter" OR k$ = "space") AND t$ <> "" THEN RANDOMIZE TIMER: EXIT SUB
  LOOP
END SUB

SUB CountLevels
  RESTORE LevelData
  DO
    READ title$, size
    IF size = 0 THEN EXIT DO
    levels = levels + 1
    FOR i = 1 TO size: READ s$: NEXT
  LOOP
END SUB

SUB DrawCursor (c)
  x = houseLeft + (col - 1) * cell: y = houseTop + (row - 1) * cell
  FOR i = 1 TO 3: LINE (x + i, y + i)-(x + cell - 1 - i, y + cell - 1 - i), c, B: NEXT
END SUB

SUB DrawDoor (r, c)
  ' A window of the title screen, with the number of its level.
  number = r * 5 - 5 + c
  lit(r, c) = stars(number) = 0 AND (number <= levels OR number = 25)
  x = houseLeft + (c - 1) * cell: y = houseTop + (r - 1) * cell
  LINE (x + 6, y + 6)-(x + cell - 7, y + cell - 7), 8, BF
  IF lit(r, c) THEN shade = 14 ELSE shade = 5
  LINE (x + 9, y + 9)-(x + cell - 10, y + cell - 10), shade, BF
  s$ = Num$(number)
  IF number = 25 THEN s$ = "?"
  IF lit(r, c) THEN shade = 13 ELSE shade = 12
  IF number <= levels OR number = 25 THEN Center x + cell \ 2, y + cell \ 2 - 15, s$, 2, shade
END SUB

SUB DrawMoons (x, y, count)
  FOR i = 0 TO 2
    IF i < count THEN c = 14 ELSE c = 12
    CIRCLE (x + 12 + i * 34, y + 12), 11, c
    IF i < count THEN
      PAINT (x + 12 + i * 34, y + 12), c, c
      CIRCLE (x + 18 + i * 34, y + 8), 9, 0
      PAINT (x + 18 + i * 34, y + 8), 0, 0
    END IF
  NEXT
END SUB

SUB DrawNight
  ' The sky, the moon, the ground, and a house for n x n windows.
  CLS
  cell = 78 - (n - 2) * 6 - (n = 3) * 6
  houseLeft = HOUSEX - n * cell \ 2
  houseTop = GROUND - 14 - n * cell
  FOR i = 1 TO 60                                 ' Stars, but none behind the texts
    x = 236 + (i * 97) MOD 400: y = (i * 53) MOD 410
    PSET (x, y), 12
    IF i MOD 5 = 0 THEN LINE (x - 1, y)-(x + 1, y), 15: LINE (x, y - 1)-(x, y + 1), 15
  NEXT
  CIRCLE (600, 38), 22, 14: PAINT (600, 38), 14, 14
  CIRCLE (592, 32), 5, 11: CIRCLE (606, 46), 7, 11: CIRCLE (608, 28), 3, 11
  LINE (0, GROUND)-(639, 479), 9, BF
  FOR x = 6 TO houseLeft - 44 STEP 16             ' The fence
    LINE (x, GROUND - 16)-STEP(7, 24), 8, BF
    LINE (x + 2, GROUND - 19)-STEP(3, 2), 8, BF
  NEXT
  LINE (0, GROUND - 10)-(x - 5, GROUND - 7), 8, BF
  LINE (0, GROUND)-(x - 5, GROUND + 3), 8, BF
  x1 = houseLeft - 14: x2 = houseLeft + n * cell + 13
  ' The chimney and the roof
  LINE (x1 + 40, houseTop - 52)-(x1 + 64, houseTop - 12), 2, BF
  LINE (x1 + 36, houseTop - 56)-(x1 + 68, houseTop - 50), 4, BF
  FOR i = 0 TO 37
    c = 3: IF i MOD 8 = 7 THEN c = 4
    LINE (x1 - 14 + i, houseTop - 9 - i)-(x2 + 14 - i, houseTop - 9 - i), c
  NEXT
  LINE (x1, houseTop - 8)-(x2, GROUND - 1), 1, BF
  LINE (x1, houseTop - 8)-(x2, houseTop - 6), 4, BF
  FOR y = houseTop TO GROUND - 8 STEP 8
    FOR x = x1 + ((y \ 8) MOD 2) * 12 TO x2 - 12 STEP 24
      LINE (x, y)-(x + 10, y), 2
    NEXT
  NEXT
END SUB

SUB DrawWindow (r, c)
  x = houseLeft + (c - 1) * cell + 7: y = houseTop + (r - 1) * cell + 7
  size = cell - 15
  LINE (x - 1, y - 1)-STEP(size + 2, size + 2), 8, BF
  x = x + 2: y = y + 2: size = size - 4
  middle = x + size \ 2: low = y + size
  IF lit(r, c) THEN
    LINE (x, y)-STEP(size, size), 14, BF
    LINE (x, y + size * 2 \ 3)-(x + size, low), 11, BF
    SELECT CASE (r * 3 + c * 5) MOD 7
      CASE 0, 1                                   ' Somebody looks out
        CIRCLE (middle, y + size * 2 \ 5), size \ 7, 13
        PAINT (middle, y + size * 2 \ 5), 13, 13
        LINE (middle - size \ 5, y + size * 3 \ 5)-(middle + size \ 5, low), 13, BF
      CASE 2, 3                                   ' A plant
        LINE (middle - size \ 8, low - size \ 5)-(middle + size \ 8, low), 3, BF
        FOR i = -2 TO 2
          LINE (middle, low - size \ 5)-(middle + i * size \ 8, low - size \ 2 + ABS(i) * 3), 9
          LINE (middle + 1, low - size \ 5)-(middle + 1 + i * size \ 8, low - size \ 2 + ABS(i) * 3), 9
        NEXT
      CASE 4                                      ' A cat
        w = size \ 7
        LINE (middle - w, low - w * 2)-(middle + w, low), 13, BF
        LINE (middle - w - 1, low - w * 7 \ 2)-(middle + w + 1, low - w * 3 \ 2), 13, BF
        FOR i = 0 TO w - 1
          LINE (middle - w - 1, low - w * 7 \ 2 - i)-STEP(w - 1 - i, 0), 13
          LINE (middle + w + 1, low - w * 7 \ 2 - i)-STEP(i - w + 1, 0), 13
        NEXT
        LINE (middle + w, low - 2)-STEP(w, 1), 13, BF
        LINE (middle + w * 2, low - w * 2)-STEP(1, w * 2 - 1), 13, BF
      CASE ELSE                                   ' Curtains
        FOR i = 0 TO size \ 4
          LINE (x + i, y)-(x + i, low - i * 2), 13 - 10 * (i MOD 3 > 0)
          LINE (x + size - i, y)-(x + size - i, low - i * 2), 13 - 10 * (i MOD 3 > 0)
        NEXT
    END SELECT
  ELSE
    LINE (x, y)-STEP(size, size), 5, BF
    FOR i = 0 TO size \ 5: LINE (x + size \ 2 + i, y + 3)-(x + 3, y + size \ 2 + i), 6: NEXT
  END IF
  LINE (middle - 1, y)-(middle, low), 8, B
  LINE (x, y + size \ 3)-(x + size, y + size \ 3), 8
END SUB

SUB Flip (r, c)
  ' Changes one window, if there is one.
  IF r < 1 OR r > n OR c < 1 OR c > n THEN EXIT SUB
  lit(r, c) = NOT lit(r, c)
END SUB

SUB GiveHint
  ' Shows one window that belongs to the solution.
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF todo(r, c) AND (r <> row OR c <> col) THEN goR = r: goC = c
    NEXT
  NEXT
  IF goR = 0 THEN goR = row: goC = col
  hints = hints + 1
  row = goR: col = goC
  FOR i = 1 TO 3
    DrawCursor 15: SOUND 900, .5: Pause .12
    DrawCursor 1: Pause .1
  NEXT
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

SUB MakeLevel
  ' Presses the windows of the solution, starting from a dark house.
  IF level = 25 THEN
    n = 5: title$ = "A surprise"
  ELSE
    RESTORE LevelData
    FOR i = 1 TO level - 1
      READ title$, n
      FOR j = 1 TO n: READ s$: NEXT
    NEXT
    READ title$, n
  END IF
  FOR r = 1 TO 6: FOR c = 1 TO 6: lit(r, c) = 0: todo(r, c) = 0: NEXT c, r
  fewest = 0
  FOR r = 1 TO n
    IF level < 25 THEN READ s$
    FOR c = 1 TO n
      IF level < 25 THEN IF MID$(s$, c, 1) = "#" THEN PressWindow r, c: fewest = fewest + 1
    NEXT
  NEXT
  IF level = 25 THEN
    DO WHILE fewest < SURPRISE
      r = INT(RND * n) + 1: c = INT(RND * n) + 1
      IF todo(r, c) = 0 THEN PressWindow r, c: fewest = fewest + 1
    LOOP
  END IF
END SUB

SUB MoveCursor (k$)
  ' The cursor comes in again on the other side.
  SELECT CASE k$
    CASE "up": row = row - 1: IF row < 1 THEN row = n
    CASE "down": row = row + 1: IF row > n THEN row = 1
    CASE "left": col = col - 1: IF col < 1 THEN col = n
    CASE "right": col = col + 1: IF col > n THEN col = 1
    CASE ELSE: EXIT SUB
  END SELECT
  SOUND 500, .2
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayLevel
  ' Plays the level. After it, level is the next one, or 0 to go back.
  MakeLevel
  DrawNight
  FOR r = 1 TO n: FOR c = 1 TO n: DrawWindow r, c: NEXT c, r
  IF level = 25 THEN s$ = "SURPRISE" ELSE s$ = "LEVEL" + STR$(level)
  BigText 27, 27, s$, 3, 4
  BigText 24, 24, s$, 3, 14
  BigText 24, 80, title$, 1, 15
  BigText 24, 130, "Presses", 1, 7
  BigText 24, 200, "It can be done in " + Num$(fewest), 1, 7
  BigText 24, 300, "Arrows  choose a window", 1, 7
  BigText 24, 320, "Space   press it", 1, 7
  BigText 24, 340, "Enter   a hint", 1, 7
  IF level = 25 THEN s$ = "another one" ELSE s$ = "start again"
  BigText 24, 360, "R       " + s$, 1, 7
  BigText 24, 380, "Esc     go back", 1, 7
  presses = 0: hints = 0
  row = (n + 1) \ 2: col = row
  ShowPresses
  early = PEN(0)                                  ' Forget a second tap on the title
  DO
    DrawCursor 10
    k$ = WaitKey$
    DrawCursor 1
    SELECT CASE k$
      CASE "space", "tap"
        IF k$ = "tap" THEN row = tapRow: col = tapCol
        PressWindow row, col
        IF presses < 999 THEN presses = presses + 1
        FOR r = row - 1 TO row + 1
          FOR c = col - 1 TO col + 1
            inside = r > 0 AND c > 0 AND r <= n AND c <= n
            IF inside AND ABS(r - row) + ABS(c - col) < 2 THEN DrawWindow r, c
          NEXT
        NEXT
        IF lit(row, col) THEN SOUND 700, .6 ELSE SOUND 250, .6
        ShowPresses
      CASE "enter": GiveHint
      CASE "r": EXIT SUB
      CASE "esc"
        row = (level - 1) \ 5 + 1: col = (level - 1) MOD 5 + 1
        level = 0: EXIT SUB
      CASE ELSE: MoveCursor k$
    END SELECT
    dark = -1
    FOR r = 1 TO n: FOR c = 1 TO n: dark = dark AND NOT lit(r, c): NEXT c, r
  LOOP UNTIL dark
  ShowResult
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter. A tap on a window gives "tap", and one beside the house "off".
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
      tapRow = (PEN(2) - houseTop + cell) \ cell: tapCol = (PEN(1) - houseLeft + cell) \ cell
      k$ = "off"
      IF tapRow >= 1 AND tapRow <= n AND tapCol >= 1 AND tapCol <= n THEN k$ = "tap"
    END IF
  END IF
  PressedKey$ = k$
END FUNCTION

SUB PressWindow (r, c)
  todo(r, c) = NOT todo(r, c)
  Flip r, c
  Flip r - 1, c
  Flip r + 1, c
  Flip r, c - 1
  Flip r, c + 1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowPresses
  LINE (24, 148)-(200, 195), 0, BF
  BigText 24, 146, Num$(presses), 3, 15
END SUB

SUB ShowResult
  won = 1
  IF presses <= fewest * 2 THEN won = 2
  IF presses <= fewest AND hints = 0 THEN won = 3
  IF won > stars(level) THEN stars(level) = won
  PLAY "MB T140 L8 O3 G E C L4 < G"
  FOR i = 1 TO 3                                  ' The house snores
    BigText houseLeft + 34 + i * 22, houseTop - 58 - i * 16, "Z", 1, 15 + (i = 1) * 8
    Pause .3
  NEXT
  LINE (300, 180)-(579, 350), 0, BF
  LINE (302, 182)-(577, 348), 14, B
  Center 440, 196, "GOOD NIGHT", 3, 14
  DrawMoons 390, 250, won
  s$ = Num$(presses) + " presses"
  IF presses = 1 THEN s$ = "1 press"
  IF hints > 0 THEN s$ = s$ + " and" + STR$(hints) + " hint"
  IF hints > 1 THEN s$ = s$ + "s"
  Center 440, 286, s$, 1, 15
  Center 440, 316, "Enter goes on, Esc goes back", 1, 7
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0       ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap" OR k$ = "off"
  IF k$ <> "esc" AND level < levels THEN
    level = level + 1
  ELSEIF k$ = "esc" OR level < 25 THEN
    row = (level - 1) \ 5 + 1: col = (level - 1) MOD 5 + 1
    level = 0
  END IF
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION
