' Title: Pinball
' Kind: Arcade
' About: Three balls, two flippers, and five letters to light.
' Keys: Left and Right move the flippers, Space shoots the ball. Esc goes back.
' Touch: Tap to shoot the ball. Then hold the left or the right half of the picture for that flipper.
DEFINT A-Z

' Things to try: change these numbers.
CONST BALLS = 3
CONST GOAL = 15000        ' Points that win the game
CONST GRAVITY = 400       ' The slope of the table. Try 200 or 700
CONST BUMP = 330          ' How hard the round bumpers push
CONST FLIP = 13           ' How fast the flippers turn
CONST SAVETIME = 8        ' A ball that is lost in the first seconds comes back

' The table has its own measure: 280 wide and 480 high. ShowX and ShowY turn it into places on the screen, where
' dots are higher than they are wide.
CONST CORNER = 180
CONST SQUASH! = .73
CONST BALLR = 6
CONST DT! = .004          ' The ball moves in steps of this many seconds,
CONST STEPS = 5           ' and there are so many in each picture.
CONST MAXWALLS = 60, WALL = 0, SLING = 1, TARGET = 2, GATE = 3, POST = 4
CONST ROUNDS = 5          ' Round things: three bumpers and two posts

DIM SHARED wx1!(MAXWALLS), wy1!(MAXWALLS), wx2!(MAXWALLS), wy2!(MAXWALLS), kind(MAXWALLS), number(MAXWALLS), walls
DIM SHARED lowX!(MAXWALLS), highX!(MAXWALLS), lowY!(MAXWALLS), highY!(MAXWALLS), square!(MAXWALLS)
DIM SHARED cx!(ROUNDS), cy!(ROUNDS), cr!(ROUNDS), glow(ROUNDS)
DIM SHARED x!, y!, vx!, vy!                       ' The ball
DIM SHARED turn!(1), spin!(1), up(1), tapTime(1), shown!(1)   ' The flippers: 0 is the left one, 1 the right one
DIM SHARED behindBall(60), ballX, ballY, ballArt(60), ballMask(60), ballThere
DIM SHARED behindFlip(700, 1), lit(1 TO 5), litShown(1 TO 5)
DIM SHARED score&, shownScore&, best&, ball, times, inLane, resting, saveUntil#, stillTime
DIM SHARED held(127), pressed$, robot, note$, noteTime

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1, and copy it to page 0 when the picture is ready
PEN ON
PALETTE 1, 8: PALETTE 2, 5: PALETTE 3, 3: PALETTE 4, 36: PALETTE 5, 40: PALETTE 6, 38: PALETTE 7, 7
PALETTE 8, 56: PALETTE 9, 25: PALETTE 10, 18: PALETTE 11, 59: PALETTE 12, 60: PALETTE 13, 61: PALETTE 14, 62
BuildTable
DrawTable
MakeBall
LoadBest
DO
  robot = -1
  IF NOT Invite THEN EXIT DO
  robot = 0
  DO: LOOP WHILE PlayGame
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "The lamps go out one by one. Bye."
END

' Walls: two ends, the kind, and a number. The arcs at the top are made in BuildTable.
WallData:
DATA 6,68, 6,480, 0,0,     66,8, 210,8, 0,0,      276,74, 276,480, 0,0,   254,112, 254,480, 0,0
DATA 254,452, 276,452, 0,0,  254,112, 276,92, 3,0
DATA 30,322, 30,372, 0,0,  30,372, 78,409, 0,0,   230,322, 230,372, 0,0,  230,372, 182,409, 0,0
DATA 50,306, 50,356, 0,0,  50,356, 82,381, 0,0,   82,381, 50,306, 1,0
DATA 210,306, 210,356, 0,0,  210,356, 178,381, 0,0,  178,381, 210,306, 1,0
DATA 10,190, 10,208, 2,1,  10,216, 10,234, 2,2,   10,242, 10,260, 2,3
DATA 250,216, 250,234, 2,4,  250,242, 250,260, 2,5
DATA -1,0,0,0,0,0
' Round things: the middle and the radius
DATA 84,130,16, 172,130,16, 128,190,16, 92,56,4, 164,56,4

SUB AddWall (x1!, y1!, x2!, y2!, k, n)
  walls = walls + 1
  wx1!(walls) = x1!: wy1!(walls) = y1!: wx2!(walls) = x2!: wy2!(walls) = y2!
  kind(walls) = k: number(walls) = n
  ' The box around it: a ball outside of the box can't touch the wall. That saves much counting.
  IF x1! < x2! THEN lowX!(walls) = x1! - BALLR: highX!(walls) = x2! + BALLR ELSE lowX!(walls) = x2! - BALLR: highX!(walls) = x1! + BALLR
  IF y1! < y2! THEN lowY!(walls) = y1! - BALLR: highY!(walls) = y2! + BALLR ELSE lowY!(walls) = y2! - BALLR: highY!(walls) = y1! + BALLR
  square!(walls) = (x2! - x1!) ^ 2 + (y2! - y1!) ^ 2
END SUB

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, x, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  LINE (8, 168)-STEP(w, 13), 0, BF
  COLOR 15: LOCATE 13, 2: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(8 + i, 168 + j): NEXT i, j
  LINE (8, 168)-STEP(w, 13), 0, BF
  FOR j = 0 TO 13: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB BuildTable
  RESTORE WallData
  DO
    READ x1!, y1!, x2!, y2!, k, n
    IF x1! < 0 THEN EXIT DO
    AddWall x1!, y1!, x2!, y2!, k, n
  LOOP
  FOR i = 1 TO ROUNDS: READ cx!(i), cy!(i), cr!(i): NEXT
  ' The two arcs at the top, each out of eight straight pieces
  q! = 3.14159 / 16
  FOR i = 0 TO 7
    AddWall 66 - 60 * COS(i * q!), 68 - 60 * SIN(i * q!), 66 - 60 * COS((i + 1) * q!), 68 - 60 * SIN((i + 1) * q!), WALL, 0
    AddWall 210 + 66 * COS(i * q!), 74 - 66 * SIN(i * q!), 210 + 66 * COS((i + 1) * q!), 74 - 66 * SIN((i + 1) * q!), WALL, 0
  NEXT
END SUB

' Takes the ball away from the picture, moves the flippers and lamps, and puts the ball back in its new place.
SUB DrawAll
  IF ballThere THEN PUT (ballX, ballY), behindBall, PSET
  FOR i = 1 TO 5
    IF lit(i) <> litShown(i) THEN DrawLetter i
  NEXT
  FOR i = 1 TO 3
    IF glow(i) > 0 THEN
      glow(i) = glow(i) - 1
      IF glow(i) = 5 THEN DrawBumper i, 15
      IF glow(i) = 0 THEN DrawBumper i, 4
    END IF
  NEXT
  FOR i = 0 TO 1
    IF turn!(i) <> shown!(i) THEN DrawFlipper i
  NEXT
  ballX = ShowX(x!) - 6: ballY = ShowY(y!) - 4
  ballThere = (ballY < 338)
  IF ballThere THEN
    GET (ballX, ballY)-STEP(12, 9), behindBall
    PUT (ballX, ballY), ballMask, AND
    PUT (ballX, ballY), ballArt, OR
  END IF
  IF score& <> shownScore& THEN
    COLOR 15: LOCATE 6, 62: PRINT USING "###,###"; score&;
    shownScore& = score&
  END IF
  IF noteTime > 0 THEN
    noteTime = noteTime - 1
    IF noteTime = 0 THEN LINE (472, 252)-(631, 265), 0, BF
  END IF
  PCOPY 1, 0
END SUB

SUB DrawBumper (i, c)
  sx = ShowX(cx!(i)): sy = ShowY(cy!(i))
  CIRCLE (sx, sy), 16, 14: PAINT (sx, sy), 14, 14
  CIRCLE (sx, sy), 12, c: PAINT (sx, sy), c, c
  CIRCLE (sx, sy), 5, 15: PAINT (sx, sy), 15, 15
END SUB

SUB DrawFlipper (i)
  px = 82 + i * 96
  sx = ShowX(px * 1!): sy = ShowY(414)
  PUT (sx - 10 - i * 35, sy - 24), behindFlip(0, i), PSET
  a! = turn!(i)
  tx! = px + 38 * COS(a!) * (1 - 2 * i): ty! = 414 + 38 * SIN(a!)
  FOR j = -4 TO 4
    LINE (sx, sy + j)-(ShowX(tx!), ShowY(ty!) + j * .6), 6 + 8 * -(j < -1)
  NEXT
  CIRCLE (sx, sy), 6, 14: PAINT (sx, sy), 14, 14
  CIRCLE (sx, sy), 2, 8
  shown!(i) = turn!(i)
END SUB

SUB DrawLetter (i)
  IF lit(i) THEN c = 14: d = 6 ELSE c = 8: d = 1
  sx = ShowX(76 + i * 18): sy = ShowY(262)
  LINE (sx - 7, sy - 7)-STEP(15, 15), d, BF
  LINE (sx - 7, sy - 7)-STEP(15, 15), c, B
  letter$ = MID$("BASIC", i, 1)
  DrawSmall letter$, sx - 2, sy - 3, 15 * -(lit(i) <> 0) + 7 * -(lit(i) = 0)
  FOR j = 1 TO walls
    IF kind(j) = TARGET AND number(j) = i THEN
      IF lit(i) THEN c = 14 ELSE c = 10
      sx = ShowX(wx1!(j)): LINE (sx - 2, ShowY(wy1!(j)))-(sx + 2, ShowY(wy2!(j))), c, BF
    END IF
  NEXT
  litShown(i) = lit(i)
END SUB

' A small letter without a black box around it: only the letters of BASIC are here. 5 dots wide, 7 high.
SUB DrawSmall (letter$, x, y, c)
  SELECT CASE letter$
    CASE "B": d$ = "F9F99F."
    CASE "A": d$ = "699F99."
    CASE "S": d$ = "786196."
    CASE "I": d$ = "E4444E."
    CASE "C": d$ = "698896."
  END SELECT
  FOR j = 0 TO 5
    bits = VAL("&H" + MID$(d$, j + 1, 1))
    FOR i = 0 TO 3
      IF bits AND 2 ^ (3 - i) THEN PSET (x + i, y + j), c: PSET (x + i + 1, y + j), c
    NEXT
  NEXT
END SUB

SUB DrawTable
  CLS
  ' The field: dark blue, with rings of light
  LINE (CORNER + 6, 5)-(CORNER + 276, 349), 1, BF
  FOR i = 1 TO 5
    CIRCLE (ShowX(128), ShowY(150)), i * 21, 2 + 3 * (i AND 1)
  NEXT
  FOR i = 1 TO 5
    LINE (ShowX(128) - 60 + i * 6, ShowY(330) - i * 9)-(ShowX(128), ShowY(410)), 2
    LINE (ShowX(128) + 60 - i * 6, ShowY(330) - i * 9)-(ShowX(128), ShowY(410)), 2
  NEXT
  ' Outside of the arcs it's black.
  FOR i = 1 TO walls
    IF kind(i) = WALL AND wy1!(i) < 75 AND i > 21 THEN
      IF wx1!(i) < 100 THEN edge = CORNER ELSE edge = CORNER + 280
      FOR j = 0 TO 20
        part! = j / 20
        sx = ShowX(wx1!(i) + (wx2!(i) - wx1!(i)) * part!): sy = ShowY(wy1!(i) + (wy2!(i) - wy1!(i)) * part!)
        LINE (edge, sy)-(sx, sy), 0
      NEXT
    END IF
  NEXT
  FOR i = 0 TO 1                                  ' The two triangles
    s = 1 - 2 * i
    x1 = ShowX(50 + i * 160): x2 = ShowX(82 + i * 96)
    LINE (x1, ShowY(306))-(x1, ShowY(356)), 13
    LINE -(x2, ShowY(381)), 13
    LINE -(x1, ShowY(306)), 13
    PAINT (x1 + 10 * s, ShowY(348)), 5, 13
  NEXT
  FOR i = 1 TO walls
    x1 = ShowX(wx1!(i)): y1 = ShowY(wy1!(i)): x2 = ShowX(wx2!(i)): y2 = ShowY(wy2!(i))
    SELECT CASE kind(i)
      CASE WALL: c = 11
      CASE SLING: c = 13
      CASE GATE: c = 7
      CASE ELSE: c = 10
    END SELECT
    IF y2 > 349 THEN y2 = 349
    LINE (x1, y1)-(x2, y2), c
    LINE (x1 + 1, y1)-(x2 + 1, y2), c
  NEXT
  FOR i = 1 TO 3: DrawBumper i, 4: NEXT
  FOR i = 4 TO ROUNDS
    CIRCLE (ShowX(cx!(i)), ShowY(cy!(i))), 4, 15: PAINT (ShowX(cx!(i)), ShowY(cy!(i))), 7, 15
  NEXT
  ' The hole that throws the ball back
  CIRCLE (ShowX(128), ShowY(76)), 9, 9: PAINT (ShowX(128), ShowY(76)), 0, 9
  FOR i = 1 TO 5: DrawLetter i: NEXT
  FOR i = 0 TO 1
    GET (ShowX(82 + i * 96) - 10 - i * 35, ShowY(414) - 24)-STEP(55, 45), behindFlip(0, i)
    turn!(i) = .47: DrawFlipper i
  NEXT

  ' Left and right of the table
  BigText "PIN", 8, 14, 6, 11
  BigText "BALL", 8, 90, 5, 13
  COLOR 7
  LOCATE 14, 2: PRINT CHR$(27); " left flipper";
  LOCATE 15, 2: PRINT CHR$(26); " right flipper";
  LOCATE 16, 2: PRINT "Space  shoots";
  LOCATE 17, 2: PRINT "Esc    stops";
  LOCATE 19, 2: PRINT "Light all letters";
  LOCATE 20, 2: PRINT "of BASIC, and all";
  LOCATE 21, 2: PRINT "points count more.";
  COLOR 11: LOCATE 5, 62: PRINT "Score";
  LOCATE 8, 62: PRINT "Goal";
  COLOR 15: LOCATE 9, 62: PRINT USING "###,###"; GOAL;
  COLOR 11: LOCATE 11, 62: PRINT "Best";
END SUB

' Moves a flipper, and finds out how fast it turns: that is what makes the ball fly.
SUB Flippers
  FOR i = 0 TO 1
    IF up(i) THEN aim! = -.5 ELSE aim! = .47
    was! = turn!(i)
    IF turn!(i) > aim! THEN turn!(i) = turn!(i) - FLIP * DT!: IF turn!(i) < aim! THEN turn!(i) = aim!
    IF turn!(i) < aim! THEN turn!(i) = turn!(i) + FLIP * DT!: IF turn!(i) > aim! THEN turn!(i) = aim!
    spin!(i) = (turn!(i) - was!) / DT!
    IF y! > 380 AND y! < 450 THEN
      ' The nearest place on the flipper, seen from the ball. side is 1 for the left flipper and -1 for the right one.
      side = 1 - 2 * i
      px = 82 + i * 96
      dx! = side * COS(turn!(i)): dy! = SIN(turn!(i))
      along! = (x! - px) * dx! + (y! - 414) * dy!
      IF along! < 0 THEN along! = 0
      IF along! > 38 THEN along! = 38
      nx! = x! - px - dx! * along!: ny! = y! - 414 - dy! * along!
      far! = SQR(nx! * nx! + ny! * ny!)
      IF far! < BALLR + 5 AND far! > 0 THEN
        nx! = nx! / far!: ny! = ny! / far!
        x! = x! + nx! * (BALLR + 5 - far!): y! = y! + ny! * (BALLR + 5 - far!)
        ' The flipper's own speed there
        fx! = -SIN(turn!(i)) * side * along! * spin!(i): fy! = COS(turn!(i)) * along! * spin!(i)
        hit! = (vx! - fx!) * nx! + (vy! - fy!) * ny!
        IF hit! < 0 THEN
          vx! = vx! - 1.4 * hit! * nx!: vy! = vy! - 1.4 * hit! * ny!
        END IF
      END IF
    END IF
  NEXT
END SUB

' The first screen: the table plays by itself. False for Esc.
FUNCTION Invite
  NewGame
  COLOR 15: LOCATE 23, 62: PRINT "Enter: play      ";
  LOCATE 24, 62: PRINT "Esc: stop        ";
  DO
    t# = TIMER
    IF inLane AND vy! = 0 THEN vy! = -600 - RND * 150
    IF y! > 470 THEN NewBall
    MoveBall
    DrawAll
    WaitUntil t# + DT! * STEPS
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  LINE (472, 308)-(631, 336), 0, BF
  Invite = (k$ <> CHR$(27))
END FUNCTION

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

SUB MakeBall
  FOR layer = 0 TO 1
    LINE (0, 0)-(12, 9), 15 * (1 - layer), BF
    CIRCLE (6, 4), 6, 7 * layer: PAINT (6, 4), 7 * layer, 7 * layer
    IF layer = 1 THEN LINE (3, 2)-(6, 3), 15, BF: GET (0, 0)-(12, 9), ballArt ELSE GET (0, 0)-(12, 9), ballMask
  NEXT
  LINE (0, 0)-(12, 9), 0, BF
END SUB

' One picture's worth of moves for the ball
SUB MoveBall
  FOR i = 0 TO 1
    IF robot THEN
      ' The table's own player: it flips when the ball is near.
      up(i) = (y! > 396 AND y! < 428 AND ABS(x! - 112 - i * 36) < 17 AND vy! > -50)
      IF RND < .02 THEN up(i) = -1
    ELSE
      IF tapTime(i) > 0 THEN tapTime(i) = tapTime(i) - 1
      up(i) = (tapTime(i) > 0 OR held(75 + i * 2))
    END IF
  NEXT
  FOR n = 1 TO STEPS
    IF resting > 0 THEN
      ' In the hole: wait, and fly out.
      resting = resting - 1
      IF resting = 0 THEN vx! = RND * 300 - 150: vy! = 200: y! = 88: SOUND 300, 1
      Flippers
    ELSE
      IF NOT (inLane AND vy! = 0) THEN vy! = vy! + GRAVITY * DT!
      fast! = SQR(vx! * vx! + vy! * vy!)
      IF fast! > 820 THEN vx! = vx! * 820 / fast!: vy! = vy! * 820 / fast!
      x! = x! + vx! * DT!: y! = y! + vy! * DT!
      IF x! < 246 THEN
        IF inLane THEN inLane = 0: saveUntil# = TIMER + SAVETIME
      ELSEIF inLane AND y! > 445 AND vy! > 0 THEN
        y! = 445: vx! = 0: vy! = 0: x! = 265       ' Not hard enough: it's back on the spring.
      END IF
      TouchWalls
      TouchRounds
      Flippers
      IF ABS(x! - 128) < 7 AND ABS(y! - 76) < 7 AND fast! < 330 THEN
        resting = 200: x! = 128: y! = 76: vx! = 0: vy! = 0
        Points 500
        Say "In the hole!"
        PLAY "MB T240 L32 O4 C D E F G"
      END IF
      ' A ball that lies still gets a push, but not on a flipper.
      IF fast! < 12 AND NOT inLane AND y! < 380 THEN stillTime = stillTime + 1 ELSE stillTime = 0
      IF stillTime > 300 THEN vx! = RND * 200 - 100: vy! = -200: stillTime = 0
    END IF
  NEXT
END SUB

SUB NewBall
  x! = 265: y! = 445: vx! = 0: vy! = 0
  inLane = -1: resting = 0: stillTime = 0
END SUB

SUB NewGame
  score& = 0: shownScore& = -1: ball = 1: times = 1
  FOR i = 1 TO 5: lit(i) = 0: NEXT
  tapTime(0) = 0: tapTime(1) = 0
  ERASE held
  NewBall
  ShowBall
  COLOR 15: LOCATE 12, 62: PRINT USING "###,###"; best&;
END SUB

' Three balls. True when the player wants another game.
FUNCTION PlayGame
  DIM under(6500)                                 ' What is behind the box at the end
  NewGame
  won = 0
  Say "Space shoots!"
  DO
    t# = TIMER
    ReadKeys
    IF pressed$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
    IF inLane AND vy! = 0 THEN
      ' The spring's bar goes up and down until Space is pressed.
      pull = pull + 1: power = ABS((pull * 3) MOD 200 - 100)
      LINE (464, 340)-(468, 230), 8, BF
      LINE (464, 340)-(468, 340 - power * 1.1), 12 - 2 * (power > 60), BF
      IF pressed$ = " " OR pressed$ = CHR$(13) OR pressed$ = CHR$(0) + "P" THEN
        vy! = -575 - power * 2.4
        SOUND 200, 1
        LINE (464, 340)-(468, 230), 0, BF
      END IF
    END IF
    MoveBall
    IF y! > 474 THEN
      IF TIMER < saveUntil# THEN
        Say "Saved! Once more."
        PLAY "MB T240 L32 O3 C E G"
        NewBall: saveUntil# = 0
      ELSE
        PLAY "MB T200 L16 O2 G E C"
        DrawAll
        Pause .8
        ball = ball + 1
        IF ball <= BALLS THEN NewBall: ShowBall: Say "Space shoots!"
      END IF
    END IF
    IF score& >= GOAL AND NOT won THEN
      won = -1
      Say "GOAL REACHED!"
      PLAY "MB T200 L16 O4 C E G > C E G L4 > C"
    END IF
    DrawAll
    WaitUntil t# + DT! * STEPS
  LOOP UNTIL ball > BALLS

  GET (CORNER + 24, 96)-(CORNER + 236, 214), under
  LINE (CORNER + 24, 96)-(CORNER + 236, 214), 0, BF
  LINE (CORNER + 24, 96)-(CORNER + 236, 214), 14, B
  COLOR 14
  IF won THEN t$ = "YOU WIN!" ELSE t$ = "GAME OVER"
  LOCATE 9, 40 - LEN(t$) \ 2: PRINT t$;
  COLOR 15
  t$ = LTRIM$(STR$(score&)) + " points"
  LOCATE 11, 40 - LEN(t$) \ 2: PRINT t$;
  IF score& > best& THEN
    IF best& > 0 THEN t$ = "Your best game so far!" ELSE t$ = ""
    best& = score&: SaveBest
    IF won THEN t$ = "The machine is yours!"
  ELSE
    t$ = "Your best is" + STR$(best&)
  END IF
  IF NOT won THEN LOCATE 13, 40 - LEN("Not yet the goal") \ 2: PRINT "Not yet the goal"; ELSE LOCATE 13, 40 - LEN(t$) \ 2: PRINT t$;
  COLOR 7: LOCATE 15, 28: PRINT "Enter: again   Esc: stop";
  PCOPY 1, 0
  Pause .6
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  PUT (CORNER + 24, 96), under, PSET
  PlayGame = (k$ <> CHR$(27))
END FUNCTION

SUB Pause (seconds!)
  WaitUntil TIMER + seconds!
END SUB

SUB Points (n)
  score& = score& + n * times
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$
    IF k$ = CHR$(0) + "K" THEN tapTime(0) = 9     ' A tap keeps the flipper up for 9 pictures
    IF k$ = CHR$(0) + "M" THEN tapTime(1) = 9
    IF k$ = CHR$(0) + "K" OR k$ = CHR$(0) + "M" THEN SOUND 90, .3
  LOOP UNTIL k$ = "" OR k$ = CHR$(27) OR k$ = " "
  ' A finger on the left or the right half of the picture is that flipper, as long as it is down. A tap also shoots, but not
  ' in the first half second, when it was still meant for the flippers.
  touched = PEN(0)
  IF touched THEN SOUND 90, .3
  IF touched OR PEN(3) THEN i = PEN(4) \ 320: IF tapTime(i) < 2 THEN tapTime(i) = 2
  IF touched THEN tapTime(PEN(1) \ 320) = 9: IF inLane AND noteTime < 95 THEN pressed$ = " "
END SUB

SUB Say (text$)
  COLOR 14
  LINE (472, 252)-(631, 265), 0, BF
  LOCATE 19, 62: PRINT text$;
  noteTime = 120
END SUB

SUB ShowBall
  COLOR 11: LOCATE 14, 62: PRINT "Ball";
  COLOR 15: PRINT ball; "of"; BALLS;
  COLOR 11: LOCATE 16, 62: PRINT "Points x";
  COLOR 15: PRINT LTRIM$(STR$(times)); " ";
END SUB

FUNCTION ShowX (tableX!)
  ShowX = CORNER + tableX!
END FUNCTION

FUNCTION ShowY (tableY!)
  ShowY = tableY! * SQUASH!
END FUNCTION

' Bumpers and posts: the ball goes away from the middle, and a bumper gives it a push.
SUB TouchRounds
  FOR i = 1 TO ROUNDS
    dx! = x! - cx!(i): dy! = y! - cy!(i)
    reach! = cr!(i) + BALLR
    IF ABS(dx!) < reach! AND ABS(dy!) < reach! THEN
      far! = SQR(dx! * dx! + dy! * dy!)
      IF far! < reach! AND far! > 0 THEN
        nx! = dx! / far!: ny! = dy! / far!
        x! = cx!(i) + nx! * reach!: y! = cy!(i) + ny! * reach!
        hit! = vx! * nx! + vy! * ny!
        IF hit! < 0 THEN
          vx! = vx! - 1.6 * hit! * nx!: vy! = vy! - 1.6 * hit! * ny!
          IF i <= 3 THEN
            vx! = vx! + nx! * BUMP: vy! = vy! + ny! * BUMP
            glow(i) = 6
            Points 100
            IF NOT robot THEN SOUND 500 + i * 100, .5
          END IF
        END IF
      END IF
    END IF
  NEXT
END SUB

' Walls: find the nearest place on the wall. When it's nearer than the ball's radius, the ball goes back and bounces.
SUB TouchWalls
  FOR i = 1 TO walls
    IF x! > lowX!(i) THEN
      IF x! < highX!(i) THEN
        IF y! > lowY!(i) AND y! < highY!(i) AND (kind(i) <> GATE OR NOT inLane) THEN
          ax! = wx2!(i) - wx1!(i): ay! = wy2!(i) - wy1!(i)
          along! = ((x! - wx1!(i)) * ax! + (y! - wy1!(i)) * ay!) / square!(i)
          IF along! < 0 THEN along! = 0
          IF along! > 1 THEN along! = 1
          nx! = x! - wx1!(i) - ax! * along!: ny! = y! - wy1!(i) - ay! * along!
          far! = SQR(nx! * nx! + ny! * ny!)
          IF far! < BALLR AND far! > 0 THEN
            nx! = nx! / far!: ny! = ny! / far!
            x! = x! + nx! * (BALLR - far!): y! = y! + ny! * (BALLR - far!)
            hit! = vx! * nx! + vy! * ny!
            IF hit! < 0 THEN
              vx! = vx! - 1.45 * hit! * nx!: vy! = vy! - 1.45 * hit! * ny!
              SELECT CASE kind(i)
                CASE SLING
                  IF hit! < -40 THEN
                    vx! = vx! + nx! * 260: vy! = vy! + ny! * 260
                    Points 20
                    IF NOT robot THEN SOUND 350, .5
                  END IF
                CASE TARGET
                  Points 250
                  IF NOT robot THEN SOUND 900, .5
                  lit(number(i)) = -1
                  all = 0
                  FOR j = 1 TO 5: all = all - lit(j): NEXT
                  IF all = 5 THEN
                    Points 2500
                    IF times < 5 THEN times = times + 1
                    FOR j = 1 TO 5: lit(j) = 0: NEXT
                    ShowBall
                    Say "BASIC! Points x" + LTRIM$(STR$(times))
                    IF NOT robot THEN PLAY "MB T240 L16 O3 C E G > C E G"
                  END IF
              END SELECT
            END IF
          END IF
        END IF
      END IF
    END IF
  NEXT
END SUB

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. That is how a held arrow keeps its flipper up. 75 is Left and 77 is Right.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB

' Reads the best score from this game's own disk, which the browser keeps.
SUB LoadBest
  OPEN "PINBALL.DAT" FOR APPEND AS #1: CLOSE #1          ' Makes the file if there is none yet
  OPEN "PINBALL.DAT" FOR INPUT AS #1
  IF NOT EOF(1) THEN INPUT #1, best&
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "PINBALL.DAT" FOR OUTPUT AS #1
  PRINT #1, best&
  CLOSE #1
END SUB
