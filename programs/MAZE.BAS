' Title: Maze
' Kind: Science
' About: Watch a maze being built, then see it solved, or walk it yourself.
' Keys: Up/Down pick, Left/Right change, Enter goes. Space hurries, or helps you walk. Esc back or end.
' Touch: Tap a setting to change it, and the maze for a new one. Hold a finger where you want to walk. Buttons: space
'
' Every maze here is "perfect": from each square to each other one there is just
' one way. So there is always a way out, and never a short cut.
'
' Things to try: other sizes in SUB SetSize, a digger that turns less often in
' SUB Digger, or a few extra doors, so that there is more than one way.
DEFINT A-Z
CONST MOSTX = 64, MOSTY = 42
CONST WALL = 1, FLOOR = 2, WET = 3, HEAD = 14, EXITINK = 10, TRAIL = 12, FADED = 4
CONST WATER = 5                 ' The first of five shades, 5 to 9
CONST SOFT = 13, AQUA = 11

DIM SHARED door(MOSTX, MOSTY, 3)        ' -1 where you can go up, right, down, left
DIM SHARED dx(3), dy(3), wide, high, cell, thick, leftEdge, topEdge
DIM SHARED dist(MOSTX, MOSTY), mark(MOSTX, MOSTY)
DIM SHARED queueX(MOSTX * MOSTY), queueY(MOSTX * MOSTY)
DIM SHARED wallAt(MOSTX * MOSTY * 2), group(MOSTX * MOSTY)
DIM SHARED setting(3), hurry, quit, owed!, squares, shortest

dy(0) = -1: dx(1) = 1: dy(2) = 1: dx(3) = -1
setting(1) = 2                  ' Size: small, medium or large
setting(2) = 1                  ' Built by: digger, crystal or lots
setting(3) = 2                  ' Then: walk, flood, hand or dead ends
picked = 3
RANDOMIZE TIMER
SCREEN 12
PEN ON                          ' A tap or a click comes as the touch of a light pen
SetColors
COLOR 14: LOCATE 1, 2: PRINT "MAZE";
k$ = CHR$(13)                   ' Begin with a show

DO
  SELECT CASE k$
    CASE CHR$(0) + "H": picked = picked - 1: IF picked < 1 THEN picked = 3
    CASE CHR$(0) + "P": picked = picked + 1: IF picked > 3 THEN picked = 1
    CASE CHR$(0) + "K": setting(picked) = setting(picked) - 1
    CASE CHR$(0) + "M": setting(picked) = setting(picked) + 1
    CASE CHR$(13)
      ShowMenu 0
      BuildMaze
      hurry = quit              ' Space only hurried the building
      IF NOT quit THEN
        SELECT CASE setting(3)
          CASE 1: WalkIt
          CASE 2: Flood
          CASE 3: RightHand
          CASE 4: FillDeadEnds
        END SELECT
      END IF
      IF quit THEN Say "Pick what you want to see, and press", "Enter for a new maze."
      DO: LOOP UNTIL INKEY$ = "" AND NOT PEN(0)
  END SELECT
  FOR i = 1 TO 3
    most = 3: IF i = 3 THEN most = 4
    IF setting(i) < 1 THEN setting(i) = most
    IF setting(i) > most THEN setting(i) = 1
  NEXT
  ShowMenu picked
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      k$ = CHR$(13)
      IF PEN(2) > 425 AND PEN(1) < 300 THEN     ' The nearest setting: its next value
        picked = PEN(6) - 27
        IF picked < 1 THEN picked = 1
        k$ = CHR$(0) + "M"
      END IF
    END IF
  LOOP WHILE k$ = ""
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "You found the way out."
END

SUB BuildMaze
  SetSize setting(1)
  FOR y = 1 TO high
    FOR x = 1 TO wide
      FOR d = 0 TO 3: door(x, y, d) = 0: NEXT
      mark(x, y) = 0
    NEXT
  NEXT
  hurry = 0: quit = 0: owed! = 0
  LOCATE 1, 60: PRINT SPACE$(20);
  LINE (0, 16)-(639, 431), 0, BF
  LINE (leftEdge, topEdge)-STEP(wide * cell + thick - 1, high * cell + thick - 1), WALL, BF
  SELECT CASE setting(2)
    CASE 1
      Say "It digs at random where it hasn't been,", "and goes back when it is stuck."
      Digger
    CASE 2
      Say "It grows on all sides from one square.", "Red squares may be the next."
      Crystal
    CASE 3
      Say "Walls go down in random order, but only", "between squares that aren't joined yet."
      DrawLots
  END SELECT
  FOR y = 1 TO high
    FOR x = 1 TO wide: mark(x, y) = 0: NEXT
  NEXT
  FindDistances 1, 1            ' So that we know the shortest way
  PaintCell 1, 1, HEAD
  PaintCell wide, high, EXITINK
END SUB

SUB Crystal
  ' Squares next to the maze wait in a list. One of them joins, again and again.
  x = wide \ 2: y = high \ 2
  mark(x, y) = 2
  PaintCell x, y, FLOOR
  waiting = 0
  DO
    FOR d = 0 TO 3
      nx = x + dx(d): ny = y + dy(d)
      IF Inside(nx, ny) THEN
        IF mark(nx, ny) = 0 THEN
          mark(nx, ny) = 1
          waiting = waiting + 1
          queueX(waiting) = nx: queueY(waiting) = ny
          PaintCell nx, ny, TRAIL
        END IF
      END IF
    NEXT
    IF waiting = 0 THEN EXIT DO
    i = INT(RND * waiting) + 1
    x = queueX(i): y = queueY(i)
    queueX(i) = queueX(waiting): queueY(i) = queueY(waiting)
    waiting = waiting - 1
    DO                          ' Open a door to a neighbour in the maze
      d = INT(RND * 4)
      nx = x + dx(d): ny = y + dy(d)
      found = 0
      IF Inside(nx, ny) THEN found = mark(nx, ny) = 2
    LOOP UNTIL found
    mark(x, y) = 2
    PaintCell x, y, FLOOR
    OpenDoor x, y, d
    Pause 4 / squares
  LOOP
END SUB

SUB Digger
  x = 1: y = 1
  mark(x, y) = 1
  depth = 0
  DO
    choices = 0
    FOR d = 0 TO 3
      nx = x + dx(d): ny = y + dy(d)
      IF Inside(nx, ny) THEN
        IF mark(nx, ny) = 0 THEN
          choices = choices + 1
          IF INT(RND * choices) = 0 THEN way = d ' Each choice has the same chance
        END IF
      END IF
    NEXT
    IF choices > 0 THEN
      depth = depth + 1
      queueX(depth) = x: queueY(depth) = y
      PaintCell x, y, WET
      OpenDoor x, y, way
      PaintDoor x, y, way, WET
      x = x + dx(way): y = y + dy(way)
      mark(x, y) = 1
    ELSE                        ' Stuck: back along the same way
      PaintCell x, y, FLOOR
      IF depth = 0 THEN EXIT DO
      nx = queueX(depth): ny = queueY(depth)
      depth = depth - 1
      FOR d = 0 TO 3
        IF x + dx(d) = nx AND y + dy(d) = ny THEN PaintDoor x, y, d, FLOOR
      NEXT
      x = nx: y = ny
    END IF
    PaintCell x, y, HEAD
    Pause 2.5 / squares
  LOOP
END SUB

SUB DrawLots
  ' All walls in random order. A wall goes if it parts two groups of squares.
  walls = 0
  FOR y = 1 TO high
    FOR x = 1 TO wide
      n = (y - 1) * wide + x
      group(n) = n
      IF x < wide THEN walls = walls + 1: wallAt(walls) = n
      IF y < high THEN walls = walls + 1: wallAt(walls) = -n
    NEXT
  NEXT
  FOR i = walls TO 1 STEP -1
    j = INT(RND * i) + 1
    n = ABS(wallAt(j))
    d = 1: IF wallAt(j) < 0 THEN d = 2
    wallAt(j) = wallAt(i)
    m = n + 1: IF d = 2 THEN m = n + wide
    a = GroupOf(n): b = GroupOf(m)
    IF a <> b THEN
      group(a) = b
      x = (n - 1) MOD wide + 1: y = (n - 1) \ wide + 1
      PaintCell x, y, FLOOR
      PaintCell x + dx(d), y + dy(d), FLOOR
      OpenDoor x, y, d
      Pause 4 / squares
    END IF
  NEXT
END SUB

SUB FillDeadEnds
  Say "It fills in every dead end, again and", "again. What stays is the way."
  DO
    filled = 0
    FOR y = 1 TO high
      FOR x = 1 TO wide
        cx = x: cy = y
        DO                      ' Follow a dead end until it meets another way
          ways = 0
          FOR d = 0 TO 3
            IF door(cx, cy, d) THEN
              IF mark(cx + dx(d), cy + dy(d)) = 0 THEN ways = ways + 1: way = d
            END IF
          NEXT
          IF ways <> 1 OR mark(cx, cy) OR (cx = 1 AND cy = 1) OR (cx = wide AND cy = high) THEN EXIT DO
          mark(cx, cy) = 1
          filled = filled + 1
          PaintCell cx, cy, FADED
          PaintDoor cx, cy, way, FADED
          cx = cx + dx(way): cy = cy + dy(way)
          Pause 5 / squares
          IF quit THEN EXIT SUB
        LOOP
      NEXT
    NEXT
  LOOP UNTIL filled = 0
  ShowWay wide, high
  Say "All dead ends are gone. What is left is", "the way:" + STR$(shortest) + " steps."
  Cheer
END SUB

SUB FindDistances (fromX, fromY)
  ' How many steps is each square from here? Works like water: first all squares
  ' at 1 step, then those at 2, and so on.
  FOR y = 1 TO high
    FOR x = 1 TO wide: dist(x, y) = -1: NEXT
  NEXT
  dist(fromX, fromY) = 0
  queueX(1) = fromX: queueY(1) = fromY
  first = 1: last = 1
  DO WHILE first <= last
    x = queueX(first): y = queueY(first)
    first = first + 1
    FOR d = 0 TO 3
      IF door(x, y, d) THEN
        nx = x + dx(d): ny = y + dy(d)
        IF dist(nx, ny) < 0 THEN
          dist(nx, ny) = dist(x, y) + 1
          last = last + 1
          queueX(last) = nx: queueY(last) = ny
        END IF
      END IF
    NEXT
  LOOP
  shortest = dist(1, 1) + dist(wide, high)      ' One of these is 0
END SUB

SUB Flood
  ' The list of FindDistances is in the order in which water gets everywhere
  Say "Water runs in from the corner, one step", "at a time, and into every passage."
  FOR i = 1 TO squares
    x = queueX(i): y = queueY(i)
    c = WATER + 5& * dist(x, y) \ (shortest + 1)
    PaintCell x, y, c
    FOR d = 0 TO 3
      IF door(x, y, d) THEN
        IF dist(x + dx(d), y + dy(d)) < dist(x, y) THEN PaintDoor x, y, d, c
      END IF
    NEXT
    IF x = wide AND y = high THEN EXIT FOR
    Pause 5 / squares
    IF quit THEN EXIT SUB
  NEXT
  ShowWay wide, high
  Say "The water took" + STR$(shortest) + " steps, and no", "way is shorter. It saw" + STR$(i) + " of" + STR$(squares) + "."
  Cheer
END SUB

FUNCTION GroupOf (n)
  ' Follows the names of a group to its last one, and shortens the way there
  g = n                         ' A copy, or the caller's n would change
  DO WHILE group(g) <> g
    group(g) = group(group(g))
    g = group(g)
  LOOP
  GroupOf = g
END FUNCTION

FUNCTION Inside (x, y)
  Inside = x >= 1 AND x <= wide AND y >= 1 AND y <= high
END FUNCTION

SUB OpenDoor (x, y, d)
  door(x, y, d) = -1
  door(x + dx(d), y + dy(d), (d + 2) MOD 4) = -1
  PaintDoor x, y, d, FLOOR
END SUB

SUB PaintCell (x, y, c)
  px = leftEdge + (x - 1) * cell + thick
  py = topEdge + (y - 1) * cell + thick
  LINE (px, py)-(px + cell - thick - 1, py + cell - thick - 1), c, BF
END SUB

SUB PaintDoor (x, y, d, c)
  ' The gap in the wall between a square and the next one
  px = leftEdge + (x - 1) * cell + thick
  py = topEdge + (y - 1) * cell + thick
  inner = cell - thick - 1
  SELECT CASE d
    CASE 0: LINE (px, py - thick)-(px + inner, py - 1), c, BF
    CASE 1: LINE (px + inner + 1, py)-(px + inner + thick, py + inner), c, BF
    CASE 2: LINE (px, py + inner + 1)-(px + inner, py + inner + thick), c, BF
    CASE 3: LINE (px - thick, py)-(px - 1, py + inner), c, BF
  END SELECT
END SUB

SUB PaintSpot (x, y, c)
  ' A smaller square in the middle of a square
  px = leftEdge + (x - 1) * cell + thick
  py = topEdge + (y - 1) * cell + thick
  edge = (cell - thick) \ 4
  LINE (px + edge, py + edge)-(px + cell - thick - 1 - edge, py + cell - thick - 1 - edge), c, BF
END SUB

SUB Pause (seconds!)
  ' Waits a little. Very short waits are saved up until they are worth it.
  IF hurry THEN EXIT SUB
  owed! = owed! + seconds!
  IF owed! < .02 THEN EXIT SUB
  t# = TIMER
  DO
    k$ = INKEY$
    IF k$ = " " OR PEN(0) THEN hurry = -1
    IF k$ = CHR$(27) THEN hurry = -1: quit = -1
  LOOP UNTIL hurry OR ABS(TIMER - t#) >= owed!
  owed! = 0
END SUB

SUB RightHand
  Say "It keeps its right hand on the wall, and", "just walks on. That always works here."
  x = 1: y = 1: d = 1
  steps = 0
  DO UNTIL x = wide AND y = high
    d = (d + 1) MOD 4           ' Right if it can, then ahead, left, or back
    DO UNTIL door(x, y, d)
      d = (d + 3) MOD 4
    LOOP
    StepOn x, y, d
    steps = steps + 1
    Pause 8 / squares
    IF quit THEN EXIT SUB
  LOOP
  ShowWay wide, high
  Say "The hand on the wall took" + STR$(steps) + " steps.", "The shortest way is" + STR$(shortest) + "."
  Cheer
END SUB

SUB Say (a$, b$)
  COLOR AQUA
  LOCATE 28, 40: PRINT LEFT$(a$ + SPACE$(40), 40);
  LOCATE 29, 40: PRINT LEFT$(b$ + SPACE$(40), 40);
END SUB

SUB SetColors
  ' Red + 256 * green + 65536 * blue, each from 0 to 63
  PALETTE 0, 65536 * 9 + 256 * 1 + 1
  PALETTE WALL, 65536 * 40 + 256 * 22 + 14
  PALETTE FLOOR, 65536 * 13 + 256 * 4 + 3
  PALETTE WET, 65536 * 30 + 256 * 30 + 4
  PALETTE FADED, 65536 * 24 + 256 * 9 + 20
  PALETTE WATER, 65536 * 52 + 256& * 56 + 10
  PALETTE WATER + 1, 65536 * 54 + 256& * 46 + 6
  PALETTE WATER + 2, 65536 * 54 + 256& * 34 + 8
  PALETTE WATER + 3, 65536 * 52 + 256 * 22 + 16
  PALETTE WATER + 4, 65536 * 46 + 256 * 12 + 28
  PALETTE EXITINK, 65536 * 20 + 256& * 58 + 16
  PALETTE TRAIL, 65536 * 14 + 256 * 22 + 56
  PALETTE SOFT, 65536 * 50 + 256& * 44 + 40
END SUB

SUB SetSize (size)
  SELECT CASE size
    CASE 1: cell = 32: thick = 4
    CASE 2: cell = 20: thick = 3
    CASE 3: cell = 10: thick = 2
  END SELECT
  wide = (639 - thick) \ cell
  high = (414 - thick) \ cell
  squares = wide * high
  leftEdge = (640 - wide * cell - thick) \ 2
  topEdge = 16 + (416 - high * cell - thick) \ 2
END SUB

SUB ShowMenu (picked)
  ' With picked 0 the show is on, and the keys do other things
  FOR i = 1 TO 3
    LOCATE 27 + i, 2
    COLOR SOFT: IF i = picked THEN COLOR 14
    IF i = picked THEN PRINT CHR$(16);  ELSE PRINT " ";
    SELECT CASE i * 10 + setting(i)
      CASE 11: a$ = "Size      small"
      CASE 12: a$ = "Size      medium"
      CASE 13: a$ = "Size      large"
      CASE 21: a$ = "Built by  a digger"
      CASE 22: a$ = "Built by  a crystal"
      CASE 23: a$ = "Built by  drawing lots"
      CASE 31: a$ = "Then      you walk it"
      CASE 32: a$ = "Then      a flood solves it"
      CASE 33: a$ = "Then      a hand on the wall"
      CASE 34: a$ = "Then      dead ends go"
    END SELECT
    PRINT LEFT$(a$ + SPACE$(34), 34);
  NEXT
  COLOR SOFT: LOCATE 30, 40
  IF picked THEN
    PRINT CHR$(24); CHR$(25); " pick  "; CHR$(27); CHR$(26); " change  Enter go  Esc end   ";
  ELSE
    PRINT "Space hurry   Esc back to the menu     ";
  END IF
END SUB

SUB ShowHelp (fromX, fromY)
  ' Lights up the next few squares of the way out for a moment
  FOR look = 1 TO 2
    x = fromX: y = fromY
    FOR i = 1 TO 8
      d = Nearer(x, y)
      x = x + dx(d): y = y + dy(d)
      IF dist(x, y) = 0 THEN EXIT FOR
      IF look = 1 THEN
        PaintSpot x, y, EXITINK
      ELSE
        PaintSpot x, y, StepInk(x, y)
      END IF
    NEXT
    IF look = 1 THEN t# = TIMER: DO: LOOP WHILE ABS(TIMER - t#) < .8
  NEXT
END SUB

SUB ShowWay (fromX, fromY)
  ' Always one step nearer, until there is no step left
  x = fromX: y = fromY
  DO
    PaintSpot x, y, HEAD
    IF dist(x, y) = 0 THEN EXIT DO
    d = Nearer(x, y)
    x = x + dx(d): y = y + dy(d)
    Pause 1.5 / shortest
  LOOP
END SUB

FUNCTION Nearer (x, y)
  ' The door that leads one step nearer to where the distances were counted from
  FOR d = 0 TO 3
    IF door(x, y, d) THEN
      IF dist(x + dx(d), y + dy(d)) < dist(x, y) THEN Nearer = d
    END IF
  NEXT
END FUNCTION

FUNCTION StepInk (x, y)
  ' Red where somebody walked once, darker where they came back
  SELECT CASE mark(x, y)
    CASE 0: StepInk = FLOOR
    CASE 1: StepInk = TRAIL
    CASE ELSE: StepInk = FADED
  END SELECT
END FUNCTION

SUB StepOn (x, y, d)
  ' One step through door d, with a trail
  mark(x, y) = mark(x, y) + 1
  PaintCell x, y, StepInk(x, y)
  PaintDoor x, y, d, StepInk(x, y)
  x = x + dx(d): y = y + dy(d)
  PaintCell x, y, HEAD
END SUB

SUB Cheer
  PLAY "MB T200 O3 L12 C E G > L6 C"
END SUB

FUNCTION Toward (x, y, goalX, goalY)
  ' The open door that leads nearer to where the finger is, or -1
  Toward = -1
  FOR try = 1 TO 2              ' First along the longer way
    IF (ABS(goalX - x) >= ABS(goalY - y)) = (try = 1) THEN
      d = 2 - SGN(goalX - x): IF goalX = x THEN d = -1
    ELSE
      d = 1 + SGN(goalY - y): IF goalY = y THEN d = -1
    END IF
    IF d >= 0 THEN
      IF door(x, y, d) THEN Toward = d: EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

SUB WalkIt
  ' The arrows run on as far as the next side way. Space shows a bit of the way.
  Say "You are yellow. The arrows take you to", "the green square."
  COLOR SOFT: LOCATE 30, 40
  PRINT CHR$(24); CHR$(25); CHR$(27); CHR$(26); " walk   Space help   Esc give up     ";
  FindDistances wide, high      ' From the end now, so that help is easy
  x = 1: y = 1
  steps = 0: helped = 0
  begin# = TIMER
  tap = PEN(0): goalX = 0
  DO UNTIL x = wide AND y = high
    k$ = INKEY$
    d = -1
    ' The yellow square goes where the finger is, as far as the walls let it
    IF PEN(0) THEN goalX = 1
    IF goalX > 0 THEN
      held = PEN(3)
      goalX = Within((PEN(4) - leftEdge) \ cell + 1, wide)
      goalY = Within((PEN(5) - topEdge) \ cell + 1, high)
      d = Toward(x, y, goalX, goalY)
      IF d < 0 AND NOT held THEN goalX = 0
      IF d >= 0 THEN
        StepOn x, y, d
        steps = steps + 1
        COLOR SOFT: LOCATE 1, 60: PRINT USING "Steps #####"; steps;
        t# = TIMER: DO: LOOP WHILE ABS(TIMER - t#) < .03
        d = -1
      END IF
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H": d = 0
      CASE CHR$(0) + "M": d = 1
      CASE CHR$(0) + "P": d = 2
      CASE CHR$(0) + "K": d = 3
      CASE " "
        helped = helped + 1
        ShowHelp x, y
      CASE CHR$(27)
        hurry = 0
        ShowWay 1, 1
        Say "This is the way. The next maze is", "yours!"
        EXIT SUB
    END SELECT
    IF d >= 0 THEN
      DO WHILE door(x, y, d)
        StepOn x, y, d
        steps = steps + 1
        IF x = wide AND y = high THEN EXIT DO
        sideways = door(x, y, (d + 1) MOD 4) OR door(x, y, (d + 3) MOD 4)
        IF sideways THEN EXIT DO
        t# = TIMER: DO: LOOP WHILE ABS(TIMER - t#) < .015
      LOOP
      COLOR SOFT: LOCATE 1, 60: PRINT USING "Steps #####"; steps;
    END IF
  LOOP
  seconds& = TIMER - begin#
  IF seconds& < 0 THEN seconds& = seconds& + 86400      ' It was midnight
  ShowWay 1, 1
  a$ = "You are out, in" + STR$(seconds&) + " seconds!"
  IF helped THEN a$ = "Out in" + STR$(seconds&) + " seconds, with some help."
  IF steps = shortest THEN
    Say a$, "And" + STR$(steps) + " steps: nobody can do better."
  ELSE
    Say a$, LTRIM$(STR$(steps)) + " steps. The shortest way is" + STR$(shortest) + "."
  END IF
  Cheer
  LOCATE 1, 60: PRINT SPACE$(20);
END SUB

FUNCTION Within (n, most)
  Within = n
  IF n < 1 THEN Within = 1
  IF n > most THEN Within = most
END FUNCTION
