' Title: Spirals
' Kind: Graphics
' About: A drawing machine that never runs out of patterns.
' Keys: Any key draws the next one. Esc stops.
' Touch: Tap for the next pattern.
' Change the numbers in the DATA lines to make your own.
SCREEN 12: PEN ON
pi = 4 * ATN(1)
DO
  READ big, small, arm
  IF big = 0 THEN RESTORE: READ big, small, arm
  CLS
  turns = small / Gcd(big, small)
  FOR a = 0 TO turns * 2 * pi STEP .04
    b = a * (big - small) / small
    x = 320 + (big - small) * COS(a) + arm * COS(b)
    y = 240 + (big - small) * SIN(a) - arm * SIN(b)
    c = INT(a / pi) MOD 6 + 9
    tap = PEN(0): IF tap THEN EXIT FOR
    IF a = 0 THEN PSET (x, y), c ELSE LINE -(x, y), c
    IF INT(a / .04) MOD 8 = 0 THEN t# = TIMER: DO: LOOP WHILE TIMER < t# + .01
  NEXT
  LOCATE 30, 1: PRINT "Any key for the next one";
  DO: k$ = INKEY$: LOOP WHILE k$ = "" AND tap = 0 AND PEN(0) = 0
LOOP UNTIL k$ = CHR$(27)
DATA 220, 84, 80, 200, 130, 110, 225, 65, 80, 210, 77, 40, 180, 111, 150, 0, 0, 0

FUNCTION Gcd (a, b)
  x = a: y = b
  DO WHILE y > 0
    r = x MOD y: x = y: y = r
  LOOP
  Gcd = x
END FUNCTION
