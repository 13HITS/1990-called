' Title: Beehive
' Kind: Daily
' About: One bee for each row, column and color. A new hive every day.
' Keys: Arrows move. Space marks a square, again it puts a bee there. Enter opens the menu, Esc goes back.
' Touch: Tap a square to mark it, and tap it again to put a bee there.
DEFINT A-Z
CONST GAME = "BEEHIVE", NICENAME = "Beehive"
CONST GOODBYE = "The bees will build a new hive tomorrow."
CONST RULES = "One bee for each row, column and color. Bees never touch, even at a corner."
CONST HELPER = -1             ' Little dots where a bee can't go any more. Try 0
CONST BOARD = 432             ' The size of the board in dots
CONST CROSS = 1, BEE = 2      ' What a square can hold. 0 is nothing

' For each day of the week, from Monday: how hard it is, the size of the hive (up to 9), and how
' many times you have to think around a corner to solve it, at least and at most.
LevelData:
DATA easy, 7, 0, 0
DATA easy, 7, 1, 4
DATA fair, 8, 0, 2
DATA fair, 8, 2, 4
DATA tricky, 8, 4, 99
DATA hard, 9, 1, 4
DATA very hard, 9, 3, 99

KeyData:
DATA "Arrows  move", "Space   mark it,", "        then a bee", "Enter   this menu"
DATA "U       undo", "Esc     go back"

CONST MAXDAYS = 1500          ' How many results the file keeps
CONST PLAYING = 0, SOLVED = 1, GAVEUP = 2, AWAY = 3       ' How the game stands
CONST ONTIME = 1, LATE = 2, SEEN = 3          ' How a day ended: SEEN is given up

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED today, puzzle, weekday             ' Days have numbers. 1 is 1 January 1990
DIM SHARED made                               ' The puzzle that is ready to play, or 0
DIM SHARED ending, seconds, hints, said       ' said is -1 if there is a message to wipe out
DIM SHARED menu$(4), menuAt, menuOpen, sure
DIM SHARED tapX, tapY                         ' Where the screen was touched
' The results: the day, seconds, hints and how it ended. They are in the file too
DIM SHARED dayOf(MAXDAYS + 1), timeOf(MAXDAYS + 1), hintsOf(MAXDAYS + 1), kindOf(MAXDAYS + 1)
DIM SHARED results, streak, longest, trouble

' The puzzle
DIM SHARED n, patch(10, 10), home(10)         ' n x n squares with their patches, and the solution
DIM SHARED mark(9, 9), atR, atC, size         ' What the player put there, and the cursor
DIM SHARED undoR(200), undoC(200), undoWas(200), undos
' For making puzzles. A row of squares is kept in one number, with a bit for each column
DIM SHARED power(10), bitsIn(511), columnOf(256), near(10), all
DIM SHARED other(10), patchBit(10, 10), homeBit(10)
DIM SHARED part(9, 10), top(9), low(9)        ' part(f, r) is what patch f has in row r
DIM SHARED maybe(10), rowDone(10), colDone(10), patchDone(10), missing
DIM SHARED cells                              ' Of the honeycomb that grows meanwhile

SCREEN 12
PEN ON
LoadFont
SetColours
Prepare
today = DayNumber
puzzle = today
LoadResults
DO
  DrawTitle
  ChooseDay
  IF puzzle = 0 THEN EXIT DO
  PlayPuzzle
LOOP
SCREEN 0
PRINT GOODBYE
END

FileTrouble:                  ' Errors with files come here, and the program goes on
trouble = -1
RESUME NEXT

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' 1 to 6 and 9 to 11 are the patches, 12 the lines, 13 is for mistakes.
ColourData:
DATA 11,6,3,  60,31,27,  37,53,29,  30,44,61,  63,55,34,  46,35,58,  26,51,50,  46,38,26
DATA 25,16,8,  63,43,51,  52,52,51,  46,32,19,  8,4,2,  61,6,6,  63,47,8,  63,61,54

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

SUB Celebrate
  ' The bees dance.
  PLAY "MB T180 L16 O3 C E G > C E G > C8 < G8 > L4 C"
  FOR i = 1 TO 3
    FOR r = 1 TO n
      DrawSquare r, home(r)
      DrawBee SquareX(home(r)) + size \ 2, SquareX(r) + size \ 2 - 4 * (i MOD 2), size * 2 \ 5
      Pause .04
    NEXT
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB CheckHive
  ' Solved if every row has a bee, and all of them are happy.
  FOR r = 1 TO n
    bees = 0
    FOR c = 1 TO n
      IF mark(r, c) = BEE THEN
        bees = bees + 1
        IF Troubled(r, c) THEN EXIT SUB
      END IF
    NEXT
    IF bees <> 1 THEN EXIT SUB
  NEXT
  ending = SOLVED
END SUB

SUB ChooseDay
  ' The lower part of the title screen. Leaves the chosen day in puzzle, or 0 to stop.
  Center 320, 456, "Left, Right  a day    Up, Down  a week    Enter  play    Esc  stop", 1, 7
  drawn = 0
  DO
    IF DayNumber <> today THEN today = DayNumber: puzzle = today: drawn = 0   ' Midnight!
    IF drawn <> puzzle THEN
      LINE (0, 292)-(639, 350), 0, BF
      LINE (0, 420)-(639, 450), 0, BF
      Center 320, 294, DateText$(puzzle), 2, 15
      IF puzzle > 1 THEN BigText 40, 294, "<", 2, 14
      IF puzzle < today THEN BigText 584, 294, ">", 2, 14
      s$ = "Puzzle" + STR$(puzzle) + ", " + Level$((puzzle - 1) MOD 7 + 1) + ". "
      IF made = puzzle THEN
        s$ = s$ + "It waits for you at " + Clock$(seconds) + "."
      ELSE
        s$ = s$ + ResultText$(puzzle)
      END IF
      Center 320, 330, s$, 1, 14
      CountStreak
      first = today - 13                      ' A row of 14 days, up to today if that fits
      IF puzzle < first THEN first = puzzle
      IF stays THEN first = oldFirst: stays = 0           ' The day stays under the finger
      IF drawn = 0 OR first <> oldFirst THEN LINE (0, 352)-(639, 416), 0, BF
      FOR i = 0 TO 13
        number = first + i
        fresh = drawn = 0 OR first <> oldFirst OR number = drawn OR number = puzzle
        IF fresh AND number > 0 THEN DrawDay number, 56 + i * 38, 374
      NEXT
      oldFirst = first
      drawn = puzzle
      s$ = "Streak: " + Plural$(streak, "day") + "      Longest: " + Plural$(longest, "day")
      IF Shareable(puzzle) THEN s$ = s$ + "      S  share"
      Center 320, 424, s$, 1, 15
    END IF
    k$ = PressedKey$
    IF k$ = "tap" THEN
      SELECT CASE tapY
        CASE IS < 286: k$ = "enter"           ' The picture
        CASE IS < 352                         ' The date, between its arrows
          k$ = "enter"
          IF tapX < 120 THEN k$ = "left"
          IF tapX > 519 THEN k$ = "right"
        CASE IS < 412                         ' A day. The one that is chosen starts
          i = (tapX - 54) \ 38
          IF i < 0 THEN i = 0
          IF i > 13 THEN i = 13
          IF first + i = puzzle THEN k$ = "enter" ELSE puzzle = first + i: stays = -1
        CASE IS < 450: IF tapX > 432 THEN k$ = "s"
        CASE ELSE                             ' The words in the last line
          k$ = "left"
          IF tapX > 99 THEN k$ = "right"
          IF tapX > 215 THEN k$ = "up"
          IF tapX > 259 THEN k$ = "down"
          IF tapX > 375 THEN k$ = "enter"
          IF tapX > 495 THEN k$ = ""
      END SELECT
    END IF
    SELECT CASE k$
      CASE "left": puzzle = puzzle - 1
      CASE "right": puzzle = puzzle + 1
      CASE "up": puzzle = puzzle - 7
      CASE "down": puzzle = puzzle + 7
      CASE "s"
        IF Shareable(puzzle) THEN
          WriteShare
          LINE (0, 420)-(639, 444), 0, BF
          Center 320, 424, "Ready to share, in the file SHARE.TXT", 1, 14
        END IF
      CASE "enter", "space": EXIT SUB
      CASE "esc": puzzle = 0: EXIT SUB
    END SELECT
    IF puzzle < 1 THEN puzzle = 1
    IF puzzle > today THEN puzzle = today
    IF puzzle <> drawn THEN SOUND 500, .3
  LOOP
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB CopyResult (source, target)
  dayOf(target) = dayOf(source)
  timeOf(target) = timeOf(source)
  hintsOf(target) = hintsOf(source)
  kindOf(target) = kindOf(source)
END SUB

SUB CountStreak
  ' Counts the days in a row that were solved on their day. Today may still be open.
  streak = 0
  day = today
  i = FindDay(day)
  IF i = 0 THEN day = today - 1: i = FindDay(day)
  DO WHILE i > 0
    IF dayOf(i) <> day OR kindOf(i) <> ONTIME THEN EXIT DO
    streak = streak + 1
    day = day - 1
    i = i - 1
  LOOP
  IF streak > longest THEN longest = streak
END SUB

SUB CutOff (f, g)
  ' Pieces of patch f that have lost their bee go to patch g.
  DIM reached(10, 10), queueR(81), queueC(81)
  queueR(1) = f: queueC(1) = home(f)          ' Start from the bee and go everywhere
  reached(f, home(f)) = -1
  first = 1: last = 1
  DO WHILE first <= last
    r = queueR(first): c = queueC(first)
    first = first + 1
    FOR way = 0 TO 3
      r2 = r + (way = 0) - (way = 1): c2 = c + (way = 2) - (way = 3)
      IF patch(r2, c2) = f AND reached(r2, c2) = 0 THEN
        reached(r2, c2) = -1
        last = last + 1
        queueR(last) = r2: queueC(last) = c2
      END IF
    NEXT
  LOOP
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF patch(r, c) = f AND reached(r, c) = 0 THEN patch(r, c) = g
    NEXT
  NEXT
END SUB

FUNCTION DateText$ (n)
  ' Turns the number of a day into something like Thursday, December 24, 2026.
  day = n: month = 1: year = 1990
  DO WHILE day > 337 + DaysIn(2, year)        ' Whole years, then whole months
    day = day - 337 - DaysIn(2, year)
    year = year + 1
  LOOP
  DO WHILE day > DaysIn(month, year)
    day = day - DaysIn(month, year)
    month = month + 1
  LOOP
  s$ = "January  February March    April    May      June     July     August   SeptemberOctober  November December"
  DateText$ = DayName$(n) + ", " + RTRIM$(MID$(s$, month * 9 - 8, 9)) + STR$(day) + "," + STR$(year)
END FUNCTION

FUNCTION DayName$ (n)
  ' Day 1 was a Monday.
  s$ = "Monday   Tuesday  WednesdayThursday Friday   Saturday Sunday"
  DayName$ = RTRIM$(MID$(s$, ((n - 1) MOD 7) * 9 + 1, 9))
END FUNCTION

FUNCTION DayNumber
  ' How many days it is since 1 January 1990, which is number 1.
  s$ = DATE$                                  ' Like 12-24-2026
  month = VAL(LEFT$(s$, 2))
  year = VAL(RIGHT$(s$, 4))
  IF year > 2078 THEN year = 2078             ' An INTEGER can't hold more days
  count = VAL(MID$(s$, 4, 2))
  FOR y = 1990 TO year - 1
    count = count + 365
    IF y MOD 4 = 0 THEN count = count + 1
  NEXT
  FOR m = 1 TO month - 1
    count = count + DaysIn(m, year)
  NEXT
  IF year < 1990 THEN count = 1
  DayNumber = count
END FUNCTION

FUNCTION DaysIn (month, year)
  SELECT CASE month
    CASE 4, 6, 9, 11: DaysIn = 30
    CASE 2: IF year MOD 4 = 0 THEN DaysIn = 29 ELSE DaysIn = 28
    CASE ELSE: DaysIn = 31
  END SELECT
END FUNCTION

SUB Disc (x, y, wide, high, c)
  ' A filled ellipse, line by line.
  FOR i = -high TO high
    half = wide * SQR(1 - (i / (high + .5)) ^ 2)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawBee (x, y, r)
  Disc x - r \ 6, y - r \ 2, r \ 4 + 1, r \ 2, 12
  Disc x + r \ 3, y - r \ 2, r \ 4 + 1, r \ 2, 12
  Disc x - r \ 6, y - r \ 2, r \ 4, r \ 2 - 1, 15
  Disc x + r \ 3, y - r \ 2, r \ 4, r \ 2 - 1, 15
  Disc x, y + r \ 5, r, r * 3 \ 5, 12
  Disc x, y + r \ 5, r - 2, r * 3 \ 5 - 2, 14
  FOR i = 0 TO 1                              ' Its stripes
    sx = x - r \ 4 + i * r \ 2
    half = r * 3 \ 5 - 2 - r \ 12
    LINE (sx, y + r \ 5 - half)-(sx + r \ 5, y + r \ 5 + half), 12, BF
  NEXT
  LINE (x - r * 3 \ 4, y + r \ 12)-STEP(r \ 10, r \ 8), 12, BF        ' Its eye
END SUB

SUB DrawBoard
  LINE (4, 6)-(8 + BOARD + 3, 10 + BOARD + 3), 12, BF
  FOR r = 1 TO n: FOR c = 1 TO n: DrawSquare r, c: NEXT c, r
END SUB

SUB DrawDay (n, x, y)
  ' One day of the row on the title screen, bright if it was solved.
  c = 8: ink = 7
  i = FindDay(n)
  IF i > 0 THEN
    IF kindOf(i) = ONTIME THEN c = 14: ink = 0
    IF kindOf(i) = LATE THEN c = 7: ink = 0
  END IF
  Center x + 17, y - 18, LEFT$(DayName$(n), 1), 1, 7
  LINE (x, y)-STEP(33, 33), 0, BF
  LINE (x + 2, y + 2)-STEP(29, 29), c, BF
  IF n = puzzle THEN
    LINE (x, y)-STEP(33, 33), 15, B
    LINE (x + 1, y + 1)-STEP(31, 31), 15, B
  END IF
  s$ = DateText$(n)
  s$ = MID$(s$, INSTR(s$, ",") + 2)           ' The day of the month is behind the month
  number = VAL(MID$(s$, INSTR(s$, " ")))
  Center x + 17, y + 9, Num$(number), 1, ink
END SUB

SUB DrawMenu
  ' The buttons on the right. Enter goes there and back.
  FOR i = 1 TO 4
    IF menu$(i) <> "" THEN
      y = 180 + i * 32
      c = 8: ink = 15
      IF menuOpen AND i = menuAt THEN c = 14: ink = 0
      LINE (456, y)-STEP(176, 27), c, BF
      Center 544, y + 6, menu$(i), 1, ink
    END IF
  NEXT
END SUB

SUB DrawPanel
  ' Everything on the right of the board.
  BigText 456, 10, GAME, 2, 14
  BigText 456, 50, DayName$(puzzle), 1, 7
  BigText 456, 68, "Puzzle" + STR$(puzzle), 1, 7
  BigText 456, 86, Level$(weekday), 1, 7
  ShowTime
  ShowHints
  DrawMenu
  RESTORE KeyData
  FOR i = 0 TO 5
    READ s$
    BigText 456, 350 + i * 17, s$, 1, 7
  NEXT
END SUB

SUB DrawSquare (r, c)
  x = SquareX(c): y = SquareX(r)
  f = patch(r, c)
  shade = f: IF f > 6 THEN shade = f + 2
  LINE (x, y)-STEP(size - 1, size - 1), 12, BF
  ' The line to another patch is thick, the one inside a patch thin.
  x1 = x: y1 = y: x2 = x + size - 1: y2 = y + size - 1
  IF patch(r, c - 1) <> f THEN x1 = x + 2
  IF patch(r, c + 1) <> f THEN x2 = x2 - 2 ELSE x2 = x2 - 1
  IF patch(r - 1, c) <> f THEN y1 = y + 2
  IF patch(r + 1, c) <> f THEN y2 = y2 - 2 ELSE y2 = y2 - 1
  LINE (x1, y1)-(x2, y2), shade, BF
  mx = x + size \ 2: my = y + size \ 2
  SELECT CASE mark(r, c)
    CASE BEE
      IF Troubled(r, c) THEN LINE (x1 + 2, y1 + 2)-(x2 - 2, y2 - 2), 13, BF
      DrawBee mx, my, size * 2 \ 5
    CASE CROSS
      FOR i = 0 TO 2
        LINE (mx - 8 + i, my - 8)-(mx + 6 + i, my + 8), 12
        LINE (mx + 6 + i, my - 8)-(mx - 8 + i, my + 8), 12
      NEXT
    CASE ELSE
      IF HELPER THEN IF Troubled(r, c) THEN LINE (mx - 2, my - 2)-STEP(4, 4), 12, BF
  END SELECT
  IF r = atR AND c = atC AND ending = PLAYING THEN
    LINE (x, y)-STEP(size - 1, size - 1), 12, B
    FOR i = 1 TO 3: LINE (x + i, y + i)-(x + size - 1 - i, y + size - 1 - i), 15, B: NEXT
    LINE (x + 4, y + 4)-(x + size - 5, y + size - 5), 12, B
  END IF
END SUB

SUB DrawTitle
  CLS
  FOR r = 0 TO 5
    FOR c = 0 TO 11
      seed = (r * 7 + c * 5 + r * c * 3) MOD 11
      shade = 8
      IF seed = 1 OR seed = 5 THEN shade = 14
      IF seed = 3 THEN shade = 11
      IF r < 5 OR c MOD 2 = 0 THEN HexCell 28 + c * 53, 4 + r * 56 + (c MOD 2) * 28, 32, shade
    NEXT
  NEXT
  LINE (96, 72)-(544, 214), 12, BF
  LINE (100, 76)-(540, 210), 14, B
  Center 323, 83, GAME, 6, 11
  Center 320, 80, GAME, 6, 14
  Center 320, 180, "One bee for each row, column and color", 1, 15
  DrawBee 96, 74, 34
  DrawBee 556, 196, 26
  LINE (0, 262)-(639, 291), 0, BF
  Center 320, 268, "Two bees never touch, not even at a corner.", 1, 7
END SUB

FUNCTION FindDay (n)
  ' Where the result of day n is in the list, or 0. The list goes from old to new.
  low = 1: high = results
  DO WHILE low <= high
    middle = (low + high) \ 2
    IF dayOf(middle) = n THEN FindDay = middle: EXIT FUNCTION
    IF dayOf(middle) < n THEN low = middle + 1 ELSE high = middle - 1
  LOOP
END FUNCTION

SUB FindOther (found)
  ' Looks for a solution other than home(). It takes row after row and turns back
  ' as soon as a patch has got no bee although its last row is full.
  DIM free(10), ends(10)
  FOR f = 1 TO n: ends(low(f)) = ends(low(f)) + power(f): NEXT
  r = 1: free(1) = all: cols = 0: patches = 0
  found = 0
  DO
    IF free(r) = 0 THEN
      r = r - 1
      IF r = 0 THEN EXIT SUB
      cols = cols - power(other(r))
      patches = patches - patchBit(r, other(r))
    ELSE
      b = free(r) AND homeBit(r)              ' First where the bee lives, then from the left
      IF b = 0 THEN b = free(r) AND -free(r)
      free(r) = free(r) - b
      c = columnOf(b): f = patchBit(r, c)
      IF (patches AND f) = 0 THEN
        IF ((patches OR f) AND ends(r)) = ends(r) THEN
          other(r) = c
          IF r = n THEN
            FOR i = 1 TO n
              IF other(i) <> home(i) THEN found = -1
            NEXT
            IF found THEN EXIT SUB
          ELSE
            cols = cols + b
            patches = patches + f
            r = r + 1
            free(r) = all AND NOT (cols OR near(c))
          END IF
        END IF
      END IF
    END IF
  LOOP
END SUB

SUB GiveHint
  ' Takes a wrong bee away, or else puts a right one where the least space is left.
  hints = hints + 1
  ShowHints
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF mark(r, c) = BEE AND home(r) <> c THEN
        MoveTo r, c
        SetMark CROSS
        Say "A bee can't live here.", 15
        EXIT SUB
      END IF
    NEXT
  NEXT
  fewest = 99
  FOR r = 1 TO n
    IF mark(r, home(r)) <> BEE THEN
      count = 0
      FOR y = 1 TO n
        FOR x = 1 TO n
          IF patch(y, x) = r AND mark(y, x) = 0 THEN IF Troubled(y, x) = 0 THEN count = count + 1
        NEXT
      NEXT
      IF count < fewest THEN fewest = count: best = r
    END IF
  NEXT
  MoveTo best, home(best)
  SetMark BEE
  Say "Here lives a bee.", 15
END SUB

SUB HexCell (x, y, r, c)
  ' A cell of a honeycomb: a hexagon with flat sides above and below.
  h = r * 7 \ 8 - 2
  FOR i = -h TO h
    half = r - 2 - ABS(i) * 4 \ 7
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB KeepResult
  ' Puts the result of this puzzle in the list and in the file. Only the first one of a day counts.
  today = DayNumber
  repeated = FindDay(puzzle) > 0
  IF repeated = 0 THEN
    IF results = MAXDAYS THEN                 ' Full: forget the oldest
      FOR i = 1 TO results - 1
        CopyResult i + 1, i
      NEXT
      results = results - 1
    END IF
    i = results
    DO WHILE i > 0
      IF dayOf(i) < puzzle THEN EXIT DO
      CopyResult i, i + 1
      i = i - 1
    LOOP
    results = results + 1
    i = i + 1
    dayOf(i) = puzzle
    timeOf(i) = seconds: IF seconds = 0 THEN timeOf(i) = 1
    hintsOf(i) = hints
    kindOf(i) = LATE
    IF puzzle = today THEN kindOf(i) = ONTIME
    IF ending = GAVEUP THEN kindOf(i) = SEEN
    CountStreak
    SaveResults
  END IF
  CountStreak
END SUB

FUNCTION Level$ (d)
  RESTORE LevelData
  FOR i = 1 TO d
    READ s$, wide, least, most
  NEXT
  Level$ = Num$(wide) + " x" + STR$(wide) + ", " + s$
END FUNCTION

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

SUB LoadResults
  ' Reads the file: a line with the name and the longest streak, then a line for each day.
  ' It may be missing or damaged. Lines that make no sense are left out.
  DIM part#(5)
  results = 0: longest = 0
  trouble = 0
  ON ERROR GOTO FileTrouble
  OPEN GAME + ".DAT" FOR INPUT AS #1
  IF trouble = 0 THEN LINE INPUT #1, s$
  mark$ = CHR$(34) + GAME + CHR$(34) + ","
  IF LEFT$(s$, LEN(mark$)) <> mark$ THEN trouble = -1
  most# = VAL(MID$(s$, LEN(mark$) + 1))
  IF trouble = 0 AND most# > 0 AND most# < today THEN longest = most#
  DO WHILE trouble = 0
    IF EOF(1) THEN EXIT DO
    LINE INPUT #1, s$
    s$ = s$ + ",,,,,"
    FOR i = 1 TO 5                            ' The numbers between the commas
      j = INSTR(s$, ",")
      part#(i) = VAL(LEFT$(s$, j - 1))
      s$ = MID$(s$, j + 1)
    NEXT
    good = part#(1) > dayOf(results) AND part#(1) <= today
    good = good AND part#(2) > 0 AND part#(2) < 6000 AND part#(3) >= 0 AND part#(3) < 1000
    good = good AND part#(4) >= ONTIME AND part#(4) <= SEEN
    IF good AND trouble = 0 AND results < MAXDAYS THEN
      results = results + 1
      dayOf(results) = part#(1)
      timeOf(results) = part#(2)
      hintsOf(results) = part#(3)
      kindOf(results) = part#(4)
    END IF
  LOOP
  CLOSE #1
  ON ERROR GOTO 0
END SUB

SUB MakePatches
  ' First the bees, by chance, and then each patch grows from its bee until all is full.
  DO
    r = 1
    DO WHILE r <= n
      home(r) = INT(RND * n) + 1
      good = ABS(home(r) - home(r - 1)) > 1 OR r = 1
      FOR i = 1 TO r - 1
        IF home(i) = home(r) THEN good = 0
      NEXT
      IF good THEN r = r + 1 ELSE tries = tries + 1: IF tries MOD 40 = 0 THEN r = 1
    LOOP
  LOOP UNTIL good
  FOR r = 0 TO 10: FOR c = 0 TO 10: patch(r, c) = 0: NEXT c, r
  FOR r = 1 TO n: patch(r, home(r)) = r: NEXT
  todo = n * n - n
  DO WHILE todo > 0
    r = INT(RND * n) + 1: c = INT(RND * n) + 1
    IF patch(r, c) = 0 THEN
      way = INT(RND * 4)
      f = patch(r + (way = 0) - (way = 1), c + (way = 2) - (way = 3))
      IF f > 0 THEN patch(r, c) = f: todo = todo - 1
    END IF
  LOOP
END SUB

SUB MakePuzzle
  ' Everything here follows from the number of the day, so it is the same for everybody.
  x! = RND(-puzzle)
  RESTORE LevelData
  FOR i = 1 TO weekday: READ s$, n, least, most: NEXT
  size = BOARD \ n
  all = 2 ^ n - 1
  Center 320, 40, "The bees build hive" + STR$(puzzle), 2, 14
  cells = 0
  begin# = TIMER
  DO
    MakePatches
    Working
    DO                                        ' Change the patches until no other solution is left
      MeasurePatches
      FindOther found
      IF found THEN MendPatches
    LOOP WHILE found
    SolveByThinking hard
    attempts = attempts + 1
    IF attempts > 16 AND least > 1 THEN least = 1         ' Nobody should wait too long
  LOOP UNTIL hard >= least AND hard <= most
  DO WHILE TIMER < begin# + .8 AND TIMER >= begin#        ' Too quick to see anything
    Working
    Pause .01
  LOOP
  FOR r = 1 TO n: FOR c = 1 TO n: mark(r, c) = 0: NEXT c, r
  undos = 0
  atR = (n + 1) \ 2: atC = atR
END SUB

SUB MeasurePatches
  ' For each patch its first and its last row, and its squares in every row.
  FOR f = 1 TO n
    top(f) = 0
    FOR r = 1 TO n: part(f, r) = 0: NEXT
  NEXT
  FOR r = 1 TO n
    homeBit(r) = power(home(r))
    FOR c = 1 TO n
      f = patch(r, c)
      patchBit(r, c) = power(f)
      part(f, r) = part(f, r) + power(c)
      IF top(f) = 0 THEN top(f) = r
      low(f) = r
    NEXT
  NEXT
END SUB

SUB MendPatches
  ' Takes a square where the other solution has a bee, and goes from there in a straight line to
  ' another patch. That patch gets all the squares on the way, and so the other solution fails.
  DO
    r = INT(RND * n) + 1
    c = other(r)
    IF c <> home(r) THEN
      way = INT(RND * 4)
      down = (way = 0) - (way = 1): across = (way = 2) - (way = 3)
      f = patch(r, c)
      steps = 0
      DO
        steps = steps + 1
        g = patch(r + steps * down, c + steps * across)
        IF r + steps * down = f AND c + steps * across = home(f) THEN g = 0       ' Its own bee
      LOOP WHILE g = f
      IF g > 0 THEN
        FOR i = 0 TO steps - 1: patch(r + i * down, c + i * across) = g: NEXT
        CutOff f, g
        EXIT SUB
      END IF
    END IF
  LOOP
END SUB

SUB MenuAction (i)
  SELECT CASE i
    CASE 1: GiveHint
    CASE 2: Undo
    CASE 3
      FOR r = 1 TO n: FOR c = 1 TO n: mark(r, c) = 0: NEXT c, r
      undos = 0
      DrawBoard
    CASE 4
      ending = GAVEUP
      FOR r = 1 TO n
        FOR c = 1 TO n
          mark(r, c) = 0
          IF home(r) = c THEN mark(r, c) = BEE
        NEXT
      NEXT
      DrawBoard
  END SELECT
END SUB

SUB MoveTo (r, c)
  oldR = atR: oldC = atC
  atR = r: atC = c
  DrawSquare oldR, oldC
  DrawSquare atR, atC
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlaceBee (r, c)
  ' For SolveByThinking: a bee in this square rules out many others.
  f = patch(r, c)
  FOR i = 1 TO n
    maybe(i) = maybe(i) AND NOT (power(c) OR part(f, i))
  NEXT
  maybe(r - 1) = maybe(r - 1) AND NOT near(c)
  maybe(r + 1) = maybe(r + 1) AND NOT near(c)
  maybe(r) = power(c)
  rowDone(r) = -1: colDone(c) = -1: patchDone(f) = -1
  missing = missing - 1
END SUB

SUB PlayPuzzle
  ' Plays the puzzle of the chosen day. If you left it before, it goes on where it was.
  weekday = (puzzle - 1) MOD 7 + 1            ' 1 is Monday
  CLS
  IF made <> puzzle THEN
    made = puzzle
    seconds = 0: hints = 0
    MakePuzzle
    CLS
  END IF
  ending = PLAYING
  menuOpen = 0: menuAt = 1: sure = 0
  DrawPanel
  DrawBoard
  Say "", 0
  DO: LOOP UNTIL PressedKey$ = ""             ' Forget the keys pressed too early
  start# = TIMER
  start# = start# - seconds
  DO
    k$ = PressedKey$
    IF k$ = "tap" THEN TapButton
    IF k$ <> "" THEN
      IF menuOpen THEN UseMenu k$ ELSE UseBoard k$
    END IF
    now# = TIMER
    IF now# < start# - 1 THEN start# = start# - 86400 ' Midnight
    IF INT(now# - start#) > seconds AND seconds < 5999 THEN seconds = seconds + 1: ShowTime
  LOOP WHILE ending = PLAYING
  IF ending <> AWAY THEN ShowEnd
END SUB

FUNCTION Plural$ (amount, thing$)
  ' Like 1 day, 2 days.
  s$ = Num$(amount) + " " + thing$
  IF amount <> 1 THEN s$ = s$ + "s"
  Plural$ = s$
END FUNCTION

SUB Prepare
  ' Tables that save a lot of time, and the menu.
  FOR i = 1 TO 10: power(i) = 2 ^ (i - 1): NEXT
  FOR i = 0 TO 511
    FOR c = 1 TO 9
      IF i AND power(c) THEN bitsIn(i) = bitsIn(i) + 1
    NEXT
  NEXT
  FOR c = 1 TO 9
    columnOf(power(c)) = c
    near(c) = power(c) + power(c + 1)
    IF c > 1 THEN near(c) = near(c) + power(c - 1)
  NEXT
  menu$(1) = "Hint": menu$(2) = "Undo": menu$(3) = "Start again": menu$(4) = "Show the solution"
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter. A tap or a click arrives as the touch
  ' of a light pen, and gives "tap".
  k$ = INKEY$
  IF k$ = "" THEN IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "tap"
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE CHR$(8): k$ = "back"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  PressedKey$ = k$
END FUNCTION

FUNCTION ResultText$ (n)
  i = FindDay(n)
  s$ = "Not solved yet."
  IF i > 0 THEN
    s$ = "Solved in "
    IF kindOf(i) = LATE THEN s$ = "Solved later, in "
    s$ = s$ + Clock$(timeOf(i)) + ", " + Plural$(hintsOf(i), "hint") + "."
    IF hintsOf(i) = 0 THEN s$ = LEFT$(s$, LEN(s$) - 8) + "no hints."
    IF kindOf(i) = SEEN THEN s$ = "You have seen the solution."
  END IF
  ResultText$ = s$
END FUNCTION

SUB SaveResults
  ' If the disk is full or locked, the game goes on without the file.
  ON ERROR GOTO FileTrouble
  trouble = 0
  OPEN GAME + ".DAT" FOR OUTPUT AS #1
  IF trouble = 0 THEN
    WRITE #1, GAME, longest
    FOR i = 1 TO results
      WRITE #1, dayOf(i), timeOf(i), hintsOf(i), kindOf(i)
    NEXT
  END IF
  CLOSE #1
  ON ERROR GOTO 0
END SUB

SUB Say (s$, c)
  ' A message in the bottom line, or the rules if there is none.
  LINE (0, 454)-(639, 479), 0, BF
  IF s$ = "" THEN Center 320, 458, RULES, 1, 7 ELSE Center 320, 458, s$, 1, c
  said = (s$ <> "")
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB SetMark (what)
  ' Puts something in the square of the cursor. The dots elsewhere may change too.
  IF undos = 200 THEN                         ' Forget the oldest move
    FOR i = 1 TO 199
      undoR(i) = undoR(i + 1): undoC(i) = undoC(i + 1): undoWas(i) = undoWas(i + 1)
    NEXT
    undos = 199
  END IF
  undos = undos + 1
  undoR(undos) = atR: undoC(undos) = atC: undoWas(undos) = mark(atR, atC)
  was = mark(atR, atC)
  mark(atR, atC) = what
  IF was = BEE OR what = BEE THEN ShowAround ELSE DrawSquare atR, atC
  IF what = BEE THEN CheckHive
END SUB

FUNCTION Shareable (n)
  ' True if day n was solved. A puzzle that you gave up is nothing to boast about.
  i = FindDay(n)
  IF i > 0 THEN Shareable = kindOf(i) <> SEEN
END FUNCTION

SUB ShowAround
  ' Draws every square again that the bee at the cursor can change.
  FOR r = 1 TO n
    FOR c = 1 TO n
      beside = ABS(r - atR) < 2 AND ABS(c - atC) < 2
      IF beside OR r = atR OR c = atC OR patch(r, c) = patch(atR, atC) THEN DrawSquare r, c
    NEXT
  NEXT
END SUB

SUB ShowEnd
  ' Keeps the result and shows it on the right, next to the finished board.
  repeated = FindDay(puzzle) > 0
  KeepResult
  made = 0
  Say " ", 0
  LINE (448, 0)-(639, 452), 0, BF
  LINE (452, 60)-(635, 440), 8, BF
  LINE (454, 62)-(633, 438), 14, B
  BigText 456, 10, GAME, 2, 14
  IF ending = SOLVED THEN
    Celebrate
    Center 544, 78, "SOLVED!", 2, 14
    Center 544, 122, Clock$(seconds), 3, 15
    s$ = Plural$(hints, "hint")
    IF hints = 0 THEN s$ = "no hints"
    Center 544, 176, s$, 1, 15
    IF repeated THEN
      Center 544, 212, "Your first result", 1, 7
      Center 544, 230, "is the one that", 1, 7
      Center 544, 248, "counts.", 1, 7
    ELSEIF puzzle = today THEN
      Center 544, 212, "Streak: " + Plural$(streak, "day"), 1, 15
      Center 544, 230, "Longest: " + Plural$(longest, "day"), 1, 15
    ELSE
      Center 544, 212, "Only the puzzle of", 1, 7
      Center 544, 230, "today counts for", 1, 7
      Center 544, 248, "the streak.", 1, 7
    END IF
  ELSE
    PLAY "MB T120 L8 O2 G E C < L4 G"
    Center 544, 78, "NOT", 2, 15
    Center 544, 110, "THIS TIME", 2, 15
    Center 544, 176, "That was the", 1, 7
    Center 544, 194, "solution.", 1, 7
    Center 544, 230, "The next puzzle", 1, 7
    IF puzzle = today THEN s$ = "comes at midnight." ELSE s$ = "is waiting."
    Center 544, 248, s$, 1, 7
  END IF
  IF Shareable(puzzle) THEN
    WriteShare
    Center 544, 330, "Press S to share", 1, 14
  END IF
  Center 544, 392, "Enter  go on", 1, 15
  DO: LOOP UNTIL PressedKey$ = ""             ' Forget the keys pressed too early
  DO
    k$ = WaitKey$
    IF k$ = "tap" THEN                        ' It goes on, but not on the line about sharing
      k$ = "enter"
      IF tapX > 447 AND tapY > 306 AND tapY < 370 AND Shareable(puzzle) THEN k$ = "s"
    END IF
    IF k$ = "s" AND Shareable(puzzle) THEN
      WriteShare
      SOUND 900, 1
      Say "Ready to share, in the file SHARE.TXT", 14
    END IF
  LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "space"
END SUB

SUB ShowHints
  LINE (456, 172)-(639, 190), 0, BF
  BigText 456, 172, "Hints" + STR$(hints), 1, 7
END SUB

SUB ShowTime
  LINE (456, 118)-(639, 160), 0, BF
  BigText 456, 116, Clock$(seconds), 3, 15
END SUB

SUB SolveByThinking (hard)
  ' Solves the puzzle as a person would. hard is how often the simple rules were not enough,
  ' or -1 if it can't be done without guessing.
  FOR i = 1 TO n
    maybe(i) = all: rowDone(i) = 0: colDone(i) = 0: patchDone(i) = 0
  NEXT
  missing = n: hard = 0
  DO
    before = 0
    FOR i = 1 TO n: before = before + bitsIn(maybe(i)): NEXT
    TakeLast
    IF missing = 0 THEN EXIT SUB
    TakeLines
    after = 0
    FOR i = 1 TO n: after = after + bitsIn(maybe(i)): NEXT
    IF before = after THEN
      ThinkAhead
      hard = hard + 1
      after = 0
      FOR i = 1 TO n: after = after + bitsIn(maybe(i)): NEXT
      IF before = after THEN hard = -1: EXIT SUB
    END IF
  LOOP
END SUB

FUNCTION SquareX (i)
  ' Where column i begins, and row i as well.
  SquareX = 8 + (i - 1) * size
END FUNCTION

SUB TakeLast
  ' Rows, columns and patches with one possible square get their bee.
  FOR i = 1 TO n
    IF rowDone(i) = 0 AND bitsIn(maybe(i)) = 1 THEN PlaceBee i, columnOf(maybe(i))
  NEXT
  FOR i = 1 TO n
    IF colDone(i) = 0 THEN
      count = 0
      FOR r = 1 TO n
        IF maybe(r) AND power(i) THEN count = count + 1: where = r
      NEXT
      IF count = 1 THEN PlaceBee where, i
    END IF
    IF patchDone(i) = 0 THEN
      count = 0
      FOR r = top(i) TO low(i)
        b = maybe(r) AND part(i, r)
        IF b THEN count = count + bitsIn(b): where = r: which = b
      NEXT
      IF count = 1 THEN PlaceBee where, columnOf(which)
    END IF
  NEXT
END SUB

SUB TakeLines
  ' If a patch fits only in one row, then nothing else can be in that row. The same for columns,
  ' and the other way round.
  FOR f = 1 TO n
    IF patchDone(f) = 0 THEN
      rowsUsed = 0: colsUsed = 0
      FOR r = top(f) TO low(f)
        b = maybe(r) AND part(f, r)
        IF b THEN rowsUsed = rowsUsed + 1: where = r: colsUsed = colsUsed OR b
      NEXT
      IF rowsUsed = 1 THEN maybe(where) = maybe(where) AND part(f, where)
      IF bitsIn(colsUsed) = 1 THEN
        FOR r = 1 TO n
          maybe(r) = maybe(r) AND (part(f, r) OR NOT colsUsed)
        NEXT
      END IF
    END IF
  NEXT
  FOR i = 1 TO n
    IF rowDone(i) = 0 THEN
      f = patch(i, columnOf(maybe(i) AND -maybe(i)))
      IF (maybe(i) AND NOT part(f, i)) = 0 THEN
        FOR r = 1 TO n
          IF r <> i THEN maybe(r) = maybe(r) AND NOT part(f, r)
        NEXT
      END IF
    END IF
    IF colDone(i) = 0 THEN
      f = 0
      FOR r = 1 TO n
        IF maybe(r) AND power(i) THEN
          IF f = 0 THEN f = patch(r, i)
          IF patch(r, i) <> f THEN f = 99
        END IF
      NEXT
      IF f < 99 THEN
        FOR r = 1 TO n
          maybe(r) = maybe(r) AND NOT (part(f, r) AND NOT power(i))
        NEXT
      END IF
    END IF
  NEXT
END SUB

SUB TapButton
  ' A tap on a button goes there, and UseMenu does the rest. Elsewhere it closes the menu.
  IF tapX > 447 AND tapY > 195 AND tapY < 346 THEN
    i = (tapY - 178) \ 32
    IF i < 1 THEN i = 1
    IF i > 4 THEN i = 4
    IF i <> menuAt THEN sure = 0
    menuOpen = -1: menuAt = i
  ELSEIF menuOpen THEN
    menuOpen = 0: sure = 0
    Say "", 0
    DrawMenu
  END IF
END SUB

SUB ThinkAhead
  ' Would a bee here leave no square for another row, column or patch? Then it can't be here.
  DIM rest(10)
  FOR r = 1 TO n
    IF rowDone(r) = 0 THEN
      FOR c = 1 TO n
        IF maybe(r) AND power(c) THEN
          f = patch(r, c)
          bad = 0
          union = power(c)
          FOR i = 1 TO n
            rest(i) = 0
            IF i <> r THEN
              IF ABS(i - r) = 1 THEN gone = near(c) ELSE gone = power(c)
              rest(i) = maybe(i) AND NOT (gone OR part(f, i))
              IF rest(i) = 0 THEN bad = -1: EXIT FOR
              union = union OR rest(i)
            END IF
          NEXT
          IF union <> all THEN bad = -1
          FOR g = 1 TO n
            IF bad THEN EXIT FOR
            IF g <> f THEN
              bad = -1
              FOR i = top(g) TO low(g)
                IF rest(i) AND part(g, i) THEN bad = 0: EXIT FOR
              NEXT
            END IF
          NEXT
          IF bad THEN maybe(r) = maybe(r) - power(c): EXIT SUB
        END IF
      NEXT
    END IF
  NEXT
END SUB

FUNCTION Troubled (r, c)
  ' True if a bee in this square has another one too near or in its row, column or patch.
  FOR y = 1 TO n
    FOR x = 1 TO n
      IF mark(y, x) = BEE AND (y <> r OR x <> c) THEN
        bad = y = r OR x = c OR patch(y, x) = patch(r, c) OR (ABS(y - r) < 2 AND ABS(x - c) < 2)
        IF bad THEN Troubled = -1: EXIT FUNCTION
      END IF
    NEXT
  NEXT
END FUNCTION

SUB Undo
  IF undos = 0 THEN Say "There is nothing to undo.", 7: EXIT SUB
  MoveTo undoR(undos), undoC(undos)
  mark(atR, atC) = undoWas(undos)
  undos = undos - 1
  ShowAround
  CheckHive
END SUB

SUB UseBoard (k$)
  IF said THEN Say "", 0
  r = atR: c = atC
  IF k$ = "tap" THEN                          ' On a square: go there, and then as with Space
    IF tapX > 447 OR tapY > 450 THEN EXIT SUB
    c = (tapX - 8) \ size + 1: IF c > n THEN c = n
    r = (tapY - 8) \ size + 1: IF r > n THEN r = n
    MoveTo r, c: k$ = "space"
  END IF
  SELECT CASE k$
    CASE "left": c = c - 1: IF c < 1 THEN c = n
    CASE "right": c = c + 1: IF c > n THEN c = 1
    CASE "up": r = r - 1: IF r < 1 THEN r = n
    CASE "down": r = r + 1: IF r > n THEN r = 1
    CASE "space"
      SOUND 400 + 200 * mark(r, c), .4
      SetMark (mark(r, c) + 1) MOD 3
    CASE "u", "back": Undo: EXIT SUB
    CASE "h": GiveHint: EXIT SUB
    CASE "enter": menuOpen = -1: menuAt = 1: DrawMenu: SOUND 600, .3
    CASE "esc": ending = AWAY
  END SELECT
  IF r <> atR OR c <> atC THEN MoveTo r, c: SOUND 300, .1
END SUB

SUB UseMenu (k$)
  SELECT CASE k$
    CASE "up": DO: menuAt = (menuAt + 2) MOD 4 + 1: LOOP WHILE menu$(menuAt) = "": sure = 0
    CASE "down": DO: menuAt = menuAt MOD 4 + 1: LOOP WHILE menu$(menuAt) = "": sure = 0
    CASE "enter", "space", "tap"
      s$ = LEFT$(menu$(menuAt), 4)
      IF s$ = "Show" AND sure = 0 THEN
        sure = -1
        Say "Do you give up? Press it again to see the solution, or Esc to go on.", 15
      ELSEIF s$ = "Star" AND sure = 0 AND k$ = "tap" THEN         ' A finger may miss
        sure = -1
        Say "Do you want to start again? Then press it once more.", 15
      ELSE
        menuOpen = 0: sure = 0
        Say "", 0
        MenuAction menuAt
      END IF
    CASE "esc", "left", "right": menuOpen = 0: sure = 0: Say "", 0
    CASE ELSE: EXIT SUB
  END SELECT
  SOUND 600, .3
  DrawMenu
  IF sure AND k$ = "tap" THEN Pause .4: x = PEN(0)          ' A double tap isn't enough
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB Working
  ' Something to look at while the puzzle is made: a honeycomb that grows.
  c = cells MOD 10: r = cells \ 10
  IF r > 5 THEN r = r MOD 6: shade = 11 ELSE shade = 14
  IF (r + c) MOD 4 = 0 THEN shade = 8
  HexCell 82 + c * 53, 140 + r * 56 + (c MOD 2) * 28, 32, shade
  cells = cells + 1
END SUB

SUB WriteShare
  ' The page finds this file and offers to share it.
  i = FindDay(puzzle)
  s$ = "Solved in " + Clock$(timeOf(i)) + ", " + Plural$(hintsOf(i), "hint") + "."
  IF hintsOf(i) = 0 THEN s$ = "Solved in " + Clock$(timeOf(i)) + ", no hints."
  IF streak > 0 THEN s$ = s$ + " Streak:" + STR$(streak)
  ON ERROR GOTO FileTrouble
  trouble = 0
  OPEN "SHARE.TXT" FOR OUTPUT AS #1
  IF trouble = 0 THEN
    PRINT #1, "1990 Called: " + NICENAME + STR$(puzzle)
    PRINT #1, s$
  END IF
  CLOSE #1
  ON ERROR GOTO 0
END SUB
