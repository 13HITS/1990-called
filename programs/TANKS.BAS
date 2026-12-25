' Title: Tanks
' Kind: Arcade
' About: Two tanks on the hills at dusk. Find the angle, mind the wind.
' Keys: Left and Right turn the gun, Up and Down set the power, Space fires. 1 and 2 pick a shell.
' Touch: The gun turns to your finger, farther away is stronger, and Space fires. Tap a shell's name to pick it. Buttons: space
DEFINT A-Z

' Things to try: change these numbers.
CONST WINS = 3            ' Rounds that win the match
CONST GRAVITY = 220       ' Try 80 for the moon
CONST MAXWIND = 50        ' Try 0 or 150
CONST SMALLSHELL = 30     ' The size of a hole
CONST BIGSHELL = 52       ' ... and of a big one
CONST BIGONES = 2         ' Big shells for each round
CONST CLUMSY = 14         ' How far off the computer aims at first. 0 never misses, 20 is easy

CONST SKYTOP = 32, FLOOR = 463
CONST SKYBANDS = 5

TYPE TankType
  x AS INTEGER
  y AS INTEGER
  angle AS INTEGER        ' 0 is to the right, 90 is straight up
  power AS INTEGER
  health AS INTEGER
  big AS INTEGER          ' Big shells left
  rounds AS INTEGER
  c AS INTEGER
  shots AS INTEGER
END TYPE

DIM SHARED tank(1 TO 2) AS TankType, who$(2)
DIM SHARED ground(639), far(639), bandY(SKYBANDS + 1)
DIM SHARED behind(500, 1 TO 2)                    ' What is behind each tank
DIM SHARED trailX(400), trailY(400), trailC(400), dots
DIM SHARED wind, players, turn, bigNow, quit

RANDOMIZE TIMER
SCREEN 12
PEN ON
FOR i = 1 TO SKYBANDS + 1: READ bandY(i): NEXT
DATA 32, 120, 185, 235, 275, 480
FOR i = 1 TO 14
  READ r, g, b
  PALETTE i, r + 256& * g + 65536 * b
NEXT
' Red, green and blue of the colours 1 to 14, from 0 to 63: the sky, the mountains, and the rest
DATA 5,4,18, 14,6,28, 29,10,32, 46,18,28, 60,32,22, 13,7,24, 42,42,42, 22,22,22
DATA 24,40,63, 34,54,16, 15,36,12, 63,22,18, 26,15,9, 63,56,20
tank(1).c = 9: tank(2).c = 12

DO
  players = Menu
  IF players = 0 THEN EXIT DO
  DO: PlayMatch: LOOP UNTIL quit
LOOP
SCREEN 0: WIDTH 80, 25: CLS
PRINT "It gets dark, and the tanks go home. Bye."
END

' Writes text in big letters: prints it small first, reads the dots there and draws each as a block.
SUB BigText (text$, y, size, c)
  w = LEN(text$) * 8
  DIM dot(w, 15)
  COLOR 15: LOCATE 13, 31: PRINT text$;
  FOR j = 0 TO 15: FOR i = 0 TO w - 1: dot(i, j) = POINT(240 + i, 192 + j): NEXT i, j
  LINE (240, 192)-STEP(w, 15), 0, BF
  x = 320 - LEN(text$) * 4 * size
  FOR j = 0 TO 15: FOR i = 0 TO w - 1
    IF dot(i, j) > 0 THEN LINE (x + i * size, y + j * size)-STEP(size - 1, size - 1), c, BF
  NEXT i, j
END SUB

SUB Center (row, text$, c)
  COLOR c
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' The computer tries many shots in its head and takes the best. Its hand shakes less after every shot.
SUB ComputerAims
  best! = 9999: goalA = 120: goalP = 60
  FOR try = 1 TO 45
    a = 100 + RND * 55
    p = 35 + RND * 65
    miss! = Fly(2, a, p, 0)
    IF miss! < best! THEN best! = miss!: goalA = a: goalP = p
  NEXT
  shake! = CLUMSY / (1 + tank(2).shots * .4)
  goalA = goalA + (RND - .5) * shake!
  goalP = goalP + (RND - .5) * shake!
  IF goalP > 100 THEN goalP = 100
  bigNow = (tank(2).big > 0 AND tank(2).shots > 0 AND RND < .4)
  Delay .5
  ShowPanel
  DO WHILE tank(2).angle <> goalA OR tank(2).power <> goalP
    tank(2).angle = tank(2).angle + SGN(goalA - tank(2).angle)
    tank(2).power = tank(2).power + SGN(goalP - tank(2).power)
    DrawTank 2
    ShowPanel
    Delay .03
    IF INKEY$ = CHR$(27) THEN quit = -1: EXIT SUB
  LOOP
  Delay .4
END SUB

SUB Delay (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds!
END SUB

' A filled circle, line by line
SUB Disc (x, y, r, c)
  FOR i = -r TO r
    half = SQR(r * r - i * i)
    IF y + i >= SKYTOP AND y + i <= FLOOR THEN LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawGround (x1, x2)
  FOR x = x1 TO x2
    g = ground(x)
    LINE (x, g)-(x, FLOOR), 13
    low = g + 12 + (x * 7 MOD 5): IF low > FLOOR THEN low = FLOOR
    LINE (x, g)-(x, low), 11
    LINE (x, g)-(x, g + 3), 10
  NEXT
END SUB

' The sky and the mountains, from one row to another, in one column
SUB DrawSky (x, y1, y2)
  FOR i = 1 TO SKYBANDS
    a = bandY(i): b = bandY(i + 1) - 1
    IF a < y1 THEN a = y1
    IF b > y2 THEN b = y2
    IF b > far(x) THEN b = far(x)
    IF a <= b THEN LINE (x, a)-(x, b), i
  NEXT
  a = far(x): IF a < y1 THEN a = y1
  IF a <= y2 THEN LINE (x, a)-(x, y2), 6
END SUB

SUB DrawTank (p)
  x = tank(p).x: y = tank(p).y: c = tank(p).c
  PUT (x - 26, y - 32), behind(0, p), PSET
  a! = tank(p).angle * 3.14159 / 180
  FOR i = -1 TO 1
    LINE (x + i, y - 13)-(x + i + COS(a!) * 18, y - 13 - SIN(a!) * 18), 15
    LINE (x, y - 13 + i)-(x + COS(a!) * 18, y - 13 + i - SIN(a!) * 18), 15
  NEXT
  LINE (x - 5, y - 16)-(x + 5, y - 10), c, BF
  LINE (x - 12, y - 10)-(x + 12, y - 5), c, BF
  LINE (x - 14, y - 5)-(x + 14, y - 1), 8, BF
  FOR i = -12 TO 12 STEP 6: LINE (x + i - 1, y - 4)-STEP(2, 2), 7, BF: NEXT
END SUB

' Makes a hole. What was above it falls down.
SUB Explode (x, y, size)
  SOUND 70, 4
  FOR r = 4 TO size STEP 4
    Disc x, y, r, 14
    Disc x, y, r - 10, 15
    Delay .012
  NEXT
  FOR r = 6 TO size STEP 6
    Disc x, y, r, 12
    Delay .012
  NEXT
  FOR p = 1 TO 2: PUT (tank(p).x - 26, tank(p).y - 32), behind(0, p), PSET: NEXT
  FOR i = x - size - 1 TO x + size + 1
    IF i >= 0 AND i <= 639 THEN
      half = 0
      IF ABS(i - x) < size THEN half = SQR(size * size - (i - x) * (i - x))
      above = y - half: below = y + half
      g = ground(i)
      IF half > 0 AND g < below THEN
        IF g >= above THEN g = below ELSE g = g + below - above
        IF g > FLOOR - 6 THEN g = FLOOR - 6
      END IF
      first = y - size - 1: IF first < SKYTOP THEN first = SKYTOP
      IF ground(i) < first THEN first = ground(i)
      ground(i) = g
      IF first <= g THEN DrawSky i, first, g
      DrawGround i, i
    END IF
  NEXT
  FOR p = 1 TO 2
    ' How near was it?
    d! = SQR((tank(p).x - x) * 1! * (tank(p).x - x) + (tank(p).y - 7 - y) * 1! * (tank(p).y - 7 - y))
    IF d! < size + 12 THEN
      harm = 10 + 65 * (1 - d! / (size + 14))
      IF size > SMALLSHELL THEN harm = harm * 1.4
      tank(p).health = tank(p).health - harm
      IF tank(p).health < 0 THEN tank(p).health = 0
    END IF
  NEXT
  FOR p = 1 TO 2: GET (tank(p).x - 26, tank(p).y - 32)-STEP(52, 32), behind(0, p): DrawTank p: NEXT
  FOR p = 1 TO 2: SettleTank p: NEXT
END SUB

' One shot. When show is 0 it is only a thought: it gives how far from the other tank the shell comes down.
FUNCTION Fly! (p, angle, power, show)
  DIM under(20)
  a! = angle * 3.14159 / 180
  x! = tank(p).x + COS(a!) * 20: y! = tank(p).y - 13 - SIN(a!) * 20
  vx! = COS(a!) * power * 4.2: vy! = -SIN(a!) * power * 4.2
  foe = 3 - p: n = 0: dt! = .02: hit = 0
  IF show = 0 THEN dt! = .035
  DO
    n = n + 1
    vy! = vy! + GRAVITY * dt!: vx! = vx! + wind * dt!
    x! = x! + vx! * dt!: y! = y! + vy! * dt!
    IF x! < -150 OR x! > 789 THEN hit = 2: EXIT DO
    inside = (x! >= 2 AND x! <= 636)
    IF inside THEN
      IF y! >= ground(x!) THEN hit = 1
    ELSEIF y! > FLOOR THEN
      hit = 2: EXIT DO
    END IF
    IF ABS(x! - tank(foe).x) < 13 AND ABS(y! - tank(foe).y + 8) < 9 THEN hit = 1
    IF n > 12 AND ABS(x! - tank(p).x) < 13 AND ABS(y! - tank(p).y + 8) < 9 THEN hit = 1
    IF show THEN
      IF drawn THEN PUT (oldX, oldY), under, PSET: drawn = 0
      IF inside THEN
        oldX = x! - 1: oldY = y! - 1
        IF oldY < SKYTOP + 2 THEN oldY = SKYTOP + 2    ' Above the picture: it goes along the edge
        IF n MOD 3 = 0 AND y! > SKYTOP AND dots < 400 AND hit = 0 THEN
          dots = dots + 1
          trailX(dots) = x!: trailY(dots) = y!: trailC(dots) = POINT(x!, y!)
          PSET (x!, y!), 7
        END IF
        IF hit = 0 THEN
          GET (oldX, oldY)-STEP(2 + bigNow * -1, 2 + bigNow * -1), under
          LINE (oldX, oldY)-STEP(2 + bigNow * -1, 2 + bigNow * -1), 15, BF
          drawn = -1
        END IF
      END IF
      Delay .014
    END IF
  LOOP UNTIL hit
  Fly! = ABS(x! - tank(foe).x)
  IF hit = 1 AND show THEN
    size = SMALLSHELL: IF bigNow THEN size = BIGSHELL
    Explode INT(x!), INT(y!), size
  ELSEIF hit = 2 AND show THEN
    ShowNote "Out of the field!"
    SOUND 120, 2
    Delay .7
  END IF
END FUNCTION

' The first screen. Gives the number of players, or 0 to stop.
FUNCTION Menu
  STATIC choice
  IF choice = 0 THEN choice = 1
  tank(1).rounds = 0: tank(2).rounds = 0: tank(1).angle = 60: tank(2).angle = 120
  wind = 0: who$(1) = "Blue": who$(2) = "Red"
  NewRound
  LINE (0, 0)-(639, SKYTOP - 1), 0, BF
  LINE (0, FLOOR + 1)-(639, 479), 0, BF
  LINE (130, 60)-(510, 250), 0, BF
  LINE (133, 63)-(507, 247), 8, B
  BigText "TANKS", 74, 6, 14
  Center 12, "Shoot over the hills, and mind the wind.", 7
  Center 30, "Up and Down choose, Enter starts, Esc stops", 7
  DO
    FOR i = 1 TO 2
      IF i = choice THEN COLOR 15: t$ = CHR$(16) + " " ELSE COLOR 8: t$ = "  "
      IF i = 1 THEN t$ = t$ + "One player against the computer" ELSE t$ = t$ + "Two players take turns"
      LOCATE 13 + i, 24: PRINT t$;
    NEXT
    DO: k$ = INKEY$: LOOP UNTIL k$ <> "" OR PEN(0)
    IF k$ = "" THEN                               ' A tap: on one of the two lines it chooses, too.
      k$ = " "
      IF PEN(2) > 187 AND PEN(2) < 250 THEN choice = 1 - (PEN(2) > 223)
    END IF
    IF k$ = CHR$(0) + "H" THEN choice = 1
    IF k$ = CHR$(0) + "P" THEN choice = 2
    IF k$ = "1" OR k$ = "2" THEN choice = VAL(k$): k$ = " "
    IF k$ = CHR$(27) THEN Menu = 0: EXIT FUNCTION
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
  Menu = choice
END FUNCTION

' New hills out of a few waves, and a tank on both sides
SUB NewRound
  a! = RND * 6: b! = RND * 6: c! = RND * 6
  high1 = 30 + RND * 50: high2 = 12 + RND * 25
  middle = RND * 90
  FOR x = 0 TO 639
    ground(x) = 350 - high1 * SIN(x / 95 + a!) - high2 * SIN(x / 37 + b!) - middle * EXP(-((x - 320) / 90!) ^ 2)
    IF ground(x) > FLOOR - 20 THEN ground(x) = FLOOR - 20
    far(x) = 262 - 26 * SIN(x / 60 + c!) - 12 * SIN(x / 19 + a!) - 6 * SIN(x / 7)
  NEXT
  FOR p = 1 TO 2
    tank(p).x = 45 + RND * 90: IF p = 2 THEN tank(2).x = 505 + RND * 90
    level = ground(tank(p).x)                     ' A flat place for it, with a slope on both sides
    FOR x = 0 TO 40
      part! = (x - 17) / 23: IF part! < 0 THEN part! = 0
      ground(tank(p).x - x) = level + (ground(tank(p).x - x) - level) * part!
      ground(tank(p).x + x) = level + (ground(tank(p).x + x) - level) * part!
    NEXT
    tank(p).y = ground(tank(p).x)
    tank(p).health = 100: tank(p).big = BIGONES: tank(p).shots = 0
    tank(p).angle = 60: IF p = 2 THEN tank(p).angle = 120
    tank(p).power = 60
  NEXT
  dots = 0
  FOR x = 0 TO 639
    DrawSky x, SKYTOP, ground(x)
    DrawGround x, x
  NEXT
  FOR i = 1 TO 40                                 ' Stars
    x = RND * 639: y = SKYTOP + RND * 110
    IF y < ground(x) - 40 THEN PSET (x, y), 7
  NEXT
  FOR p = 1 TO 2
    GET (tank(p).x - 26, tank(p).y - 32)-STEP(52, 32), behind(0, p)
    DrawTank p
  NEXT
END SUB

' A player's turn, until the shot. Quick presses turn faster.
SUB PlayerAims
  dragging = PEN(0): dragging = 0                 ' Taps from before don't count.
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      dragging = (PEN(2) < FLOOR - 22)
      IF NOT dragging THEN                        ' The line at the bottom
        SELECT CASE PEN(7)
          CASE IS < 10: k$ = "1"
          CASE IS < 32: k$ = "2"
          CASE 52 TO 66: k$ = " "
        END SELECT
      END IF
    END IF
    IF dragging THEN PointGun PEN(4), PEN(5): dragging = PEN(3)
    IF k$ <> "" THEN
      IF k$ = last$ AND TIMER < t# + .25 THEN quick = quick + 1 ELSE quick = 0
      last$ = k$: t# = TIMER
      much = 1: IF quick > 2 THEN much = 2
      IF quick > 12 THEN much = 4
      IF LEN(k$) = 2 THEN
        SELECT CASE ASC(RIGHT$(k$, 1))
          CASE 75: tank(turn).angle = tank(turn).angle + much
          CASE 77: tank(turn).angle = tank(turn).angle - much
          CASE 72: tank(turn).power = tank(turn).power + much
          CASE 80: tank(turn).power = tank(turn).power - much
        END SELECT
        IF tank(turn).angle < 0 THEN tank(turn).angle = 0
        IF tank(turn).angle > 180 THEN tank(turn).angle = 180
        IF tank(turn).power < 10 THEN tank(turn).power = 10
        IF tank(turn).power > 100 THEN tank(turn).power = 100
        DrawTank turn
      END IF
      IF k$ = "1" THEN bigNow = 0
      IF k$ = "2" AND tank(turn).big > 0 THEN bigNow = -1
      IF k$ = CHR$(27) THEN quit = -1: EXIT SUB
      ShowPanel
    END IF
  LOOP UNTIL k$ = " " OR k$ = CHR$(13)
END SUB

' Rounds until one side has enough of them
SUB PlayMatch
  who$(1) = "You": who$(2) = "Computer"
  IF players = 2 THEN who$(1) = "Blue": who$(2) = "Red"
  tank(1).rounds = 0: tank(2).rounds = 0
  quit = 0: first = 1
  DO
    NewRound
    turn = first: first = 3 - first
    wind = (RND * 2 - 1) * MAXWIND * .5
    DO
      bigNow = 0
      ShowPanel
      IF players = 1 AND turn = 2 THEN ComputerAims ELSE PlayerAims
      IF quit THEN EXIT SUB
      ' The dots of the last shot go away now.
      FOR i = dots TO 1 STEP -1
        IF POINT(trailX(i), trailY(i)) = 7 THEN PSET (trailX(i), trailY(i)), trailC(i)
      NEXT
      dots = 0
      SOUND 300, 1: SOUND 160, 1
      IF bigNow THEN tank(turn).big = tank(turn).big - 1
      tank(turn).shots = tank(turn).shots + 1
      miss! = Fly(turn, tank(turn).angle, tank(turn).power, -1)
      turn = 3 - turn
      wind = wind + (RND * 2 - 1) * MAXWIND * .4
      IF ABS(wind) > MAXWIND THEN wind = SGN(wind) * MAXWIND
    LOOP UNTIL tank(1).health = 0 OR tank(2).health = 0
    winner = 0
    IF tank(1).health > 0 THEN winner = 1
    IF tank(2).health > 0 THEN winner = 2
    turn = 0: ShowPanel
    FOR p = 1 TO 2
      IF tank(p).health = 0 THEN Wreck p
    NEXT
    IF winner > 0 THEN tank(winner).rounds = tank(winner).rounds + 1
    ShowPanel
    ShowResult winner
    IF quit THEN EXIT SUB
    over = 0
    IF winner > 0 THEN over = (tank(winner).rounds = WINS)
  LOOP UNTIL over
END SUB

' Turns the gun to the finger. The power grows with the distance.
SUB PointGun (px, py)
  dx! = px - tank(turn).x: dy! = tank(turn).y - 13 - py
  IF dy! < 0 THEN dy! = 0
  angle = 90 - 90 * SGN(dx!)
  IF dy! > 0 THEN angle = 90 - ATN(dx! / dy!) * 180 / 3.14159
  power = SQR(dx! * dx! + dy! * dy!) / 3
  IF power < 10 THEN power = 10
  IF power > 100 THEN power = 100
  IF angle = tank(turn).angle AND power = tank(turn).power THEN EXIT SUB
  tank(turn).angle = angle: tank(turn).power = power
  DrawTank turn
  ShowPanel
END SUB

' A tank falls when the ground under it is gone.
SUB SettleTank (p)
  DO
    low = FLOOR
    FOR i = tank(p).x - 7 TO tank(p).x + 7
      IF ground(i) < low THEN low = ground(i)
    NEXT
    IF tank(p).y >= low THEN EXIT DO
    PUT (tank(p).x - 26, tank(p).y - 32), behind(0, p), PSET
    tank(p).y = tank(p).y + 2: IF tank(p).y > low THEN tank(p).y = low
    GET (tank(p).x - 26, tank(p).y - 32)-STEP(52, 32), behind(0, p)
    DrawTank p
    Delay .015
  LOOP
END SUB

SUB ShowNote (text$)
  LINE (0, FLOOR + 1)-(639, 479), 0, BF
  Center 30, text$, 14
END SUB

' The two lines at the top and the one at the bottom
SUB ShowPanel
  LINE (0, 0)-(639, SKYTOP - 1), 0, BF
  FOR p = 1 TO 2
    COLOR tank(p).c
    IF p = 1 THEN x = 80: LOCATE 1, 2 ELSE x = 459: LOCATE 1, 80 - LEN(who$(2))
    PRINT who$(p);
    LINE (x, 3)-STEP(101, 9), tank(p).c, B
    IF tank(p).health > 0 THEN LINE (x + 1, 4)-STEP(tank(p).health - 1, 7), tank(p).c, BF
    FOR i = 1 TO WINS
      cx = i * 16 - 3: IF p = 2 THEN cx = 642 - i * 16
      LINE (cx - 5, 19)-STEP(9, 7), 8, B
      IF i <= tank(p).rounds THEN LINE (cx - 4, 20)-STEP(7, 5), tank(p).c, BF
    NEXT
  NEXT
  ' The wind: an arrow that is longer when it blows harder
  Center 1, "Wind", 7
  s = SGN(wind)
  IF ABS(wind) < 3 THEN
    Center 2, "none", 8
  ELSE
    arrow = wind: IF ABS(arrow) > 60 THEN arrow = s * 60
    LINE (320 - arrow, 22)-(320 + arrow, 24), 15, BF
    FOR i = 0 TO 6: LINE (320 + arrow + s * i, 17 + i)-(320 + arrow + s * i, 29 - i), 15: NEXT
  END IF
  LINE (0, FLOOR + 1)-(639, 479), 0, BF
  IF turn = 0 THEN EXIT SUB
  t$ = "Angle" + STR$(tank(turn).angle) + "  Power" + STR$(tank(turn).power)
  COLOR 15
  IF turn = 1 THEN LOCATE 2, 11 ELSE LOCATE 2, 71 - LEN(t$)
  PRINT t$;
  IF players = 1 AND turn = 2 THEN
    Center 30, "The computer takes aim...", 7
  ELSE
    t$ = "1 shell": c = 14: IF bigNow THEN c = 8
    COLOR c: LOCATE 30, 2: PRINT t$;
    c = 8: IF bigNow THEN c = 14
    COLOR c: LOCATE 30, 11: PRINT "2 big one ("; LTRIM$(STR$(tank(turn).big)); " left)";
    COLOR 7: LOCATE 30, 34: PRINT CHR$(27); CHR$(26); " gun   "; CHR$(24); CHR$(25); " power   Space fires   Esc stops";
  END IF
END SUB

SUB ShowResult (winner)
  over = 0
  IF winner > 0 THEN over = (tank(winner).rounds = WINS)
  c = 7: IF winner > 0 THEN c = tank(winner).c
  t$ = "NOBODY LEFT"
  IF winner > 0 THEN t$ = UCASE$(who$(winner)) + " WIN" + LEFT$("S", -(players = 2 OR winner = 2))
  LINE (100, 100)-(540, 240), 0, BF
  LINE (103, 103)-(537, 237), c, B
  BigText t$, 112, 4, c
  IF over THEN
    Center 13, "The match is over," + STR$(tank(winner).rounds) + " to" + STR$(tank(3 - winner).rounds) + ".", 15
    Center 14, "Enter plays again, Esc goes to the menu", 7
  ELSE
    Center 13, "The first with" + STR$(WINS) + " rounds wins the match.", 15
    Center 14, "Enter goes on, Esc goes to the menu", 7
  END IF
  IF winner = 2 AND players = 1 THEN PLAY "MB T140 L8 O3 E D C < G" ELSE PLAY "MB T200 L16 O3 C E G L8 > C"
  Delay .5
  DO WHILE INKEY$ <> "" OR PEN(0): LOOP
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  IF k$ = CHR$(27) THEN quit = -1
END SUB

SUB Wreck (p)
  FOR i = 1 TO 5
    x = tank(p).x + RND * 24 - 12: y = tank(p).y - RND * 18
    FOR r = 3 TO 15 STEP 3
      Disc x, y, r, 12
      Disc x, y, r - 6, 14
      Delay .01
    NEXT
    SOUND 50 + i * 8, 2
  NEXT
  FOR x = tank(p).x - 30 TO tank(p).x + 30
    DrawSky x, tank(p).y - 38, ground(x)
    DrawGround x, x
  NEXT
  x = tank(p).x: y = tank(p).y
  LINE (x - 14, y - 5)-(x + 14, y - 1), 8, BF
  LINE (x - 9, y - 9)-(x + 5, y - 5), 8, BF
  LINE (x, y - 9)-(x + 12, y - 16), 8
END SUB
