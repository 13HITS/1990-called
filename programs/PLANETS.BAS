' Title: Planets
' Kind: Science
' About: Where the planets are today, and on any day from 1600 to 2400.
' Keys: Up/Down pick a planet, Left/Right set the pace, Enter zooms, T is today, Space holds. Esc ends.
' Touch: Tap a planet in the sky or in the list, the date for today, or the pace to hold it. Buttons: left, right, enter
'
' The positions are real. Each planet has its own ellipse, and Kepler's laws say
' where it is on it. The planets themselves are drawn much too big, or you
' wouldn't see them.
'
' Things to try: another SQUEEZE, more star dust, or a comet of your own as a
' ninth line in the DATA (then change PLANETS too).
DEFDBL A-Z
CONST PI = 3.14159265358979#
CONST PLANETS = 8
CONST SQUEEZE = .4              ' In the first view, distance ^ SQUEEZE
CONST MIDX = 192, MIDY = 161    ' The Sun
CONST REACH = 184               ' Pixels from the Sun to the edge
CONST SQUASH = .729             ' A pixel of SCREEN 9 is taller than it is wide
CONST EARTH = 3
CONST PATCH = 220               ' Integers for the picture under a planet
CONST FRAME = .05               ' Seconds for each picture

DIM SHARED planet$(PLANETS), year$(PLANETS), day$(PLANETS), wide$(PLANETS), moons$(PLANETS)
DIM SHARED fact$(PLANETS, 3), size(PLANETS)
' The orbit: half its length, how far from a circle, its tilt, and three angles
DIM SHARED axis(PLANETS), ecc(PLANETS), tilt(PLANETS)
DIM SHARED mean(PLANETS), perihelion(PLANETS), node(PLANETS), perDay(PLANETS)
DIM SHARED x(PLANETS), y(PLANETS), z(PLANETS)   ' In distances from Earth to Sun
DIM SHARED under%(PLANETS * PATCH + PATCH), patchX(PLANETS), patchY(PLANETS)
DIM SHARED zoom, farthest(4), viewText$(4), month$(12)
DIM pace(12), pace$(12)

FOR p = 1 TO PLANETS
  READ planet$(p), year$(p), day$(p), wide$(p), moons$(p), size(p)
  READ axis(p), ecc(p), tilt(p), mean(p), perDay(p), perihelion(p), node(p)
  READ fact$(p, 1), fact$(p, 2), fact$(p, 3)
  perDay(p) = perDay(p) / 36525         ' It was in degrees per century
NEXT
FOR i = 1 TO 4: READ farthest(i), viewText$(i): NEXT
FOR i = 1 TO 12: READ month$(i): NEXT
FOR i = 1 TO 12: READ pace(i), pace$(i): NEXT

startDay = Today&
day = startDay
chosen = 4
zoom = 1
rate = 9
held = 0
SCREEN 9, , 1, 0                ' Draw on page 1 and look at page 0
PEN ON                          ' A tap or a click comes as the touch of a light pen
SetColors
DrawSky chosen
ShowTable chosen

DO
  t# = TIMER
  ShowDate day, pace$(rate), held
  FindPlanets day
  DrawPlanets chosen
  ShowPlace chosen
  PCOPY 1, 0
  LiftPlanets

  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = Tapped$(tap)
  LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= FRAME
  SELECT CASE k$
    CASE CHR$(0) + "H", CHR$(0) + "P"
      DrawOrbit chosen, 9
      IF k$ = CHR$(0) + "H" THEN chosen = chosen - 1 ELSE chosen = chosen + 1
      IF chosen < 1 THEN chosen = PLANETS
      IF chosen > PLANETS THEN chosen = 1
      DrawOrbit chosen, 10
      ShowTable chosen
    CASE "TAP"
      DrawOrbit chosen, 9
      chosen = tap
      DrawOrbit chosen, 10
      ShowTable chosen
    CASE CHR$(0) + "K": held = 0: IF rate > 1 THEN rate = rate - 1
    CASE CHR$(0) + "M": held = 0: IF rate < 12 THEN rate = rate + 1
    CASE CHR$(13): zoom = zoom MOD 4 + 1: DrawSky chosen
    CASE " ": held = NOT held
    CASE "t", "T": day = startDay: held = -1
  END SELECT
  IF NOT held THEN day = day + pace(rate) * FRAME
  IF day < DayOf&(1600, 1, 1) THEN day = DayOf&(1600, 1, 1): held = -1
  IF day > DayOf&(2400, 12, 31) THEN day = DayOf&(2400, 12, 31): held = -1
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "Safe journey!"
END

' Name, year, day (from noon to noon), width, moons, size on the screen;
' the orbit in January 2000 (from NASA's tables); and three lines about it
DATA Mercury, "88 days", "176 days", "4,879 km", "none", 2
DATA .38709927, .20563593, 7.00497902, 252.2503235, 149472.67411175, 77.45779628, 48.33076593
DATA "A day here is longer than a", "year. The Sun looks more than", "twice as wide as from Earth."
DATA Venus, "225 days", "117 days", "12,104 km", "none", 3
DATA .72333566, .00677672, 3.39467605, 181.9790995, 58517.81538729, 131.60246718, 76.67984255
DATA "The hottest planet: 460 C day", "and night, under clouds that", "never open. It spins backwards."
DATA Earth, "365.3 days", "24 hours", "12,756 km", "1", 3
DATA 1.00000261, .01671123, 0, 100.46457166, 35999.37244981, 102.93768193, 0
DATA "The only place that we know", "of with life, and with seas", "that you can swim in."
DATA Mars, "687 days", "24.7 hours", "6,792 km", "2", 2
DATA 1.52371034, .0933941, 1.84969142, -4.55343205, 19140.30268499, -23.94362959, 49.55953891
DATA "Olympus Mons is the highest", "mountain on any planet: about", "22 km. Everest is not even 9."
DATA Jupiter, "11.9 years", "9.9 hours", "142,984 km", "over 100", 6
DATA 5.202887, .04838624, 1.30439695, 34.39644051, 3034.74612775, 14.72847983, 100.47390909
DATA "It weighs more than twice as", "much as all others together.", "Its red spot is a huge storm."
DATA Saturn, "29.4 years", "10.7 hours", "120,536 km", "over 280", 5
DATA 9.53667594, .05386179, 2.48599187, 49.95424423, 1222.49362201, 92.59887831, 113.66242448
DATA "Its rings are wider than 20", "Earths and in most places no", "thicker than a house."
DATA Uranus, "84 years", "17.2 hours", "51,118 km", "28 or more", 4
DATA 19.18916464, .04725744, .77263783, 313.23810451, 428.48202785, 170.9542763, 74.01692503
DATA "It rolls along on its side.", "A pole has the Sun for 42", "years, and then 42 without."
DATA Neptune, "165 years", "16.1 hours", "49,528 km", "16 or more", 4
DATA 30.06992276, .00859048, 1.77004347, -55.12002969, 218.45945325, 44.96476227, 131.78422574
DATA "Sums showed where to look, and", "it was found in 1846. It has", "been around the Sun once."

DATA 30.4, "All eight, with the great distances squeezed so that they fit."
DATA 30.4, "True distances. The four inner planets are lost beside the Sun."
DATA 10.2, "True distances as far as Saturn."
DATA 1.7, "The four inner planets, at true distances."
DATA January, February, March, April, May, June, July
DATA August, September, October, November, December
' How many days go by in a second
DATA -1826, "5 years a second back", -365.25, "1 year a second back", -91, "3 months a second back"
DATA -30, "1 month a second back", -7, "1 week a second back", -1, "1 day a second back"
DATA 1, "1 day a second", 7, "1 week a second", 30, "1 month a second"
DATA 91, "3 months a second", 365.25, "1 year a second", 1826, "5 years a second"

FUNCTION DayOf& (year, month, d)
  ' Days are counted from far back, so that they can be added and compared.
  ' 1 January 2000 is day 2451545.
  a& = (14 - month) \ 12
  y& = year + 4800 - a&
  m& = month + 12 * a& - 3
  DayOf& = d + (153 * m& + 2) \ 5 + 365 * y& + y& \ 4 - y& \ 100 + y& \ 400 - 32045
END FUNCTION

SUB DrawOrbit (p, c)
  IF axis(p) > farthest(zoom) THEN EXIT SUB
  FOR i = 0 TO 90
    Orbit p, i * PI / 45, ax, ay, az
    Place ax, ay, px, py
    IF i = 0 THEN PSET (px, py), c ELSE LINE -(px, py), c
  NEXT
END SUB

SUB DrawPlanets (chosen)
  FOR p = 1 TO PLANETS
    Place x(p), y(p), px, py
    patchX(p) = 0
    IF px > 14 AND px < 378 AND py > 28 AND py < 294 THEN
      patchX(p) = INT(px) - 12
      patchY(p) = INT(py) - 10
      GET (patchX(p), patchY(p))-(patchX(p) + 24, patchY(p) + 20), under%(p * PATCH)
      IF zoom > 1 AND p <= EARTH + 1 AND zoom < 4 THEN r = 1 ELSE r = size(p)
      CIRCLE (px, py), r, p
      PAINT (px, py), p
      IF planet$(p) = "Saturn" THEN CIRCLE (px, py), r + 4, 15, , , .3
      IF p = chosen THEN CIRCLE (px, py), 11, 15
    END IF
  NEXT
END SUB

SUB DrawSky (chosen)
  ' All that doesn't move: stars, Sun and orbits
  LINE (0, 14)-(384, 306), 10, B
  LINE (1, 15)-(383, 305), 0, BF
  dummy = RND(-7)               ' Always the same stars
  FOR i = 1 TO 150
    PSET (RND * 380 + 2, RND * 288 + 16), 12
  NEXT
  FOR p = 1 TO PLANETS
    IF p <> chosen THEN DrawOrbit p, 9
  NEXT
  DrawOrbit chosen, 10
  IF zoom = 2 OR zoom = 3 THEN r = 2 ELSE r = 6
  CIRCLE (MIDX, MIDY), r, 14
  PAINT (MIDX, MIDY), 14
  LOCATE 24, 2: PRINT SPACE$(78);
  COLOR 13: LOCATE 24, 2: PRINT viewText$(zoom);
END SUB

SUB FindPlanets (day)
  ' Kepler: a planet is fast when near the Sun. "far" is the angle that it would
  ' have gone from its nearest point at an even speed. The loop turns that into
  ' the true place on the ellipse.
  days = day - 2451545
  FOR p = 1 TO PLANETS
    far = mean(p) + perDay(p) * days - perihelion(p)
    far = (far - 360 * INT(far / 360)) * PI / 180
    e = far
    FOR i = 1 TO 6
      e = e - (e - ecc(p) * SIN(e) - far) / (1 - ecc(p) * COS(e))
    NEXT
    Orbit p, e, x(p), y(p), z(p)
  NEXT
END SUB

SUB LiftPlanets
  ' Puts back what was under the planets, the last one first
  FOR p = PLANETS TO 1 STEP -1
    IF patchX(p) > 0 THEN PUT (patchX(p), patchY(p)), under%(p * PATCH), PSET
  NEXT
END SUB

SUB Orbit (p, e, ox, oy, oz)
  ' The place on the orbit at angle e, seen from the Sun, in space
  a = axis(p) * (COS(e) - ecc(p))
  b = axis(p) * SQR(1 - ecc(p) * ecc(p)) * SIN(e)
  turn = (perihelion(p) - node(p)) * PI / 180
  c = a * COS(turn) - b * SIN(turn)
  s = a * SIN(turn) + b * COS(turn)
  lean = tilt(p) * PI / 180
  up = node(p) * PI / 180
  ox = c * COS(up) - s * COS(lean) * SIN(up)
  oy = c * SIN(up) + s * COS(lean) * COS(up)
  oz = s * SIN(lean)
END SUB

SUB Place (ax, ay, px, py)
  ' From distances to pixels. We look down on the north side.
  IF zoom = 1 THEN
    r = SQR(ax * ax + ay * ay)
    k = REACH / farthest(1) ^ SQUEEZE * r ^ SQUEEZE / r
  ELSE
    k = REACH / farthest(zoom)
  END IF
  px = MIDX + ax * k
  py = MIDY - ay * k * SQUASH
END SUB

SUB SetColors
  ' Each is 4 * red + 2 * green + blue, and 32, 16 and 8 for a bit more of each
  PALETTE 1, 7: PALETTE 2, 55: PALETTE 3, 43: PALETTE 4, 52
  PALETTE 5, 46: PALETTE 6, 62: PALETTE 7, 59: PALETTE 8, 57
  PALETTE 9, 17                 ' Orbits
  PALETTE 10, 3                 ' The orbit of the chosen planet, and the frame
  PALETTE 12, 56                ' Stars
  PALETTE 13, 7                 ' Quiet texts
END SUB

SUB ShowDate (day, pace$, held)
  ' Turns the number of the day into a date
  a& = INT(day) + 32044
  b& = (4 * a& + 3) \ 146097
  c& = a& - 146097 * b& \ 4
  d& = (4 * c& + 3) \ 1461
  e& = c& - 1461 * d& \ 4
  m& = (5 * e& + 2) \ 153
  dom& = e& - (153 * m& + 2) \ 5 + 1
  month = m& + 3 - 12 * (m& \ 10)
  year& = 100 * b& + d& - 4800 + m& \ 10
  COLOR 14: LOCATE 1, 2: PRINT "PLANETS";
  COLOR 15: LOCATE 1, 15
  PRINT LEFT$(month$(month) + STR$(dom&) + "," + STR$(year&) + SPACE$(20), 20);
  COLOR 13: LOCATE 1, 50
  IF held THEN PRINT "Time stands still     ";  ELSE PRINT LEFT$(pace$ + SPACE$(22), 22);
END SUB

SUB ShowPlace (chosen)
  ' How far the chosen planet is, and where to look for it
  sun = SQR(x(chosen) ^ 2 + y(chosen) ^ 2 + z(chosen) ^ 2)
  dx = x(chosen) - x(EARTH): dy = y(chosen) - y(EARTH): dz = z(chosen) - z(EARTH)
  away = SQR(dx * dx + dy * dy + dz * dz)
  COLOR 15
  LOCATE 15, 64: PRINT USING "#,### million km"; sun * 149.598;
  LOCATE 16, 64
  IF chosen = EARTH THEN
    PRINT "you are on it   ";
    LOCATE 17, 64: PRINT "-               ";
    LOCATE 23, 2
    COLOR 11
    PRINT "The Earth is nearest to the Sun in early January, and farthest in early July. ";
  ELSE
    PRINT USING "#,### million km"; away * 149.598;
    LOCATE 17, 64: PRINT USING "###.# minutes"; away * 8.31675;
    ' The angle between the planet and the Sun, east of it above 0
    angle = Direction(dx, dy) - Direction(-x(EARTH), -y(EARTH))
    angle = angle - 360 * INT((angle + 180) / 360)
    where$ = planet$(chosen) + " is"
    SELECT CASE ABS(angle)
      CASE IS < 12: where$ = where$ + " too near the Sun in our sky to be seen."
      CASE IS > 150
        where$ = where$ + " opposite the Sun: it is up almost all night."
        IF chosen > 6 THEN where$ = where$ + " Take a telescope."
      CASE ELSE
        where$ = where$ + STR$(CINT(ABS(angle))) + " degrees from the Sun: "
        IF chosen > 6 THEN where$ = where$ + "take a telescope " ELSE where$ = where$ + "look for it "
        IF angle > 0 THEN where$ = where$ + "in the evening." ELSE where$ = where$ + "before sunrise."
    END SELECT
    COLOR 11: LOCATE 23, 2: PRINT LEFT$(where$ + SPACE$(78), 78);
  END IF
END SUB

FUNCTION Direction (dx, dy)
  ' In degrees, against the clock from the right
  IF dx = 0 THEN dx = .000001
  a = ATN(dy / dx) * 180 / PI
  IF dx < 0 THEN a = a + 180
  Direction = a
END FUNCTION

SUB ShowTable (chosen)
  LINE (388, 14)-(639, 306), 10, B
  FOR p = 1 TO PLANETS
    CIRCLE (418, 24 + 14 * p), 4, p
    PAINT (418, 24 + 14 * p), p
    IF p = chosen THEN COLOR 14 ELSE COLOR 13
    LOCATE 2 + p, 50
    IF p = chosen THEN PRINT CHR$(16);  ELSE PRINT " ";
    LOCATE 2 + p, 55: PRINT planet$(p);
    LOCATE 2 + p, 64: PRINT year$(p);
  NEXT
  COLOR 10
  LOCATE 2, 55: PRINT "Planet   Time around Sun";
  COLOR 13
  LOCATE 12, 50: PRINT "One day       "; : COLOR 15: PRINT LEFT$(day$(chosen) + SPACE$(12), 12); : COLOR 13
  LOCATE 13, 50: PRINT "Width         "; : COLOR 15: PRINT LEFT$(wide$(chosen) + SPACE$(12), 12); : COLOR 13
  LOCATE 14, 50: PRINT "Moons         "; : COLOR 15: PRINT LEFT$(moons$(chosen) + SPACE$(12), 12); : COLOR 13
  LOCATE 15, 50: PRINT "To the Sun";
  LOCATE 16, 50: PRINT "To the Earth";
  LOCATE 17, 50: PRINT "Light needs";
  COLOR 11
  FOR i = 1 TO 3
    LOCATE 18 + i, 50: PRINT LEFT$(fact$(chosen, i) + SPACE$(30), 30);
  NEXT
  COLOR 13: LOCATE 25, 2
  PRINT CHR$(24); CHR$(25); " planet  "; CHR$(27); CHR$(26);
  PRINT " pace  Enter zoom  Space hold  T today  Esc end";
END SUB

FUNCTION Tapped$ (tap)
  ' The key that does what somebody has tapped, or TAP for the planet in tap
  IF PEN(2) > 306 THEN
    Tapped$ = CHR$(13)          ' The view
  ELSEIF PEN(2) < 27 THEN
    IF PEN(1) < 388 THEN Tapped$ = "T" ELSE Tapped$ = " "
  ELSEIF PEN(1) < 388 THEN      ' The nearest planet in the sky
    best = 1000
    FOR p = 1 TO PLANETS
      far = SQR((patchX(p) + 12 - PEN(1)) ^ 2 + (patchY(p) + 10 - PEN(2)) ^ 2)
      IF patchX(p) > 0 AND far < best THEN best = far: tap = p: Tapped$ = "TAP"
    NEXT
  ELSEIF PEN(6) < PLANETS + 4 THEN
    tap = PEN(6) - 2
    IF tap > PLANETS THEN tap = PLANETS
    Tapped$ = "TAP"
  END IF
END FUNCTION

FUNCTION Today&
  d$ = DATE$                    ' Such as 12-31-2026
  Today& = DayOf&(VAL(MID$(d$, 7, 4)), VAL(LEFT$(d$, 2)), VAL(MID$(d$, 4, 2)))
END FUNCTION
