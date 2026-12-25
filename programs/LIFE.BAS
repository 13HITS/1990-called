' Title: Life
' Kind: Science
' About: Conway's game of life, with a pen to draw your own creatures.
' Keys: Enter runs or stops. Running: arrows pick. Stopped: arrows and Space draw. Esc ends.
' Touch: Draw or rub out cells with your finger, then Enter runs. Tap the name for another pattern. Buttons: enter, C, up, down
'
' The rules: a living cell with 2 or 3 living neighbours stays alive, and an
' empty square with exactly 3 becomes alive. All else dies or stays empty.
'
' Things to try: other rules (see SUB SetRules), bigger squares (CELL), and
' your own pattern in the DATA lines at the end.
DEFINT A-Z
CONST CELL = 6                  ' Size of a square in pixels
CONST WIDE = 106, HIGH = 66     ' The board, in squares
CONST LEFTEDGE = 2, TOPEDGE = 18
CONST HIDDEN = 7                ' Squares past each edge that you don't see
CONST FIELD = 1, TRACE = 2      ' Colours of the board and of what has died
CONST TRUE = -1, FALSE = 0

' grid holds for each square 2 * its living neighbours, and 1 more if it lives
DIM SHARED grid(-HIDDEN TO WIDE + HIDDEN + 1, -HIDDEN TO HIGH + HIDDEN + 1)
DIM SHARED changes(17)          ' Which of those numbers lead to a change
DIM SHARED leftOf(-HIDDEN TO WIDE + HIDDEN + 1), rightOf(-HIDDEN TO WIDE + HIDDEN + 1)
DIM SHARED above(-HIDDEN TO HIGH + HIDDEN + 1), below(-HIDDEN TO HIGH + HIDDEN + 1)
DIM SHARED stirred(-HIDDEN TO HIGH + HIDDEN + 1) AS LONG
DIM SHARED listX(9600), listY(9600)
DIM SHARED x1, x2, y1, y2       ' The part of the grid that is alive
DIM SHARED generation AS LONG, cells, wrap, ink, touched
DIM SHARED penX, penY, patterns, patternName$, patternText$

DIM pause!(5)                   ' Seconds between generations at each speed
pause!(1) = .5: pause!(2) = .2: pause!(3) = .1: pause!(4) = .05: pause!(5) = 0

SCREEN 12
PEN ON                          ' A finger or the mouse, as a light pen
RANDOMIZE TIMER
PALETTE 0, 65536 * 9            ' Red + 256 * green + 65536 * blue, 0 to 63 each
PALETTE FIELD, 65536 * 16 + 256 * 3 + 2
PALETTE TRACE, 65536 * 27 + 256 * 9 + 6

SetRules
CountPatterns
SetEdges
pattern = 1
speed = 4
LoadPattern pattern
running = TRUE
penX = WIDE \ 2: penY = HIGH \ 2
ShowKeys running

DO
  t# = TIMER
  IF running THEN NextGeneration
  ShowNumbers speed, running
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      IF PEN(2) <= TOPEDGE + HIGH * CELL THEN
        k$ = "TAP"
        IF running THEN running = FALSE: ShowKeys running
        ink = 14
        DrawCells
      ELSEIF running THEN       ' The name below: another pattern
        k$ = CHR$(0) + "M"
      END IF
    END IF
  LOOP UNTIL k$ <> "" OR (running AND ABS(TIMER - t#) >= pause!(speed))

  dx = 0: dy = 0
  SELECT CASE k$
    CASE CHR$(0) + "H": dy = -1
    CASE CHR$(0) + "P": dy = 1
    CASE CHR$(0) + "K": dx = -1
    CASE CHR$(0) + "M": dx = 1
    CASE CHR$(13)
      running = NOT running
      ShowKeys running
      IF running THEN DrawPen FIELD ELSE DrawPen 15
    CASE " "
      IF running THEN
        running = FALSE
        ShowKeys running
        DrawPen 15
      ELSE
        ink = 14
        Flip penX, penY, FIELD
      END IF
    CASE "s", "S"
      IF running THEN running = FALSE: ShowKeys running
      NextGeneration
      DrawPen 15
    CASE "c", "C"
      pattern = patterns
      LoadPattern pattern
      running = FALSE
      ShowKeys running
      DrawPen 15
    CASE "r", "R"
      pattern = patterns - 1
      LoadPattern pattern
    CASE "w", "W"
      wrap = NOT wrap
      SetEdges
  END SELECT

  IF running THEN               ' The arrows choose a pattern and the speed
    IF dx <> 0 THEN
      pattern = pattern + dx
      IF pattern < 1 THEN pattern = patterns
      IF pattern > patterns THEN pattern = 1
      LoadPattern pattern
    END IF
    speed = speed - dy
    IF speed < 1 THEN speed = 1
    IF speed > 5 THEN speed = 5
  ELSEIF dx <> 0 OR dy <> 0 THEN  ' They move the pen
    DrawPen FIELD
    penX = (penX - 1 + dx + WIDE) MOD WIDE + 1
    penY = (penY - 1 + dy + HIGH) MOD HIGH + 1
    DrawPen 15
  END IF
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "Life went on for"; generation; "generations."
END

' Each pattern: its name, what to say about it, where it goes (squares right of
' and below the middle), its rows, and "end".
Patterns:
DATA "Glider gun", "Found by Bill Gosper in 1970. It fires a new glider every 30 generations."
DATA -30, -20
DATA "........................O..........."
DATA "......................O.O..........."
DATA "............OO......OO............OO"
DATA "...........O...O....OO............OO"
DATA "OO........O.....O...OO.............."
DATA "OO........O...O.OO....O.O..........."
DATA "..........O.....O.......O..........."
DATA "...........O...O...................."
DATA "............OO......................", "end"
DATA "Glider", "Five cells that crawl one square down and right every 4 generations."
DATA -40, -24
DATA ".O.", "..O", "OOO", "end"
DATA "Spaceships", "Light, middle and heavy. All three fly two squares every 4 generations."
DATA 36, 0
DATA ".O..O..", "O......", "O...O..", "OOOO...", ".......", ".......", "......."
DATA "...O...", ".O...O.", "O......", "O....O.", "OOOOO..", ".......", ".......", "......."
DATA "...OO..", ".O....O", "O......", "O.....O", "OOOOOO.", "end"
DATA "Pulsar", "It beats in 3 steps, with 48, 56 and 72 cells."
DATA 0, 0
DATA "..OOO...OOO..", ".............", "O....O.O....O", "O....O.O....O", "O....O.O....O"
DATA "..OOO...OOO..", ".............", "..OOO...OOO..", "O....O.O....O", "O....O.O....O"
DATA "O....O.O....O", ".............", "..OOO...OOO..", "end"
DATA "Ten in a row", "A simple row turns into a beast that comes back every 15 generations."
DATA 0, 0
DATA "OOOOOOOOOO", "end"
DATA "Galaxy", "It whirls, and is back where it began after 8 generations."
DATA 0, 0
DATA "OOOOOO.OO", "OOOOOO.OO", ".......OO", "OO.....OO", "OO.....OO", "OO.....OO"
DATA "OO.......", "OO.OOOOOO", "OO.OOOOOO", "end"
DATA "R-pentomino", "Only five cells, but on an endless board they need 1103 generations to settle."
DATA 0, 0
DATA ".OO", "OO.", ".O.", "end"
DATA "Acorn", "Seven cells. On an endless board they grow for 5206 generations."
DATA 10, 0
DATA ".O.....", "...O...", "OO..OOO", "end"
DATA "Diehard", "Seven cells that seem to do well, and are all gone in generation 130."
DATA 0, 0
DATA "......O.", "OO......", ".O...OOO", "end"
DATA "Random soup", "Cells at random. Most die at once, and islands of order remain."
DATA 0, 0, "end"
DATA "Empty board", "A world for you to fill. Enter stops time, and then Space draws."
DATA 0, 0, "end"
DATA ""

SUB CountPatterns
  ' Counts the patterns in the DATA lines
  RESTORE Patterns
  DO
    READ a$
    IF a$ = "" THEN EXIT DO
    READ b$, dx, dy
    patterns = patterns + 1
    DO: READ a$: LOOP UNTIL a$ = "end"
  LOOP
END SUB

SUB DrawCells
  ' The finger is the pen. If it begins on a living cell, it rubs out.
  DrawPen FIELD
  penX = Near((PEN(1) - LEFTEDGE) \ CELL + 1, WIDE)
  penY = Near((PEN(2) - TOPEDGE) \ CELL + 1, HIGH)
  lives = 1 - (grid(penX, penY) AND 1)
  Flip penX, penY, FIELD
  DO
    held = PEN(3)
    toX = Near((PEN(4) - LEFTEDGE) \ CELL + 1, WIDE)
    toY = Near((PEN(5) - TOPEDGE) \ CELL + 1, HIGH)
    fromX = penX: fromY = penY
    far = ABS(toX - fromX)
    IF ABS(toY - fromY) > far THEN far = ABS(toY - fromY)
    FOR i = 1 TO far            ' A fast finger skips squares, but its line doesn't
      penX = fromX + (toX - fromX) * i / far
      penY = fromY + (toY - fromY) * i / far
      IF (grid(penX, penY) AND 1) <> lives THEN Flip penX, penY, FIELD
    NEXT
  LOOP WHILE held
  DrawPen 15
END SUB

SUB DrawPen (c)
  ' The pen is a box on the lines between the squares
  x = LEFTEDGE + (penX - 1) * CELL
  y = TOPEDGE + (penY - 1) * CELL
  LINE (x, y)-(x + CELL, y + CELL), c, B
END SUB

SUB Flip (x, y, deadInk)
  ' Turns a square on or off, and tells its neighbours
  IF grid(x, y) AND 1 THEN
    grid(x, y) = grid(x, y) - 1
    cells = cells - 1
    more = -2
    c = deadInk
  ELSE
    grid(x, y) = grid(x, y) + 1
    cells = cells + 1
    more = 2
    c = ink
    IF x = x1 OR x = x2 OR y = y1 OR y = y2 THEN touched = TRUE
  END IF
  l = leftOf(x): r = rightOf(x): u = above(y): d = below(y)
  grid(l, u) = grid(l, u) + more
  grid(x, u) = grid(x, u) + more
  grid(r, u) = grid(r, u) + more
  grid(l, y) = grid(l, y) + more
  grid(r, y) = grid(r, y) + more
  grid(l, d) = grid(l, d) + more
  grid(x, d) = grid(x, d) + more
  grid(r, d) = grid(r, d) + more
  stirred(u) = generation: stirred(y) = generation: stirred(d) = generation
  IF x > 0 AND x <= WIDE AND y > 0 AND y <= HIGH THEN
    px = LEFTEDGE + (x - 1) * CELL + 1
    py = TOPEDGE + (y - 1) * CELL + 1
    LINE (px, py)-(px + CELL - 2, py + CELL - 2), c, BF
  END IF
END SUB

SUB LoadPattern (number)
  ' Clears the board and puts a pattern from the DATA lines on it
  FOR y = -HIDDEN TO HIGH + HIDDEN + 1
    FOR x = -HIDDEN TO WIDE + HIDDEN + 1
      grid(x, y) = 0
    NEXT
  NEXT
  LINE (LEFTEDGE, TOPEDGE)-(LEFTEDGE + WIDE * CELL, TOPEDGE + HIGH * CELL), FIELD, BF
  generation = 0
  cells = 0
  ink = 14

  RESTORE Patterns
  FOR i = 1 TO number
    READ patternName$, patternText$, dx, dy
    IF i < number THEN
      DO: READ row$: LOOP UNTIL row$ = "end"
    END IF
  NEXT
  rows = 0
  READ row$
  DO UNTIL row$ = "end"
    IF rows = 0 THEN x = (WIDE - LEN(row$)) \ 2 + dx + 1
    FOR i = 1 TO LEN(row$)
      IF MID$(row$, i, 1) = "O" THEN Flip x + i - 1, HIGH \ 2 - 4 + dy + rows, FIELD
    NEXT
    rows = rows + 1
    READ row$
  LOOP

  IF number = patterns - 1 THEN ' The soup
    FOR y = 8 TO HIGH - 7
      FOR x = 18 TO WIDE - 17
        IF RND < .3 THEN Flip x, y, FIELD
      NEXT
    NEXT
  END IF

  LOCATE 27, 2: PRINT SPACE$(78);
  LOCATE 28, 2: PRINT SPACE$(78);
  COLOR 14: LOCATE 27, 2: PRINT patternName$; "  ";
  COLOR 7: PRINT "("; LTRIM$(STR$(number)); " of"; STR$(patterns); ")";
  COLOR 11: LOCATE 28, 2: PRINT patternText$;
END SUB

FUNCTION Near (n, most)
  ' The nearest square on the board
  Near = n
  IF n < 1 THEN Near = 1
  IF n > most THEN Near = most
END FUNCTION

SUB NextGeneration
  ' First find everything that changes, then change it all at once
  count = 0
  FOR y = y1 TO y2
    IF stirred(y) = generation THEN     ' Nothing happens in a quiet row
      FOR x = x1 TO x2
        IF changes(grid(x, y)) THEN
          count = count + 1
          listX(count) = x
          listY(count) = y
        END IF
      NEXT
    END IF
  NEXT
  generation = generation + 1
  SELECT CASE (generation \ 25) MOD 6   ' The colour tells when a cell was born
    CASE 0: ink = 14
    CASE 1: ink = 10
    CASE 2: ink = 11
    CASE 3: ink = 9
    CASE 4: ink = 13
    CASE 5: ink = 12
  END SELECT
  touched = FALSE
  FOR i = 1 TO count
    Flip listX(i), listY(i), TRACE
  NEXT
  IF touched AND NOT wrap THEN SweepHidden
END SUB

SUB SetEdges
  ' Says which square is next to which. With wrap, the board's right edge is next
  ' to its left one. Without it, life can walk a little way out of sight.
  IF wrap THEN more = 0 ELSE more = HIDDEN
  x1 = 1 - more: x2 = WIDE + more
  y1 = 1 - more: y2 = HIGH + more
  FOR x = x1 TO x2: leftOf(x) = x - 1: rightOf(x) = x + 1: NEXT
  FOR y = y1 TO y2: above(y) = y - 1: below(y) = y + 1: NEXT
  IF wrap THEN
    leftOf(1) = WIDE: rightOf(WIDE) = 1
    above(1) = HIGH: below(HIGH) = 1
  END IF
  ' Lift all that lives off the board and put it down again, to count the neighbours
  count = 0
  FOR y = -HIDDEN TO HIGH + HIDDEN + 1
    FOR x = -HIDDEN TO WIDE + HIDDEN + 1
      IF (grid(x, y) AND 1) AND x > 0 AND x <= WIDE AND y > 0 AND y <= HIGH THEN
        count = count + 1
        listX(count) = x
        listY(count) = y
      END IF
      grid(x, y) = 0
    NEXT
  NEXT
  cells = 0
  FOR i = 1 TO count
    Flip listX(i), listY(i), FIELD
  NEXT
END SUB

SUB SetRules
  ' A square's number is 2 * neighbours, and 1 more if it lives
  FOR neighbours = 0 TO 8
    changes(2 * neighbours) = (neighbours = 3)
    changes(2 * neighbours + 1) = NOT (neighbours = 2 OR neighbours = 3)
  NEXT
END SUB

SUB ShowKeys (running)
  LOCATE 30, 2: PRINT SPACE$(78);
  COLOR 15: LOCATE 30, 2
  IF running THEN
    PRINT CHR$(27); CHR$(26); " pattern  "; CHR$(24); CHR$(25);
    PRINT " speed  Enter stop and draw  R random  C clear  W edges  Esc end";
  ELSE
    PRINT CHR$(27); CHR$(26); CHR$(24); CHR$(25);
    PRINT " move  Space draw or rub out  S one step  C clear  Enter run  Esc end";
  END IF
END SUB

SUB ShowNumbers (speed, running)
  COLOR 14: LOCATE 1, 2: PRINT "LIFE";
  COLOR 15
  LOCATE 1, 9: PRINT USING "Generation ######   Cells ####   "; generation; cells;
  IF running THEN
    PRINT "Speed "; STRING$(speed, 254); STRING$(5 - speed, 250); "      ";
  ELSE
    PRINT "Time stands still";
  END IF
  COLOR 7: LOCATE 1, 64
  IF wrap THEN PRINT "  Edges: joined"; ELSE PRINT "    Edges: open";
END SUB

SUB SweepHidden
  ' What walks off an open board is gone, or it would come back
  FOR y = y1 TO y2
    FOR x = x1 TO x2
      IF x = 1 AND y > 0 AND y <= HIGH THEN x = WIDE + 1
      IF grid(x, y) AND 1 THEN Flip x, y, FIELD
    NEXT
  NEXT
END SUB
