' Title: Coins
' Kind: Daily
' About: Fill the tray with gold and silver. A new one every day.
' Keys: Arrows move. Space puts gold, then silver, then nothing. Enter opens the menu, Esc goes back.
' Touch: Tap a square for gold, again for silver, and once more to take the coin away.
DEFINT A-Z
CONST GAME = "COINS", NICENAME = "Coins"
CONST GOODBYE = "The bank opens again tomorrow."
CONST RULES = "Never three alike in a line. Half gold, half silver. = is same, x different."
CONST BOARD = 432             ' The size of the tray in dots
CONST GOLD = 1, SILVER = 2    ' What a square can hold. 0 is nothing

' For each day of the week, from Monday: how hard it is, the size (6 or 8), how many signs and
' at least how many coins there are at the start, and how often the simple rules aren't enough:
' at least and at most.
LevelData:
DATA easy, 6, 6, 13, 0, 0
DATA easy, 6, 7, 9, 0, 0
DATA fair, 6, 8, 7, 1, 2
DATA fair, 6, 8, 5, 2, 4
DATA tricky, 6, 9, 0, 4, 99
DATA hard, 8, 14, 14, 1, 4
DATA very hard, 8, 14, 0, 4, 99

KeyData:
DATA "Arrows  move", "Space   gold, then", "        silver", "Enter   this menu"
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
DIM SHARED n, size                            ' n x n squares of size dots
DIM SHARED coin(9, 9), answer(9, 9), given(9, 9)        ' given is -1 for coins from the start
DIM SHARED red(9, 9)                          ' -1 where a coin breaks a rule
DIM SHARED atR, atC
DIM SHARED undoR(300), undoC(300), undoWas(300), undos
' For making puzzles: lines 1 to n are the rows, and the columns follow. A line is kept in one
' number, with a bit for each square: which are known, and which of these are gold
DIM SHARED power(9), bitsIn(255), beside(255), all
DIM SHARED known(16), golden(16), unknown
DIM SHARED sign(16), differ(16)               ' A bit for a sign behind a square, and if it is an x
DIM SHARED pattern(34), change(34), patterns  ' All the ways to fill a line
DIM SHARED piled                              ' Coins on the piles that grow meanwhile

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
' 3, 14 and 4 are the shades of gold, 6, 5 and 9 of silver, 13 is for mistakes.
ColourData:
DATA 2,14,11,  10,35,27,  6,25,20,  41,26,3,  63,60,34,  46,49,54,  25,28,35,  32,46,39
DATA 6,25,20,  62,63,63,  58,55,46,  8,10,10,  1,8,6,  63,14,10,  63,48,12,  63,63,57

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
  ' A gleam runs over the coins.
  PLAY "MB T200 L16 O4 C E G > C < G > C E L4 G"
  FOR i = 2 TO 2 * n + 1
    FOR pass = 0 TO 1
      FOR r = 1 TO n
        c = i - r - pass
        IF c >= 1 AND c <= n THEN
          half = size * 2 \ 5
          IF pass = 0 THEN Disc SquareX(c) + size \ 2, SquareX(r) + size \ 2, half, half, 15 ELSE DrawSquare r, c
        END IF
      NEXT
    NEXT
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB CheckTray
  ' There is only one solution, so it's enough to compare.
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF coin(r, c) <> answer(r, c) THEN EXIT SUB
    NEXT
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

SUB DrawBoard
  LINE (2, 4)-(14 + BOARD, 14 + BOARD), 3, BF
  LINE (4, 6)-(12 + BOARD, 12 + BOARD), 12, BF
  FOR r = 1 TO n: FOR c = 1 TO n: DrawSquare r, c: NEXT c, r
END SUB

SUB DrawCoin (x, y, r, what)
  IF what = GOLD THEN
    dark = 3: plain = 14: light = 4: s$ = "G"
  ELSE
    dark = 6: plain = 5: light = 9: s$ = "S"
  END IF
  Disc x, y, r, r, dark
  Disc x - 1, y - 1, r - 2, r - 2, light
  Disc x, y, r - 3, r - 3, plain
  CIRCLE (x, y), r - 7, dark
  Center x + 1, y - 15, s$, 2, light
  Center x, y - 16, s$, 2, dark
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

SUB DrawFrame (r, c)
  ' The cursor, or the edge of the square's paper. The signs lie on top of it.
  paper = 1
  IF given(r, c) THEN paper = 2
  IF red(r, c) THEN paper = 13
  IF r = atR AND c = atC AND ending = PLAYING THEN paper = 15
  FOR i = 1 TO 3: LINE (SquareX(c) + i, SquareX(r) + i)-STEP(size - 1 - 2 * i, size - 1 - 2 * i), paper, B: NEXT
  DrawSign r, c
  DrawSign r, c - 1
  DrawSign n + c, r
  DrawSign n + c, r - 1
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

SUB DrawSign (i, j)
  ' The sign behind square j of line i, if there is one. It turns red if it isn't obeyed.
  IF j < 1 OR j >= n THEN EXIT SUB
  IF (sign(i) AND power(j)) = 0 THEN EXIT SUB
  IF i <= n THEN
    a = coin(i, j): b = coin(i, j + 1)
    x = SquareX(j + 1): y = SquareX(i) + size \ 2
  ELSE
    a = coin(j, i - n): b = coin(j + 1, i - n)
    x = SquareX(i - n) + size \ 2: y = SquareX(j + 1)
  END IF
  s$ = "=": good = (a = b)
  IF differ(i) AND power(j) THEN s$ = "x": good = (a <> b)
  ink = 11: paper = 10
  IF a > 0 AND b > 0 AND good = 0 THEN ink = 15: paper = 13
  LINE (x - 11, y - 8)-(x + 10, y + 7), 12, BF        ' A square with its corners cut
  LINE (x - 8, y - 11)-(x + 7, y + 10), 12, BF
  LINE (x - 9, y - 7)-(x + 8, y + 6), paper, BF
  LINE (x - 7, y - 9)-(x + 6, y + 8), paper, BF
  BigText x - 4, y - 8 + (s$ = "x"), s$, 1, ink
END SUB

SUB DrawSquare (r, c)
  x = SquareX(c): y = SquareX(r)
  paper = 1
  IF given(r, c) THEN paper = 2
  IF red(r, c) THEN paper = 13
  LINE (x, y)-STEP(size - 1, size - 1), 12, B
  LINE (x + 1, y + 1)-STEP(size - 3, size - 3), paper, BF
  IF coin(r, c) > 0 THEN DrawCoin x + size \ 2, y + size \ 2, size * 2 \ 5, coin(r, c)
  DrawFrame r, c
END SUB

SUB DrawTitle
  CLS
  FOR i = 0 TO 12
    FOR j = 1 TO 5 + (i * i + 3 * i) MOD 7 - ABS(i - 6) \ 2 + 2 * (ABS(i - 6) \ 5)
      PileCoin 32 + i * 48, 258 - j * 12, (i * 5 + j * j) MOD 3
    NEXT
  NEXT
  Center 324, 20, GAME, 7, 3
  Center 320, 16, GAME, 7, 14
  Center 320, 268, "Never three alike in a line, and as much gold as silver.", 1, 7
END SUB

SUB FillTray
  ' A full tray by chance, row after row. It turns back where nothing fits.
  DIM row(9), first(9), tried(9), count(9, 9)
  r = 1: first(1) = INT(RND * patterns): tried(1) = 0
  DO WHILE r <= n
    IF tried(r) = patterns THEN
      r = r - 1
    ELSE
      tried(r) = tried(r) + 1
      p = pattern((first(r) + tried(r)) MOD patterns + 1)
      good = -1
      IF r > 2 THEN good = (((p XOR row(r - 1)) OR (p XOR row(r - 2))) = all)
      IF good THEN
        FOR c = 1 TO n
          count(r, c) = count(r - 1, c) - ((p AND power(c)) > 0)
          IF count(r, c) > n \ 2 OR r - count(r, c) > n \ 2 THEN good = 0: EXIT FOR
        NEXT
      END IF
      IF good THEN
        row(r) = p
        r = r + 1
        IF r <= n THEN first(r) = INT(RND * patterns): tried(r) = 0
      END IF
    END IF
  LOOP
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF row(r) AND power(c) THEN answer(r, c) = GOLD ELSE answer(r, c) = SILVER
    NEXT
  NEXT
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

SUB FindStep (i, forced, goldBits, clever)
  ' Looks for squares that follow from the others in their line, starting behind line i.
  ' forced gets a bit for each of them, goldBits for those that must be gold.
  ' clever is -1 if the simple rules weren't enough.
  FOR clever = 0 TO -1 STEP -1
    FOR j = 1 TO 2 * n
      i = i MOD (2 * n) + 1
      IF known(i) <> all THEN
        IF clever THEN TryPatterns i, forced, goldBits ELSE SimpleRules i, forced, goldBits
        IF forced THEN EXIT SUB
      END IF
    NEXT
  NEXT
END SUB

SUB GiveHint
  ' Takes a wrong coin away, or else puts one that follows from what is there.
  hints = hints + 1
  ShowHints
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF coin(r, c) > 0 AND coin(r, c) <> answer(r, c) THEN
        MoveTo r, c
        SetCoin 0
        Say "That coin was wrong.", 15
        EXIT SUB
      END IF
    NEXT
  NEXT
  LoadTray
  i = 0
  FindStep i, forced, goldBits, clever
  FOR j = 1 TO n
    IF forced AND power(j) THEN c = j
  NEXT
  IF i <= n THEN
    MoveTo i, c
    s$ = "This follows from the other coins in its row."
  ELSE
    MoveTo c, i - n
    s$ = "This follows from the other coins in its column."
  END IF
  SetCoin answer(atR, atC)
  Say s$, 15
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

SUB Learn (r, c, isGold)
  ' Notes a coin in its row and in its column.
  known(r) = known(r) OR power(c)
  known(n + c) = known(n + c) OR power(r)
  IF isGold THEN
    golden(r) = golden(r) OR power(c)
    golden(n + c) = golden(n + c) OR power(r)
  END IF
  unknown = unknown - 1
END SUB

FUNCTION Level$ (d)
  RESTORE LevelData
  FOR i = 1 TO d
    READ s$, wide, signs, coins, least, most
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

SUB LoadTray
  ' Tells the solver which coins are there.
  FOR i = 1 TO 2 * n: known(i) = 0: golden(i) = 0: NEXT
  unknown = n * n
  FOR r = 1 TO n
    FOR c = 1 TO n
      IF coin(r, c) > 0 THEN Learn r, c, coin(r, c) = GOLD
    NEXT
  NEXT
END SUB

SUB MakePatterns
  ' Every line that obeys the rules: half of it gold, and never three alike side by side.
  patterns = 0
  FOR p = 0 TO all
    s = all - p
    IF bitsIn(p) = n \ 2 AND (p AND (p \ 2) AND (p \ 4)) = 0 AND (s AND (s \ 2) AND (s \ 4)) = 0 THEN
      patterns = patterns + 1
      pattern(patterns) = p
      change(patterns) = p XOR (p \ 2)        ' A bit where the next coin is different
    END IF
  NEXT
END SUB

SUB MakePuzzle
  ' Everything here follows from the number of the day, so it is the same for everybody.
  x! = RND(-puzzle)
  RESTORE LevelData
  FOR i = 1 TO weekday: READ s$, n, signs, coins, least, most: NEXT
  size = BOARD \ n
  all = 2 ^ n - 1
  Center 320, 40, "The bank counts tray" + STR$(puzzle), 2, 14
  piled = 0
  begin# = TIMER
  MakePatterns
  DO
    FillTray
    PlaceSigns signs
    TakeCoins coins, most, hard
  LOOP UNTIL hard >= least
  DO WHILE TIMER < begin# + .8 AND TIMER >= begin#        ' Too quick to see anything
    Working
    Pause .01
  LOOP
  FOR r = 1 TO n
    FOR c = 1 TO n
      given(r, c) = (coin(r, c) > 0)
      red(r, c) = 0
    NEXT
  NEXT
  undos = 0
  atR = n \ 2: atC = atR
END SUB

SUB MenuAction (i)
  SELECT CASE i
    CASE 1: GiveHint
    CASE 2: Undo
    CASE 3, 4
      IF i = 4 THEN ending = GAVEUP
      FOR r = 1 TO n
        FOR c = 1 TO n
          IF i = 4 THEN coin(r, c) = answer(r, c)
          IF i = 3 AND given(r, c) = 0 THEN coin(r, c) = 0
          red(r, c) = 0
        NEXT
      NEXT
      undos = 0
      DrawBoard
  END SELECT
END SUB

SUB MoveTo (r, c)
  oldR = atR: oldC = atC
  atR = r: atC = c
  DrawFrame oldR, oldC
  DrawFrame atR, atC
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PileCoin (x, y, what)
  ' A coin that lies on a pile, seen from the side.
  IF what = 0 THEN dark = 6: light = 5 ELSE dark = 3: light = 14
  LINE (x - 21, y)-STEP(42, 9), dark, BF
  LINE (x - 20, y + 1)-STEP(40, 6), light, BF
  FOR i = -16 TO 16 STEP 8: LINE (x + i, y + 1)-STEP(1, 6), dark, BF: NEXT
END SUB

SUB PlaceSigns (signs)
  ' Signs at places by chance. What they say comes from the solution.
  FOR i = 1 TO 2 * n: sign(i) = 0: differ(i) = 0: NEXT
  todo = signs
  DO WHILE todo > 0
    i = INT(RND * 2 * n) + 1
    j = INT(RND * (n - 1)) + 1
    IF (sign(i) AND power(j)) = 0 THEN
      sign(i) = sign(i) + power(j)
      IF i <= n THEN
        same = answer(i, j) = answer(i, j + 1)
      ELSE
        same = answer(j, i - n) = answer(j + 1, i - n)
      END IF
      IF same = 0 THEN differ(i) = differ(i) + power(j)
      todo = todo - 1
    END IF
  LOOP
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
  FOR i = 1 TO 9: power(i) = 2 ^ (i - 1): NEXT
  FOR i = 0 TO 255
    FOR j = 1 TO 8
      IF i AND power(j) THEN bitsIn(i) = bitsIn(i) + 1
    NEXT
    two = i AND (i \ 2): gap = i AND (i \ 4)
    beside(i) = two \ 2 OR two * 4 OR gap * 2          ' Next to two alike, or between them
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

SUB SetCoin (what)
  ' Puts something in the square of the cursor. Others in its row and column may turn red.
  IF undos = 300 THEN                         ' Forget the oldest move
    FOR i = 1 TO 299
      undoR(i) = undoR(i + 1): undoC(i) = undoC(i + 1): undoWas(i) = undoWas(i + 1)
    NEXT
    undos = 299
  END IF
  undos = undos + 1
  undoR(undos) = atR: undoC(undos) = atC: undoWas(undos) = coin(atR, atC)
  coin(atR, atC) = what
  ShowChange
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

FUNCTION Shareable (n)
  ' True if day n was solved. A puzzle that you gave up is nothing to boast about.
  i = FindDay(n)
  IF i > 0 THEN Shareable = kindOf(i) <> SEEN
END FUNCTION

SUB ShowChange
  red(atR, atC) = Troubled(atR, atC)
  DrawSquare atR, atC
  FOR i = 1 TO n
    IF Troubled(atR, i) <> red(atR, i) THEN red(atR, i) = NOT red(atR, i): DrawSquare atR, i
    IF Troubled(i, atC) <> red(i, atC) THEN red(i, atC) = NOT red(i, atC): DrawSquare i, atC
  NEXT
  CheckTray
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

SUB SimpleRules (i, forced, goldBits)
  ' What follows at a glance: two alike have the other kind on both sides, there is none of the
  ' same kind between two alike, half of a line is gold, and the signs.
  g = golden(i): s = known(i) - g
  mustGold = beside(s): mustSilver = beside(g)
  IF bitsIn(s) = n \ 2 THEN mustGold = all
  IF bitsIn(g) = n \ 2 THEN mustSilver = all
  a = known(i) AND sign(i)                    ' Known squares with a sign behind them
  b = (g XOR differ(i)) AND a
  mustGold = mustGold OR b * 2
  mustSilver = mustSilver OR (a - b) * 2
  a = (known(i) \ 2) AND sign(i)              ' Known squares with a sign before them
  b = ((g \ 2) XOR differ(i)) AND a
  mustGold = mustGold OR b
  mustSilver = mustSilver OR (a - b)
  free = all - known(i)
  goldBits = mustGold AND free
  forced = (mustGold OR mustSilver) AND free
END SUB

SUB SolveCoins (most, hard)
  ' Solves the tray as a person would. hard is how often the simple rules weren't enough,
  ' or -1 if it was more than most, or if it can't be done without guessing.
  LoadTray
  hard = 0: i = 0
  DO WHILE unknown > 0
    FindStep i, forced, goldBits, clever
    IF clever THEN hard = hard + 1
    IF forced = 0 OR hard > most THEN hard = -1: EXIT SUB
    FOR j = 1 TO n
      IF forced AND power(j) THEN
        IF i <= n THEN Learn i, j, goldBits AND power(j) ELSE Learn j, i - n, goldBits AND power(j)
      END IF
    NEXT
  LOOP
END SUB

FUNCTION SquareX (i)
  ' Where column i begins, and row i as well.
  SquareX = 8 + (i - 1) * size
END FUNCTION

SUB TakeCoins (coins, most, hard)
  ' Starts with the full tray and takes coins away, as long as it can still be solved.
  DIM order(64)
  count = n * n
  FOR i = 1 TO count: order(i) = i - 1: NEXT
  FOR i = 1 TO count: SWAP order(i), order(INT(RND * count) + 1): NEXT
  FOR r = 1 TO n: FOR c = 1 TO n: coin(r, c) = answer(r, c): NEXT c, r
  hard = 0
  FOR i = 1 TO n * n
    IF count > coins THEN
      r = order(i) \ n + 1: c = order(i) MOD n + 1
      coin(r, c) = 0
      SolveCoins most, now
      IF now < 0 THEN coin(r, c) = answer(r, c) ELSE count = count - 1: hard = now
    END IF
    IF i MOD 8 = 0 THEN Working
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

FUNCTION Troubled (r, c)
  ' True if this coin is one of three alike side by side, or if its line has too many of them.
  what = coin(r, c)
  IF what = 0 THEN EXIT FUNCTION
  FOR way = 0 TO 1
    count = 0: together = 0
    place = c: IF way = 1 THEN place = r
    FOR i = 1 TO n
      IF way = 0 THEN other = coin(r, i) ELSE other = coin(i, c)
      IF other = what THEN count = count + 1: together = together + 1 ELSE together = 0
      IF together >= 3 AND place <= i AND place > i - 3 THEN Troubled = -1: EXIT FUNCTION
    NEXT
    IF count > n \ 2 THEN Troubled = -1: EXIT FUNCTION
  NEXT
END FUNCTION

SUB TryPatterns (i, forced, goldBits)
  ' Goes through every line that is still possible. What is the same in all of them must be so.
  always = all: ever = 0
  FOR j = 1 TO patterns
    IF ((pattern(j) XOR golden(i)) AND known(i)) = 0 THEN
      IF ((change(j) XOR differ(i)) AND sign(i)) = 0 THEN
        always = always AND pattern(j)
        ever = ever OR pattern(j)
      END IF
    END IF
  NEXT
  free = all - known(i)
  goldBits = always AND free
  forced = (always OR NOT ever) AND free
END SUB

SUB Undo
  IF undos = 0 THEN Say "There is nothing to undo.", 7: EXIT SUB
  MoveTo undoR(undos), undoC(undos)
  coin(atR, atC) = undoWas(undos)
  undos = undos - 1
  ShowChange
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
    CASE "space", "g", "s"
      IF given(r, c) THEN
        SOUND 110, 1
        Say "This coin was there from the start. It stays.", 7
      ELSE
        what = (coin(r, c) + 1) MOD 3
        IF k$ = "g" THEN what = GOLD
        IF k$ = "s" THEN what = SILVER
        IF what = 0 THEN SOUND 300, .4 ELSE SOUND 1600 - 400 * what, .3
        SetCoin what
      END IF
      EXIT SUB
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
  ' Something to look at while the puzzle is made: piles of coins that grow.
  i = (piled * 5) MOD 12
  PileCoin 56 + i * 48, 400 - (piled \ 12) * 12, (piled \ 3) MOD 3
  piled = piled + 1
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
