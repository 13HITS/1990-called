' Title: Wires
' Kind: Daily
' About: One wire through all the lamps and every square. New each day.
' Keys: Arrows lay the wire and take it back. Space cuts it at the last lamp. Enter opens the menu, Esc goes back.
' Touch: Draw the wire with your finger, or tap where it goes. A tap on the wire cuts it there.
DEFINT A-Z
CONST GAME = "WIRES", NICENAME = "Wires"
CONST GOODBYE = "Lights out until tomorrow."
CONST RULES = "Join the lamps in their order, from 1 on, with one wire through every square."
CONST BOARD = 432             ' The size of the board in dots
CONST WALLS = .4              ' How many of the extra clues are walls. 0 is none, .9 nearly all
CONST MIXES = 8               ' More make the way wilder
CONST CHOICES = 30            ' With more, fewer lamps and walls are needed, but it takes longer
CONST MAXTRIES = 3000         ' So that it doesn't take too long

' For each day of the week, from Monday: how hard it is, the size of the board (5 to 8), how
' far it is from one lamp to the next, and how often you may have to try a way in your head.
' More lamps and walls come by themselves, until there is only one solution.
LevelData:
DATA easy, 5, 5, 0
DATA easy, 6, 6, 0
DATA fair, 6, 9, 2
DATA fair, 7, 10, 3
DATA tricky, 7, 14, 9
DATA hard, 8, 13, 9
DATA very hard, 8, 20, 99

KeyData:
DATA "Arrows  lay the wire,", "        or take it", "        back", "Space   cut to a lamp"
DATA "Enter   this menu", "Esc     go back"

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

' The puzzle. Square s is row * 10 + column, so that its neighbours are 10 or 1 away
DIM SHARED n, size, squares                   ' n x n squares of size dots
DIM SHARED route(64), stepOf(99)              ' The solution, and when it comes to each square
DIM SHARED lamp(99), lamps                    ' The number of the lamp in a square, or 0
DIM SHARED wall(99, 3), way(3)                ' -1 if a wall is on that side. The ways are up, down, left, right
DIM SHARED wire(64), length, wired(99), cutFrom         ' What the player has laid so far
DIM SHARED dragX, dragY, dragAt               ' Where the finger was, and in which square

' For making puzzles: what is known about the links between squares. All is in one list, so
' that a try can be taken back. A piece of wire is known by its two ends
CONST LINKED = 400, FREES = 500, TIPS = 600, NEAREST = 700, TOTAL = 800
DIM SHARED fact(800)                          ' square * 4 + way: is there a link? 1 yes, -1 no
DIM SHARED trailAt(3000), trailWas(3000), trail         ' To take a try back
DIM SHARED queue(99), waiting(99), queued     ' Squares to look at again
DIM SHARED nextLamp(64), need(99), wrong, picture, hard, tries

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
' 3 and 9 are the wire, 4 a dark lamp, 5 and 14 a bright one, 6 the walls.
ColourData:
DATA 3,5,15,  10,15,31,  17,20,38,  63,38,8,  24,29,46,  63,60,38,  55,59,63,  33,40,58
DATA 9,13,27,  34,16,6,  44,30,20,  40,46,60,  6,9,21,  63,14,10,  63,52,16,  63,63,60

SUB AddClue
  ' Nothing more follows from what is there, so a wall or another lamp must help. It tries some
  ' by chance and takes the one that most other facts follow from.
  most = 0
  FOR try = 1 TO CHOICES
    DO
      p = INT(RND * squares) + 1
      s = route(p): w = INT(RND * 4)
      IF RND < WALLS THEN
        good = fact(s * 4 + w) = 0 AND ABS(stepOf(s) - stepOf(s + way(w))) > 1
      ELSE
        w = -1
        good = lamp(s) = 0
      END IF
    LOOP UNTIL good
    PutClue p, w
    Reason
    IF trail > most THEN most = trail: bestP = p: bestW = w
    TakeBack
    IF w < 0 THEN lamp(s) = 0: nextLamp(Before(p)) = nextLamp(p)
  NEXT
  PutClue bestP, bestW
  Reason
  trail = 0
  IF bestW >= 0 THEN
    s = route(bestP)
    wall(s, bestW) = -1
    wall(s + way(bestW), bestW XOR 1) = -1
  END IF
END SUB

FUNCTION Allowed (s, t)
  ' Could there be a link between these two squares? It may not close a ring, must keep the
  ' lamps in their order, and may not finish the wire too early.
  IF fact(LINKED + t) = need(t) OR fact(TIPS + s) = t THEN EXIT FUNCTION
  a = fact(TIPS + s): b = fact(TIPS + t)      ' The other ends of the two pieces
  x = fact(NEAREST + s): y = fact(NEAREST + t)
  IF x > 0 AND y > 0 THEN
    IF x < y THEN
      IF nextLamp(x) <> y OR fact(NEAREST + a) > x OR fact(NEAREST + b) < y THEN EXIT FUNCTION
    ELSE
      IF nextLamp(y) <> x OR fact(NEAREST + a) < x OR fact(NEAREST + b) > y THEN EXIT FUNCTION
    END IF
  END IF
  IF fact(TOTAL) < squares - 2 THEN
    IF fact(LINKED + a) - (a = s) = need(a) AND fact(LINKED + b) - (b = t) = need(b) THEN EXIT FUNCTION
  END IF
  Allowed = -1
END FUNCTION

FUNCTION Before (p)
  ' The last lamp before place p of the route.
  i = p - 1
  DO WHILE lamp(route(i)) = 0: i = i - 1: LOOP
  Before = i
END FUNCTION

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
  ' The current runs through the wire, and the lamps go on once more.
  PLAY "MB T200 L16 O2 C G > C G > C G > C E L4 G"
  FOR i = 1 TO squares
    s = wire(i)
    Disc MiddleX(s), MiddleY(s), size \ 5, size \ 5, 15
    IF i MOD 2 = 0 THEN Pause .01
    DrawSquare s
  NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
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

SUB CutBack (newLength)
  ' Takes the wire away behind square newLength.
  FOR i = length TO newLength + 1 STEP -1
    length = i - 1
    wired(wire(i)) = 0
    DrawSquare wire(i)
  NEXT
  DrawSquare wire(length)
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
  LINE (2, 4)-(14 + BOARD, 14 + BOARD), 6, BF
  LINE (5, 7)-(11 + BOARD, 11 + BOARD), 12, BF
  FOR r = 1 TO n: FOR c = 1 TO n: DrawSquare r * 10 + c: NEXT c, r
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

SUB DrawLamp (x, y, r, number, lit)
  IF lit THEN
    Disc x, y, r, r, 9
    Disc x, y, r - 2, r - 2, 14
    Disc x - r \ 6, y - r \ 6, r * 2 \ 3, r * 2 \ 3, 5
    ink = 9
  ELSE
    Disc x, y, r, r, 11
    Disc x, y, r - 2, r - 2, 4
    ink = 15
  END IF
  IF number > 0 THEN Center x, y - 7 + 8 * (r > 19), Num$(number), 1 - (r > 19), ink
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

SUB DrawPiece (x, y, d, half, c)
  ' A piece of wire from the middle of a square to its side. d is the way: 10 is down, 1 right.
  SELECT CASE d
    CASE -10: LINE (x - half, y - size \ 2)-(x + half, y), c, BF
    CASE 10: LINE (x - half, y)-(x + half, y + (size - 1) \ 2), c, BF
    CASE -1: LINE (x - size \ 2, y - half)-(x, y + half), c, BF
    CASE 1: LINE (x, y - half)-(x + (size - 1) \ 2, y + half), c, BF
  END SELECT
END SUB

SUB DrawSquare (s)
  r = s \ 10: c = s MOD 10
  x = MiddleX(s): y = MiddleY(s)
  x1 = x - size \ 2: y1 = y - size \ 2
  LINE (x1, y1)-STEP(size - 1, size - 1), 12, BF
  IF wired(s) THEN paper = 2 ELSE paper = 1
  LINE (x1 + 1, y1 + 1)-STEP(size - 3, size - 3), paper, BF
  i = wired(s)
  IF i > 0 THEN                               ' The wire goes to the squares before and behind it
    FOR pass = 0 TO 1
      half = size \ 7 - pass * 3
      ink = 9: IF pass THEN ink = 3
      IF i > 1 THEN DrawPiece x, y, wire(i - 1) - s, half, ink
      IF i < length THEN DrawPiece x, y, wire(i + 1) - s, half, ink
      Disc x, y, half, half, ink
    NEXT
  END IF
  IF lamp(s) > 0 THEN
    DrawLamp x, y, size \ 3, lamp(s), wired(s)
  END IF
  IF i = length AND i > 0 AND ending = PLAYING THEN     ' Here it goes on
    FOR j = 1 TO 3: LINE (x1 + j, y1 + j)-STEP(size - 1 - 2 * j, size - 1 - 2 * j), 15, B: NEXT
  END IF
  FOR w = 0 TO 3
    IF wall(s, w) THEN
      SELECT CASE w
        CASE 0: LINE (x1, y1)-STEP(size - 1, 2), 6, BF
        CASE 1: LINE (x1, y1 + size - 3)-STEP(size - 1, 2), 6, BF
        CASE 2: LINE (x1, y1)-STEP(2, size - 1), 6, BF
        CASE 3: LINE (x1 + size - 3, y1)-STEP(2, size - 1), 6, BF
      END SELECT
    END IF
  NEXT
END SUB

SUB DrawTitle
  ' The wire runs around the title: a letter for the way to go, then how far.
  CLS
  s$ = "R2D1R2U1R7D1R2U1R2D2L2D2R2D1L3U1L2D1L5U1L2D1L3U1R2U1L2U1"
  FOR pass = 0 TO 2                           ' The dark edge, the wire itself, and the lamps
    x = 20: y = 36
    half = 7 - pass * 3
    c = 9: IF pass THEN c = 3
    FOR i = 1 TO LEN(s$) STEP 2
      IF pass = 2 AND i MOD 8 = 1 THEN DrawLamp x, y, 16, i \ 8 + 1, -1
      far = VAL(MID$(s$, i + 1, 1)) * 40
      x2 = x: y2 = y
      SELECT CASE MID$(s$, i, 1)
        CASE "R": x2 = x + far
        CASE "L": x2 = x - far
        CASE "U": y2 = y - far
        CASE "D": y2 = y + far
      END SELECT
      IF pass < 2 THEN
        IF x2 < x OR y2 < y THEN
          LINE (x2 - half, y2 - half)-(x + half, y + half), c, BF
        ELSE
          LINE (x - half, y - half)-(x2 + half, y2 + half), c, BF
        END IF
      END IF
      x = x2: y = y2
    NEXT
  NEXT
  DrawLamp x, y, 16, 8, 0
  Center 324, 74, GAME, 6, 9
  Center 320, 70, GAME, 6, 14
  Center 320, 268, "One wire, every lamp, every square.", 1, 7
END SUB

SUB Extend (w)
  ' The wire goes a square on, if it can, or back the way it came.
  s = wire(length)
  t = s + way(w)
  IF length > 1 THEN
    IF t = wire(length - 1) THEN              ' Back the way it came
      CutBack length - 1
      SOUND 180, .2
      cutFrom = 0
      EXIT SUB
    END IF
  END IF
  last = 0
  FOR i = 1 TO length
    IF lamp(wire(i)) > 0 THEN last = lamp(wire(i))
  NEXT
  IF stepOf(t) = 0 OR wall(s, w) THEN
    SOUND 90, 1
  ELSEIF wired(t) THEN
    SOUND 90, 1
    Say "The wire is there already. It can't cross itself.", 15
  ELSEIF lamp(t) > last + 1 THEN
    SOUND 90, 1
    Say "First comes lamp" + STR$(last + 1) + ".", 15
  ELSE
    cutFrom = 0
    LayWire t
    IF lamp(t) = lamps AND length < squares THEN Say "The last lamp is on, but some squares have no wire yet.", 15
  END IF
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

SUB FollowFinger
  ' The wire goes after the finger, square by square. Between two looks the finger may have come
  ' far, so this goes the same way in small steps.
  DO
    x = PEN(4) - dragX: y = PEN(5) - dragY
    far = ABS(x): IF ABS(y) > far THEN far = ABS(y)
    parts = far \ 4 + 1
    dragX = dragX + x \ parts: dragY = dragY + y \ parts
    s = SquareAt(dragX, dragY)
    IF s <> dragAt THEN
      dragAt = s
      IF said THEN Say "", 0
      FOR w = 0 TO 3
        IF wire(length) + way(w) = s THEN
          IF wired(s) = 0 OR wired(s) = length - 1 THEN Extend w: EXIT FOR
        END IF
      NEXT
    END IF
  LOOP UNTIL parts = 1 OR ending <> PLAYING
END SUB

SUB GiveHint
  ' Cuts the wire where it went wrong, and lays three squares.
  hints = hints + 1
  ShowHints
  good = length
  FOR i = length TO 1 STEP -1
    IF wire(i) <> route(i) THEN good = i - 1
  NEXT
  IF good < length THEN Say "The wire was right up to here.", 15
  CutBack good
  cutFrom = 0
  FOR i = 1 TO 3
    Pause .15
    IF length < squares THEN LayWire route(length + 1)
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

SUB LayWire (s)
  length = length + 1
  wire(length) = s
  wired(s) = length
  DrawSquare wire(length - 1)
  DrawSquare s
  IF lamp(s) > 0 THEN SOUND 500 + 60 * lamp(s), 1.5 ELSE SOUND 220 + length * 3, .2
  IF length = squares THEN ending = SOLVED
END SUB

FUNCTION Level$ (d)
  RESTORE LevelData
  FOR i = 1 TO d
    READ s$, wide, far, most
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

SUB Look (s)
  ' Puts a square in the queue, if it isn't there yet.
  IF waiting(s) THEN EXIT SUB
  waiting(s) = -1
  queued = queued + 1
  queue(queued) = s
END SUB

SUB MakePuzzle
  ' Everything here follows from the number of the day, so it is the same for everybody.
  x! = RND(-puzzle)
  RESTORE LevelData
  FOR i = 1 TO weekday: READ s$, n, far, most: NEXT
  size = BOARD \ n: squares = n * n
  Center 320, 40, "Laying wire" + STR$(puzzle), 2, 14
  picture = 0
  begin# = TIMER
  MakeRoute
  StartFacts
  lamp(route(1)) = 1: nextLamp(1) = squares   ' For now the number of a lamp is its place on the route
  lamp(route(squares)) = squares
  need(route(1)) = 1: need(route(squares)) = 1
  fact(NEAREST + route(1)) = 1: fact(NEAREST + route(squares)) = squares
  p = 1 + far
  DO WHILE p < squares - 2
    PutLamp p
    p = p + far - 1 + INT(RND * 3)
  LOOP
  Reason
  trail = 0: tries = 0: hard = 0
  DO WHILE fact(TOTAL) < squares - 1          ' Until every link is known, so there is one solution
    found = 0
    IF hard < most AND tries < MAXTRIES THEN ThinkAhead found
    IF found THEN hard = hard + 1 ELSE AddClue
    Working
  LOOP
  lamps = 0
  FOR p = 1 TO squares                        ' Now the lamps get their real numbers
    s = route(p)
    IF lamp(s) > 0 THEN lamps = lamps + 1: lamp(s) = lamps
  NEXT
  DO WHILE TIMER < begin# + .8 AND TIMER >= begin#        ' Too quick to see anything
    Working
    Pause .01
  LOOP
  StartWire
END SUB

SUB MakeRoute
  ' Begins with a route that goes up and down, and changes it many times: one end is joined to
  ' a square beside it, and the route is cut there.
  FOR i = 1 TO squares
    r = (i - 1) \ n + 1: c = (i - 1) MOD n + 1
    IF r MOD 2 = 0 THEN c = n + 1 - c
    route(i) = r * 10 + c
  NEXT
  FOR s = 0 TO 99: stepOf(s) = 0: NEXT
  FOR i = 1 TO squares: stepOf(route(i)) = i: NEXT
  FOR i = 1 TO MIXES * squares
    IF RND < .5 THEN                          ' Turn the first part around, or the last
      p = stepOf(route(1) + way(INT(RND * 4)))
      low = 1: high = p - 1
    ELSE
      p = stepOf(route(squares) + way(INT(RND * 4)))
      low = p + 1: high = squares
    END IF
    IF p > 0 THEN
      DO WHILE low < high
        SWAP route(low), route(high)
        stepOf(route(low)) = low: stepOf(route(high)) = high
        low = low + 1: high = high - 1
      LOOP
    END IF
  NEXT
END SUB

SUB MenuAction (i)
  SELECT CASE i
    CASE 1: GiveHint
    CASE 2: Undo
    CASE 3
      cutFrom = length
      CutBack 1
    CASE 4
      ending = GAVEUP
      CutBack 1
      FOR i = 2 TO squares
        LayWire route(i)
        Pause .02
      NEXT
      ending = GAVEUP
  END SELECT
END SUB

FUNCTION MiddleX (s)
  MiddleX = 8 + (s MOD 10 - 1) * size + size \ 2
END FUNCTION

FUNCTION MiddleY (s)
  MiddleY = 10 + (s \ 10 - 1) * size + size \ 2
END FUNCTION

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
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
    IF k$ = "" AND began THEN IF PEN(3) THEN k$ = "drag"
    IF k$ = "tap" THEN began = tapX < 448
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
  ' The menu, and the four ways to go.
  way(0) = -10: way(1) = 10: way(2) = -1: way(3) = 1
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

SUB PutClue (p, w)
  ' A wall at side w of this place of the route, or a lamp if w is -1.
  IF w < 0 THEN PutLamp p ELSE SetLink route(p), w, -1
END SUB

SUB PutLamp (p)
  ' A new lamp at place p of the route. The ends of its piece of wire have to know it.
  s = route(p)
  lamp(s) = p
  nextLamp(p) = nextLamp(Before(p))
  nextLamp(Before(p)) = p
  IF fact(LINKED + s) < 2 THEN Store NEAREST + s, p
  FOR w = 0 TO 3
    IF fact(s * 4 + w) = 1 THEN               ' Follow the links to the end
      here = s: last = p: d = w
      DO
        here = here + way(d)
        IF lamp(here) > 0 THEN last = lamp(here)
        back = d XOR 1
        d = -1
        FOR v = 0 TO 3
          IF v <> back AND fact(here * 4 + v) = 1 THEN d = v
        NEXT
      LOOP UNTIL d < 0
      Store NEAREST + here, last
    END IF
  NEXT
  FOR i = 1 TO squares: Look route(i): NEXT
END SUB

SUB Reason
  ' Follows up every change until nothing more comes of it. wrong gets -1 if that's impossible.
  DO WHILE queued > 0 AND wrong = 0
    s = queue(queued): queued = queued - 1
    waiting(s) = 0
    toLink = need(s) - fact(LINKED + s)
    free = fact(FREES + s)
    IF toLink < 0 OR free < toLink THEN wrong = -1: free = 0
    IF free > 0 THEN
      FOR w = 0 TO 3
        IF fact(s * 4 + w) = 0 THEN
          IF toLink = 0 THEN
            SetLink s, w, -1
          ELSEIF Allowed(s, s + way(w)) = 0 THEN
            SetLink s, w, -1
            free = free - 1
          ELSEIF free = toLink THEN
            SetLink s, w, 1
            free = free - 1: toLink = toLink - 1
          END IF
        END IF
      NEXT
    END IF
  LOOP
  DO WHILE queued > 0                         ' Only if it went wrong
    waiting(queue(queued)) = 0
    queued = queued - 1
  LOOP
END SUB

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

SUB SetLink (s, w, yes)
  ' Notes that there is a link from square s that way, or that there isn't.
  t = s + way(w)
  Store s * 4 + w, yes
  Store t * 4 + (w XOR 1), yes
  Store FREES + s, fact(FREES + s) - 1
  Store FREES + t, fact(FREES + t) - 1
  IF yes = 1 THEN                             ' Two pieces of wire become one
    a = fact(TIPS + s): b = fact(TIPS + t)
    x = fact(NEAREST + s): y = fact(NEAREST + t)
    Store LINKED + s, fact(LINKED + s) + 1
    Store LINKED + t, fact(LINKED + t) + 1
    Store TOTAL, fact(TOTAL) + 1
    Store TIPS + a, b
    Store TIPS + b, a
    IF fact(NEAREST + a) = 0 THEN Store NEAREST + a, y
    IF fact(NEAREST + b) = 0 THEN Store NEAREST + b, x
    Look a
    Look b
  END IF
  Look s
  Look t
END SUB

FUNCTION Shareable (n)
  ' True if day n was solved. A puzzle that you gave up is nothing to boast about.
  i = FindDay(n)
  IF i > 0 THEN Shareable = kindOf(i) <> SEEN
END FUNCTION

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

FUNCTION SquareAt (x, y)
  ' The square at this place of the screen, or the nearest one.
  c = (x - 8) \ size + 1: IF c > n THEN c = n
  r = (y - 10) \ size + 1: IF r > n THEN r = n
  SquareAt = r * 10 + c
END FUNCTION

SUB StartFacts
  ' At the start only the edge of the board is known.
  FOR i = 0 TO 800: fact(i) = 0: NEXT
  FOR s = 0 TO 99
    lamp(s) = 0: need(s) = 2: waiting(s) = 0
    FOR w = 0 TO 3: wall(s, w) = 0: NEXT
  NEXT
  queued = 0: wrong = 0: trail = 0
  FOR i = 1 TO squares
    s = route(i)
    fact(TIPS + s) = s
    fact(FREES + s) = 4
    FOR w = 0 TO 3
      IF stepOf(s + way(w)) = 0 THEN fact(s * 4 + w) = -1: fact(FREES + s) = fact(FREES + s) - 1
    NEXT
    Look s
  NEXT
END SUB

SUB StartWire
  FOR s = 0 TO 99: wired(s) = 0: NEXT
  length = 1
  wire(1) = route(1)
  wired(wire(1)) = 1
  cutFrom = 0
END SUB

SUB Store (place, value)
  ' Changes a fact, and remembers what it was.
  trail = trail + 1
  trailAt(trail) = place
  trailWas(trail) = fact(place)
  fact(place) = value
END SUB

SUB TakeBack
  ' Undoes all changes since trail was 0.
  DO WHILE trail > 0
    fact(trailAt(trail)) = trailWas(trail)
    trail = trail - 1
  LOOP
END SUB

SUB TapBoard
  ' The wire goes straight to the square that was touched. If it is there already, it is cut there.
  IF tapX > 447 OR tapY > 452 THEN EXIT SUB
  dragX = tapX: dragY = tapY
  t = SquareAt(tapX, tapY): dragAt = t
  s = wire(length)
  IF t = s THEN EXIT SUB
  IF wired(t) THEN
    cutFrom = length
    CutBack wired(t)
    SOUND 200, 1
    IF cutFrom > length + 2 THEN Say "Undo puts the wire back.", 7
    EXIT SUB
  END IF
  w = -1
  IF t \ 10 = s \ 10 THEN w = 2 - (t > s)
  IF t MOD 10 = s MOD 10 THEN w = -(t > s)
  IF w < 0 THEN
    SOUND 90, 1
    Say "Tap a square in line with the end of the wire.", 15
  ELSEIF wired(s + way(w)) THEN
    SOUND 90, 1
    Say "The wire is there already. It can't cross itself.", 15
  ELSE
    DO
      was = length
      Extend w
    LOOP UNTIL length = was OR wire(length) = t OR ending <> PLAYING
  END IF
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

SUB ThinkAhead (found)
  ' Where only one way is too many, tries each of them. If that leads to something impossible,
  ' there can't be a link.
  FOR i = 1 TO squares
    s = route(i)
    toLink = need(s) - fact(LINKED + s)
    IF toLink > 0 AND fact(FREES + s) = toLink + 1 THEN
      FOR w = 0 TO 3
        IF fact(s * 4 + w) = 0 THEN
          tries = tries + 1
          trail = 0
          SetLink s, w, 1
          Reason
          TakeBack
          IF wrong THEN
            wrong = 0
            SetLink s, w, -1
            Reason
            trail = 0
            found = -1
            EXIT SUB
          END IF
        END IF
      NEXT
    END IF
  NEXT
END SUB

SUB Undo
  ' Puts back what was cut off, or takes one square back.
  IF cutFrom > length THEN
    FOR i = length + 1 TO cutFrom
      LayWire wire(i)
    NEXT
    cutFrom = 0
  ELSEIF length > 1 THEN
    CutBack length - 1
  ELSE
    Say "There is nothing to undo.", 7
  END IF
END SUB

SUB UseBoard (k$)
  IF k$ = "drag" THEN FollowFinger: EXIT SUB
  IF said THEN Say "", 0
  w = -1
  SELECT CASE k$
    CASE "up": w = 0
    CASE "down": w = 1
    CASE "left": w = 2
    CASE "right": w = 3
    CASE "space"
      i = length - 1
      IF i > 0 THEN
        DO WHILE i > 1 AND lamp(wire(i)) = 0: i = i - 1: LOOP
        cutFrom = length
        CutBack i
        SOUND 200, 1
      END IF
    CASE "u", "back": Undo
    CASE "h": GiveHint
    CASE "enter": menuOpen = -1: menuAt = 1: DrawMenu: SOUND 600, .3
    CASE "tap": TapBoard
    CASE "esc": ending = AWAY
  END SELECT
  IF w >= 0 THEN Extend w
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
  ' Something to look at while the puzzle is made: a row of lamps after the other.
  r = (picture \ 11) MOD 5: c = picture MOD 11
  IF r MOD 2 THEN c = 10 - c
  x = 70 + c * 50: y = 150 + r * 60
  IF picture > 0 THEN
    IF c = 0 AND r MOD 2 = 0 OR c = 10 AND r MOD 2 = 1 THEN
      LINE (x - 2, y - 40)-(x + 2, y - 16), 3, BF
    ELSEIF r MOD 2 THEN
      LINE (x + 16, y - 2)-(x + 34, y + 2), 3, BF
    ELSE
      LINE (x - 34, y - 2)-(x - 16, y + 2), 3, BF
    END IF
  END IF
  DrawLamp x, y, 15, 0, (picture MOD 5 = 0)
  picture = picture + 1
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
