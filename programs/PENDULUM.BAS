' Title: Pendulum
' Kind: Science
' About: One pendulum is a clock. Hang a second one from it, and it is chaos.
' Keys: Up/Down pick a setting, Left/Right change it, Enter lets go again, Space holds, Esc ends.
' Touch: Pull at a ball and let go, or tap the graph to hold it. Tap a setting, and change it with the arrows. Buttons: left, right
'
' The program knows nothing but the forces. It works out how fast each rod speeds
' up, 400 times for each second, and all that you see follows from that.
'
' Things to try: more places in SUB SetGravity, a longer TRAIL, or a bigger
' difference (HAIR) between the twins, to see how much sooner they part.
DEFDBL A-Z
CONST PI = 3.14159265358979#
CONST FRAME = .04               ' Seconds for each picture
CONST SUBSTEPS = 16             ' Steps of the sum for each picture
CONST TRAIL = 200               ' Pieces of the trail behind the end
CONST HAIR = .01                ' How far apart the twins start, in degrees
CONST PIVOTX = 214, PIVOTY = 161
CONST SQUASH = .729             ' A pixel of SCREEN 9 is taller than it is wide
CONST GRAPHX = 440, GRAPHY = 266, GRAPHWIDE = 192, GRAPHTALL = 36
CONST SETTINGS = 8

DIM SHARED show, length1, length2, weight1, weight2, place, start, air
DIM SHARED gravity, place$, drag
DIM SHARED angle1(2), speed1(2), angle2(2), speed2(2)
DIM SHARED trailX(2, 400), trailY(2, 400), trailEnd, trailLen
DIM SHARED scale                ' Pixels for a metre
DIM SHARED clock, period, lastCross, parted, energy0, lastG(2), graphAt

show = 2                        ' 1 one rod, 2 two rods, 3 twins
length1 = 1: length2 = 1        ' In metres
weight1 = 1: weight2 = 1        ' In kilograms
place = 3                       ' 1 Moon, 2 Mars, 3 Earth, 4 Jupiter
start = 120                     ' In degrees. 0 hangs down
air = 0                         ' 0 no air, 1 thin, 2 thick
picked = 1

SCREEN 9, , 1, 0                ' Draw on page 1 and look at page 0
PEN ON                          ' A finger or the mouse, as a light pen
SetColors
DrawFrame
SetGravity
LetGo
ShowSettings picked
held = 0

DO
  t# = TIMER
  k$ = INKEY$
  IF PEN(0) THEN
    IF PEN(1) < 430 AND PEN(2) < 307 THEN       ' The nearer ball comes to the finger
      EndOf 1, x1, y1, x2, y2
      pulled = 2
      IF (PEN(1) - x1) ^ 2 + (PEN(2) - y1) ^ 2 < (PEN(1) - x2) ^ 2 + (PEN(2) - y2) ^ 2 THEN pulled = 1
    ELSEIF PEN(1) >= 430 AND PEN(2) < 147 THEN
      picked = Limit(PEN(6) - 2, 1, SETTINGS)
      k$ = "TAP"
    ELSE
      k$ = " "
    END IF
  END IF
  IF pulled > 0 THEN
    finger = PEN(3)
    Pull pulled, PEN(4), PEN(5)
    k$ = "TAP": held = 0
    IF NOT finger THEN pulled = 0
  END IF
  SELECT CASE k$
    CASE CHR$(0) + "H": picked = picked - 1: IF picked < 1 THEN picked = SETTINGS
    CASE CHR$(0) + "P": picked = picked + 1: IF picked > SETTINGS THEN picked = 1
    CASE CHR$(0) + "K": Change picked, -1
    CASE CHR$(0) + "M": Change picked, 1
    CASE " ": held = NOT held
    CASE CHR$(13): LetGo: held = 0
  END SELECT
  IF k$ <> "" THEN ShowSettings picked

  IF NOT held AND pulled = 0 THEN
    FOR i = 1 TO SUBSTEPS
      MoveOn 1, FRAME / SUBSTEPS
      IF show = 3 THEN MoveOn 2, FRAME / SUBSTEPS
      clock = clock + FRAME / SUBSTEPS
      IF i MOD 8 = 0 THEN AddToTrail
    NEXT
    DrawGraph
  END IF
  DrawPendulums
  ShowReadings
  PCOPY 1, 0
  DO: LOOP WHILE ABS(TIMER - t#) < FRAME
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "It swung for"; CINT(clock); "seconds."
END

SUB AddToTrail
  trailEnd = trailEnd MOD TRAIL + 1
  IF trailLen < TRAIL THEN trailLen = trailLen + 1
  FOR p = 1 TO 2
    EndOf p, x1, y1, x2, y2
    trailX(p, trailEnd) = x2
    trailY(p, trailEnd) = y2
  NEXT
END SUB

SUB Change (which, by)
  ' Changes a setting. Most changes start a new swing.
  SELECT CASE which
    CASE 1: show = (show - 1 + by + 3) MOD 3 + 1
    CASE 2: length1 = Limit(length1 + by * .1, .2, 1.2)
    CASE 3: length2 = Limit(length2 + by * .1, .2, 1.2)
    CASE 4: weight1 = Limit(weight1 + by * .5, .5, 5)
    CASE 5: weight2 = Limit(weight2 + by * .5, .5, 5)
    CASE 6: place = Limit(place + by, 1, 4): SetGravity
    CASE 7: start = Limit(start + by * 5, 5, 175)
    CASE 8: air = Limit(air + by, 0, 2): drag = air * air * .1: EXIT SUB
  END SELECT
  LetGo
END SUB

SUB DrawFrame
  COLOR 14: LOCATE 1, 2: PRINT "PENDULUM";
  LINE (0, 14)-(428, 306), 10, B
  LINE (432, 14)-(639, 306), 10, B
  COLOR 9: LOCATE 25, 2
  PRINT CHR$(24); CHR$(25); " pick  "; CHR$(27); CHR$(26);
  PRINT " change  Enter let go again  Space hold  Esc end";
END SUB

SUB DrawGraph
  ' The angle of the lowest rod, as a line that starts again when it is full
  graphAt = graphAt + 1
  IF graphAt > GRAPHWIDE THEN graphAt = 1
  x = GRAPHX + graphAt - 1
  LINE (x, GRAPHY - GRAPHTALL)-(x + 6, GRAPHY + GRAPHTALL), 0, BF
  PSET (x, GRAPHY), 10
  FOR p = 1 TO 2
    IF p = 1 OR show = 3 THEN
      IF show = 1 THEN a = angle1(p) ELSE a = angle2(p)
      a = a - 2 * PI * INT(a / (2 * PI) + .5)   ' Between half a turn left and right
      y = GRAPHY - a / PI * GRAPHTALL
      IF graphAt > 1 AND ABS(y - lastG(p)) < GRAPHTALL THEN
        LINE (x - 1, lastG(p))-(x, y), 4 * p
      ELSE
        PSET (x, y), 4 * p
      END IF
      lastG(p) = y
    END IF
  NEXT
  LINE (GRAPHX + GRAPHWIDE, GRAPHY - GRAPHTALL)-(GRAPHX + GRAPHWIDE + 6, GRAPHY + GRAPHTALL), 0, BF
END SUB

SUB DrawPendulums
  LINE (1, 15)-(427, 305), 0, BF
  FOR y = PIVOTY TO 300 STEP 6: PSET (PIVOTX, y), 9: NEXT
  FOR p = 2 TO 1 STEP -1
    IF p = 1 OR show = 3 THEN
      IF show = 3 THEN pieces = TRAIL / 2 ELSE pieces = TRAIL
      IF pieces > trailLen THEN pieces = trailLen
      FOR i = pieces - 1 TO 0 STEP -1           ' From old and dark to new and bright
        n = (trailEnd - i + TRAIL - 1) MOD TRAIL + 1
        IF i = pieces - 1 THEN
          PSET (trailX(p, n), trailY(p, n)), 0
        ELSE
          LINE -(trailX(p, n), trailY(p, n)), 4 * p - INT(i * 4 / pieces)
        END IF
      NEXT
    END IF
  NEXT
  FOR p = 2 TO 1 STEP -1
    IF p = 1 OR show = 3 THEN
      EndOf p, x1, y1, x2, y2
      LINE (PIVOTX, PIVOTY)-(x1, y1), 9
      IF show > 1 THEN LINE (x1, y1)-(x2, y2), 9: Ball x1, y1, weight1, 15
      IF show = 1 THEN Ball x2, y2, weight1, 4 ELSE Ball x2, y2, weight2, 4 * p
    END IF
  NEXT
  LINE (PIVOTX - 5, PIVOTY - 3)-(PIVOTX + 5, PIVOTY + 3), 15, BF
END SUB

SUB Ball (x, y, weight, c)
  r = 4 + 2.5 * SQR(weight)
  ' Line by line, as PAINT stops at the trail, which can have the same color
  FOR i = -INT(r) TO INT(r)
    half = SQR(r * r - i * i)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB EndOf (p, x1, y1, x2, y2)
  ' Where the balls are on the screen
  x1 = PIVOTX + SIN(angle1(p)) * length1 * scale
  y1 = PIVOTY + COS(angle1(p)) * length1 * scale * SQUASH
  IF show = 1 THEN
    x2 = x1: y2 = y1
  ELSE
    x2 = x1 + SIN(angle2(p)) * length2 * scale
    y2 = y1 + COS(angle2(p)) * length2 * scale * SQUASH
  END IF
END SUB

FUNCTION EnergyOf (p, moving)
  ' The energy of motion (into moving), and of height above the lowest point
  v1 = length1 * speed1(p)
  high = weight1 * gravity * length1 * (1 - COS(angle1(p)))
  moving = weight1 * v1 * v1 / 2
  IF show > 1 THEN
    v2 = length2 * speed2(p)
    moving = moving + weight2 * (v1 * v1 + v2 * v2 + 2 * v1 * v2 * COS(angle1(p) - angle2(p))) / 2
    high = high + weight2 * gravity * (length1 * (1 - COS(angle1(p))) + length2 * (1 - COS(angle2(p))))
  END IF
  EnergyOf = moving + high
END FUNCTION

SUB Forces (a1, v1, a2, v2, up1, up2)
  ' How fast the rods speed up, from Newton's laws for weights on stiff rods
  IF show = 1 THEN
    up1 = -gravity / length1 * SIN(a1) - drag * v1
    up2 = 0
  ELSE
    d = a1 - a2
    both = weight1 + weight2
    share = 2 * weight1 + weight2 - weight2 * COS(2 * d)
    up1 = -gravity * (2 * weight1 + weight2) * SIN(a1) - weight2 * gravity * SIN(a1 - 2 * a2)
    up1 = up1 - 2 * SIN(d) * weight2 * (v2 * v2 * length2 + v1 * v1 * length1 * COS(d))
    up1 = up1 / (length1 * share) - drag * v1
    up2 = v1 * v1 * length1 * both + gravity * both * COS(a1) + v2 * v2 * length2 * weight2 * COS(d)
    up2 = 2 * SIN(d) * up2 / (length2 * share) - drag * v2
  END IF
END SUB

SUB LetGo
  ' Everything back to the start, and let go
  IF show = 1 THEN scale = 155 ELSE scale = 80
  FOR p = 1 TO 2
    angle1(p) = start * PI / 180
    angle2(p) = (start + (p - 1) * HAIR) * PI / 180
  NEXT
  Begin
END SUB

SUB Begin
  ' From where the balls are now, and at rest
  FOR p = 1 TO 2
    speed1(p) = 0
    speed2(p) = 0
  NEXT
  clock = 0
  period = 0
  lastCross = -1
  parted = 0
  trailLen = 0
  trailEnd = 0
  graphAt = 0
  energy0 = EnergyOf(1, moving)
  IF energy0 < .000001 THEN energy0 = .000001   ' It hangs straight down
  LINE (GRAPHX, GRAPHY - GRAPHTALL)-(GRAPHX + GRAPHWIDE + 6, GRAPHY + GRAPHTALL), 0, BF
  COLOR 9
  LOCATE 16, 56: PRINT "Angle of the lowest rod";
  LOCATE 23, 2: PRINT SPACE$(78);
  LOCATE 24, 2: PRINT SPACE$(78);
  COLOR 11
  SELECT CASE show
    CASE 1
      LOCATE 23, 2: PRINT "The weight makes no difference to the time of a swing. Length and gravity do.";
      LOCATE 24, 2: PRINT "Wide swings take longer than small ones, so a clock's pendulum swings little.";
    CASE 2
      LOCATE 23, 2: PRINT "The rules are simple, and yet nobody can tell what it does in half a minute.";
      LOCATE 24, 2: PRINT "That is chaos: the smallest push now makes a great difference later.";
    CASE 3
      LOCATE 23, 2: PRINT USING "Two of them on one nail. The blue one began just #.## degrees higher."; HAIR;
  END SELECT
END SUB

FUNCTION Limit (x, least, most)
  Limit = x
  IF x < least + .001 THEN Limit = least
  IF x > most - .001 THEN Limit = most
END FUNCTION

SUB MoveOn (p, dt)
  ' One small step in time, by the method of Runge and Kutta: look at the forces
  ' now, twice halfway and once at the end, and go on with the mean of them
  k1 = 0: k2 = 0: up1 = 0: up2 = 0
  sum1 = 0: sum2 = 0: more1 = 0: more2 = 0
  FOR look = 1 TO 4
    SELECT CASE look
      CASE 1: ahead = 0: share = 1 / 6
      CASE 2, 3: ahead = dt / 2: share = 1 / 3
      CASE 4: ahead = dt: share = 1 / 6
    END SELECT
    a1 = angle1(p) + ahead * k1
    a2 = angle2(p) + ahead * k2
    k1 = speed1(p) + ahead * up1
    k2 = speed2(p) + ahead * up2
    Forces a1, k1, a2, k2, up1, up2
    sum1 = sum1 + share * k1
    sum2 = sum2 + share * k2
    more1 = more1 + share * up1
    more2 = more2 + share * up2
  NEXT
  before = angle1(p)
  angle1(p) = angle1(p) + dt * sum1
  angle2(p) = angle2(p) + dt * sum2
  speed1(p) = speed1(p) + dt * more1
  speed2(p) = speed2(p) + dt * more2

  IF p = 1 AND show = 1 AND before < 0 AND angle1(1) >= 0 THEN
    now = clock + dt * before / (before - angle1(1))    ' It passed the lowest point
    IF lastCross >= 0 THEN period = now - lastCross
    lastCross = now
  END IF
END SUB

SUB Pull (ball, px, py)
  ' Brings a ball to a place on the screen, or as near as the rods let it
  right = (px - PIVOTX) / scale
  down = (py - PIVOTY) / SQUASH / scale
  IF ball = 1 OR show = 1 THEN
    angle1(1) = AngleTo(right, down)
    IF show = 1 THEN start = CINT(ABS(angle1(1)) * 180 / PI)
  ELSE                          ' The end pulls the middle after it
    a = AngleTo(SIN(angle1(1)) * length1 - right, COS(angle1(1)) * length1 - down)
    angle1(1) = AngleTo(right + SIN(a) * length2, down + COS(a) * length2)
    angle2(1) = AngleTo(right - SIN(angle1(1)) * length1, down - COS(angle1(1)) * length1)
  END IF
  angle1(2) = angle1(1)
  angle2(2) = angle2(1) + HAIR * PI / 180
  Begin
END SUB

FUNCTION AngleTo (right, down)
  ' From hanging straight down, more than 0 to the right and less to the left
  IF down = 0 THEN a = PI / 2 * SGN(right) ELSE a = ATN(right / down)
  IF down < 0 THEN a = a + PI
  IF a > PI THEN a = a - 2 * PI
  AngleTo = a
END FUNCTION

SUB SetColors
  ' Each is 4 * red + 2 * green + blue, and 32, 16 and 8 for a bit more of each
  PALETTE 1, 32: PALETTE 2, 4: PALETTE 3, 52: PALETTE 4, 54     ' The trail, yellow
  PALETTE 5, 8: PALETTE 6, 17: PALETTE 7, 11: PALETTE 8, 27     ' The twin's, blue
  PALETTE 9, 7                  ' Rods and quiet texts
  PALETTE 10, 17                ' Frames
END SUB

SUB SetGravity
  SELECT CASE place
    CASE 1: gravity = 1.62: place$ = "Moon"
    CASE 2: gravity = 3.72: place$ = "Mars"
    CASE 3: gravity = 9.81: place$ = "Earth"
    CASE 4: gravity = 24.8: place$ = "Jupiter"
  END SELECT
END SUB

SUB ShowReadings
  COLOR 15
  total = EnergyOf(1, moving)
  LOCATE 12, 56: PRINT USING "Time       ####.# s"; clock;
  IF show = 1 THEN
    ' The rule for small swings, and what to divide it by for wide ones
    small = 2 * PI * SQR(length1 / gravity)
    a = 1: b = COS(start * PI / 360)
    FOR i = 1 TO 5
      mean = (a + b) / 2: b = SQR(a * b): a = mean
    NEXT
    LOCATE 13, 56
    IF period > 0 THEN PRINT USING "One swing  ##.### s "; period;  ELSE PRINT "One swing  ...      ";
    LOCATE 14, 56
    IF air = 0 THEN
      PRINT USING "By formula ##.### s"; small / a;
    ELSE
      PRINT USING "If small   ##.### s"; small;
    END IF
  ELSEIF show = 3 THEN
    apart = ABS(angle2(1) - angle2(2)) * 180 / PI
    IF parted = 0 AND apart > 20 THEN
      parted = clock
      LOCATE 24, 2
      PRINT USING "They kept together for ##.# seconds. Then each went its own way."; parted;
    END IF
    LOCATE 13, 56
    IF parted = 0 THEN PRINT USING "Apart     ###.## deg"; apart;  ELSE PRINT "Apart      for good ";
    LOCATE 14, 56: PRINT SPACE$(22);
  ELSE
    LOCATE 13, 56: PRINT USING "Energy    ###.## J "; total;
    LOCATE 14, 56: PRINT SPACE$(22);
  END IF
  ' The energy: yellow for motion, blue for height
  wide = 190 / energy0
  x = GRAPHX + moving * wide
  LINE (GRAPHX, 202)-(GRAPHX + 191, 206), 0, BF
  IF moving * wide >= 1 THEN LINE (GRAPHX, 202)-(x, 206), 4, BF
  LINE (x, 202)-(GRAPHX + total * wide, 206), 6, BF
END SUB

SUB ShowSettings (picked)
  FOR i = 1 TO SETTINGS
    IF i = picked THEN COLOR 14 ELSE COLOR 9
    LOCATE 2 + i, 56
    IF i = picked THEN PRINT CHR$(16);  ELSE PRINT " ";
    SELECT CASE i
      CASE 1
        PRINT "Hang up  ";
        IF show = 1 THEN PRINT "one rod    ";
        IF show = 2 THEN PRINT "two rods   ";
        IF show = 3 THEN PRINT "twins      ";
      CASE 2: PRINT USING "Length   #.# m      "; length1;
      CASE 3
        IF show = 1 THEN PRINT "  below  -          ";  ELSE PRINT USING "  below  #.# m      "; length2;
      CASE 4: PRINT USING "Weight   #.# kg     "; weight1;
      CASE 5
        IF show = 1 THEN PRINT "  below  -          ";  ELSE PRINT USING "  below  #.# kg     "; weight2;
      CASE 6: PRINT USING "Gravity ##.# \     \"; gravity; place$;
      CASE 7: PRINT USING "Start  ### degrees  "; start;
      CASE 8
        PRINT "Air      ";
        IF air = 0 THEN PRINT "none       ";
        IF air = 1 THEN PRINT "thin       ";
        IF air = 2 THEN PRINT "thick      ";
    END SELECT
  NEXT
END SUB
