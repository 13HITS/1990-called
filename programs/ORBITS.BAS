' Title: Orbits
' Kind: Science
' About: Stars and planets that pull at each other. Add your own.
' Keys: Left/Right another system, Space adds a body, Up/Down pace, Enter holds, C clears trails, Esc ends.
' Touch: Tap the sky to add a planet, or pull to throw it. Tap the pace to change it, the text to hold. Buttons: left, right, space
'
' There is one law in here: each body pulls each other one, with a force that
' goes with the weights, and with one over the distance squared (SUB Pull).
'
' Things to try: a system of your own in the DATA lines, or a world where the
' force goes with one over the distance: see SUB Pull.
DEFDBL A-Z
CONST MOST = 24                 ' Bodies at a time
CONST GRAVITY = 2500            ' The strength of the pull
CONST FRAME = .04               ' Seconds for each picture
CONST STEPS = 16                ' Steps of the sum for each picture
CONST MIDX = 320, MIDY = 154    ' The middle of the screen
CONST SQUASH = .729             ' A pixel of SCREEN 9 is taller than it is wide
CONST DUST = 250                ' Dots of the trails that fade in each picture
CONST PATCH = 200               ' Integers for the picture under a body
CONST SYSTEMS = 8

DIM SHARED x(MOST), y(MOST), vx(MOST), vy(MOST), ax(MOST), ay(MOST)
DIM SHARED weight(MOST), ink(MOST), bodies
DIM SHARED under%(MOST * PATCH + PATCH), patchX(MOST), patchY(MOST)
DIM SHARED clock, energy0, title$, text$, wide

RANDOMIZE TIMER
SCREEN 9, , 1, 0                ' Draw on page 1 and look at page 0
PEN ON                          ' A finger or the mouse, as a light pen
SetColors
system1 = 1
LoadSystem system1
pace = 1
held = 0
ShowKeys

DO
  t# = TIMER
  IF NOT held THEN
    FOR i = 1 TO STEPS
      MoveAll FRAME * pace / STEPS
      IF i MOD 2 = 0 THEN DrawTrails: Collide
    NEXT
    FOR i = 1 TO DUST           ' The trails turn to dust, dot by dot
      PSET (INT(RND * 640), 14 + INT(RND * 280)), 0
    NEXT
  END IF
  ShowState pace, held
  DrawBodies -1
  PCOPY 1, 0
  LiftBodies

  DO
    k$ = INKEY$
    IF PEN(0) THEN
      k$ = "TAP"
      IF PEN(2) > 290 THEN k$ = CHR$(13)
      IF PEN(2) < 26 THEN
        IF PEN(1) > 290 THEN k$ = "PACE" ELSE k$ = CHR$(0) + "M"
      END IF
    END IF
  LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= FRAME
  SELECT CASE k$
    CASE CHR$(0) + "K", CHR$(0) + "M"
      IF k$ = CHR$(0) + "K" THEN system1 = system1 - 1 ELSE system1 = system1 + 1
      IF system1 < 1 THEN system1 = SYSTEMS
      IF system1 > SYSTEMS THEN system1 = 1
      LoadSystem system1
      held = 0
    CASE CHR$(0) + "H": IF pace < 2 THEN pace = pace * 2
    CASE CHR$(0) + "P": IF pace > .125 THEN pace = pace / 2
    CASE CHR$(13): held = NOT held
    CASE "c", "C": LINE (0, 14)-(639, 293), 0, BF
    CASE " ": AddBody 1: held = 0
    CASE "TAP": AddBody 3: held = 0
    CASE "PACE": pace = pace * 2: IF pace > 2 THEN pace = .125
  END SELECT
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "Everything goes on moving, even when nobody looks."
END

' Each system: its name, what to see, how many bodies, and for each of them
' where it is (right, down), its speed (right, down) and its weight.
Worlds:
DATA "Two planets", "Twice as far out, a round takes 2.8 times as long. That's Kepler's third law.", 3
DATA 0, 0, 0, 0, 1000
DATA 80, 0, 0, -176.78, 1
DATA -160, 0, 0, 125, 1
DATA "Figure eight", "Three equal stars chase each other around an eight. It was found only in 1993.", 3
DATA 184.3008284, -46.1866307, 53.4772303, 49.5957506, 1000
DATA -184.3008284, 46.1866307, 53.4772303, 49.5957506, 1000
DATA 0, 0, -106.9544605, -99.1915012, 1000
DATA "Comet", "Far from the star it crawls, and close by it races: Kepler's second law.", 3
DATA 0, 0, 0, 0, 1000
DATA -280, 0, 0, 38.258, 1
DATA 100, 0, 0, -158.11, 5
DATA "Planet with a moon", "The moon goes around the planet, and both go around the star.", 3
DATA 0, 0, 0, 0, 1000
DATA 170, 0, 0, -121.27, 40
DATA 184, 0, 0, -205.8, .5
DATA "Two suns", "Twin stars go around a point where there is nothing. A planet circles both.", 3
DATA 30, 0, 0, -102.062, 500
DATA -30, 0, 0, 102.062, 500
DATA 0, 180, 117.85, 0, 1
DATA "Three in a ring", "It balances like a pencil on its point. One star is 0.1 % too heavy. Wait...", 3
DATA 0, -130, 94.246, 0, 800
DATA 112.583, 65, -47.123, 81.6195, 800.8
DATA -112.583, 65, -47.123, -81.6195, 800
DATA "Birth of planets", "A star and a cloud of lumps. When lumps meet they stick, and so planets grow.", 0
DATA "Empty space", "A world of your own. Press Space to add a star or a planet.", 0

SUB AddBody (first)
  ' Asks with the arrow keys: where, how heavy, and how fast. With first 3, the finger has
  ' said where it is, and pulls the arrow for its speed until it leaves the screen.
  IF bodies = MOST THEN EXIT SUB
  SCREEN 9, , 0, 0              ' Draw on the page that we see
  new = bodies + 1
  x(new) = 100: y(new) = -50: vx(new) = 0: vy(new) = 0
  heavy = 2
  IF bodies = 0 THEN heavy = 5: x(new) = 0: y(new) = 0
  IF first = 3 THEN
    finger = -1: fromX = PEN(1): fromY = PEN(2): weight(new) = 10
    x(new) = Within(fromX - MIDX, 300): y(new) = Within((fromY - MIDY) / SQUASH, 170)
  END IF
  FOR stage = first TO 3
    IF stage = 3 THEN RoundOrbit new: untouched = -1
    DO
      SELECT CASE heavy
        CASE 1: weight(new) = 1
        CASE 2: weight(new) = 10
        CASE 3: weight(new) = 50
        CASE 4: weight(new) = 300
        CASE 5: weight(new) = 1000
      END SELECT
      ink(new) = new MOD 6 + 1
      PCOPY 1, 0
      bodies = new
      DrawBodies 0
      bodies = new - 1
      px = MIDX + x(new): py = MIDY + y(new) * SQUASH
      COLOR 14
      LOCATE 23, 2: PRINT SPACE$(78);
      LOCATE 24, 2: PRINT SPACE$(78);
      LOCATE 25, 2: PRINT SPACE$(78);
      LOCATE 23, 2
      SELECT CASE stage
        CASE 1
          LINE (px - 14, py)-(px + 14, py), 15: LINE (px, py - 10)-(px, py + 10), 15
          PRINT "1. Where?  Move it with the arrows.";
        CASE 2
          PRINT "2. How heavy?  Left and Right change it:"; weight(new);
          IF weight(new) >= 300 THEN PRINT "(a star)"; ELSE PRINT "(a planet)";
        CASE 3
          LINE (px, py)-(px + vx(new) / 2, py + vy(new) / 2 * SQUASH), 15
          CIRCLE (px + vx(new) / 2, py + vy(new) / 2 * SQUASH), 3, 15
          PRINT "3. How fast?  Pull the arrow with the arrows.";
          IF untouched AND bodies > 0 THEN PRINT " As it is, it makes a round orbit.";
      END SELECT
      COLOR 13: LOCATE 25, 2: PRINT "Space goes on   Esc forgets it";
      DO
        k$ = INKEY$
        IF PEN(0) THEN                  ' Heavier on the right, and the text goes on
          finger = -1: fromX = -1
          IF stage = 2 THEN IF PEN(1) < MIDX THEN k$ = CHR$(0) + "K" ELSE k$ = CHR$(0) + "M"
          IF PEN(2) > 300 THEN k$ = " ": finger = 0
        END IF
        IF finger AND k$ = "" AND stage <> 2 AND (PEN(4) <> fromX OR PEN(5) <> fromY) THEN
          fromX = PEN(4): fromY = PEN(5)
          IF stage = 1 THEN
            x(new) = Within(fromX - MIDX, 300): y(new) = Within((fromY - MIDY) / SQUASH, 170)
            k$ = "TAP"
          ELSEIF first = 1 OR NOT untouched OR ABS(fromX - PEN(1)) + ABS(fromY - PEN(2)) > 12 THEN
            vx(new) = Within((fromX - px) * 2, 500): vy(new) = Within((fromY - py) / SQUASH * 2, 500)
            k$ = "TAP"
          END IF
        ELSEIF finger AND NOT PEN(3) THEN
          finger = 0
          IF first = 3 THEN k$ = " "
        END IF
      LOOP WHILE k$ = ""
      dx = 0: dy = 0
      SELECT CASE k$
        CASE CHR$(0) + "K": dx = -1
        CASE CHR$(0) + "M": dx = 1
        CASE CHR$(0) + "H": dy = -1
        CASE CHR$(0) + "P": dy = 1
        CASE CHR$(27)
          SCREEN 9, , 1, 0
          EXIT SUB
      END SELECT
      SELECT CASE stage
        CASE 1
          x(new) = x(new) + dx * 10: y(new) = y(new) + dy * 10
          IF ABS(x(new)) > 300 THEN x(new) = x(new) - dx * 10
          IF ABS(y(new)) > 180 THEN y(new) = y(new) - dy * 10
        CASE 2
          heavy = heavy + dx - dy
          IF heavy < 1 THEN heavy = 1
          IF heavy > 5 THEN heavy = 5
        CASE 3
          vx(new) = vx(new) + dx * 10: vy(new) = vy(new) + dy * 10
          untouched = 0
          IF ABS(vx(new)) > 500 THEN vx(new) = vx(new) - dx * 10
          IF ABS(vy(new)) > 500 THEN vy(new) = vy(new) - dy * 10
      END SELECT
    LOOP UNTIL k$ = " " OR k$ = CHR$(13)
  NEXT
  bodies = new
  SCREEN 9, , 1, 0
  Settle
END SUB

SUB Collide
  ' Two bodies that touch become one, and lumps that get lost are forgotten
  i = 1
  DO WHILE i <= bodies
    IF ABS(x(i)) > 3000 OR ABS(y(i)) > 3000 THEN
      Remove i
      energy0 = Energy
    ELSE
      j = i + 1
      DO WHILE j <= bodies
        dx = x(j) - x(i): dy = y(j) - y(i)
        IF SQR(dx * dx + dy * dy) < (Radius(i) + Radius(j)) * .8 THEN
          both = weight(i) + weight(j)
          vx(i) = (vx(i) * weight(i) + vx(j) * weight(j)) / both
          vy(i) = (vy(i) * weight(i) + vy(j) * weight(j)) / both
          x(i) = (x(i) * weight(i) + x(j) * weight(j)) / both
          y(i) = (y(i) * weight(i) + y(j) * weight(j)) / both
          IF weight(j) > weight(i) THEN ink(i) = ink(j)
          weight(i) = both
          Remove j
          SOUND 90 + 300 / SQR(both), 1
          Pull
          energy0 = Energy
        ELSE
          j = j + 1
        END IF
      LOOP
      i = i + 1
    END IF
  LOOP
END SUB

SUB DrawBodies (keep)
  ' With keep, notes what was under each, for LiftBodies
  FOR i = 1 TO bodies
    px = INT(MIDX + x(i)): py = INT(MIDY + y(i) * SQUASH)
    patchX(i) = 0
    IF px > 15 AND px < 624 AND py > 25 AND py < 282 THEN
      IF keep THEN
        patchX(i) = px - 14
        patchY(i) = py - 11
        GET (px - 14, py - 11)-(px + 14, py + 11), under%(i * PATCH)
      END IF
      r = Radius(i)
      CIRCLE (px, py), r, ink(i) + 6
      PAINT (px, py), ink(i) + 6
    END IF
  NEXT
END SUB

SUB DrawTrails
  FOR i = 1 TO bodies
    py = INT(MIDY + y(i) * SQUASH)
    IF py > 14 AND py < 293 THEN PSET (INT(MIDX + x(i)), py), ink(i)
  NEXT
END SUB

FUNCTION Energy
  ' Of motion, less what it would take to pull all apart. It should never change.
  e = 0
  FOR i = 1 TO bodies
    e = e + weight(i) * (vx(i) * vx(i) + vy(i) * vy(i)) / 2
    FOR j = 1 TO i - 1
      dx = x(j) - x(i): dy = y(j) - y(i)
      e = e - GRAVITY * weight(i) * weight(j) / SQR(dx * dx + dy * dy)
    NEXT
  NEXT
  Energy = e
END FUNCTION

SUB LiftBodies
  ' Puts back what was under the bodies, the last one first
  FOR i = bodies TO 1 STEP -1
    IF patchX(i) > 0 THEN PUT (patchX(i), patchY(i)), under%(i * PATCH), PSET
  NEXT
END SUB

SUB LoadSystem (number)
  RESTORE Worlds
  FOR s = 1 TO number
    READ title$, text$, bodies
    FOR i = 1 TO bodies
      READ x(i), y(i), vx(i), vy(i), weight(i)
      ink(i) = i MOD 6 + 1
    NEXT
  NEXT
  IF number = 7 THEN            ' A star and a cloud
    x(1) = 0: y(1) = 0: vx(1) = 0: vy(1) = 0: weight(1) = 1000: ink(1) = 2
    bodies = 16
    FOR i = 2 TO bodies
      far = 50 + RND * 135
      a = RND * 6.2832
      v = SQR(GRAVITY * weight(1) / far) * (.95 + RND * .1)
      x(i) = far * COS(a): y(i) = far * SIN(a)
      vx(i) = v * SIN(a): vy(i) = -v * COS(a)
      weight(i) = 1 + RND * 9
      ink(i) = i MOD 6 + 1
    NEXT
  END IF
  LINE (0, 14)-(639, 293), 0, BF
  COLOR 14: LOCATE 1, 2: PRINT "ORBITS";
  COLOR 13: LOCATE 1, 11: PRINT CHR$(27); " ";
  COLOR 15: PRINT title$;
  COLOR 13: PRINT " "; CHR$(26); SPACE$(20 - LEN(title$));
  COLOR 11
  LOCATE 23, 2: PRINT LEFT$(text$ + SPACE$(78), 78);
  Settle
END SUB

SUB MoveAll (dt)
  ' One small step in time: half a push, move, and half a push from the new place
  FOR i = 1 TO bodies
    vx(i) = vx(i) + ax(i) * dt / 2
    vy(i) = vy(i) + ay(i) * dt / 2
    x(i) = x(i) + vx(i) * dt
    y(i) = y(i) + vy(i) * dt
  NEXT
  Pull
  FOR i = 1 TO bodies
    vx(i) = vx(i) + ax(i) * dt / 2
    vy(i) = vy(i) + ay(i) * dt / 2
  NEXT
  clock = clock + dt
END SUB

SUB Pull
  ' Newton's law. ax and ay are how fast each body speeds up.
  FOR i = 1 TO bodies: ax(i) = 0: ay(i) = 0: NEXT
  FOR i = 2 TO bodies
    FOR j = 1 TO i - 1
      dx = x(j) - x(i)
      dy = y(j) - y(i)
      square = dx * dx + dy * dy + .01
      f = GRAVITY / (square * SQR(square))      ' Try GRAVITY / 100 / square
      ax(i) = ax(i) + dx * f * weight(j)
      ay(i) = ay(i) + dy * f * weight(j)
      ax(j) = ax(j) - dx * f * weight(i)
      ay(j) = ay(j) - dy * f * weight(i)
    NEXT
  NEXT
END SUB

FUNCTION Radius (i)
  Radius = 1.6 + .75 * weight(i) ^ (1 / 3)
END FUNCTION

SUB Remove (gone)
  SWAP x(gone), x(bodies): SWAP y(gone), y(bodies)
  SWAP vx(gone), vx(bodies): SWAP vy(gone), vy(bodies)
  SWAP weight(gone), weight(bodies): SWAP ink(gone), ink(bodies)
  bodies = bodies - 1
  Pull
END SUB

SUB RoundOrbit (new)
  ' The speed for a circle around whatever pulls the new body most
  most1 = 0
  FOR i = 1 TO bodies
    dx = x(i) - x(new): dy = y(i) - y(new)
    square = dx * dx + dy * dy + 1
    IF weight(i) / square > most1 THEN
      most1 = weight(i) / square
      far = SQR(square)
      v = SQR(GRAVITY * (weight(i) + weight(new)) / far)
      vx(new) = vx(i) - v * dy / far
      vy(new) = vy(i) + v * dx / far
    END IF
  NEXT
END SUB

SUB SetColors
  ' Each is 4 * red + 2 * green + blue, and 32, 16 and 8 for a bit more of each.
  ' Trails are 1 to 6, and the bodies that make them 7 to 12
  PALETTE 1, 2: PALETTE 2, 20: PALETTE 3, 17: PALETTE 4, 4: PALETTE 5, 3: PALETTE 6, 40
  PALETTE 7, 58: PALETTE 8, 62: PALETTE 9, 27: PALETTE 10, 52: PALETTE 11, 59: PALETTE 12, 61
  PALETTE 13, 7
END SUB

SUB Settle
  ' Makes the middle of all the weight stand still, so that nothing drifts away
  FOR i = 1 TO bodies
    all = all + weight(i)
    mx = mx + weight(i) * vx(i)
    my = my + weight(i) * vy(i)
  NEXT
  FOR i = 1 TO bodies
    vx(i) = vx(i) - mx / all
    vy(i) = vy(i) - my / all
  NEXT
  clock = 0
  Pull
  energy0 = Energy
END SUB

SUB ShowKeys
  COLOR 13: LOCATE 25, 2
  PRINT CHR$(27); CHR$(26); " system  Space add a body  "; CHR$(24); CHR$(25);
  PRINT " pace  Enter hold  C clear trails  Esc end";
END SUB

SUB ShowState (pace, held)
  COLOR 13: LOCATE 1, 40
  IF held THEN
    PRINT "Time stands still";
  ELSEIF pace >= 1 THEN
    PRINT USING "Pace x #         "; pace;
  ELSE
    PRINT USING "Pace x 1/#       "; 1 / pace;
  END IF
  LOCATE 24, 2: PRINT USING "Bodies ##    Time ####.# s"; bodies; clock;
  wrong = 0                       ' How well the sums keep to the law of energy
  IF bodies > 1 AND energy0 <> 0 THEN wrong = ABS((Energy - energy0) / energy0) * 100
  IF wrong < 99 THEN PRINT USING "    Energy off by ##.#### %"; wrong;
END SUB

FUNCTION Within (n, most)
  Within = n
  IF ABS(n) > most THEN Within = most * SGN(n)
END FUNCTION
