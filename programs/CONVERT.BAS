' Title: Unit Converter
' Kind: Tools
' About: Type a number once and read it in every other unit.
' Keys: Type a number. Up and Down choose its unit, Left and Right the kind. Esc ends.
' Touch: Type a number. Tap another unit to go on from there, or a name at the top for its units. Buttons: keyboard
DEFINT A-Z

' Things to try: a unit of your own. Add it to the DATA at the end, with how
' many of the first unit of its kind go into it, and add 1 to the count.
CONST DESK = 0, FRAME = 2, BAR = 2         ' Colours
CONST TOPROW = 6, ROWS = 14                ' Where the units are
CONST POINTCOL = 54                        ' The column of the decimal points
CONST KINDS = 8

TYPE UnitType
  full AS STRING * 22
  sign AS STRING * 5
  size AS DOUBLE                           ' How many basic units it has
  zero AS DOUBLE                           ' Where it begins (for temperatures)
END TYPE

DIM SHARED kind$(KINDS), units(KINDS), unit(KINDS, ROWS) AS UnitType
DIM SHARED things(KINDS), thing$(KINDS, 14), thingSize#(KINDS, 14)
DIM SHARED typed$                          ' The number as it is typed

FOR k = 1 TO KINDS
  READ kind$(k), units(k)
  FOR u = 1 TO units(k)
    READ unit(k, u).full, unit(k, u).sign, unit(k, u).size, unit(k, u).zero
  NEXT
  READ things(k)
  FOR i = 1 TO things(k): READ thing$(k, i), thingSize#(k, i): NEXT
NEXT

SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click arrives as the touch of a light pen
kind = 1: chosen = 1
DrawDesk
ShowKinds kind
typed$ = "5": fresh = -1                   ' FRESH: the next digit starts anew
DO
  amount# = VAL(typed$) * unit(kind, chosen).size + unit(kind, chosen).zero
  ShowUnits kind, chosen, amount#
  ShowThing kind, amount#
  LOCATE TOPROW + chosen - 1, PointAt(typed$) + LEN(typed$), 1
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      row = PEN(6): u = row - TOPROW + 1
      IF row > 22 THEN
        k$ = KeyTapped$
      ELSEIF row < 5 THEN
        k = KindTapped
        IF k <> kind THEN kind = k - 1: k$ = CHR$(0) + "M"   ' Goes to the one before, and on from there
      ELSEIF u > 0 AND u <= units(kind) AND u <> chosen THEN
        chosen = u - 1: k$ = CHR$(0) + "P"
      END IF
    END IF
  LOOP WHILE k$ = ""
  LOCATE , , 0

  SELECT CASE k$
  CASE CHR$(0) + "H", CHR$(0) + "P"        ' Up and Down
    IF k$ = CHR$(0) + "H" THEN chosen = chosen - 1 ELSE chosen = chosen + 1
    IF chosen < 1 THEN chosen = units(kind)
    IF chosen > units(kind) THEN chosen = 1
    x# = (amount# - unit(kind, chosen).zero) / unit(kind, chosen).size
    typed$ = Show$(x#, 0)                  ' What is measured stays the same
    fresh = -1
  CASE CHR$(0) + "K", CHR$(0) + "M"        ' Left and Right
    IF k$ = CHR$(0) + "K" THEN kind = kind - 1 ELSE kind = kind + 1
    IF kind < 1 THEN kind = KINDS
    IF kind > KINDS THEN kind = 1
    chosen = 1
    IF kind$(kind) = "Temperature" THEN typed$ = "20" ELSE typed$ = "1"
    fresh = -1
    ShowKinds kind
  CASE "0" TO "9"
    IF fresh OR typed$ = "0" THEN typed$ = ""
    IF typed$ = "-0" THEN typed$ = "-"
    IF LEN(typed$) < 14 THEN typed$ = typed$ + k$ ELSE BEEP
    fresh = 0
  CASE ".", ","
    IF fresh THEN typed$ = "0"
    IF typed$ = "-" THEN typed$ = "-0"
    IF INSTR(typed$, ".") = 0 AND LEN(typed$) < 14 THEN typed$ = typed$ + "."
    fresh = 0
  CASE "-"
    IF LEFT$(typed$, 1) = "-" THEN typed$ = MID$(typed$, 2) ELSE typed$ = "-" + typed$
    IF fresh THEN typed$ = "-": fresh = 0
  CASE CHR$(8)
    IF fresh THEN typed$ = "0"
    typed$ = LEFT$(typed$, LEN(typed$) - 1)
    IF typed$ = "" THEN typed$ = "0"
    fresh = 0
  CASE CHR$(0) + "S", "c", "C"             ' Delete
    typed$ = "0": fresh = 0
  CASE CHR$(27)
    EXIT DO
  END SELECT
LOOP
COLOR 7, 0: CLS
PRINT "Goodbye."
END

' Each kind has its name and its units: name, sign, size, and where it begins.
' Then come some things to compare with, the smallest first.
DATA Length, 11
DATA Meter, m, 1, 0, Kilometer, km, 1000, 0, Centimeter, cm, .01, 0
DATA Millimeter, mm, .001, 0, Mile, mi, 1609.344, 0, Yard, yd, .9144, 0
DATA Foot, ft, .3048, 0, Inch, in, .0254, 0, Nautical mile, nmi, 1852, 0
DATA Astronomical unit, au, 149597870700, 0, Light-year, ly, 9460730472580800, 0
DATA 13, a grain of sand, .0005, a bee, .015, a new pencil, .19, the height of a door, 2
DATA a blue whale, 25, a soccer field, 105, the Eiffel Tower, 330
DATA Mount Everest, 8849, a marathon, 42195, "the Moon's width", 3474800
DATA the way around the Earth, 40075000, the way to the Moon, 384400000
DATA the way to the Sun, 149597870700

DATA Weight, 10
DATA Kilogram, kg, 1, 0, Gram, g, .001, 0, Milligram, mg, .000001, 0
DATA Tonne, t, 1000, 0, Pound, lb, .45359237, 0, Ounce, oz, .028349523125, 0
DATA Stone, st, 6.35029318, 0, US ton, ton, 907.18474, 0
DATA UK ton, ton, 1016.0469088, 0, Carat, ct, .0002, 0
DATA 12, a raindrop, .00003, a mouse, .02, an egg, .06, a loaf of bread, .75
DATA a cat, 4.5, a grown person, 70, a horse, 500, a small car, 1200
DATA an elephant, 5000, a blue whale, 140000, the Great Pyramid, 5900000000
DATA the Moon, 7.35E22

DATA Temperature, 5
DATA Celsius, C, 1, 273.15, Fahrenheit, F, .5555555555555556, 255.3722222222222
DATA Kelvin, K, 1, 0, Rankine, R, .5555555555555556, 0, Reaumur, Re, 1.25, 273.15
DATA 14, the coldest that there is, 0, liquid nitrogen, 77.35
DATA the coldest day on Earth, 183.95, a freezer, 255.15, melting ice, 273.15
DATA a day in early spring, 283.15, a warm room, 294.15, a hot summer day, 306.15
DATA your own body, 310.15, a very hot bath, 315.15, boiling water, 373.15
DATA a hot oven, 493.15, melting iron, 1811, the face of the Sun, 5772

DATA Volume, 14
DATA Liter, l, 1, 0, Deciliter, dl, .1, 0, Milliliter, ml, .001, 0
DATA Cubic meter, m3, 1000, 0, US gallon, gal, 3.785411784, 0
DATA US quart, qt, .946352946, 0, US pint, pt, .473176473, 0
DATA US cup, cup, .2365882365, 0, US fluid ounce, floz, .0295735295625, 0
DATA US tablespoon, tbsp, .01478676478125, 0, US teaspoon, tsp, .00492892159375, 0
DATA UK gallon, gal, 4.54609, 0, UK pint, pt, .56826125, 0
DATA Barrel of oil, bbl, 158.987294928, 0
DATA 8, a raindrop, .00003, a wine glass, .15, a big mug, .35, a bucket, 10
DATA a bathtub, 150, a tank truck, 30000, an Olympic pool, 2500000
DATA Loch Ness, 7400000000000

DATA Speed, 7
DATA Meter per second, m/s, 1, 0, Kilometer per hour, km/h, .2777777777777778, 0
DATA Mile per hour, mph, .44704, 0, Knot, kn, .5144444444444444, 0
DATA Foot per second, ft/s, .3048, 0, Sound in air at 20 C, Mach, 343, 0
DATA Light, c, 299792458, 0
DATA 9, a snail, .013, a walk, 1.4, a bicycle, 5.5, a champion sprinter, 10.4
DATA a cheetah, 29, an airliner, 250, a rifle bullet, 900
DATA a satellite, 7700, light, 299792458

DATA Time, 10
DATA Second, s, 1, 0, Millisecond, ms, .001, 0, Minute, min, 60, 0
DATA Hour, h, 3600, 0, Day, d, 86400, 0, Week, wk, 604800, 0
DATA Month (30.44 days), mo, 2629746, 0, Year (365.24 days), yr, 31556952, 0
DATA Decade, "", 315569520, 0, Century, "", 3155695200, 0
DATA 9, a blink of an eye, .15, a heartbeat, .8, boiling an egg, 360
DATA a feature film, 6300, "a good night's sleep", 28800, a trip to the Moon, 259200
DATA a long life, 2700000000, the age of the pyramids, 142000000000
DATA the age of the Earth, 1.433E17

DATA Area, 9
DATA Square meter, m2, 1, 0, Square kilometer, km2, 1000000, 0
DATA Hectare, ha, 10000, 0, Square centimeter, cm2, .0001, 0
DATA Square mile, mi2, 2589988.110336, 0, Acre, ac, 4046.8564224, 0
DATA Square yard, yd2, .83612736, 0, Square foot, ft2, .09290304, 0
DATA Square inch, in2, .00064516, 0
DATA 9, a postage stamp, .0006, a sheet of paper, .0624, a bed, 2
DATA a tennis court, 260.9, a soccer field, 7140, Central Park, 3410000
DATA Iceland, 103000000000, Africa, 30370000000000, the whole Earth, 5.1E14

DATA Data, 10
DATA Byte, B, 1, 0, Bit, bit, .125, 0, Kilobyte (1000), kB, 1000, 0
DATA Kilobyte (1024), KiB, 1024, 0, Megabyte (million), MB, 1000000, 0
DATA Megabyte (1024 KiB), MiB, 1048576, 0, Gigabyte (billion), GB, 1000000000, 0
DATA Gigabyte (1024 MiB), GiB, 1073741824, 0, Terabyte (trillion), TB, 1000000000000, 0
DATA Terabyte (1024 GiB), TiB, 1099511627776, 0
DATA 7, one letter, 1, this screen, 4000, a floppy disk, 1474560
DATA a photo, 4000000, a compact disc, 700000000, a DVD, 4700000000
DATA a big hard disk, 8000000000000

SUB DrawDesk
  COLOR 7, DESK: CLS
  COLOR 0, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "CONVERT";
  LOCATE 1, 31: PRINT "One number, all units";
  COLOR FRAME, DESK
  LOCATE 5, 1: PRINT CHR$(218); STRING$(78, 196); CHR$(191);
  FOR row = TOPROW TO TOPROW + ROWS - 1
    LOCATE row, 1: PRINT CHR$(179);
    LOCATE row, 80: PRINT CHR$(179);
  NEXT
  LOCATE row, 1: PRINT CHR$(192); STRING$(78, 196); CHR$(217);
  COLOR 0, BAR
  LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  KeyLine "~0-9 . -~ number   ~" + CHR$(24) + " " + CHR$(25) + "~ its unit   ~" + CHR$(27) + " " + CHR$(26) + "~ another kind   ~Backspace~ undo   ~Esc~ end"
END SUB

' The key that the bottom line names where it was tapped, or to the left of that. Its names are the bright words.
FUNCTION KeyTapped$
  c = PEN(7) + 1
  DO
    c = c - 1
    IF c < 2 THEN EXIT FUNCTION
  LOOP UNTIL (SCREEN(25, c, 1) AND 15) > 13 AND SCREEN(25, c) <> 32
  DO WHILE SCREEN(25, c - 1) <> 32: c = c - 1: LOOP
  DO WHILE SCREEN(25, c) <> 32: t$ = t$ + CHR$(SCREEN(25, c)): c = c + 1: LOOP
  SELECT CASE t$
  CASE CHR$(24): KeyTapped$ = CHR$(0) + "H"
  CASE CHR$(25): KeyTapped$ = CHR$(0) + "P"
  CASE CHR$(27): KeyTapped$ = CHR$(0) + "K"
  CASE CHR$(26): KeyTapped$ = CHR$(0) + "M"
  CASE "Backspace": KeyTapped$ = CHR$(8)
  END SELECT
END FUNCTION

' The kind of units whose name was tapped at the top
FUNCTION KindTapped
  FOR k = 1 TO KINDS: size = size + LEN(kind$(k)) + 3: NEXT
  c = 41 - size \ 2
  FOR k = 1 TO KINDS - 1
    c = c + LEN(kind$(k)) + 3
    IF PEN(7) < c THEN EXIT FOR
  NEXT
  KindTapped = k
END FUNCTION

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyLine (t$)
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 15 ELSE COLOR 0
      PRINT c$;
    END IF
  NEXT
END SUB

' The column where a number starts, so that all decimal points are in line
FUNCTION PointAt (t$)
  i = 1
  DO WHILE i <= LEN(t$) AND INSTR("-,0123456789", MID$(t$, i, 1)) > 0
    i = i + 1
  LOOP
  PointAt = POINTCOL - i
END FUNCTION

' A number with ten digits that count, and with commas between the thousands
FUNCTION Show$ (x#, commas)
  y# = x#
  IF y# <> 0 THEN
    e = INT(LOG(ABS(y#)) / LOG(10#))
    IF e < 10 AND e > -13 THEN
      scale# = 10# ^ (9 - e)
      y# = SGN(y#) * INT(ABS(y#) * scale# + .5#) / scale#
    ELSEIF e < 15 AND e > 0 THEN
      y# = SGN(y#) * INT(ABS(y#) + .5#)
    ELSE                                   ' Written as 1.234567891E+20
      scale# = 10# ^ e
      t$ = LTRIM$(STR$(INT(y# / scale# * 1000000000# + .5#) / 1000000000#))
      IF e > 0 THEN t$ = t$ + "E+" ELSE t$ = t$ + "E-"
      Show$ = t$ + LTRIM$(STR$(ABS(e)))
      EXIT FUNCTION
    END IF
  END IF
  t$ = LTRIM$(STR$(y#))
  IF LEFT$(t$, 1) = "." THEN t$ = "0" + t$
  IF LEFT$(t$, 2) = "-." THEN t$ = "-0" + MID$(t$, 2)
  i = INSTR(t$, "D")
  IF i > 0 THEN MID$(t$, i, 1) = "E": commas = 0
  IF commas THEN
    i = INSTR(t$, ".")
    IF i = 0 THEN i = LEN(t$) + 1
    first = 1
    IF y# < 0 THEN first = 2
    DO WHILE i - 3 > first
      i = i - 3
      t$ = LEFT$(t$, i - 1) + "," + MID$(t$, i)
    LOOP
  END IF
  Show$ = t$
END FUNCTION

SUB ShowKinds (kind)
  FOR k = 1 TO KINDS: size = size + LEN(kind$(k)) + 3: NEXT
  LOCATE 3, 41 - size \ 2
  FOR k = 1 TO KINDS
    IF k = kind THEN COLOR 15, FRAME ELSE COLOR 7, DESK
    PRINT " "; kind$(k); " ";
    COLOR 7, DESK: PRINT " ";
  NEXT
  FOR row = TOPROW TO TOPROW + ROWS - 1
    LOCATE row, 2: PRINT SPACE$(78);
  NEXT
END SUB

' Something that everybody knows, to give the number a meaning
SUB ShowThing (kind, amount#)
  COLOR 7, DESK
  LOCATE 22, 1: PRINT SPACE$(80);
  LOCATE 22, 4
  IF kind$(kind) = "Temperature" THEN
    IF amount# < -.0000001# THEN
      COLOR 12: PRINT "Nothing can be colder than -273.15 C, which is 0 K.";
      EXIT SUB
    END IF
    best = 1
    FOR i = 2 TO things(kind)
      IF ABS(amount# - thingSize#(kind, i)) < ABS(amount# - thingSize#(kind, best)) THEN best = i
    NEXT
    PRINT "The nearest thing that you know: ";
    COLOR 14: PRINT thing$(kind, best);
  ELSEIF amount# > 0 THEN
    best = 1
    FOR i = 2 TO things(kind)
      IF thingSize#(kind, i) <= amount# THEN best = i
    NEXT
    ratio# = amount# / thingSize#(kind, best)
    PRINT "That is ";
    COLOR 14
    IF ratio# < .01 THEN
      PRINT "far less than "; thing$(kind, best);
    ELSEIF ratio# > 1000000 THEN
      PRINT "far more than "; thing$(kind, best);
    ELSE
      IF ratio# >= 100 THEN
        t$ = Show$(INT(ratio# + .5#), -1)
      ELSEIF ratio# >= 10 THEN
        t$ = Show$(INT(ratio# * 10 + .5#) / 10, 0)
      ELSE
        t$ = Show$(INT(ratio# * 100 + .5#) / 100, 0)
      END IF
      IF t$ = "1" THEN PRINT "just like ";  ELSE PRINT t$; " times ";
      PRINT thing$(kind, best);
    END IF
  END IF
END SUB

SUB ShowUnits (kind, chosen, amount#)
  FOR u = 1 TO units(kind)
    row = TOPROW + u - 1
    IF u = chosen THEN
      COLOR 15, FRAME: t$ = typed$
    ELSE
      COLOR 7, DESK
      t$ = Show$((amount# - unit(kind, u).zero) / unit(kind, u).size, -1)
    END IF
    LOCATE row, 2: PRINT SPACE$(78);
    LOCATE row, 5: PRINT unit(kind, u).full;
    LOCATE row, 28: PRINT unit(kind, u).sign;
    IF u <> chosen THEN COLOR 10
    LOCATE row, PointAt(t$): PRINT t$;
  NEXT
END SUB
