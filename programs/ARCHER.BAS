' Title: Archer
' Kind: Arcade
' About: Five rounds, five arrows each, and a target that won't keep still.
' Keys: Up and Down aim, Space draws the bow, Space again shoots (or hold and let go). Esc goes back.
' Touch: Pull back like a bowstring and let go. Or tap where to aim, and tap again to shoot.
DEFINT A-Z

' Things to try: change these numbers.
CONST ARROWS = 5          ' Arrows in each round
CONST PULLSPEED = 2       ' How fast the bow is drawn. 1 is easy
CONST GRAVITY! = .5
CONST GUSTS = 6           ' The strongest wind, and one more for each round
CONST ROUNDS = 5

CONST BOWX = 92, BOWY = 238                       ' The archer's hand
CONST GRASS = 288
CONST FRAME = .04         ' Seconds for each picture
CONST AIMING = 0, DRAWING = 1, FLYING = 2, RESTING = 3
CONST BIGONE = 0, SMALLONE = 1, BODY = 2          ' Pictures

DIM SHARED art(1200, 2), mask(1200, 2), wide(2), high(2)
DIM SHARED round, state, angle!, power, pullUp, points, total, arrowsLeft, wind, tick&
DIM SHARED cloud!, wasX!                          ' How far the clouds have gone, and where the target was before
DIM SHARED targetX!, targetY!, size, ax!, ay!, avx!, avy!, rest, score$, scoreTime
DIM SHARED stuckX(ARROWS), stuckY(ARROWS), stuckN
DIM SHARED pathX(80), pathY(80), pathN
DIM SHARED held(127), pressed$, wasHeld, pullTime
DIM SHARED finger, fromX, fromY                   ' 1 when the finger has come down, 2 when it pulls, and where it came down
DIM SHARED roundName$(ROUNDS), need(ROUNDS)

RESTORE RoundData
FOR i = 1 TO ROUNDS: READ roundName$(i), need(i): NEXT
RoundData:
' The name of each round, and the points that take you to the next one. SUB MoveTarget has the moves.
DATA "The lift", 10, "The rope", 12, "The cart", 14, "The small lift", 10, "The balloon", 16

RANDOMIZE TIMER
SCREEN 9, , 1, 0          ' Draw on page 1 and show page 0
PEN ON
PALETTE 0, 43             ' Colour 0 is the sky, and also what is behind the letters
PALETTE 1, 57: PALETTE 2, 16: PALETTE 3, 34: PALETTE 4, 2: PALETTE 5, 7: PALETTE 6, 20: PALETTE 7, 56
PALETTE 8, 0: PALETTE 9, 25: PALETTE 10, 2: PALETTE 11, 59: PALETTE 12, 36: PALETTE 13, 46: PALETTE 14, 54
CLS
MakeSprites

DO WHILE Title
  DO
    again = 0
    IF PlayGame THEN again = AskAgain
  LOOP WHILE again
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "You take the string off the bow. Bye."
END

BodyArt:
DATA 14, 24
DATA "....22222C....", "...2222222C...", "..222222222...", "....DDDDD.....", "....DDD8D.....", "....DDDDD.....", ".....DDD......"
DATA "...22222222...", "..222222222DDD", "..222222222DDD", "..222222222...", "..222222222...", "...2222222....", "...6666666...."
DATA "...2222222....", "..222222222...", "..222222222...", "...666.666....", "...666.666....", "...666.666....", "...66...66...."
DATA "..888...888...", "..888...8888..", "..888...8888.."

FUNCTION AskAgain
  DO WHILE KeyOrTap$ <> "": LOOP
  DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  AskAgain = (k$ <> CHR$(27))
END FUNCTION

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 13)
  LINE (240, 126)-STEP(w, 13), 0, BF
  COLOR 8: LOCATE 10, 31: PRINT text$;
  FOR j = 0 TO 13: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 126 + j): NEXT i, j
  LINE (240, 126)-STEP(w, 13), 0, BF
  x = 320 - LEN(text$) * 4 * size
  FOR j = 0 TO 13: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' An arrow with its point at x, y
SUB DrawArrow (x!, y!, dx!, dy!)
  speed! = SQR(dx! * dx! + dy! * dy!)
  ux! = dx! / speed!: uy! = dy! / speed!
  LINE (x!, y!)-(x! - ux! * 26, y! - uy! * 26), 6
  LINE (x!, y! + 1)-(x! - ux! * 26, y! - uy! * 26 + 1), 6
  LINE (x! - 1, y!)-STEP(2, 1), 8, BF
  LINE (x! - ux! * 26, y! - uy! * 26 - 2)-(x! - ux! * 20, y! - uy! * 20), 12
  LINE (x! - ux! * 26, y! - uy! * 26 + 3)-(x! - ux! * 20, y! - uy! * 20 + 1), 12
END SUB

SUB DrawBow
  a! = angle! * 3.14159 / 180
  pull! = 4: IF state = DRAWING THEN pull! = 4 + power / 7
  bend! = 1.15 - pull! / 60
  FOR i = -4 TO 4
    b! = a! + i * bend! / 4
    x! = BOWX - 16 * COS(a!) + 26 * COS(b!): y! = BOWY + 12 * SIN(a!) - 24 * SIN(b!)
    IF i > -4 THEN LINE (oldX!, oldY!)-(x!, y!), 6: LINE (oldX! + 1, oldY!)-(x! + 1, y!), 6
    IF i = -4 THEN lowX! = x!: lowY! = y!
    oldX! = x!: oldY! = y!
  NEXT
  handX! = BOWX - COS(a!) * pull!: handY! = BOWY + SIN(a!) * pull!
  LINE (lowX!, lowY!)-(handX!, handY!), 15
  LINE -(oldX!, oldY!), 15
  FOR i = 0 TO 3                                  ' One arm holds the bow, the other one pulls.
    LINE (BOWX - 30, BOWY + i)-(BOWX + 9 * COS(a!), BOWY - 12 * SIN(a!) + i), 2
    LINE (BOWX - 42, BOWY + 1 + i)-(handX! - 2, handY! - 1 + i), 10
  NEXT
  LINE (handX! - 3, handY! - 2)-STEP(4, 4), 13, BF
  LINE (BOWX + 9 * COS(a!) - 2, BOWY - 12 * SIN(a!) - 1)-STEP(4, 4), 13, BF
  IF state <= DRAWING AND arrowsLeft > 0 THEN DrawArrow handX! + COS(a!) * 28, handY! - SIN(a!) * 28, COS(a!), -SIN(a!)
END SUB

SUB DrawField
  CLS
  cloud! = cloud! + wind * .06
  IF cloud! < 0 THEN cloud! = cloud! + 780
  IF cloud! >= 780 THEN cloud! = cloud! - 780
  FOR i = 0 TO 2                                  ' The clouds go with the wind.
    x = (i * 270 + INT(cloud!)) MOD 780 - 100
    LINE (x, 52 + i * 17)-STEP(80, 8), 15, BF
    LINE (x + 16, 45 + i * 17)-STEP(44, 7), 15, BF
  NEXT
  FOR i = 0 TO 9                                  ' Hills far away
    LINE (i * 70 - 30, 214 - (i * 37) MOD 46)-(i * 70 + 70, 262), 1, BF
  NEXT
  ' A castle
  LINE (214, 176)-(330, 270), 5, BF
  FOR i = 0 TO 7: LINE (214 + i * 16, 170)-STEP(8, 6), 5, BF: NEXT
  FOR i = 0 TO 1
    LINE (200 + i * 118, 146)-STEP(28, 124), 7, BF
    LINE (196 + i * 118, 138)-STEP(36, 8), 7, BF
    LINE (212 + i * 118, 108)-STEP(1, 30), 8, BF
    LINE (213 + i * 118, 108)-STEP(14 + 3 * SIN(tick& / 5), 10), 12, BF
    LINE (211 + i * 118, 164)-STEP(5, 14), 8, BF
  NEXT
  LINE (260, 222)-STEP(24, 48), 8, BF
  LINE (0, 258)-(639, GRASS), 3, BF
  LINE (0, GRASS)-(639, 349), 4, BF
  FOR i = 0 TO 13                                 ' Flowers
    x = (i * 97) MOD 640: y = 316 + (i * 31) MOD 28
    LINE (x, y)-STEP(3, 2), 14 - 2 * (i AND 1), BF
  NEXT
  FOR i = 1 TO pathN STEP 2                       ' The way of the last arrow
    LINE (pathX(i), pathY(i))-STEP(1, 1), 15, BF
  NEXT
  DrawTarget
  PutSprite BODY, BOWX - 48, BOWY - 20
  DrawBow
  IF state = FLYING THEN DrawArrow ax!, ay!, avx!, avy!
END SUB

SUB DrawTarget
  x = targetX!: y = targetY!: n = -(size < 40)
  SELECT CASE round
    CASE 1, 4                                     ' A lift between two poles
      LINE (x - 26, 60)-STEP(4, 250), 6, BF
      LINE (x + 22, 60)-STEP(4, 250), 6, BF
      LINE (x - 32, 54)-(x + 32, 60), 6, BF
      LINE (x - 1, 60)-(x + 1, y), 8, BF
    CASE 2                                        ' A rope from a beam
      LINE (470, 44)-(620, 50), 6, BF
      LINE (610, 50)-(618, 310), 6, BF
      LINE (545, 50)-(x, y), 8: LINE (546, 50)-(x + 1, y), 8
    CASE 3                                        ' A cart
      LINE (x - 3, y)-(x + 3, 300), 6, BF
      LINE (x - 40, 298)-(x + 40, 306), 6, BF
      FOR i = -1 TO 1 STEP 2
        CIRCLE (x + i * 26, 310), 9, 8: PAINT (x + i * 26, 310), 7, 8
      NEXT
    CASE 5                                        ' A balloon
      CIRCLE (x, y - size - 44), 34, 12: PAINT (x, y - size - 44), 12, 12
      LINE (x - 26, y - size - 48)-STEP(52, 7), 14, BF
      LINE (x - 14, y - size - 22)-(x - 5, y - size + 4), 8
      LINE (x + 14, y - size - 22)-(x + 5, y - size + 4), 8
  END SELECT
  PutSprite n, x - wide(n) \ 2, y - high(n) \ 2
  FOR i = 1 TO stuckN
    DrawArrow targetX! + stuckX(i), targetY! + stuckY(i), 5, 1.4
  NEXT
END SUB

SUB DrawPanel
  LINE (0, 0)-(639, 31), 8, BF
  LINE (0, 14)-(639, 14), 0
  LINE (0, 0)-(639, 14), 0, BF
  LINE (0, 14)-(639, 31), 0, BF
  LINE (0, 32)-(639, 32), 8
  COLOR 8
  LOCATE 1, 2: PRINT "Round"; round; "of"; ROUNDS; "- "; roundName$(round);
  LOCATE 2, 2: PRINT "Points"; points; "of the"; need(round); "that you need";
  LOCATE 1, 45: PRINT "Arrows";
  FOR i = 1 TO arrowsLeft
    LINE (404 + i * 12, 4)-STEP(1, 8), 6, BF: LINE (402 + i * 12, 3)-STEP(5, 2), 12, BF
  NEXT
  LOCATE 2, 45: PRINT "Angle"; INT(angle!);
  LOCATE 1, 64: PRINT "Wind";
  IF wind = 0 THEN
    PRINT " none";
  ELSE
    x = 568: s = SGN(wind)
    LINE (x - wind * 2, 6)-(x + wind * 2, 8), 9, BF
    FOR i = 0 TO 4: LINE (x + wind * 2 + s * i, 3 + i)-(x + wind * 2 + s * i, 11 - i), 9: NEXT
  END IF
  LOCATE 2, 64: PRINT "Total"; total;
  ' How far the bow is drawn
  LINE (20, 318)-(172, 330), 8, B
  LINE (21, 319)-(171, 329), 0, BF
  IF state = DRAWING THEN
    c = 14: IF power > 60 THEN c = 12
    LINE (21, 319)-(21 + power * 1.5, 329), c, BF
  END IF
  IF scoreTime > 0 THEN scoreTime = scoreTime - 1: Center 5, " " + score$ + " ", 8
END SUB

' The arrow flies in small steps, so that it can't jump through the target.
SUB FlyArrow
  FOR i = 1 TO 4
    IF i = 1 THEN before! = ax! - wasX! ELSE before! = ax! - targetX!     ' The target has moved, too
    wasX! = targetX!
    avy! = avy! + GRAVITY! / 4
    avx! = avx! + wind * .0025
    ax! = ax! + avx! / 4: ay! = ay! + avy! / 4
    after! = ax! - targetX!
    miss! = ABS(ay! - targetY!)
    IF before! < 0 AND after! >= 0 AND miss! <= size THEN
      ring = INT(miss! / (size / 5))
      IF ring > 4 THEN ring = 4
      got = 10 - ring * 2
      points = points + got: total = total + got
      stuckN = stuckN + 1
      stuckX(stuckN) = 4: stuckY(stuckN) = ay! - targetY!
      IF got = 10 THEN Tell "Bull's eye! 10 points" ELSE Tell STR$(got) + " points"
      SOUND 200, 1
      IF got = 10 THEN PLAY "MB T240 L32 O4 C E G > C" ELSE PLAY "MB T240 L32 O4 C E"
      state = RESTING: rest = 24
      EXIT SUB
    END IF
  NEXT
  IF pathN < 80 THEN pathN = pathN + 1: pathX(pathN) = ax!: pathY(pathN) = ay!
  IF ay! > 326 OR ax! > 680 OR ax! < -30 THEN
    Tell "Missed!"
    SOUND 110, 2
    state = RESTING: rest = 20
  END IF
END SUB

' A key, or Enter for a tap anywhere. A tap or a click arrives as the touch of a light pen.
FUNCTION KeyOrTap$
  KeyOrTap$ = INKEY$
  IF PEN(0) THEN KeyOrTap$ = CHR$(13)
END FUNCTION

SUB MakeSprites
  ' The target: rings of five colours, from the outside in. It's an ellipse, as we see it from the side.
  FOR n = BIGONE TO SMALLONE
    r = 42: IF n = SMALLONE THEN r = 27
    wide(n) = r + 2: high(n) = r * 2 + 1
    FOR layer = 0 TO 1
      LINE (0, 0)-(99, 99), 15 * (1 - layer), BF
      FOR ring = 0 TO 4
        c = VAL(MID$("1508091214", ring * 2 + 1, 2)) * layer
        part! = r * (5 - ring) / 5
        FOR y = -INT(part!) TO INT(part!)
          half = SQR(part! * part! - y * y) / 2
          LINE (r \ 2 - half, r + y)-(r \ 2 + half, r + y), c
        NEXT
      NEXT
      IF layer = 0 THEN GET (0, 0)-(r + 1, r * 2), mask(0, n) ELSE GET (0, 0)-(r + 1, r * 2), art(0, n)
    NEXT
  NEXT
  RESTORE BodyArt: ReadSprite BODY
END SUB

' Every round has its own way to move.
SUB MoveTarget
  size = 42
  SELECT CASE round
    CASE 1
      targetX! = 560: targetY! = 190 + SIN(tick& / 30) * 60
    CASE 2
      a! = SIN(tick& / 20) * .5
      targetX! = 545 + SIN(a!) * 150: targetY! = 50 + COS(a!) * 150
    CASE 3
      targetX! = 480 + SIN(tick& / 26) * 100: targetY! = 220
    CASE 4
      size = 27
      targetX! = 560: targetY! = 190 + SIN(tick& / 20) * 80
    CASE 5
      targetX! = 500 + SIN(tick& / 37) * 90: targetY! = 210 + SIN(tick& / 17) * 40
  END SELECT
END SUB

' Five rounds, or fewer when the points don't do. False when Esc stops it.
FUNCTION PlayGame
  round = 1: total = 0: angle! = 25
  DO
    points = 0: arrowsLeft = ARROWS: stuckN = 0: pathN = 0: state = AIMING: finger = 0
    NewWind
    Tell roundName$(round) + ":" + STR$(need(round)) + " points take you on"
    DO
      t# = TIMER
      tick& = tick& + 1
      ReadKeys
      ReadFinger
      IF pressed$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
      MoveTarget
      SELECT CASE state
        CASE DRAWING
          pullTime = pullTime + 1
          power = power + pullUp * PULLSPEED
          IF power >= 100 THEN power = 100: pullUp = -1
          IF power <= 20 THEN power = 20: pullUp = 1
          ' Space may be held down: then letting go shoots.
          IF wasHeld AND held(57) = 0 THEN
            IF pullTime > 8 THEN Shoot ELSE wasHeld = 0
          END IF
        CASE FLYING
          FlyArrow
        CASE RESTING
          rest = rest - 1
          IF rest = 0 THEN state = AIMING: NewWind
      END SELECT
      DrawField
      DrawPanel
      PCOPY 1, 0
      WaitUntil t# + FRAME
    LOOP UNTIL arrowsLeft = 0 AND state = AIMING
    enough = (points >= need(round))
    Report enough
    IF NOT enough OR round = ROUNDS THEN PlayGame = -1: EXIT FUNCTION
    DO: k$ = KeyOrTap$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
    IF k$ = CHR$(27) THEN PlayGame = 0: EXIT FUNCTION
    round = round + 1
  LOOP
END FUNCTION

SUB NewWind
  most = GUSTS + round
  wind = INT(RND * (most * 2 + 1)) - most
END SUB

SUB PointBow (dx!, dy!)
  angle! = 75
  IF dx! > 0 THEN angle! = INT(ATN(dy! / dx!) * 180 / 3.14159 + .5)
  IF angle! > 75 THEN angle! = 75
  IF angle! < 0 THEN angle! = 0
END SUB

SUB PutSprite (n, x, y)
  ' The mask cuts a hole in the picture, and the art fills it.
  PUT (x, y), mask(0, n), AND
  PUT (x, y), art(0, n), OR
END SUB

' Pulling back anywhere on the picture draws the bow, and letting go shoots. A tap without a pull aims at that place and
' draws like Space, and the next tap shoots.
SUB ReadFinger
  IF PEN(0) THEN
    finger = 1: fromX = PEN(1): fromY = PEN(2)
    IF state = DRAWING THEN Shoot: finger = 0
  END IF
  IF finger = 0 THEN EXIT SUB
  down = PEN(3)
  dx! = fromX - PEN(4): dy! = PEN(5) - fromY
  far! = SQR(dx! * dx! + dy! * dy!)
  IF far! > 20 THEN finger = 2
  IF state <= DRAWING THEN
    IF finger = 2 THEN
      state = AIMING                              ' Back where it began, nothing is shot.
      IF far! > 20 THEN
        state = DRAWING: pullUp = 0: wasHeld = 0
        power = far!: IF far! > 100 THEN power = 100
        PointBow dx!, dy!
        IF NOT down THEN Shoot
      END IF
    ELSEIF NOT down THEN
      IF fromX > BOWX + 20 THEN PointBow fromX - BOWX * 1!, BOWY - fromY * 1!
      state = DRAWING: power = 20: pullUp = 1: pullTime = 0: wasHeld = 0
    END IF
  END IF
  IF NOT down THEN finger = 0
END SUB

SUB ReadKeys
  pressed$ = ""
  DO
    k$ = INKEY$
    IF k$ <> "" THEN pressed$ = k$
    IF state <= DRAWING THEN
      IF k$ = CHR$(0) + "H" THEN angle! = angle! + 1
      IF k$ = CHR$(0) + "P" THEN angle! = angle! - 1
      IF angle! > 75 THEN angle! = 75
      IF angle! < 0 THEN angle! = 0
      IF k$ = " " OR k$ = CHR$(13) THEN
        IF state = AIMING THEN
          state = DRAWING: power = 20: pullUp = 1: pullTime = 0
          wasHeld = held(57)
        ELSEIF NOT wasHeld THEN
          Shoot
        END IF
      END IF
    END IF
  LOOP UNTIL k$ = "" OR k$ = CHR$(27)
END SUB

' Reads a picture from DATA. Every dot gets 2 by 2 pixels.
SUB ReadSprite (n)
  READ w, h
  DIM row$(h)
  FOR j = 0 TO h - 1: READ row$(j): NEXT
  wide(n) = w * 2: high(n) = h * 2
  FOR layer = 0 TO 1
    LINE (0, 0)-(99, 99), 15 * (1 - layer), BF
    FOR j = 0 TO h - 1: FOR i = 0 TO w - 1
      d$ = MID$(row$(j), i + 1, 1)
      IF d$ <> "." THEN LINE (i * 2, j * 2)-STEP(1, 1), VAL("&H" + d$) * layer, BF
    NEXT i, j
    IF layer = 0 THEN
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), mask(0, n)
    ELSE
      GET (0, 0)-(w * 2 - 1, h * 2 - 1), art(0, n)
    END IF
  NEXT
END SUB

SUB Report (enough)
  LINE (120, 112)-(520, 262), 0, BF
  LINE (120, 112)-(520, 262), 8, B
  LINE (123, 114)-(517, 260), 8, B
  IF enough THEN
    h$ = "WELL SHOT": IF round = ROUNDS THEN h$ = "CHAMPION!"
    PLAY "MB T200 L16 O3 C E G > C E G L4 > C"
    BigText h$, 122, 4, 12
  ELSE
    PLAY "MB T140 L8 O3 E D C < A"
    BigText "TOO LOW", 122, 4, 8
  END IF
  Center 14, "This round:" + STR$(points) + " points. You needed" + STR$(need(round)) + ".", 8
  Center 15, "All rounds together:" + STR$(total) + " points", 8
  IF enough AND round < ROUNDS THEN
    Center 18, "Enter: next is " + LCASE$(roundName$(round + 1)) + "    Esc: stop", 12
  ELSE
    IF enough THEN t$ = "The castle rings its bells for you." ELSE t$ = "The rabbits of the meadow aren't afraid."
    Center 16, t$, 8
    Center 18, "Enter: shoot again    Esc: stop", 12
  END IF
  PCOPY 1, 0
  WaitUntil TIMER + .6
  DO WHILE KeyOrTap$ <> "": LOOP
END SUB

SUB Shoot
  a! = angle! * 3.14159 / 180
  ax! = BOWX + COS(a!) * 28: ay! = BOWY - SIN(a!) * 28
  avx! = COS(a!) * power * .26: avy! = -SIN(a!) * power * .26
  arrowsLeft = arrowsLeft - 1
  state = FLYING: pathN = 0
  SOUND 900, .5: SOUND 500, .5
END SUB

SUB Tell (text$)
  score$ = LTRIM$(text$): scoreTime = 40
END SUB

' The first screen: the archer waits, and the target goes up and down. False for Esc.
FUNCTION Title
  DIM big(9000)
  CLS
  BigText "ARCHER", 4, 5, 8
  BigText "ARCHER", 0, 5, 12
  GET (200, 0)-(439, 74), big
  round = 1: stuckN = 0: pathN = 0: arrowsLeft = 1: state = AIMING: angle! = 25: wind = 3
  DO
    t# = TIMER
    tick& = tick& + 1
    MoveTarget
    angle! = 25 + SIN(tick& / 25) * 8
    DrawField
    PUT (200, 14), big, PSET
    LINE (150, 156)-(490, 282), 0, BF
    LINE (150, 156)-(490, 282), 8, B
    Center 13, "Up and Down aim.", 8
    Center 14, "Space draws the bow, longer is stronger.", 8
    Center 15, "Space again lets the arrow fly.", 8
    Center 16, "Mind the wind, and hit the yellow!", 8
    Center 19, "Enter starts, Esc stops", 12
    PCOPY 1, 0
    WaitUntil t# + FRAME
    k$ = KeyOrTap$
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27)
  Title = (k$ <> CHR$(27))
END FUNCTION

' Waits, and watches the keyboard's port at the same time: it gives a key's number when the key goes down, and 128 more
' when it comes up. 57 is Space.
SUB WaitUntil (t#)
  DO
    scan = INP(&H60)
    IF scan < 128 THEN held(scan) = -1 ELSE held(scan - 128) = 0
  LOOP WHILE TIMER < t#
END SUB
