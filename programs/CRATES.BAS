' Title: Crates
' Kind: Puzzles
' About: Push every crate onto a mark. You can't pull, so think first.
' Keys: Arrows walk and push. Space takes a step back. Enter starts again. Esc goes back.
' Touch: Tap where to go. Tap a crate beside you to push it. Space takes a step back. Buttons: space, enter
DEFINT A-Z
CONST TILE = 48               ' The size of a square in dots
CONST STEPS = 4               ' Pictures for one step. Try 2 or 8
CONST NOTHING = 0, FLOOR = 1, WALL = 2, MARK = 3, CRATE = 4, DONE = 5, MAN = 6
CONST MEMORY = 4000           ' How many steps can be taken back

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED picture(580, 1 TO 13)              ' Pictures of all the things above, for PUT
DIM SHARED ground(1 TO 9, 1 TO 12)            ' NOTHING, FLOOR, WALL or MARK
DIM SHARED box(1 TO 9, 1 TO 12)               ' -1 where a crate stands
DIM SHARED level, levels, title$, fewest, best(1 TO 20)
DIM SHARED high, wide, edgeX, edgeY          ' The size of the level, and its corner on the screen
DIM SHARED manX, manY, look                   ' The worker looks 0 up, 1 right, 2 down or 3 left
DIM SHARED path(MEMORY), walked, pushes
DIM SHARED tapX, tapY                         ' Where the screen was touched

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
LoadBest
FOR i = 1 TO 15: PALETTE i, 0: NEXT           ' Nobody has to see the preparations
LoadFont
MakePictures
CLS
SetColours
RESTORE LevelData
DO
  READ title$, fewest, high
  IF high = 0 THEN EXIT DO
  levels = levels + 1
  FOR i = 1 TO high: READ s$: NEXT
LOOP
level = 1
DO
  ChooseLevel go
  IF go = 0 THEN EXIT DO
  DO
    PlayLevel again
  LOOP WHILE again
LOOP
SCREEN 0
PRINT "Thanks for playing Crates."
END

' Each level has its name, the fewest pushes that solve it, and its lines:
' # wall   O crate   . mark   @ you   * crate on a mark   + you on a mark
' Up to 20 levels fit, each at most 12 squares wide and 8 high.
LevelData:
DATA "Hello", 3, 6
DATA "########", "#  .   #", "#    O #", "# @    #", "#      #", "########"
DATA "Up and down", 5, 6
DATA "#######", "#  .  #", "# O O #", "#  @  #", "#  .  #", "#######"
DATA "The cellar stairs", 5, 7
DATA " #####", "##@  #", "#  O#", "# O .#", "#   .#", "###  #", "  ####"
DATA "The pantry", 8, 6
DATA "####", "#@ ###", "# OO #", "#    #", "#  ..#", "######"
DATA "The back door", 10, 7
DATA "#######", "#     #", "#.    #", "#.#  ##", "###OO##", "  #@  #", "  #####"
DATA "Three in a row", 12, 8
DATA "#####", "#@  #", "#OOO#", "#   #", "#   #", "#   #", "#...#", "#####"
DATA "The side room", 11, 7
DATA "#####", "#   ###", "#O  O@#", "# O ###", "#    #", "#...##", "#####"
DATA "The narrow shelf", 10, 6
DATA "#######", "#@    #", "#   O #", "####O.#", "   # .#", "   ####"
DATA "One step too many", 12, 6
DATA "#######", "#+.   #", "###  O##", "  #  O #", "  #    #", "  ######"
DATA "Behind the wall", 13, 7
DATA " ###", "##@####", "# O## ##", "#   #  #", "# O    #", "# O ...#", "########"
DATA "The workshop", 15, 7
DATA "   #####", "   #@  #", "#### O #", "#  #   #", "# O#O  #", "# ...  #", "########"
DATA "Rush hour", 13, 6
DATA "#########", "#@      #", "# O OOO #", "#   #...#", "# ###  .#", "#########"
DATA "The long corridor", 16, 7
DATA "##########", "#@       #", "# OO     #", "# O   .###", "## ###.#", " #####.#", "     ###"
DATA "The post office", 17, 7
DATA "     ####", "   ###  #", "#### OO #", "#@O     #", "# #..   #", "# #.    #", "#########"
DATA "Full house", 16, 7
DATA "#######", "#     #", "# OOO ##", "#    O@#", "# . ####", "#...#", "#####"
DATA "Two by two", 18, 7
DATA "#######", "#+O   #", "#.#O  #", "#. O  #", "#.  O #", "#   ###", "#####"
DATA "The attic", 17, 7
DATA "  #####", "  #...#", "### . #", "#@O  O#", "# OO  #", "##    #", " ######"
DATA "The winding stair", 18, 7
DATA "  ######", " ##@   #", " # OO  #", " #.#   #", "##.  O##", "# .   #", "#######"
DATA "The last truck", 20, 7
DATA "######", "#    ###", "#  O.O@#", "# # .*.#", "# O # ##", "#   ###", "#####"
DATA "The big store", 23, 7
DATA "######", "#    #", "#  # #", "#  O ###", "#  OO+.#", "#    *.#", "########"
DATA "", 0, 0

' Red, green and blue, from 0 to 63, for each of the sixteen colours
ColourData:
DATA 5,6,12,  21,23,29,  17,19,25,  41,20,16,  24,12,11,  53,31,23,  47,31,13,  60,45,23
DATA 28,17,7,  19,43,20,  36,60,31,  9,24,11,  63,36,8,  40,45,56,  63,54,16,  63,63,63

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

SUB ChooseLevel (go)
  ' The title screen, with a crate for each level. Green ones are solved.
  CLS
  FOR i = 1 TO 6
    x = i * 78 - 16: y = 34 + (i MOD 2) * 6
    PUT (x, y), picture(0, CRATE + (i MOD 2)), PSET
    Center x + 26, y + 12, MID$("CRATES", i, 1), 2, 4
    Center x + 24, y + 10, MID$("CRATES", i, 1), 2, 15
  NEXT
  PUT (530, 37), picture(0, MAN + 3), PSET
  Center 320, 108, "Push every crate onto a mark. You can't pull them, and", 1, 13
  Center 320, 126, "you can push only one at a time, so think before you push.", 1, 13
  FOR i = 1 TO levels: DrawChoice i, 13: NEXT
  Center 320, 440, "Arrows  choose          Enter  start          Esc  stop", 1, 13
  DO
    DrawChoice level, 14
    RESTORE LevelData
    FOR i = 1 TO level
      READ title$, fewest, high
      FOR j = 1 TO high: READ s$: NEXT
    NEXT
    LINE (0, 316)-(639, 410), 0, BF
    Center 320, 322, title$, 2, 15
    s$ = "It can be done in" + STR$(fewest) + " pushes."
    IF best(level) > 0 THEN s$ = s$ + " Your best is" + STR$(best(level)) + "."
    Center 320, 366, s$, 1, 14
    k$ = WaitKey$
    DrawChoice level, 13
    SELECT CASE k$
      CASE "left": IF level > 1 THEN level = level - 1
      CASE "right": IF level < levels THEN level = level + 1
      CASE "up": IF level > 10 THEN level = level - 10
      CASE "down": IF level + 10 <= levels THEN level = level + 10
      CASE "enter", "space": go = -1: EXIT SUB
      CASE "tap"
        i = ((tapY - 168) \ 64) * 10 + (tapX + 18) \ 56
        IF tapY >= 168 AND tapX >= 38 AND tapX < 598 AND i <= levels THEN level = i: go = -1: EXIT SUB
      CASE "esc": go = 0: EXIT SUB
    END SELECT
    SOUND 400, .3
  LOOP
END SUB

SUB DrawChoice (i, c)
  x = 42 + ((i - 1) MOD 10) * 56: y = 172 + ((i - 1) \ 10) * 64
  p = CRATE: IF best(i) > 0 THEN p = DONE
  PUT (x, y), picture(0, p), PSET
  Center x + 25, y + 11, Num$(i), 2, 4
  Center x + 23, y + 9, Num$(i), 2, 15
  IF c = 13 THEN c2 = 0 ELSE c2 = c
  LINE (x - 3, y - 3)-STEP(TILE + 5, TILE + 5), c2, B
  LINE (x - 2, y - 2)-STEP(TILE + 3, TILE + 3), c2, B
END SUB

SUB DrawCrate (face, light, dark)
  ' At the top left of the screen, over a floor that is there already.
  LINE (3, 3)-(44, 44), dark, BF
  LINE (4, 4)-(43, 43), face, BF
  FOR i = 11 TO 36 STEP 8: LINE (10, i)-(37, i), dark: NEXT
  FOR i = 0 TO 5: LINE (10 + i, 37)-(32 + i, 10), light: NEXT
  LINE (9, 37)-(32, 9), dark: LINE (15, 38)-(38, 10), dark
  LINE (10, 10)-(37, 37), dark, B
  FOR i = 0 TO 1                              ' The frame, lighter on two sides
    LINE (4 + i, 4 + i)-(43 - i, 4 + i), light
    LINE (4 + i, 4 + i)-(4 + i, 43 - i), light
  NEXT
  FOR i = 0 TO 1
    FOR j = 0 TO 1
      LINE (6 + i * 34, 6 + j * 34)-STEP(1, 1), dark, BF
    NEXT
  NEXT
END SUB

SUB DrawFloor (marked)
  LINE (0, 0)-(47, 47), FLOOR, BF
  LINE (0, 47)-(47, 47), 2
  LINE (47, 0)-(47, 47), 2
  IF marked THEN
    FOR i = 0 TO 2: LINE (9 + i, 9 + i)-(38 - i, 38 - i), 12, B: NEXT
    LINE (16, 9)-(31, 38), 1, BF              ' Leave only the corners of the square
    LINE (9, 16)-(38, 31), 1, BF
    LINE (21, 22)-(26, 25), 12, BF
    LINE (22, 21)-(25, 26), 12, BF
  END IF
END SUB

SUB DrawMan (way)
  ' The worker seen from above: shoulders, arms and a yellow helmet.
  LINE (13, 13)-(34, 34), 13, BF
  LINE (11, 15)-(36, 32), 13, BF
  SELECT CASE way
    CASE 0, 2                                 ' Up and down
      LINE (6, 17)-(41, 30), 13, BF
      IF way = 0 THEN y = 6 ELSE y = 29
      LINE (6, y)-(12, y + 12), 13, BF: LINE (35, y)-(41, y + 12), 13, BF
      IF way = 0 THEN y = 4 ELSE y = 40
      LINE (6, y)-(12, y + 4), 7, BF: LINE (35, y)-(41, y + 4), 7, BF
    CASE ELSE                                 ' Right and left
      LINE (17, 6)-(30, 41), 13, BF
      IF way = 3 THEN x = 6 ELSE x = 29
      LINE (x, 6)-(x + 12, 12), 13, BF: LINE (x, 35)-(x + 12, 41), 13, BF
      IF way = 3 THEN x = 4 ELSE x = 40
      LINE (x, 6)-(x + 4, 12), 7, BF: LINE (x, 35)-(x + 4, 41), 7, BF
  END SELECT
  dx = (way = 3) - (way = 1): dy = (way = 0) - (way = 2)
  FOR i = 0 TO 11                             ' The helmet, with its peak in front
    half = SQR(132 - i * i)
    LINE (24 - half, 24 - i)-(23 + half, 24 - i), 14
    LINE (24 - half, 23 + i)-(23 + half, 23 + i), 14
  NEXT
  IF dx <> 0 THEN LINE (22 + dx * 12, 15)-(25 + dx * 12, 32), 12, BF
  IF dy <> 0 THEN LINE (15, 22 + dy * 12)-(32, 25 + dy * 12), 12, BF
  LINE (18, 18)-(21, 21), 15, BF
END SUB

SUB DrawSquare (x, y)
  p = ground(y, x)
  IF p = NOTHING THEN EXIT SUB
  IF box(y, x) THEN p = CRATE - (p = MARK)
  IF x = manX AND y = manY THEN p = MAN + look - 4 * (p = MARK)
  PUT (edgeX + (x - 1) * TILE, edgeY + (y - 1) * TILE), picture(0, p), PSET
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "CRATES.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "CRATES.DAT" FOR INPUT AS #1
  FOR i = 1 TO 20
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

SUB LoadLevel
  RESTORE LevelData
  FOR i = 1 TO level - 1
    READ title$, fewest, high
    FOR j = 1 TO high: READ s$: NEXT
  NEXT
  READ title$, fewest, high
  wide = 0
  FOR y = 1 TO 9
    FOR x = 1 TO 12: ground(y, x) = NOTHING: box(y, x) = 0: NEXT
  NEXT
  FOR y = 1 TO high
    READ s$
    IF LEN(s$) > wide THEN wide = LEN(s$)
    inside = 0                                ' Spaces before the first wall are not floor
    FOR x = 1 TO LEN(s$)
      c$ = MID$(s$, x, 1)
      IF c$ = "#" THEN inside = -1
      IF c$ = "#" THEN ground(y, x) = WALL ELSE ground(y, x) = FLOOR
      IF inside = 0 THEN ground(y, x) = NOTHING
      IF INSTR(".*+", c$) > 0 THEN ground(y, x) = MARK
      IF INSTR("O*", c$) > 0 THEN box(y, x) = -1
      IF INSTR("@+", c$) > 0 THEN manX = x: manY = y
    NEXT
  NEXT
  look = 2: walked = 0: pushes = 0
  edgeX = 320 - wide * TILE \ 2
  edgeY = 250 - high * TILE \ 2
END SUB

SUB MakePictures
  FOR p = FLOOR TO 13
    SELECT CASE p
      CASE FLOOR: DrawFloor 0
      CASE MARK: DrawFloor -1
      CASE CRATE: DrawFloor 0: DrawCrate 6, 7, 8
      CASE DONE: DrawFloor 0: DrawCrate 9, 10, 11
      CASE WALL
        LINE (0, 0)-(47, 47), 3, BF
        FOR i = 0 TO 3
          LINE (0, i * 12)-(47, i * 12), 5
          LINE (0, i * 12 + 11)-(47, i * 12 + 11), 4
          LINE (11 + (i MOD 2) * 24, i * 12)-STEP(0, 11), 4
          IF i MOD 2 = 0 THEN LINE (35, i * 12)-STEP(0, 11), 4
        NEXT
      CASE ELSE                               ' The worker, on the floor or on a mark
        DrawFloor p >= MAN + 4
        DrawMan (p - MAN) MOD 4
    END SELECT
    GET (0, 0)-(TILE - 1, TILE - 1), picture(0, p)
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

SUB PlayLevel (again)
  LoadLevel
  CLS
  s$ = Num$(level) + "  " + title$
  BigText 27, 11, s$, 2, 4
  BigText 24, 8, s$, 2, 14
  ShowHelp ""
  FOR y = 1 TO high: FOR x = 1 TO wide: DrawSquare x, y: NEXT x, y
  ShowPushes
  DO
    k$ = WaitKey$
    SELECT CASE k$
      CASE "up": Walk 0
      CASE "right": Walk 1
      CASE "down": Walk 2
      CASE "left": Walk 3
      CASE "space", "u", CHR$(8): TakeBack
      CASE "enter", "r": again = -1: EXIT SUB
      CASE "esc": again = 0: EXIT SUB
      CASE "tap": WalkTo (tapX - edgeX + TILE) \ TILE, (tapY - edgeY + TILE) \ TILE
    END SELECT
    solved = -1
    FOR y = 1 TO high
      FOR x = 1 TO wide
        IF box(y, x) AND ground(y, x) <> MARK THEN solved = 0
      NEXT
    NEXT
  LOOP UNTIL solved
  ShowResult again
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
  OPEN "CRATES.DAT" FOR OUTPUT AS #1
  FOR i = 1 TO 20: PRINT #1, best(i): NEXT
  CLOSE #1
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

SUB ShowHelp (s$)
  ' A message in the bottom line, or the keys if there is none.
  STATIC last$
  c = 14
  t$ = s$
  IF s$ = "" THEN
    t$ = "Arrows  walk      Space  step back      Enter  start again      Esc  go back"
    c = 13
  END IF
  IF t$ = last$ AND walked > 0 THEN EXIT SUB
  last$ = t$
  LINE (0, 456)-(639, 479), 0, BF
  Center 320, 460, t$, 1, c
END SUB

SUB ShowPushes
  LINE (500, 8)-(639, 43), 0, BF
  BigText 616 - LEN(Num$(pushes)) * 16, 8, Num$(pushes), 2, 15
  BigText 608 - LEN(Num$(pushes)) * 16 - 48, 16, "Pushes", 1, 13
END SUB

SUB ShowResult (again)
  IF best(level) = 0 OR pushes < best(level) THEN best(level) = pushes: SaveBest
  PLAY "MB T180 L16 O3 C E G > C < G > C E G4"
  FOR i = 1 TO 3                              ' The crates blink
    FOR p = CRATE TO DONE
      FOR y = 1 TO high
        FOR x = 1 TO wide
          sx = edgeX + (x - 1) * TILE: sy = edgeY + (y - 1) * TILE
          IF box(y, x) THEN PUT (sx, sy), picture(0, p), PSET
        NEXT
      NEXT
      Pause .12
    NEXT
  NEXT
  all = -1
  FOR i = 1 TO levels: all = all AND best(i) > 0: NEXT
  LINE (130, 178)-(509, 318), 0, BF
  LINE (132, 180)-(507, 316), 14, B
  big$ = "SOLVED!": s$ = "Enter goes on, Esc goes back"
  IF all THEN big$ = "BRILLIANT!": s$ = "That was the last one. Every level is solved!"
  Center 320, 194, big$, 3, 14
  t$ = "You pushed" + STR$(pushes) + " times. The fewest is" + STR$(fewest) + "."
  IF pushes <= fewest THEN t$ = "Only" + STR$(pushes) + " pushes. It can't be done in fewer!"
  Center 320, 256, t$, 1, 15
  Center 320, 286, s$, 1, 13
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0   ' Forget the keys and taps that came too early
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "tap"
  again = (k$ <> "esc" AND level < levels)
  IF level < levels THEN level = level + 1
END SUB

FUNCTION Stuck (x, y)
  ' A crate in a corner that is no mark can never leave it.
  sides = ground(y, x - 1) = WALL OR ground(y, x + 1) = WALL
  ends = ground(y - 1, x) = WALL OR ground(y + 1, x) = WALL
  Stuck = sides AND ends AND ground(y, x) <> MARK
END FUNCTION

SUB TakeBack
  ' Undoes the last step, and the push that came with it.
  IF walked = 0 THEN SOUND 90, 1: EXIT SUB
  look = path(walked) MOD 4
  dx = (look = 3) - (look = 1): dy = (look = 0) - (look = 2)
  oldX = manX: oldY = manY
  manX = manX - dx: manY = manY - dy
  IF path(walked) >= 4 THEN
    box(oldY + dy, oldX + dx) = 0
    box(oldY, oldX) = -1
    pushes = pushes - 1
    ShowPushes
    DrawSquare oldX + dx, oldY + dy
  END IF
  DrawSquare oldX, oldY
  DrawSquare manX, manY
  ShowHelp ""
  walked = walked - 1
  SOUND 300, .3
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB Walk (way)
  ' One step, with a crate in front if there is one and it can move.
  look = way
  dx = (way = 3) - (way = 1): dy = (way = 0) - (way = 2)
  newX = manX + dx: newY = manY + dy
  pushing = box(newY, newX)
  free = ground(newY, newX) <> WALL
  IF pushing THEN
    free = ground(newY + dy, newX + dx) <> WALL AND NOT box(newY + dy, newX + dx)
  END IF
  IF NOT free THEN DrawSquare manX, manY: SOUND 90, .5: EXIT SUB
  IF walked = MEMORY THEN walked = 0
  walked = walked + 1
  path(walked) = way - 4 * pushing

  sx = edgeX + (manX - 1) * TILE: sy = edgeY + (manY - 1) * TILE
  crate2 = CRATE - (ground(newY, newX) = MARK)
  FOR i = 1 TO STEPS
    d = TILE * i \ STEPS
    IF pushing THEN PUT (sx + dx * (TILE + d), sy + dy * (TILE + d)), picture(0, crate2), PSET
    PUT (sx + dx * d, sy + dy * d), picture(0, MAN + way), PSET
    ' The floor that the worker has left
    IF dx > 0 THEN LINE (sx, sy)-(sx + d - 1, sy + TILE - 1), 1, BF
    IF dx < 0 THEN LINE (sx + TILE - d, sy)-(sx + TILE - 1, sy + TILE - 1), 1, BF
    IF dy > 0 THEN LINE (sx, sy)-(sx + TILE - 1, sy + d - 1), 1, BF
    IF dy < 0 THEN LINE (sx, sy + TILE - d)-(sx + TILE - 1, sy + TILE - 1), 1, BF
    Pause .015
  NEXT
  IF pushing THEN
    box(newY, newX) = 0
    box(newY + dy, newX + dx) = -1
    pushes = pushes + 1
  END IF
  oldX = manX: oldY = manY
  manX = newX: manY = newY
  DrawSquare oldX, oldY
  DrawSquare manX, manY
  s$ = ""
  IF pushing THEN
    DrawSquare newX + dx, newY + dy
    ShowPushes
    IF ground(newY + dy, newX + dx) = MARK THEN SOUND 800, .8 ELSE SOUND 140, .5
    IF Stuck(newX + dx, newY + dy) THEN
      s$ = "That crate can't leave its corner any more. Space takes steps back."
      SOUND 110, 3
    END IF
  END IF
  ShowHelp s$
END SUB

SUB WalkTo (toX, toY)
  ' Goes the shortest way to a square that was tapped, up to a crate that stands there. Right beside it, he pushes it.
  IF toX < 1 OR toX > wide OR toY < 1 OR toY > high THEN EXIT SUB
  IF ground(toY, toX) = WALL OR ground(toY, toX) = NOTHING THEN EXIT SUB
  DIM far(1 TO 9, 1 TO 12), queue(1 TO 108)   ' How far it is from there, counted from 1
  far(toY, toX) = 1: queue(1) = toY * 16 + toX: count = 1
  DO WHILE i < count AND far(manY, manX) = 0
    i = i + 1
    y = queue(i) \ 16: x = queue(i) MOD 16
    FOR way = 0 TO 3
      nextX = x + (way = 3) - (way = 1): nextY = y + (way = 0) - (way = 2)
      IF far(nextY, nextX) = 0 AND ground(nextY, nextX) <> WALL AND NOT box(nextY, nextX) THEN
        far(nextY, nextX) = far(y, x) + 1
        count = count + 1: queue(count) = nextY * 16 + nextX
      END IF
    NEXT
  LOOP
  IF far(manY, manX) = 0 THEN SOUND 90, .5: EXIT SUB
  FOR togo = far(manY, manX) - 1 TO 1 STEP -1
    FOR way = 0 TO 3
      nextX = manX + (way = 3) - (way = 1): nextY = manY + (way = 0) - (way = 2)
      IF far(nextY, nextX) = togo THEN EXIT FOR
    NEXT
    IF box(nextY, nextX) THEN
      IF went = 0 THEN Walk way
      EXIT SUB
    END IF
    Walk way
    went = -1
  NEXT
END SUB
