' Title: Lantern Patrol
' Kind: Adventures
' About: Search a galaxy for raiders and stop them before the convoy sails.
' Keys: Arrows fly. Space fires the beam. Enter: torpedo, jump, shields or wait. Esc quits.
' Touch: Tap where to fly, also past the edge. Tap a raider to fire, the chart to jump, the gauges for more.
DEFINT A-Z
CONST DAYS = 30               ' Until the convoy sails. Try 50.
CONST FLEET = 11              ' Raiders, without their flagship
CONST HARBOURS = 4            ' Places where you can dock
CONST FULLENERGY = 3000, FULLSHIELD = 500, FULLHULL = 100, FULLTORPEDOES = 8
CONST WIDE = 12, HIGH = 8     ' Places in one quadrant
CONST CELLW = 34, CELLH = 26, VIEWX = 8, VIEWY = 20        ' Where the view is on the screen
CONST CHARTX = 424, CHARTY = 34, BOXW = 26, BOXH = 18      ' And the chart
CONST EMPTY = 0, STAR = 1, RAIDER = 2, HARBOUR = 3
CONST FLAGSHIP = 2

DIM SHARED raidersIn(8, 8), harbourIn(8, 8), starsIn(8, 8), known(8, 8)
DIM SHARED spot(WIDE, HIGH)                    ' What is where in this quadrant
DIM SHARED rx(12), ry(12), rlife(12), rkind(12), enemies        ' The raiders here
DIM SHARED qx, qy, sx, sy, flagX, flagY, raidersLeft, over, docked
DIM SHARED energy, shield, hull, torpedoes, today!
DIM SHARED old$(4), oldColor(4), dotX(70), dotY(70), dotColor(70), rowName$(8)
DIM SHARED tapX, tapY, tapWaits                ' Where the screen was touched (tapX is -1 after a key), and whether that is still to be done

RANDOMIZE TIMER
FOR i = 1 TO 8: READ rowName$(i): NEXT
DATA Amber, Birch, Cobalt, Dune, Ember, Flint, Garnet, Hazel
FOR i = 1 TO 70
  dotX(i) = VIEWX + 2 + RND * (WIDE * CELLW - 4): dotY(i) = VIEWY + 2 + RND * (HIGH * CELLH - 4)
  dotColor(i) = 8 + (RND < .3)
NEXT

SCREEN 9
PEN ON                                         ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  NewGame
  PlayGame
LOOP WHILE EndScreen
SCREEN 0: WIDTH 80: CLS
END

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' ---- The galaxy ----

SUB NewGame
  FOR x = 1 TO 8: FOR y = 1 TO 8
    raidersIn(x, y) = 0: harbourIn(x, y) = 0: known(x, y) = 0
    starsIn(x, y) = 2 + INT(RND * 6)
  NEXT y, x
  FOR i = 1 TO HARBOURS                         ' One harbour in each quarter of the galaxy
    x = 1 + INT(RND * 4) + (i MOD 2) * 4
    y = 1 + INT(RND * 4) + ((i - 1) \ 2 MOD 2) * 4
    harbourIn(x, y) = 1
    IF i = 1 THEN qx = x: qy = y
  NEXT
  FOR i = 1 TO FLEET
    DO: x = 1 + INT(RND * 8): y = 1 + INT(RND * 8)
    LOOP WHILE raidersIn(x, y) > 2 OR (x = qx AND y = qy)
    raidersIn(x, y) = raidersIn(x, y) + 1
  NEXT
  DO: flagX = 1 + INT(RND * 8): flagY = 1 + INT(RND * 8)
  LOOP WHILE ABS(flagX - qx) + ABS(flagY - qy) < 4 OR raidersIn(flagX, flagY) > 2
  raidersIn(flagX, flagY) = raidersIn(flagX, flagY) + 1
  raidersLeft = FLEET + 1
  energy = FULLENERGY: shield = FULLSHIELD: hull = FULLHULL: torpedoes = FULLTORPEDOES
  today! = 0: over = 0: docked = 0
  FOR i = 1 TO 4: old$(i) = "": NEXT
  CLS
  LINE (VIEWX - 2, VIEWY - 2)-(VIEWX + WIDE * CELLW + 1, VIEWY + HIGH * CELLH + 1), 8, B
  COLOR 3: LOCATE 2, 54: PRINT "Star chart";
  COLOR 8: LOCATE 25, 2: PRINT "Arrows: fly   Space: beam   Enter: torpedo, jump, shields, wait   Esc: quit";
  Tell "The harbor master waves. The Lantern is yours: one ship against a dozen.", 7
  ArriveAt 0, 0
END SUB

FUNCTION QuadrantName$ (x, y)
  QuadrantName$ = rowName$(y) + STR$(x)
END FUNCTION

' Fills the quadrant that you have come to. x and y are where you come in, or 0 for anywhere.
SUB ArriveAt (x, y)
  FOR i = 1 TO WIDE: FOR j = 1 TO HIGH: spot(i, j) = EMPTY: NEXT j, i
  sx = x: sy = y
  IF x = 0 THEN sx = 2 + INT(RND * 4): sy = 2 + INT(RND * 6)
  spot(sx, sy) = 9                              ' Keep your own place free
  FOR i = 1 TO starsIn(qx, qy): FreeSpot a, b: spot(a, b) = STAR: NEXT
  IF harbourIn(qx, qy) THEN FreeSpot a, b: spot(a, b) = HARBOUR
  enemies = raidersIn(qx, qy)
  FOR i = 1 TO enemies
    DO: FreeSpot a, b: LOOP WHILE ABS(a - sx) + ABS(b - sy) < 3
    spot(a, b) = RAIDER
    rx(i) = a: ry(i) = b: rkind(i) = 1: rlife(i) = 110 + RND * 70
    IF i = 1 AND qx = flagX AND qy = flagY THEN rkind(i) = FLAGSHIP: rlife(i) = 480
  NEXT
  spot(sx, sy) = EMPTY
  FOR i = qx - 1 TO qx + 1: FOR j = qy - 1 TO qy + 1      ' Your sensors reach the quadrants around this one
    IF i > 0 AND i < 9 AND j > 0 AND j < 9 THEN known(i, j) = -1
  NEXT j, i
  DrawView
  DrawChart
  here$ = QuadrantName$(qx, qy)
  IF enemies > 0 THEN
    SOUND 900, 2: SOUND 600, 2: SOUND 900, 2
    IF qx = flagX AND qy = flagY THEN
      Tell here$ + ". A purple hull as long as a street: the flagship, the Magpie!", 13
    ELSE
      IF enemies = 1 THEN who$ = " A raider is here." ELSE who$ = STR$(enemies) + " raiders are here."
      Tell here$ + "." + who$ + " Space fires your beam.", 12
    END IF
  ELSEIF harbourIn(qx, qy) THEN
    Tell here$ + ". There is a harbor here. Fly up to it to dock.", 10
  ELSE
    SELECT CASE INT(RND * 4)
      CASE 0: Tell here$ + ". Nothing but old light.", 7
      CASE 1: Tell here$ + ". A probe sings to itself, somewhere to port.", 7
      CASE 2: Tell here$ + ". Quiet. You drink your tea while it is hot.", 7
      CASE 3: Tell here$ + ". Dust, and a very small comet on its way home.", 7
    END SELECT
  END IF
END SUB

SUB FreeSpot (x, y)
  DO: x = 1 + INT(RND * WIDE): y = 1 + INT(RND * HIGH): LOOP UNTIL spot(x, y) = EMPTY
END SUB

' ---- Playing ----

SUB PlayGame
  DO
    DrawStatus
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = Tapped$
    SELECT CASE k$
      CASE "UP": Fly 0, -1
      CASE "DOWN": Fly 0, 1
      CASE "LEFT": Fly -1, 0
      CASE "RIGHT": Fly 1, 0
      CASE " ": Beam
      CASE "ENTER": Menu
      CASE "T": Torpedo
      CASE "J": Jump
      CASE "S": ChargeShield
      CASE "W": PassTime
      CASE "ESC"
        Tell "Resign from the patrol? Esc again: yes. Any other key: no.", 15
        IF WaitKey$ = "ESC" THEN over = 5 ELSE Tell "On patrol again.", 7
    END SELECT
    IF raidersLeft = 0 THEN over = 1
    IF over = 0 AND energy <= 0 AND NOT docked THEN energy = 0: over = 4
    IF over = 0 AND today! >= DAYS THEN over = 2
  LOOP UNTIL over
  IF over < 5 THEN
    DrawStatus
    COLOR 15: LOCATE 23, 3: PRINT "Press Enter.";
    DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
    DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  END IF
END SUB

' What a tap means: the chart is for a jump, a raider for the beam, the gauges, your ship or the words below for
' the menu, and any other place to fly there. The rim of the view leads to the next quadrant.
FUNCTION Tapped$
  Tapped$ = ""
  IF OnChart THEN
    Tapped$ = "J"
  ELSEIF tapY > 322 THEN
    IF tapX > 110 AND tapX < 225 THEN Tapped$ = " "
    IF tapX > 225 AND tapX < 550 THEN Tapped$ = "ENTER"
  ELSEIF tapX >= CHARTX AND tapY > 100 AND tapY < 250 THEN
    Tapped$ = "ENTER"
  ELSEIF tapX < CHARTX AND tapY < 250 THEN
    x = Within((tapX - VIEWX) \ CELLW + 1, 1, WIDE): y = Within((tapY - VIEWY) \ CELLH + 1, 1, HIGH)
    IF spot(x, y) = RAIDER THEN Tapped$ = " ": EXIT FUNCTION
    here = x = sx AND y = sy
    IF spot(x, y) = EMPTY THEN
      IF tapX < VIEWX + 12 THEN x = 0
      IF tapX > VIEWX + WIDE * CELLW - 12 THEN x = WIDE + 1
      IF tapY < VIEWY + 10 THEN y = 0
      IF tapY > VIEWY + HIGH * CELLH - 10 THEN y = HIGH + 1
    END IF
    IF here AND x = sx AND y = sy THEN Tapped$ = "ENTER" ELSE FlyTo x, y
  END IF
END FUNCTION

FUNCTION OnChart
  OnChart = tapX >= CHARTX AND tapY > CHARTY - 10 AND tapY < CHARTY + 8 * BOXH + 4
END FUNCTION

FUNCTION Within (n, low, high1)
  Within = n
  IF n < low THEN Within = low
  IF n > high1 THEN Within = high1
END FUNCTION

' Flies to a place, around the stars. With raiders here it is one step at a time.
SUB FlyTo (x, y)
  IF x > 0 AND x <= WIDE AND y > 0 AND y <= HIGH THEN port = spot(x, y) = HARBOUR
  fromX = qx: fromY = qy
  DO UNTIL (sx = x AND sy = y) OR (port AND docked)
    ax = 0: ay = 0: bx = 0: by = 0                      ' The longer way first, then the other one
    IF ABS(x - sx) >= ABS(y - sy) THEN
      ax = SGN(x - sx): by = SGN(y - sy): IF by = 0 THEN by = 1
    ELSE
      ay = SGN(y - sy): bx = SGN(x - sx): IF bx = 0 THEN bx = 1
    END IF
    nx = sx + ax: ny = sy + ay
    IF nx > 0 AND nx <= WIDE AND ny > 0 AND ny <= HIGH AND (nx <> x OR ny <> y) THEN
      IF Blocked(nx, ny, oldX, oldY) THEN
        ax = bx: ay = by
        IF Blocked(sx + ax, sy + ay, oldX, oldY) THEN ax = -bx: ay = -by
        IF Blocked(sx + ax, sy + ay, oldX, oldY) THEN EXIT SUB
      END IF
    END IF
    oldX = sx: oldY = sy
    Fly ax, ay
    IF sx = oldX AND sy = oldY THEN EXIT SUB
    IF qx <> fromX OR qy <> fromY OR enemies > 0 OR over OR energy <= 0 OR today! >= DAYS THEN EXIT SUB
    DrawStatus
    Pause .05
    tapWaits = PEN(0): IF tapWaits THEN EXIT SUB
  LOOP
END SUB

' Is there something in the way? Where the ship has just come from doesn't lead on, either.
FUNCTION Blocked (x, y, oldX, oldY)
  Blocked = -1
  IF x < 1 OR x > WIDE OR y < 1 OR y > HIGH THEN EXIT FUNCTION
  Blocked = spot(x, y) <> EMPTY OR (x = oldX AND y = oldY)
END FUNCTION

SUB Menu
  pick = 1
  DO
    FOR i = 1 TO 4
      IF i = pick THEN COLOR 14 ELSE COLOR 7
      LOCATE 23, 3 + (i - 1) * 13: PRINT MID$("Torpedo   Jump      Shields   Wait      ", i * 10 - 9, 10);
      LINE (10 + (i - 1) * 104, 308)-(100 + (i - 1) * 104, 321), (i = pick) * -14, B
    NEXT
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      k$ = "ESC"
      IF tapY > 285 AND tapY < 345 AND tapX < 440 THEN pick = Within((tapX - 3) \ 104 + 1, 1, 4): k$ = "ENTER"
    END IF
    IF k$ = "LEFT" THEN pick = (pick + 2) MOD 4 + 1
    IF k$ = "RIGHT" THEN pick = pick MOD 4 + 1
  LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " "
  LINE (0, 308)-(430, 322), 0, BF
  IF k$ = "ESC" THEN EXIT SUB
  SELECT CASE pick
    CASE 1: Torpedo
    CASE 2: Jump
    CASE 3: ChargeShield
    CASE 4: PassTime
  END SELECT
END SUB

SUB Fly (dx, dy)
  nx = sx + dx: ny = sy + dy
  IF nx < 1 OR nx > WIDE OR ny < 1 OR ny > HIGH THEN     ' Over the edge, into the next quadrant
    IF qx + dx < 1 OR qx + dx > 8 OR qy + dy < 1 OR qy + dy > 8 THEN
      Tell "Beyond here there are no stars, and no charts.", 8
      EXIT SUB
    END IF
    qx = qx + dx: qy = qy + dy
    today! = today! + .4: energy = energy - 30
    docked = 0
    IF nx < 1 THEN nx = WIDE
    IF nx > WIDE THEN nx = 1
    IF ny < 1 THEN ny = HIGH
    IF ny > HIGH THEN ny = 1
    ArriveAt nx, ny
    EXIT SUB
  END IF
  SELECT CASE spot(nx, ny)
    CASE STAR: Tell "You don't fly into stars. It is the first thing they teach you.", 8: EXIT SUB
    CASE RAIDER: Tell "You could wave at them from here. Try the beam.", 8: EXIT SUB
    CASE HARBOUR: Dock: EXIT SUB
  END SELECT
  x = sx: y = sy
  sx = nx: sy = ny
  DrawPlace x, y                                ' Wipes out the ship where it was
  energy = energy - 4: today! = today! + .04
  docked = 0
  DrawShip sx, sy
  SOUND 120, .3
  FOR i = -1 TO 1: FOR j = -1 TO 1
    IF sx + i > 0 AND sx + i <= WIDE AND sy + j > 0 AND sy + j <= HIGH THEN
      IF spot(sx + i, sy + j) = HARBOUR AND NOT docked THEN Dock
    END IF
  NEXT j, i
  EnemyTurn
END SUB

SUB Dock
  IF enemies > 0 THEN Tell "The harbor won't open its doors while there are raiders about.", 12: EXIT SUB
  IF docked THEN Tell "You are docked, and everything is full.", 8: EXIT SUB
  docked = -1
  IF energy < FULLENERGY - 200 OR torpedoes < FULLTORPEDOES OR hull < FULLHULL THEN
    today! = today! + .5
    Tell "You dock. New torpedoes, a full tank, fresh bread. It takes half a day.", 10
    PLAY "MB T200 L16 O3 C E G O4 C"
  END IF
  energy = FULLENERGY: shield = FULLSHIELD: hull = FULLHULL: torpedoes = FULLTORPEDOES
END SUB

' The beam hits every raider here. The more there are and the further away, the less each one gets.
SUB Beam
  IF enemies = 0 THEN Tell "Nothing to shoot at.", 8: EXIT SUB
  IF energy < 120 THEN Tell "Not enough energy for the beam.", 12: EXIT SUB
  energy = energy - 120
  many = enemies
  FOR i = enemies TO 1 STEP -1
    x1 = PlaceX(sx): y1 = PlaceY(sy): x2 = PlaceX(rx(i)): y2 = PlaceY(ry(i))
    FOR f = 1 TO 5
      LINE (x1, y1 + f - 3)-(x2, y2 + f - 3), 10 + (f = 3) * -5
      SOUND 1400 - f * 150, .5
    NEXT
    Pause .12
    HurtRaider i, 260 / many * (1.35 - Far!(rx(i), ry(i)) / 13) * (.8 + RND * .4)
  NEXT
  DrawView
  EnemyTurn
  early = PEN(0)                                ' Forget a tap on what was there before
END SUB

FUNCTION Far! (x, y)
  Far! = SQR((x - sx) * (x - sx) + (y - sy) * (y - sy))
END FUNCTION

SUB HurtRaider (i, damage)
  IF rkind(i) = FLAGSHIP THEN ship$ = "The Magpie" ELSE ship$ = "The raider"
  rlife(i) = rlife(i) - damage
  IF rlife(i) > 0 THEN
    IF rlife(i) < 60 THEN state$ = " It is burning." ELSE state$ = ""
    Tell ship$ + " takes" + STR$(damage) + "." + state$, 14
    EXIT SUB
  END IF
  Explode rx(i), ry(i)
  spot(rx(i), ry(i)) = EMPTY
  IF rkind(i) = FLAGSHIP THEN
    flagX = 0
    Tell "The Magpie breaks in two, and all of its lights go out. The fleet has no head.", 10
  ELSE
    Tell "The raider bursts like a paper bag. Its crew row home in a lifeboat.", 10
  END IF
  rx(i) = rx(enemies): ry(i) = ry(enemies): rlife(i) = rlife(enemies): rkind(i) = rkind(enemies)
  enemies = enemies - 1
  raidersIn(qx, qy) = enemies
  raidersLeft = raidersLeft - 1
  DrawChart
END SUB

SUB Explode (x, y)
  VIEW SCREEN (VIEWX, VIEWY)-(VIEWX + WIDE * CELLW - 1, VIEWY + HIGH * CELLH - 1)      ' Nothing outside the view
  FOR r = 2 TO 20 STEP 2
    CIRCLE (PlaceX(x), PlaceY(y)), r, 14 - (r MOD 4) \ 2 * 2
    SOUND 220 - r * 9, .6
    Pause .02
  NEXT
  FOR i = 1 TO 30: PSET (PlaceX(x) - 16 + RND * 32, PlaceY(y) - 12 + RND * 24), 15: NEXT
  Pause .1
  VIEW
END SUB

' A torpedo flies in a straight line to where you point, and stops at the first thing in its way.
SUB Torpedo
  IF torpedoes = 0 THEN Tell "The racks are empty. A harbor has more.", 12: EXIT SUB
  ax = sx: ay = sy
  IF enemies > 0 THEN ax = rx(1): ay = ry(1)
  IF tapX < 0 THEN Tell "Aim with the arrows. Enter or Space fires, Esc lowers the hatch.", 15 ELSE Tell "Tap where it should fly. Esc lowers the hatch.", 15
  DO
    x = VIEWX + (ax - 1) * CELLW: y = VIEWY + (ay - 1) * CELLH
    LINE (x + 1, y + 1)-(x + CELLW - 2, y + CELLH - 2), 15, B, &HF0F0
    k$ = WaitKey$
    DrawPlace ax, ay
    IF k$ = "TAP" AND tapX < CHARTX AND tapY < 250 THEN
      ax = Within((tapX - VIEWX) \ CELLW + 1, 1, WIDE): ay = Within((tapY - VIEWY) \ CELLH + 1, 1, HIGH)
      best = 40
      FOR i = 1 TO enemies                      ' A raider close to the finger is what you mean
        near = ABS(PlaceX(rx(i)) - tapX) + ABS(PlaceY(ry(i)) - tapY)
        IF near < best THEN best = near: ax = rx(i): ay = ry(i)
      NEXT
      k$ = "ENTER"
    END IF
    IF k$ = "LEFT" AND ax > 1 THEN ax = ax - 1
    IF k$ = "RIGHT" AND ax < WIDE THEN ax = ax + 1
    IF k$ = "UP" AND ay > 1 THEN ay = ay - 1
    IF k$ = "DOWN" AND ay < HIGH THEN ay = ay + 1
    IF k$ = "ESC" THEN EXIT SUB
  LOOP UNTIL (k$ = "ENTER" OR k$ = " ") AND (ax <> sx OR ay <> sy)
  torpedoes = torpedoes - 1
  long1! = Far!(ax, ay)
  FOR d = 1 TO long1! * 8
    x = PlaceX(sx) + (PlaceX(ax) - PlaceX(sx)) / long1! * d / 8
    y = PlaceY(sy) + (PlaceY(ay) - PlaceY(sy)) / long1! * d / 8
    LINE (x - 2, y - 1)-(x + 2, y + 1), 15, BF
    IF d MOD 4 = 0 THEN SOUND 500 - d * 3, .3
    Pause .015
    LINE (x - 2, y - 1)-(x + 2, y + 1), 0, BF
    cx = INT((x - VIEWX) / CELLW) + 1: cy = INT((y - VIEWY) / CELLH) + 1
    IF cx <> sx OR cy <> sy THEN
      SELECT CASE spot(cx, cy)
        CASE STAR
          Tell "The torpedo falls into a star, which doesn't notice.", 7: hit = -1
        CASE HARBOUR
          Tell "The harbor catches it in a net and sends you an angry letter.", 12: hit = -1
        CASE RAIDER
          FOR i = 1 TO enemies
            IF rx(i) = cx AND ry(i) = cy THEN who = i
          NEXT
          HurtRaider who, 240 + INT(RND * 40): hit = -1
      END SELECT
    END IF
    IF hit THEN EXIT FOR
  NEXT
  IF NOT hit THEN Tell "The torpedo flies on into the dark, and is never seen again.", 7
  DrawView
  EnemyTurn
  early = PEN(0)
END SUB

' Each raider here shoots, or moves.
SUB EnemyTurn
  IF enemies = 0 OR over THEN EXIT SUB
  total = 0
  FOR i = 1 TO enemies
    IF RND < .25 THEN
      nx = rx(i) + INT(RND * 3) - 1: ny = ry(i) + INT(RND * 3) - 1
      IF nx > 0 AND nx <= WIDE AND ny > 0 AND ny <= HIGH THEN
        IF spot(nx, ny) = EMPTY AND (nx <> sx OR ny <> sy) THEN
          spot(rx(i), ry(i)) = EMPTY: DrawPlace rx(i), ry(i)
          rx(i) = nx: ry(i) = ny
          spot(nx, ny) = RAIDER: DrawPlace nx, ny
        END IF
      END IF
    ELSEIF RND < .75 THEN
      LINE (PlaceX(rx(i)), PlaceY(ry(i)))-(PlaceX(sx), PlaceY(sy)), 12
      SOUND 300, 1: SOUND 200, 1
      Pause .06
      total = total + (18 + RND * 40) * rkind(i) * (1.25 - Far!(rx(i), ry(i)) / 16)
    END IF
  NEXT
  IF total = 0 THEN EXIT SUB
  DrawView
  shield = shield - total
  IF shield >= 0 THEN
    Tell "You are hit for" + STR$(total) + ". The shield holds.", 13
  ELSE
    hull = hull + shield \ 3: shield = 0
    IF hull <= 0 THEN
      hull = 0: over = 3
      Explode sx, sy
      Tell "The hull opens like a flower. You reach the lifeboat, but the ship is gone.", 12
    ELSE
      Tell "You are hit, and the shield is down! The hull creaks:" + STR$(hull) + "% left.", 12
    END IF
  END IF
END SUB

SUB ChargeShield
  need = FULLSHIELD - shield
  IF need = 0 THEN Tell "The shield is full already.", 8: EXIT SUB
  IF need > energy - 100 THEN need = energy - 100
  IF need <= 0 THEN Tell "There is no energy left for it.", 12: EXIT SUB
  shield = shield + need: energy = energy - need
  FOR f = 200 TO 500 STEP 60: SOUND f, .5: NEXT
  Tell "You turn" + STR$(need) + " units of energy into shield.", 11
  EnemyTurn
END SUB

SUB PassTime
  today! = today! + .25
  energy = energy + 60: IF energy > FULLENERGY THEN energy = FULLENERGY
  Tell "You wait a quarter of a day and catch some starlight: 60 units.", 7
  EnemyTurn
END SUB

' Choose a quadrant on the chart and jump there.
SUB Jump
  jx = qx: jy = qy
  IF OnChart THEN jx = Within((tapX - CHARTX) \ BOXW + 1, 1, 8): jy = Within((tapY - CHARTY) \ BOXH + 1, 1, 8)
  DO
    DrawChart
    x = CHARTX + (jx - 1) * BOXW: y = CHARTY + (jy - 1) * BOXH
    LINE (x, y)-(x + BOXW, y + BOXH), 14, B
    LINE (x + 1, y + 1)-(x + BOXW - 1, y + BOXH - 1), 14, B
    far1! = SQR((jx - qx) * (jx - qx) + (jy - qy) * (jy - qy))
    cost = far1! * 90 + 40: trip! = far1! * .5 + .3
    COLOR 15: LOCATE 23, 3
    t$ = "Jump to " + QuadrantName$(jx, jy) + ":" + STR$(cost) + " units," + STR$(INT(trip! * 10 + .5) / 10) + " days. "
    IF tapX < 0 THEN t$ = t$ + "Enter goes, Esc stays." ELSE t$ = t$ + "Tap it again to go."
    PRINT LEFT$(t$ + SPACE$(76), 76);
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      x = jx: y = jy
      IF OnChart THEN jx = Within((tapX - CHARTX) \ BOXW + 1, 1, 8): jy = Within((tapY - CHARTY) \ BOXH + 1, 1, 8)
      IF NOT OnChart AND (tapY < 295 OR tapY > 335) THEN k$ = "ESC" ELSE IF x = jx AND y = jy THEN k$ = "ENTER"
    END IF
    IF k$ = "LEFT" AND jx > 1 THEN jx = jx - 1
    IF k$ = "RIGHT" AND jx < 8 THEN jx = jx + 1
    IF k$ = "UP" AND jy > 1 THEN jy = jy - 1
    IF k$ = "DOWN" AND jy < 8 THEN jy = jy + 1
  LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " "
  LOCATE 23, 3: PRINT SPACE$(76);
  IF k$ = "ESC" OR (jx = qx AND jy = qy) THEN DrawChart: EXIT SUB
  IF cost >= energy THEN Tell "Not enough energy for a jump that long.", 12: DrawChart: EXIT SUB
  energy = energy - cost: today! = today! + trip!
  qx = jx: qy = jy: docked = 0
  x = VIEWX + WIDE * CELLW \ 2: y = VIEWY + HIGH * CELLH \ 2
  VIEW (VIEWX, VIEWY)-(VIEWX + WIDE * CELLW - 1, VIEWY + HIGH * CELLH - 1), 0
  FOR i = 1 TO 90                               ' Stars turn into lines
    a! = RND * 6.28: r = 10 + RND * 60
    LINE (204 + COS(a!) * r, 104 + SIN(a!) * r * .7)-(204 + COS(a!) * r * 4, 104 + SIN(a!) * r * 2.8), 7 + INT(RND * 3) * 4
    SOUND 100 + i * 12, .2
    Pause .008
  NEXT
  VIEW
  IF today! < DAYS THEN ArriveAt 0, 0 ELSE DrawView: DrawChart
END SUB

' ---- Pictures ----

FUNCTION PlaceX (x)
  PlaceX = VIEWX + (x - 1) * CELLW + CELLW \ 2
END FUNCTION

FUNCTION PlaceY (y)
  PlaceY = VIEWY + (y - 1) * CELLH + CELLH \ 2
END FUNCTION

SUB DrawView
  LINE (VIEWX, VIEWY)-(VIEWX + WIDE * CELLW - 1, VIEWY + HIGH * CELLH - 1), 0, BF
  FOR i = 1 TO 70: PSET (dotX(i), dotY(i)), dotColor(i): NEXT
  FOR x = 1 TO WIDE: FOR y = 1 TO HIGH
    IF spot(x, y) <> EMPTY THEN DrawPlace x, y
  NEXT y, x
  DrawShip sx, sy
END SUB

SUB DrawPlace (x, y)
  x1 = VIEWX + (x - 1) * CELLW: y1 = VIEWY + (y - 1) * CELLH
  LINE (x1, y1)-(x1 + CELLW - 1, y1 + CELLH - 1), 0, BF
  cx = PlaceX(x): cy = PlaceY(y)
  SELECT CASE spot(x, y)
    CASE EMPTY
      FOR i = 1 TO 70
        IF dotX(i) >= x1 AND dotX(i) < x1 + CELLW AND dotY(i) >= y1 AND dotY(i) < y1 + CELLH THEN PSET (dotX(i), dotY(i)), dotColor(i)
      NEXT
    CASE STAR
      size = 4 + (x * 7 + y * 3) MOD 4
      c = 14
      IF (x + y) MOD 3 = 1 THEN c = 15
      IF (x + y) MOD 3 = 2 THEN c = 6
      CIRCLE (cx, cy), size, c: PAINT (cx, cy), c, c
      LINE (cx - size - 4, cy)-(cx + size + 4, cy), c: LINE (cx, cy - size - 1)-(cx, cy + size + 1), c
    CASE HARBOUR
      CIRCLE (cx, cy), 13, 10: CIRCLE (cx, cy), 11, 2
      LINE (cx - 12, cy)-(cx + 12, cy), 7: LINE (cx, cy - 9)-(cx, cy + 9), 7
      LINE (cx - 4, cy - 3)-(cx + 4, cy + 3), 15, BF
      PSET (cx - 2, cy), 12: PSET (cx + 2, cy), 12
    CASE RAIDER
      FOR i = 1 TO enemies
        IF rx(i) = x AND ry(i) = y THEN DrawRaider cx, cy, rkind(i)
      NEXT
  END SELECT
  IF x = sx AND y = sy THEN DrawShip x, y
END SUB

SUB DrawShip (x, y)
  cx = PlaceX(x): cy = PlaceY(y)
  LINE (cx - 9, cy - 3)-(cx + 6, cy + 3), 15, BF
  LINE (cx + 7, cy - 2)-(cx + 10, cy + 2), 11, BF
  LINE (cx - 6, cy - 8)-(cx + 1, cy - 6), 7, BF: LINE (cx - 6, cy + 6)-(cx + 1, cy + 8), 7, BF
  LINE (cx - 3, cy - 6)-(cx - 1, cy + 6), 7, BF
  LINE (cx - 12, cy - 1)-(cx - 10, cy + 1), 14, BF
END SUB

SUB DrawRaider (cx, cy, kind)
  IF kind = FLAGSHIP THEN c = 13: size = 14 ELSE c = 12: size = 10
  LINE (cx - size, cy)-(cx + size \ 2, cy - size \ 2 - 2), c
  LINE -(cx + size \ 3, cy), c: LINE -(cx + size \ 2, cy + size \ 2 + 2), c
  LINE -(cx - size, cy), c
  PAINT (cx, cy), c - 8, c
  LINE (cx - 4, cy - 1)-(cx, cy + 1), 14, BF
  IF kind = FLAGSHIP THEN LINE (cx + 4, cy - 10)-(cx + 11, cy - 8), 15, BF: LINE (cx + 4, cy + 8)-(cx + 11, cy + 10), 15, BF
END SUB

SUB DrawFreighter (x, y)
  LINE (x, y)-(x + 44, y + 12), 6, BF: LINE (x + 45, y + 2)-(x + 54, y + 10), 7, BF
  LINE (x + 6, y - 5)-(x + 36, y - 1), 14, BF: LINE (x - 6, y + 4)-(x - 1, y + 8), 12, BF
END SUB

SUB DrawChart
  FOR x = 1 TO 8: FOR y = 1 TO 8
    x1 = CHARTX + (x - 1) * BOXW: y1 = CHARTY + (y - 1) * BOXH
    LINE (x1, y1)-(x1 + BOXW, y1 + BOXH), 0, BF
    LINE (x1, y1)-(x1 + BOXW, y1 + BOXH), 8, B
    IF known(x, y) THEN
      IF raidersIn(x, y) THEN
        FOR i = 0 TO raidersIn(x, y) - 1                    ' A red triangle for each raider
          c = 12: IF i = 0 AND x = flagX AND y = flagY THEN c = 13
          LINE (x1 + 4 + i * 6, y1 + 8)-(x1 + 8 + i * 6, y1 + 12), c, BF
        NEXT
      ELSEIF harbourIn(x, y) = 0 THEN
        PSET (x1 + BOXW \ 2, y1 + BOXH \ 2), 7
      END IF
      IF harbourIn(x, y) THEN CIRCLE (x1 + 20, y1 + 6), 4, 10: PAINT (x1 + 20, y1 + 6), 10, 10
    ELSE
      LINE (x1 + 2, y1 + 2)-(x1 + BOXW - 2, y1 + BOXH - 2), 1, BF
    END IF
  NEXT y, x
  x1 = CHARTX + (qx - 1) * BOXW: y1 = CHARTY + (qy - 1) * BOXH
  LINE (x1, y1)-(x1 + BOXW, y1 + BOXH), 15, B
END SUB

SUB DrawStatus
  COLOR 15
  LOCATE 1, 2: PRINT LEFT$(QuadrantName$(qx, qy) + SPACE$(14), 14);
  LOCATE 1, 19: COLOR 14: PRINT USING "Day ##.# of ##"; today!; DAYS;
  IF raidersLeft < 5 THEN COLOR 10 ELSE COLOR 12
  LOCATE 1, 40: PRINT "Raiders" + STR$(raidersLeft) + " ";
  Gauge 14, "Energy", energy, FULLENERGY, 14
  Gauge 15, "Shield", shield, FULLSHIELD, 11
  Gauge 16, "Hull", hull, FULLHULL, 10
  COLOR 7: LOCATE 17, 54: PRINT "Torpedoes";
  LINE (512, 226)-(632, 238), 0, BF
  FOR i = 1 TO torpedoes: LINE (506 + i * 14, 229)-(514 + i * 14, 233), 15, BF: LINE (503 + i * 14, 230)-(505 + i * 14, 232), 12, BF: NEXT
END SUB

SUB Gauge (row, label$, value, full, c)
  COLOR 7: LOCATE row, 54: PRINT label$;
  LOCATE row, 61: PRINT RIGHT$("   " + STR$(value), 5);
  y = row * 14 - 11
  LINE (536, y)-(632, y + 7), 8, B
  size = value * 94& \ full
  IF value * 4& < full THEN c2 = 12 ELSE c2 = c
  LINE (537, y + 1)-(631, y + 6), 0, BF
  IF size > 0 THEN LINE (537, y + 1)-(537 + size, y + 6), c2, BF
END SUB

' Shows the last four things that happened.
SUB Tell (text$, c)
  FOR i = 1 TO 3: old$(i) = old$(i + 1): oldColor(i) = oldColor(i + 1): NEXT
  old$(4) = text$: oldColor(4) = c
  FOR i = 1 TO 4
    LOCATE 18 + i, 2: COLOR oldColor(i)
    IF i < 4 AND oldColor(i) <> 8 THEN COLOR 7
    PRINT LEFT$(old$(i) + SPACE$(78), 78);
  NEXT
END SUB

SUB Pause (seconds!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + seconds! AND TIMER >= t#
END SUB

SUB TitleScreen
  CLS
  FOR i = 1 TO 260: PSET (RND * 639, RND * 210), 7 + (RND < .3) * -8 - (RND < .3): NEXT
  CIRCLE (520, 60), 60, 9: PAINT (520, 60), 1, 9
  FOR dy = -40 TO 40 STEP 4                               ' The planet's stripes
    half = 59 * SQR(1 - (dy / 44) * (dy / 44))
    LINE (520 - half, 60 + dy)-(520 + half * (.3 + RND * .6), 60 + dy), 9
  NEXT
  LINE (150, 120)-(330, 146), 15, BF                      ' The Lantern
  LINE (330, 124)-(362, 142), 11, BF: LINE (330, 120)-(362, 124), 7, BF: LINE (330, 142)-(362, 146), 7, BF
  LINE (190, 90)-(270, 100), 7, BF: LINE (190, 166)-(270, 176), 7, BF
  LINE (222, 100)-(238, 166), 7, BF
  LINE (150, 120)-(330, 146), 7, B: LINE (222, 120)-(238, 146), 8, BF
  FOR i = 0 TO 4: LINE (252 + i * 14, 128)-(260 + i * 14, 134), 14, BF: NEXT
  FOR i = 0 TO 8: LINE (148, 124 + i * 2)-(110 - RND * 30, 124 + i * 2), 14 - (i AND 1) * 2: NEXT
  FOR i = 0 TO 5: LINE (188, 92 + i)-(170 - RND * 20, 92 + i), 12: LINE (188, 169 + i)-(170 - RND * 20, 169 + i), 12: NEXT
  COLOR 14: Center 16, "L A N T E R N   P A T R O L"
  COLOR 7
  Center 18, "The Rust Fleet has come through the Gap: eleven raiders and their flagship."
  Center 19, "In" + STR$(DAYS) + " days the grain convoy sails, without a single gun."
  Center 20, "Until then there is one ship on patrol, and you are its captain."
  COLOR 11: Center 23, "Press Enter to cast off"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  IF WaitKey$ = "ESC" THEN SCREEN 0: WIDTH 80: CLS : END
END SUB

' Gives -1 to play again.
FUNCTION EndScreen
  CLS
  FOR i = 1 TO 200: PSET (RND * 639, RND * 180), 7 + (RND < .3) * -8: NEXT
  SELECT CASE over
    CASE 1
      FOR i = 0 TO 7: DrawFreighter 60 + i * 70, 90 + (i MOD 3) * 24: NEXT
      COLOR 10: Center 15, "THE WAY IS CLEAR"
      left1 = DAYS - today!
      COLOR 7: Center 17, "The convoy goes by, eighty ships full of grain, and each one blinks its lights."
      IF left1 >= 8 THEN rank$ = "They make you an admiral. You ask if you can keep the ship." ELSE rank$ = "You are home in time for the harvest dance, just."
      Center 18, rank$
      PLAY "MB T140 L8 O3 G O4 C C D E4 C4 E G2"
    CASE 2
      FOR i = 0 TO 3: DrawFreighter 60 + i * 70, 90 + (i MOD 3) * 24: NEXT
      FOR i = 0 TO 5: DrawRaider 440 + i * 30, 70 + (i * 37) MOD 90, 1: NEXT
      COLOR 12: Center 15, "THE CONVOY HAS SAILED"
      COLOR 7: Center 17, "It sailed on time, as it always does, and there were raiders on its way."
      Center 18, "It will be a hungry winter on some of the smaller moons."
    CASE 3
      LINE (296, 110)-(344, 120), 6, BF: LINE (290, 106)-(350, 110), 7, BF       ' A lifeboat with a lamp
      LINE (320, 80)-(320, 106), 7: CIRCLE (320, 76), 6, 14: PAINT (320, 76), 14, 14
      COLOR 12: Center 15, "THE LANTERN IS LOST"
      COLOR 7: Center 17, "A fishing boat picks up your lifeboat after nine days."
      Center 18, "The captain has only one question: were they expensive, the lights?"
    CASE 4
      LINE (250, 90)-(370, 108), 8, BF: LINE (280, 70)-(330, 77), 8, BF          ' No light anywhere
      LINE (280, 121)-(330, 128), 8, BF: LINE (300, 77)-(310, 121), 8, BF
      COLOR 12: Center 15, "OUT OF ENERGY"
      COLOR 7: Center 17, "The lights go out one by one, and then the heating."
      Center 18, "They tow you home in spring. You keep the blanket."
    CASE ELSE
      COLOR 7: Center 15, "YOU HAND IN YOUR CAP"
      Center 17, "Somebody else will have to do it. Somebody always says that."
  END SELECT
  IF over > 1 AND over < 5 THEN PLAY "MB T90 L4 O2 G E- C2"
  COLOR 14: Center 21, "Raiders stopped:" + STR$(FLEET + 1 - raidersLeft) + " of" + STR$(FLEET + 1) + "      Days:" + STR$(INT(today!))
  COLOR 11: Center 23, "Enter: another patrol      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  tapX = -1
  DO
    k$ = INKEY$
    IF PEN(0) OR tapWaits THEN tapX = PEN(1): tapY = PEN(2): tapWaits = 0: k$ = "TAP"
  LOOP WHILE k$ = ""
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "UP"
    CASE CHR$(0) + "P": k$ = "DOWN"
    CASE CHR$(0) + "K": k$ = "LEFT"
    CASE CHR$(0) + "M": k$ = "RIGHT"
    CASE CHR$(13): k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = UCASE$(k$)
END FUNCTION
