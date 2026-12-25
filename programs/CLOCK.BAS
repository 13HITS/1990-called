' Title: Clock
' Kind: Tools
' About: A large clock with hands and digits, a stopwatch and an alarm.
' Keys: Space: stopwatch. Enter: lap or reset. Arrows set the alarm, A switches it. H: 12 or 24 hours. Esc ends.
' Touch: Tap the stopwatch, below it for a lap or zero, the alarm to switch it, or the time for 12 hours. Buttons: arrows
DEFINT A-Z

' Things to try: other colours, other hands, another tune for the alarm.
CONST LED = 10, GLOW = 1                   ' Segments that are lit, and that aren't
CONST CX = 164, CY = 224, RADIUS = 140     ' The clock with hands
CONST HOURHAND = 12, MINUTEHAND = 15, SECONDHAND = 14
CONST SNOOZE = 5                           ' Minutes of sleep that Space buys
CONST TUNE$ = "MB T160 O4 L16 C E G > C < G E C E G > C < G E"
CONST PI = 3.14159265#

DIM SHARED segments(10)                    ' Which of seven bars each digit has
DIM SHARED shown(30)                       ' What each place shows now
DIM SHARED month$(12), day$(6)
DIM SHARED alarmAt, alarmOn                ' In minutes since midnight
DIM SHARED twelve                          ' Hours up to 12 instead of 24
DIM SHARED lap#(3), laps

FOR i = 0 TO 10: READ segments(i): NEXT
FOR i = 1 TO 12: READ month$(i): NEXT
FOR i = 0 TO 6: READ day$(i): NEXT
DATA 63, 6, 91, 79, 102, 109, 125, 7, 127, 111, 0
DATA January, February, March, April, May, June, July
DATA August, September, October, November, December
DATA Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday

SCREEN 12
PEN ON                                     ' A tap or a click, as a light pen
PALETTE GLOW, 256& * 14                    ' A very dark green
alarmAt = 7 * 60
DrawFace
ShowAlarm 0
ShowWatch 0#, -1

DO
  ' The time, as often as it changes
  t$ = TIME$
  IF t$ <> old$ THEN
    h = VAL(LEFT$(t$, 2)): m = VAL(MID$(t$, 4, 2)): s = VAL(RIGHT$(t$, 2))
    ShowTime h, m, s, old$ = ""
    MoveHands h, m, s, old$ = ""
    IF DATE$ <> oldDate$ THEN oldDate$ = DATE$: ShowDate
    minute = h * 60 + m
    IF minute <> lastMinute AND old$ <> "" THEN
      IF ringing > 0 THEN
        ringing = ringing - 1
        IF ringing = 0 THEN ShowAlarm 0
      END IF
      IF alarmOn AND (minute = alarmAt OR minute = again - 1) THEN
        ringing = 3: again = 0             ' It gives up after 3 minutes
      END IF
    END IF
    lastMinute = minute
    old$ = t$
    IF ringing > 0 THEN
      IF PLAY(0) = 0 THEN PLAY TUNE$       ' Unless the last one still plays
      ShowAlarm 1 + s MOD 2
    END IF
  END IF

  ' The stopwatch
  IF running THEN
    now# = TIMER
    IF now# < began# THEN began# = began# - 86400    ' Midnight has passed
    ShowWatch sum# + now# - began#, 0
  END IF

  k$ = INKEY$
  IF PEN(0) THEN                           ' What a tap means depends on the place
    IF ringing > 0 THEN
      k$ = "TAP"
      IF PEN(7) > 57 AND PEN(6) > 22 AND PEN(6) < 27 THEN k$ = " "
    ELSEIF PEN(1) > 316 THEN
      SELECT CASE PEN(2)
      CASE IS < 194: k$ = "H"
      CASE IS < 270: k$ = " "
      CASE IS < 346: k$ = CHR$(13)
      CASE IS < 450: k$ = "A"
      END SELECT
    END IF
  END IF
  IF ringing > 0 AND k$ <> "" THEN
    again = 0
    IF k$ = " " THEN again = (minute + SNOOZE) MOD 1440 + 1
    ringing = 0
    ShowAlarm 0
    IF again > 0 THEN
      COLOR 14: LOCATE 27, 44: PRINT "Again at "; Clock$(again - 1); SPACE$(10);
    END IF
    k$ = ""
  END IF
  SELECT CASE UCASE$(k$)
  CASE " "
    IF running THEN
      sum# = sum# + TIMER - began#: running = 0
      ShowWatch sum#, 0
      SOUND 500, .5
    ELSE
      began# = TIMER: running = -1
      SOUND 900, .5
    END IF
  CASE CHR$(13)
    IF running THEN
      NewLap sum# + TIMER - began#
      SOUND 1200, .3
    ELSE
      sum# = 0: laps = 0
      ShowWatch 0#, 0
      ShowLaps
    END IF
  CASE CHR$(0) + "K": SetAlarm -60
  CASE CHR$(0) + "M": SetAlarm 60
  CASE CHR$(0) + "H": SetAlarm 1
  CASE CHR$(0) + "P": SetAlarm -1
  CASE "A": alarmOn = NOT alarmOn: again = 0: ShowAlarm 0
  CASE "H": twelve = NOT twelve: ShowTime h, m, s, 0: ShowAlarm 0
  CASE CHR$(27): EXIT DO
  END SELECT
LOOP
SCREEN 0: WIDTH 80, 25
PRINT "It was "; TIME$
END

' One bar of a digit: lit or not
SUB Bar (x1, y1, x2, y2, lit)
  IF lit THEN c = LED ELSE c = GLOW
  LINE (x1, y1)-(x2, y2), c, BF
END SUB

' Minutes since midnight as a time that people read
FUNCTION Clock$ (minutes)
  h = minutes \ 60
  t$ = ":" + RIGHT$(STR$(100 + minutes MOD 60), 2)
  IF twelve THEN
    IF h < 12 THEN t$ = t$ + " AM" ELSE t$ = t$ + " PM"
    h = (h + 11) MOD 12 + 1
  END IF
  Clock$ = LTRIM$(STR$(h)) + t$
END FUNCTION

' A digit of seven bars. PLACE is its number, so that only the bars that
' change have to be drawn. N = 10 shows nothing.
SUB Digit (place, x, y, w, h, n, always)
  was = segments(shown(place))
  now = segments(n)
  IF was = now AND NOT always THEN EXIT SUB
  shown(place) = n
  change = was XOR now
  IF always THEN change = 127
  t = w \ 7 + 1                            ' How thick the bars are
  half = h \ 2
  x2 = x + w - 1: y2 = y + h - 1
  IF change AND 1 THEN Bar x + t + 1, y, x2 - t - 1, y + t - 1, now AND 1
  IF change AND 2 THEN Bar x2 - t + 1, y + 2, x2, y + half - 2, now AND 2
  IF change AND 4 THEN Bar x2 - t + 1, y + half + 2, x2, y2 - 2, now AND 4
  IF change AND 8 THEN Bar x + t + 1, y2 - t + 1, x2 - t - 1, y2, now AND 8
  IF change AND 16 THEN Bar x, y + half + 2, x + t - 1, y2 - 2, now AND 16
  IF change AND 32 THEN Bar x, y + 2, x + t - 1, y + half - 2, now AND 32
  IF change AND 64 THEN Bar x + t + 1, y + half - t \ 2, x2 - t - 1, y + half + (t - 1) \ 2, now AND 64
END SUB

SUB DrawFace
  COLOR 11: LOCATE 1, 2: PRINT "CLOCK";
  LINE (0, 20)-(639, 20), 3
  LINE (0, 456)-(639, 456), 3
  COLOR 7: LOCATE 30, 2
  KeyLine "~Space~ stopwatch  ~Enter~ lap, reset  ~Arrows~ alarm  ~A~ on, off  ~H~ 12/24  ~Esc~ end"

  CIRCLE (CX, CY), RADIUS + 6, 3
  CIRCLE (CX, CY), RADIUS + 2, 3
  PAINT (CX, CY - RADIUS - 4), 3, 3
  DIM picture(80)
  FOR i = 1 TO 60
    a# = i * PI / 30
    IF i MOD 5 = 0 THEN
      FOR j = -1 TO 1                      ' The mark of an hour is thicker
        LINE (CX + SIN(a# + j * .008) * (RADIUS - 4), CY - COS(a# + j * .008) * (RADIUS - 4))-(CX + SIN(a# + j * .008) * (RADIUS - 14), CY - COS(a# + j * .008) * (RADIUS - 14)), 15
      NEXT
      ' Its number is printed in a corner first, as PRINT knows only whole columns
      t$ = LTRIM$(STR$(i \ 5))
      COLOR 15: LOCATE 28, 1: PRINT t$;
      GET (0, 432)-(LEN(t$) * 8 - 1, 447), picture
      PUT (CX + SIN(a#) * (RADIUS - 26) - LEN(t$) * 4, CY - COS(a#) * (RADIUS - 26) - 8), picture, PSET
    ELSE
      PSET (CX + SIN(a#) * (RADIUS - 5), CY - COS(a#) * (RADIUS - 5)), 7
      PSET (CX + SIN(a#) * (RADIUS - 6), CY - COS(a#) * (RADIUS - 6)), 7
    END IF
  NEXT
  LOCATE 28, 1: PRINT "  ";

  LINE (330, 208)-(632, 336), 3, B
  COLOR 11: LOCATE 14, 44: PRINT " Stopwatch ";
  LINE (330, 360)-(632, 440), 3, B
  LOCATE 23, 44: PRINT " Alarm ";
  FOR i = 0 TO 1                           ' The points between the digits
    LINE (448, 72 + i * 30)-(455, 79 + i * 30), LED, BF
    LINE (377, 239 + i * 12)-(380, 242 + i * 12), LED, BF
    LINE (443, 239 + i * 12)-(446, 242 + i * 12), LED, BF
  NEXT
  LINE (509, 257)-(512, 260), LED, BF
END SUB

' One hand, or its shadow if the colour is 0
SUB Hand (turn#, size, thick, c)
  sx# = SIN(turn# * 2 * PI): sy# = -COS(turn# * 2 * PI)
  LINE (CX - sx# * 12, CY - sy# * 12)-(CX + sx# * size, CY + sy# * size), c
  IF thick = 0 THEN EXIT SUB
  FOR i = -thick TO thick
    x = CX - sy# * i: y = CY + sx# * i
    FOR j = 0 TO 1                         ' The second line fills the holes
      LINE (x + j - sx# * 12, y - sy# * 12)-(x + j + sx# * size * .7, y + sy# * size * .7), c
      LINE (x + j + sx# * size * .7, y + sy# * size * .7)-(CX + sx# * size, CY + sy# * size), c
    NEXT
  NEXT
END SUB

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyLine (t$)
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 14 ELSE COLOR 7
      PRINT c$;
    END IF
  NEXT
END SUB

SUB MoveHands (h, m, s, first) STATIC
  IF NOT first THEN
    Hand oldS# / 60, 96, 0, 0
    Hand oldM# / 60, 92, 3, 0
    Hand oldH# / 12, 62, 4, 0
  END IF
  oldS# = s: oldM# = m + s / 60: oldH# = h MOD 12 + m / 60
  Hand oldH# / 12, 62, 4, HOURHAND
  Hand oldM# / 60, 92, 3, MINUTEHAND
  Hand oldS# / 60, 96, 0, SECONDHAND
  CIRCLE (CX, CY), 4, SECONDHAND
  PAINT (CX, CY), SECONDHAND, SECONDHAND
END SUB

' Keeps the time of a lap. The last three stay on the screen.
SUB NewLap (total#)
  IF laps >= 3 THEN lap#(1) = lap#(2): lap#(2) = lap#(3)
  laps = laps + 1
  IF laps > 3 THEN lap#(3) = total# ELSE lap#(laps) = total#
  ShowLaps
END SUB

SUB SetAlarm (change)
  alarmAt = (alarmAt + change + 1440) MOD 1440
  alarmOn = -1
  ShowAlarm 0
END SUB

' RINGS: 0 is quiet, 1 and 2 flash in turn
SUB ShowAlarm (rings)
  IF rings = 1 THEN c = 12 ELSE c = 3
  LINE (330, 360)-(632, 440), c, B
  COLOR 11: LOCATE 23, 44: PRINT " Alarm ";
  LOCATE 25, 44
  COLOR 15: PRINT Clock$(alarmAt); "   ";
  IF alarmOn THEN COLOR 10: PRINT "is on       ";  ELSE COLOR 8: PRINT "is off      ";
  LOCATE 27, 44
  IF rings > 0 THEN
    COLOR 11 + rings
    PRINT "Wake up! Any key stops it.";
    COLOR 15: LOCATE 25, 60: PRINT "Space:"; SNOOZE; "minutes";
  ELSE
    COLOR 7
    PRINT CHR$(27); " "; CHR$(26); " hours   "; CHR$(24); " "; CHR$(25); " minutes       ";
    LOCATE 25, 64: PRINT SPACE$(14);
  END IF
END SUB

SUB ShowDate
  m = VAL(LEFT$(DATE$, 2)): d = VAL(MID$(DATE$, 4, 2)): y = VAL(RIGHT$(DATE$, 4))
  mm = m: yy = y                           ' The rule for the weekday counts
  IF mm < 3 THEN mm = mm + 12: yy = yy - 1 '   January with the year before
  w = (d + (13 * (mm + 1)) \ 5 + yy + yy \ 4 - yy \ 100 + yy \ 400 + 6) MOD 7
  t$ = day$(w) + ", " + month$(m) + STR$(d) + "," + STR$(y)
  COLOR 15
  LOCATE 11, 42: PRINT SPACE$(38);
  LOCATE 11, 61 - LEN(t$) \ 2: PRINT t$;
END SUB

SUB ShowLaps
  first = laps - 2
  IF first < 1 THEN first = 1
  FOR i = 1 TO 3
    LOCATE 17 + i, 44
    IF i <= laps THEN
      n = first + i - 1
      before# = 0
      IF i > 1 THEN before# = lap#(i - 1)
      COLOR 7: PRINT USING "Lap ###  "; n;
      COLOR 15: PRINT USING "######.## s"; lap#(i);
      IF i > 1 THEN COLOR 10: PRINT USING "  +####.##"; lap#(i) - before#;  ELSE PRINT SPACE$(10);
    ELSE
      PRINT SPACE$(32);
    END IF
  NEXT
END SUB

SUB ShowTime (h, m, s, always)
  hh = h: t$ = "  "
  IF twelve THEN
    hh = (h + 11) MOD 12 + 1
    IF h < 12 THEN t$ = "AM" ELSE t$ = "PM"
  END IF
  tens = hh \ 10
  IF twelve AND tens = 0 THEN tens = 10    ' No zero in front: 7:05 and not 07:05
  Digit 1, 330, 44, 48, 94, tens, always
  Digit 2, 388, 44, 48, 94, hh MOD 10, always
  Digit 3, 466, 44, 48, 94, m \ 10, always
  Digit 4, 524, 44, 48, 94, m MOD 10, always
  Digit 5, 584, 94, 22, 44, s \ 10, always
  Digit 6, 612, 94, 22, 44, s MOD 10, always
  COLOR 10: LOCATE 4, 74: PRINT t$;
END SUB

' The stopwatch. ALWAYS draws every bar, for the first time.
SUB ShowWatch (seconds#, always)
  t& = INT(seconds# * 100)
  Digit 7, 350, 226, 22, 40, (t& \ 360000) MOD 10, always
  Digit 8, 388, 226, 22, 40, (t& \ 60000) MOD 6, always
  Digit 9, 416, 226, 22, 40, (t& \ 6000) MOD 10, always
  Digit 10, 454, 226, 22, 40, (t& \ 1000) MOD 6, always
  Digit 11, 482, 226, 22, 40, (t& \ 100) MOD 10, always
  Digit 12, 520, 226, 22, 40, (t& \ 10) MOD 10, always
  Digit 13, 548, 226, 22, 40, t& MOD 10, always
END SUB
