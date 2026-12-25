' Title: Waves
' Kind: Science
' About: Two stones in a pond: where their rings meet, a pattern appears.
' Keys: Up/Down pick a setting, Left/Right change it, Enter one source or two, Space holds, Esc ends.
' Touch: Drag a source up or down, or tap a setting and change it with the arrows. Buttons: left, right, enter, space
'
' The water moves, but no dot of it is ever drawn twice. Each dot gets a colour
' that stands for how high its wave goes and where in its swing it is. After that
' only the palette changes, 25 times a second.
'
' Things to try: other water in SUB MixColors, a faster SWING, or sources
' that stand somewhere else (SOURCEX).
DEFINT A-Z
CONST PI = 3.141593
CONST WIDE = 256, TOP = 10, HIGH = 128  ' The tank
CONST SOURCEX = 40, MIDDLE = 74         ' The sources stand above each other
CONST PHASES = 30               ' Steps in one swing of the water
CONST LEVELS = 7                ' Steps in height, from calm to wild
CONST SWING = 1                 ' Steps that it moves on for each picture
CONST BLACK = 0, WHITE = 241, GOLD = 242, SOFT = 243, AQUA = 244, DARK = 245
CONST SETTINGS = 4

DIM SHARED spacing, wavelength, late, look, two, picked
DIM SHARED shade&(LEVELS, PHASES - 1)
DIM SHARED across!(WIDE)        ' The square of the distance from SOURCEX

spacing = 48                    ' In pixels, like the wavelength
wavelength = 14
late = 0                        ' Quarters of a wave that the upper one is late
look = 1                        ' 1 the waves, 2 how strong they are
two = -1                        ' -1 two sources, 0 one
picked = 1
FOR x = 0 TO WIDE - 1
  across!(x) = (x - SOURCEX) * 1! * (x - SOURCEX)
NEXT

SCREEN 13
PEN ON                          ' A finger or the mouse, as a light pen
MixColors
COLOR GOLD: LOCATE 1, 1: PRINT "WAVES";
COLOR SOFT: LOCATE 1, 33: PRINT "Strength";
ShowSettings
ShowLesson
rowsDone = 0
moment = 0

DO
  t# = TIMER
  ' The picture is made row by row, first every eighth row and then those between
  FOR i = 1 TO 6
    IF rowsDone < HIGH THEN
      pass = rowsDone \ (HIGH \ 8)
      y = (rowsDone MOD (HIGH \ 8)) * 8 + VAL(MID$("04261537", pass + 1, 1))
      DrawRow TOP + y
      rowsDone = rowsDone + 1
      IF rowsDone = HIGH THEN DrawSources
    END IF
  NEXT
  IF NOT held THEN moment = (moment + SWING) MOD PHASES
  Swing2 moment

  DO
    k$ = INKEY$
    IF PEN(0) THEN
      IF PEN(2) > 156 THEN      ' The nearest setting
        picked = Within(PEN(6) - 20, 1, SETTINGS)
        k$ = "TAP"
      ELSEIF PEN(1) < WIDE AND PEN(2) < TOP + HIGH + 4 THEN
        moving = -1             ' Where there is no source yet, it puts one
        IF PEN(2) > MIDDLE AND NOT two THEN two = -1: rowsDone = 0: k$ = "TAP"
      END IF
    END IF
    IF moving THEN              ' The nearer source goes with the finger, and the other one
      moving = PEN(3)           ' keeps as far from the middle
      apart = Within((ABS(PEN(5) - MIDDLE) \ 2) * 4, 4, 112)
      IF apart <> spacing THEN spacing = apart: picked = 1: rowsDone = 0: DrawSources: k$ = "TAP"
    END IF
  LOOP UNTIL k$ <> "" OR ABS(TIMER - t#) >= .04
  change = 0
  SELECT CASE k$
    CASE CHR$(0) + "H": picked = picked - 1: IF picked < 1 THEN picked = SETTINGS
    CASE CHR$(0) + "P": picked = picked + 1: IF picked > SETTINGS THEN picked = 1
    CASE CHR$(0) + "K": change = -1
    CASE CHR$(0) + "M": change = 1
    CASE CHR$(13): two = NOT two: rowsDone = 0
    CASE " ": held = NOT held
  END SELECT
  IF change <> 0 THEN
    SELECT CASE picked
      CASE 1: spacing = Within(spacing + change * 4, 4, 112): rowsDone = 0
      CASE 2: wavelength = Within(wavelength + change, 6, 40): rowsDone = 0
      CASE 3: late = (late + change + 4) MOD 4: rowsDone = 0
      CASE 4: look = 3 - look
    END SELECT
  END IF
  IF k$ <> "" THEN ShowSettings: ShowLesson
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "The water is calm again."
END

SUB DrawRow (y)
  ' For each dot: how many waves is it from either source?
  up! = (y - MIDDLE + spacing / 2) ^ 2
  down! = (y - MIDDLE - spacing / 2) ^ 2
  FOR x = 0 TO WIDE - 1
    waves1! = SQR(across!(x) + up!) / wavelength + late / 4
    IF two THEN
      waves2! = SQR(across!(x) + down!) / wavelength
      height! = COS(PI * (waves1! - waves2!))   ' 1: in step, 0: they cancel
      phase! = (waves1! + waves2!) / 2
      IF height! < 0 THEN height! = -height!: phase! = phase! + .5
    ELSE
      height! = .5
      phase! = waves1!
    END IF
    p = INT(phase! * PHASES) MOD PHASES
    PSET (x, y), 1 + CINT(height! * LEVELS) * PHASES + p
  NEXT
  ' The strength at the right edge of the tank goes with the height squared
  long1 = height! * height! * 56
  LINE (262, y)-(319, y), BLACK
  LINE (262, y)-(262 + long1, y), GOLD
  PSET (260, y), DARK
END SUB

SUB DrawSources
  LINE (SOURCEX - 1, MIDDLE - spacing / 2 - 1)-STEP(2, 2), WHITE, BF
  IF two THEN LINE (SOURCEX - 1, MIDDLE + spacing / 2 - 1)-STEP(2, 2), WHITE, BF
END SUB

SUB MixColors
  ' Red + 256 * green + 65536 * blue, each from 0 to 63
  PALETTE WHITE, 65536 * 63 + 256& * 63 + 63
  PALETTE GOLD, 65536 * 20 + 256& * 52 + 63
  PALETTE SOFT, 65536 * 48 + 256& * 42 + 38
  PALETTE AQUA, 65536 * 58 + 256& * 56 + 24
  PALETTE DARK, 65536 * 26 + 256& * 18 + 14
  FOR level = 0 TO LEVELS
    FOR p = 0 TO PHASES - 1
      h! = level / LEVELS * COS(2 * PI * p / PHASES)    ' From -1 to 1
      IF h! > 0 THEN            ' From sea blue up to white foam
        red = 2 + 58 * h! * h!
        green = 22 + 41 * h!
        blue = 40 + 23 * h!
      ELSE                      ' And down to the dark
        red = 2 + 2 * h!
        green = 22 + 20 * h!
        blue = 40 + 28 * h!
      END IF
      shade&(level, p) = 65536 * blue + 256& * green + red
    NEXT
  NEXT
END SUB

SUB ShowLesson
  COLOR AQUA
  a$ = "One source makes even rings."
  b$ = "Enter puts the other one back."
  IF two THEN
    ' Water is calm where one way is half a wave longer than the other, or 1.5,
    ' or 2.5... No way can be longer by more than the spacing.
    calm = 0
    FOR half = -39 TO 39 STEP 2
      IF ABS(half / 2 - late / 4) * wavelength < spacing THEN calm = calm + 1
    NEXT
    a$ = "Crest upon crest: the water is wild."
    IF calm = 1 THEN
      b$ = "On 1 line crest meets trough: calm."
    ELSE
      b$ = "On" + STR$(calm) + " lines crest meets trough: calm."
    END IF
    IF calm = 0 THEN a$ = "So near each other they work as one": b$ = "source. There are no calm lines."
  END IF
  LOCATE 19, 2: PRINT LEFT$(a$ + SPACE$(38), 38);
  LOCATE 20, 2: PRINT LEFT$(b$ + SPACE$(38), 38);
END SUB

SUB ShowSettings
  FOR i = 1 TO SETTINGS
    IF i = picked THEN COLOR GOLD ELSE COLOR SOFT
    LOCATE 20 + i, 1
    IF i = picked THEN PRINT CHR$(16);  ELSE PRINT " ";
    SELECT CASE i
      CASE 1: PRINT USING "Spacing     ###  = ##.# waves"; spacing; spacing / wavelength;
      CASE 2: PRINT USING "Wavelength  ###"; wavelength;
      CASE 3
        PRINT "Upper one    ";
        SELECT CASE late
          CASE 0: PRINT "in step          ";
          CASE 1: PRINT "1/4 wave late    ";
          CASE 2: PRINT "1/2 wave late    ";
          CASE 3: PRINT "3/4 wave late    ";
        END SELECT
      CASE 4
        PRINT "Look at      ";
        IF look = 1 THEN PRINT "the waves   ";  ELSE PRINT "the strength";
    END SELECT
  NEXT
  COLOR SOFT: LOCATE 25, 2
  PRINT CHR$(24); CHR$(25); CHR$(27); CHR$(26); " set  Enter 1 or 2  Space hold  Esc";
END SUB

SUB Swing2 (moment)
  ' Moves the water on, by giving each colour the shade of the next moment
  FOR level = 0 TO LEVELS
    first = 1 + level * PHASES
    IF look = 1 THEN
      FOR p = 0 TO PHASES - 1
        PALETTE first + p, shade&(level, (p - moment + PHASES) MOD PHASES)
      NEXT
    ELSE
      strong! = (level / LEVELS) ^ 2
      glow& = 65536 * INT(50 * strong! * strong!) + 256& * INT(56 * strong!) + INT(63 * SQR(strong!))
      FOR p = 0 TO PHASES - 1
        PALETTE first + p, glow&
      NEXT
    END IF
  NEXT
END SUB

FUNCTION Within (n, least, most)
  Within = n
  IF n < least THEN Within = least
  IF n > most THEN Within = most
END FUNCTION
