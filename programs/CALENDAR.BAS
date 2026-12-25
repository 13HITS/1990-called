' Title: Calendar
' Kind: Tools
' About: Any month from 1753 on, with its holidays, moons and weekdays.
' Keys: Left, Right: month. Up, Down: year. + and -: day. Space: today. Enter: type a date. W: week. Esc ends.
' Touch: Tap a day or a holiday, or the left or right of the month's name to turn the page. Buttons: up, down
DEFINT A-Z

' Things to try: add the birthdays of your family to the DATA at the end.
CONST DESK = 3, BAR = 1                    ' The colours around the paper
CONST PAPER = 7, INK = 0, RED = 4          ' The colours of the paper
CONST FIRSTYEAR = 1753, LASTYEAR = 9999    ' Older dates used another calendar
CONST CELL = 8                             ' The width of a day with its frame

TYPE Holiday
  kind AS STRING * 1                       ' F, N or E: see the DATA
  month AS INTEGER
  a AS INTEGER
  b AS INTEGER
  since AS INTEGER
  last AS INTEGER
  full AS STRING * 17
  brief AS STRING * 7
END TYPE

DIM SHARED holidays(60) AS Holiday, known  ' All that the DATA has
DIM SHARED when(30), what$(30), brief$(30), marks    ' Those of this month
DIM SHARED newMoon(3), fullMoon(3), news, fulls      ' The days of its moons
DIM SHARED monthName$(12), dayName$(6)
DIM SHARED startDay                        ' 0: weeks begin on Sunday, 1: Monday

FOR i = 1 TO 12: READ monthName$(i): NEXT
FOR i = 0 TO 6: READ dayName$(i): NEXT
READ kind$
DO UNTIL kind$ = "END"
  known = known + 1
  holidays(known).kind = kind$
  READ holidays(known).month, holidays(known).a, holidays(known).b
  READ holidays(known).since, holidays(known).last
  READ holidays(known).full, holidays(known).brief
  READ kind$
LOOP

SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click arrives as the touch of a light pen
DrawDesk
Today d, m, y
fresh = -1
DO
  IF fresh THEN ShowMonth d, m, y: fresh = 0
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = TapKey$(d, m, y)
  LOOP WHILE k$ = ""
  fresh = -1
  SELECT CASE UCASE$(k$)
  CASE CHR$(0) + "K"                       ' Left
    m = m - 1
    IF m = 0 THEN m = 12: y = y - 1
  CASE CHR$(0) + "M"                       ' Right
    m = m + 1
    IF m = 13 THEN m = 1: y = y + 1
  CASE CHR$(0) + "H": y = y + 1            ' Up
  CASE CHR$(0) + "P": y = y - 1            ' Down
  CASE CHR$(0) + "I": y = y + 10           ' Page up
  CASE CHR$(0) + "Q": y = y - 10           ' Page down
  CASE "+", "=": AnotherDay 1, d, m, y
  CASE "-": AnotherDay -1, d, m, y
  CASE " ", "T": Today d, m, y
  CASE "W": startDay = 1 - startDay
  CASE CHR$(13): TypeDate d, m, y
  CASE "TAP"                               ' It has chosen a day already
  CASE CHR$(27): EXIT DO
  CASE ELSE: fresh = 0
  END SELECT
  IF y < FIRSTYEAR THEN y = FIRSTYEAR: m = 1: d = 1: BEEP
  IF y > LASTYEAR THEN y = LASTYEAR: m = 12: d = 31: BEEP
  IF d > DaysIn(m, y) THEN d = DaysIn(m, y)
LOOP
COLOR 7, 0: CLS
PRINT "It is "; dayName$(WeekDay(DayNumber&(d, m, y))); ", "; monthName$(m); STR$(d); ","; y
END

MonthNames:
DATA January, February, March, April, May, June, July
DATA August, September, October, November, December
DATA Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday

' The holidays. First a letter that says how a day is found, and then the month
' and two numbers:
'   F: the day of the month, 0
'   N: a weekday (0 is Sunday), and which one in the month (5 is the last)
'   E: 0 for the month, the days after Easter, 0
' Then the first and the last year, the name, and a name of 7 letters at most.
' A birthday would be:  DATA F, 5, 17, 0, 1985, 9999, "Anna's birthday", Anna
DATA F, 1, 1, 0, 1753, 9999, "New Year's Day", NewYear
DATA F, 1, 6, 0, 1753, 9999, Epiphany, Epiph.
DATA N, 1, 1, 3, 1986, 9999, M. L. King Day, King
DATA F, 2, 14, 0, 1753, 9999, "Valentine's Day", Hearts
DATA F, 2, 22, 0, 1879, 1970, "Washington's Day", Washin.
DATA N, 2, 1, 3, 1971, 9999, "Presidents' Day", Presid.
DATA F, 3, 8, 0, 1975, 9999, "Women's Day", Women
DATA F, 3, 17, 0, 1753, 9999, "St Patrick's Day", Patrick
DATA F, 4, 1, 0, 1753, 9999, "April Fools' Day", Fools
DATA F, 4, 22, 0, 1970, 9999, Earth Day, Earth
DATA F, 5, 1, 0, 1753, 9999, May Day, May Day
DATA N, 5, 0, 2, 1914, 9999, "Mother's Day", Mothers
DATA F, 5, 30, 0, 1868, 1970, Memorial Day, Memor.
DATA N, 5, 1, 5, 1971, 9999, Memorial Day, Memor.
DATA N, 6, 0, 3, 1910, 9999, "Father's Day", Fathers
DATA F, 6, 19, 0, 2021, 9999, Juneteenth, June 19
DATA F, 7, 4, 0, 1777, 9999, Independence Day, July 4
DATA N, 9, 1, 1, 1894, 9999, Labor Day, Labor
DATA F, 10, 12, 0, 1934, 1970, Columbus Day, Columb.
DATA N, 10, 1, 2, 1971, 9999, Columbus Day, Columb.
DATA F, 10, 31, 0, 1753, 9999, Halloween, Hallow.
DATA F, 11, 1, 0, 1753, 9999, "All Saints' Day", Saints
DATA F, 11, 11, 0, 1919, 1953, Armistice Day, Armist.
DATA F, 11, 11, 0, 1954, 1970, Veterans Day, Veteran
DATA N, 10, 1, 4, 1971, 1977, Veterans Day, Veteran
DATA F, 11, 11, 0, 1978, 9999, Veterans Day, Veteran
DATA N, 11, 4, 5, 1870, 1938, Thanksgiving, Thanks
DATA N, 11, 4, 4, 1939, 1939, Thanksgiving, Thanks
DATA N, 11, 4, 3, 1940, 1941, Thanksgiving, Thanks
DATA N, 11, 4, 4, 1942, 9999, Thanksgiving, Thanks
DATA F, 12, 24, 0, 1753, 9999, Christmas Eve, XmasEve
DATA F, 12, 25, 0, 1753, 9999, Christmas Day, Xmas
DATA F, 12, 26, 0, 1753, 9999, Boxing Day, Boxing
DATA F, 12, 31, 0, 1753, 9999, "New Year's Eve", Eve
DATA E, 0, -47, 0, 1753, 9999, Shrove Tuesday, Shrove
DATA E, 0, -46, 0, 1753, 9999, Ash Wednesday, Ash Wed
DATA E, 0, -7, 0, 1753, 9999, Palm Sunday, Palms
DATA E, 0, -2, 0, 1753, 9999, Good Friday, GoodFri
DATA E, 0, 0, 0, 1753, 9999, Easter Sunday, Easter
DATA E, 0, 1, 0, 1753, 9999, Easter Monday, Easter
DATA E, 0, 39, 0, 1753, 9999, Ascension Day, Ascens.
DATA E, 0, 49, 0, 1753, 9999, Pentecost, Pentec.
DATA END

SUB AddMark (d, t$, brief$)
  IF marks = 30 THEN EXIT SUB
  marks = marks + 1
  i = marks                                ' Keep them in order of the day
  DO WHILE i > 1
    IF when(i - 1) <= d THEN EXIT DO
    when(i) = when(i - 1): what$(i) = what$(i - 1): brief$(i) = brief$(i - 1)
    i = i - 1
  LOOP
  when(i) = d: what$(i) = RTRIM$(t$): brief$(i) = RTRIM$(brief$)
END SUB

SUB AnotherDay (by, d, m, y)
  n& = DayNumber&(d, m, y) + by
  IF n& >= DayNumber&(1, 1, FIRSTYEAR) THEN FromNumber n&, d, m, y
END SUB

SUB Box (top, lft, bottom, rght, t$)
  LOCATE top, lft
  PRINT CHR$(218); STRING$(rght - lft - 1, 196); CHR$(191);
  FOR row = top + 1 TO bottom - 1
    LOCATE row, lft: PRINT CHR$(179); SPACE$(rght - lft - 1); CHR$(179);
  NEXT
  LOCATE bottom, lft
  PRINT CHR$(192); STRING$(rght - lft - 1, 196); CHR$(217);
  LOCATE top, lft + 2: PRINT " "; t$; " ";
END SUB

' Days since the first of March of the year 0. Counting years from March puts
' the leap day at the end of a year, which makes the sum simple.
FUNCTION DayNumber& (d, m, y)
  mm = m - 3: yy& = y
  IF mm < 0 THEN mm = mm + 12: yy& = yy& - 1
  DayNumber& = 365 * yy& + yy& \ 4 - yy& \ 100 + yy& \ 400 + (153 * mm + 2) \ 5 + d - 1
END FUNCTION

FUNCTION DaysIn (m, y)
  SELECT CASE m
  CASE 4, 6, 9, 11: DaysIn = 30
  CASE 2
    DaysIn = 28
    IF y MOD 4 = 0 AND (y MOD 100 <> 0 OR y MOD 400 = 0) THEN DaysIn = 29
  CASE ELSE: DaysIn = 31
  END SELECT
END FUNCTION

SUB DrawDesk
  COLOR 0, DESK: CLS
  COLOR 15, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "CALENDAR";
  LOCATE 25, 1: PRINT SPACE$(80);
  KeyLine "~" + CHR$(27) + " " + CHR$(26) + "~ month  ~" + CHR$(24) + " " + CHR$(25) + "~ year  ~+ -~ day  ~Space~ today  ~Enter~ a date  ~W~ weeks  ~Esc~ end"
END SUB

' Easter Sunday as a day number, by the rule of the Gregorian calendar
FUNCTION Easter& (y)
  golden = y MOD 19
  century = y \ 100
  epact = (century - century \ 4 - (8 * century + 13) \ 25 + 19 * golden + 15) MOD 30
  epact = epact - (epact \ 28) * (1 - (29 \ (epact + 1)) * ((21 - golden) \ 11))
  wd = (y + y \ 4 + epact + 2 - century + century \ 4) MOD 7
  n = epact - wd                           ' Days from the 28th of March
  Easter& = DayNumber&(28, 3, y) + n
END FUNCTION

' Which of the holidays fall in this month
SUB FindHolidays (m, y)
  marks = 0
  FOR i = 1 TO known
    IF y >= holidays(i).since AND y <= holidays(i).last THEN
      a = holidays(i).a: b = holidays(i).b: d = 0
      SELECT CASE holidays(i).kind
      CASE "F"
        IF holidays(i).month = m THEN d = a
      CASE "N"
        IF holidays(i).month = m THEN
          d = 1 + (a - WeekDay(DayNumber&(1, m, y)) + 7) MOD 7 + 7 * (b - 1)
          IF d > DaysIn(m, y) THEN d = d - 7
        END IF
      CASE "E"
        FromNumber Easter&(y) + a, ed, em, ey
        IF em = m THEN d = ed
      END SELECT
      IF d > 0 AND d <= DaysIn(m, y) THEN AddMark d, holidays(i).full, holidays(i).brief
    END IF
  NEXT
  IF y <= 3000 AND m MOD 3 = 0 THEN        ' The formulas are good until then
    FromNumber Season&(m, y), d, em, ey
    IF m MOD 6 = 0 THEN AddMark d, "Solstice", "Solst." ELSE AddMark d, "Equinox", "Equinox"
  END IF
END SUB

' New and full moons, from the mean moon and the seven largest corrections
SUB FindMoons (m, y)
  news = 0: fulls = 0
  IF y > 3000 THEN EXIT SUB
  turn# = 3.141592653589793# / 180
  first& = DayNumber&(1, m, y)
  k& = INT((y + (m - 1) / 12 - 2000) * 12.3685#) - 1
  FOR i = 0 TO 7
    k# = k& + i / 2
    t# = k# / 1236.85#
    at# = 2451550.09766# + 29.530588861# * k# + .00015437# * t# * t#
    sun# = (2.5534# + 29.1053567# * k#) * turn#
    moon# = (201.5643# + 385.81693528# * k#) * turn#
    node# = (160.7108# + 390.67050284# * k#) * turn#
    at# = at# - .4067# * SIN(moon#) + .1727# * SIN(sun#) + .0161# * SIN(2 * moon#)
    at# = at# + .0104# * SIN(2 * node#) + .0074# * SIN(moon# - sun#)
    at# = at# - .0051# * SIN(moon# + sun#) + .0021# * SIN(2 * sun#)
    d& = INT(at# - 1721119.5#) - first& + 1
    IF d& >= 1 AND d& <= DaysIn(m, y) THEN
      IF i MOD 2 = 0 THEN
        news = news + 1: newMoon(news) = d&
        AddMark newMoon(news), "New moon " + CHR$(1), ""
      ELSE
        fulls = fulls + 1: fullMoon(fulls) = d&
        AddMark fullMoon(fulls), "Full moon " + CHR$(2), ""
      END IF
    END IF
  NEXT
END SUB

' The date of a day number
SUB FromNumber (n&, d, m, y)
  y = INT((n& + 306) / 365.2425# )         ' A good guess, and then exactly
  DO WHILE DayNumber&(1, 1, y + 1) <= n&: y = y + 1: LOOP
  DO WHILE DayNumber&(1, 1, y) > n&: y = y - 1: LOOP
  rest& = n& - DayNumber&(1, 1, y)
  m = 1
  DO WHILE rest& >= DaysIn(m, y)
    rest& = rest& - DaysIn(m, y): m = m + 1
  LOOP
  d = rest& + 1
END SUB

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyLine (t$)
  LOCATE 25, 2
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
  CASE "Enter": KeyTapped$ = CHR$(13)
  CASE "Space": KeyTapped$ = " "
  CASE ELSE: IF LEN(t$) = 1 THEN KeyTapped$ = t$
  END SELECT
END FUNCTION

' The day on which a season begins, as a day number
FUNCTION Season& (m, y)
  c# = (y - 2000) / 1000#
  SELECT CASE m
  CASE 3: at# = 2451623.80984# + 365242.37404# * c# + .05169# * c# * c#
  CASE 6: at# = 2451716.56767# + 365241.62603# * c# + .00325# * c# * c#
  CASE 9: at# = 2451810.21715# + 365242.01767# * c# - .11575# * c# * c#
  CASE 12: at# = 2451900.05952# + 365242.74049# * c# - .06223# * c# * c#
  END SELECT
  Season& = INT(at# - 1721119.5#)
END FUNCTION

' One day of the paper. TODAYS and CHOSEN colour it.
SUB ShowCell (row, col, d, wd, inside, todays, chosen)
  back = PAPER: tone = 0
  IF wd = 0 THEN tone = RED
  IF NOT inside THEN tone = 8
  IF chosen THEN back = 1: tone = 15
  IF todays THEN back = 4: tone = 15
  COLOR tone, back
  LOCATE row, col: PRINT SPACE$(CELL - 1);
  LOCATE row + 1, col: PRINT SPACE$(CELL - 1);
  LOCATE row, col + 1: PRINT LTRIM$(STR$(d));
  IF chosen AND todays THEN LOCATE row, col: PRINT CHR$(16);
  IF NOT inside THEN EXIT SUB
  FOR i = 1 TO fulls
    IF fullMoon(i) = d THEN COLOR 15: LOCATE row, col + 5: PRINT CHR$(2);
  NEXT
  FOR i = 1 TO news
    IF newMoon(i) = d THEN COLOR 8: LOCATE row, col + 5: PRINT CHR$(1);
  NEXT
  FOR i = marks TO 1 STEP -1
    IF when(i) = d AND brief$(i) <> "" THEN
      IF back = PAPER THEN COLOR 1 ELSE COLOR 14
      LOCATE row + 1, col: PRINT LEFT$(brief$(i) + SPACE$(7), 7);
    END IF
  NEXT
END SUB

' What there is to know about the chosen day
SUB ShowDay (d, m, y)
  COLOR 0, DESK
  Box 3, 59, 10, 80, "This day"
  n& = DayNumber&(d, m, y)
  wd = WeekDay(n&)
  Today td, tm, ty
  away& = n& - DayNumber&(td, tm, ty)
  COLOR 15
  LOCATE 4, 61: PRINT dayName$(wd);
  LOCATE 5, 61: PRINT monthName$(m); STR$(d); ","; y;
  COLOR 0
  LOCATE 6, 61: PRINT "Day"; n& - DayNumber&(1, 1, y) + 1; "of"; 337 + DaysIn(2, y);
  thursday& = n& - (wd + 6) MOD 7 + 3      ' A week belongs to its Thursday's year
  wy = y
  IF thursday& < DayNumber&(1, 1, y) THEN wy = y - 1
  IF thursday& > DayNumber&(31, 12, y) THEN wy = y + 1
  LOCATE 7, 61: PRINT "Week"; (thursday& - DayNumber&(1, 1, wy)) \ 7 + 1;
  COLOR 1
  LOCATE 9, 61
  SELECT CASE away&
  CASE 0: PRINT "Today";
  CASE 1: PRINT "Tomorrow";
  CASE -1: PRINT "Yesterday";
  CASE IS > 0: PRINT "In"; away&; "days";
  CASE ELSE: PRINT LTRIM$(STR$(-away&)); " days ago";
  END SELECT
END SUB

SUB ShowMonth (d, m, y)
  FindHolidays m, y
  FindMoons m, y
  t$ = monthName$(m) + STR$(y)
  COLOR 15, RED
  LOCATE 2, 1: PRINT SPACE$(57);
  LOCATE 2, 29 - LEN(t$) \ 2: PRINT t$;
  COLOR 15, 0
  LOCATE 3, 1: PRINT SPACE$(57);
  FOR i = 0 TO 6
    LOCATE 3, 3 + i * CELL: PRINT LEFT$(dayName$((i + startDay) MOD 7), 3);
  NEXT

  ' The day at the top left may belong to the month before
  n& = DayNumber&(1, m, y)
  n& = n& - (WeekDay(n&) - startDay + 7) MOD 7
  FromNumber n&, cd, cm, cy
  Today td, tm, ty
  Rule 4, 218, 194, 191
  FOR week = 0 TO 5
    row = 5 + week * 3
    COLOR INK, PAPER
    FOR i = 0 TO 7
      LOCATE row, 1 + i * CELL: PRINT CHR$(179);
      LOCATE row + 1, 1 + i * CELL: PRINT CHR$(179);
    NEXT
    FOR i = 0 TO 6
      ShowCell row, 2 + i * CELL, cd, (i + startDay) MOD 7, cm = m, cd = td AND cm = tm AND cy = ty, cd = d AND cm = m
      cd = cd + 1
      IF cd > DaysIn(cm, cy) THEN cd = 1: cm = cm + 1
      IF cm > 12 THEN cm = 1: cy = cy + 1
    NEXT
    IF week < 5 THEN Rule row + 2, 195, 197, 180 ELSE Rule row + 2, 192, 193, 217
  NEXT

  ShowDay d, m, y
  COLOR 0, DESK
  Box 11, 59, 22, 80, "This month"
  row = 12
  FOR i = 1 TO marks
    IF row <= 21 THEN
      COLOR 15: LOCATE row, 61: PRINT USING "##"; when(i);
      COLOR 0: LOCATE row, 64: PRINT LEFT$(what$(i), 16);
      row = row + 1
    END IF
  NEXT
END SUB

' A line across the paper
SUB Rule (row, lft, middle, rght)
  COLOR INK, PAPER
  LOCATE row, 1: PRINT CHR$(lft);
  FOR i = 1 TO 7
    PRINT STRING$(CELL - 1, 196);
    IF i < 7 THEN PRINT CHR$(middle);  ELSE PRINT CHR$(rght);
  NEXT
END SUB

' What a tap does, as a key: TAP if it has chosen a day, or nothing
FUNCTION TapKey$ (d, m, y)
  row = PEN(6): col = PEN(7)
  IF row > 22 THEN
    TapKey$ = KeyTapped$
  ELSEIF col < 58 AND row < 5 THEN         ' The month's name: back at the left, and on at the right
    IF col < 29 THEN TapKey$ = CHR$(0) + "K" ELSE TapKey$ = CHR$(0) + "M"
  ELSEIF col < 58 THEN
    n& = DayNumber&(1, m, y)
    n& = n& - (WeekDay(n&) - startDay + 7) MOD 7 + (row - 5) \ 3 * 7 + (col - 2) \ CELL
    FromNumber n&, d, m, y
    TapKey$ = "TAP"
  ELSEIF row < 11 THEN
    TapKey$ = CHR$(13)                     ' The date: type another one
  ELSEIF row > 11 AND row < 22 AND row - 11 <= marks THEN
    d = when(row - 11): TapKey$ = "TAP"
  END IF
END FUNCTION

SUB Today (d, m, y)
  m = VAL(LEFT$(DATE$, 2)): d = VAL(MID$(DATE$, 4, 2)): y = VAL(RIGHT$(DATE$, 4))
END SUB

' Asks for a date and goes there. The month is a word, as 4/7 means one day in
' London and another one in New York.
SUB TypeDate (d, m, y)
  message$ = "Type a date, such as  July 4, 1976"
  DO
    COLOR 15, DESK: LOCATE 24, 1: PRINT SPACE$(80);
    LOCATE 23, 1: PRINT SPACE$(80);
    LOCATE 23, 2: PRINT message$;
    COLOR 14, 0: LOCATE 24, 2: PRINT SPACE$(30);
    t$ = ""
    DO
      LOCATE 24, 3: PRINT t$; " ";
      LOCATE 24, 3 + LEN(t$), 1
      k$ = INPUT$(1)                       ' While it waits, a tap opens a phone's keyboard
      IF k$ = CHR$(27) THEN t$ = "": EXIT DO
      IF k$ = CHR$(8) AND t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
      IF LEN(k$) = 1 AND k$ >= " " AND LEN(t$) < 27 THEN t$ = t$ + k$
    LOOP UNTIL k$ = CHR$(13)
    LOCATE , , 0: early = PEN(0)           ' Those taps are over
    IF LTRIM$(t$) = "" THEN EXIT DO

    nd = 0: nm = 0: ny = 0: word$ = ""
    t$ = LCASE$(t$) + " "
    FOR i = 1 TO LEN(t$)
      c$ = MID$(t$, i, 1)
      IF c$ >= "0" AND c$ <= "9" OR c$ >= "a" AND c$ <= "z" THEN
        word$ = word$ + c$
      ELSEIF word$ <> "" THEN
        ' Only its first digits, as VAL takes 2d12 for a huge number.
        digits = 0
        DO WHILE digits < 4 AND INSTR("0123456789", MID$(word$ + "x", digits + 1, 1)) > 0
          digits = digits + 1
        LOOP
        n = VAL(LEFT$(word$, digits))
        IF n > 31 THEN
          ny = n
        ELSEIF n > 0 THEN
          nd = n
        ELSE
          FOR j = 1 TO 12
            IF LEFT$(word$, 3) = LCASE$(LEFT$(monthName$(j), 3)) THEN nm = j
          NEXT
        END IF
        word$ = ""
      END IF
    NEXT
    IF ny = 0 THEN ny = y
    IF nd = 0 THEN nd = 1
    IF nm = 0 THEN
      message$ = "Please write the month as a word, such as  July 4, 1976"
    ELSEIF ny < FIRSTYEAR THEN
      message$ = "This calendar begins in 1753. Try another year."
    ELSEIF nd > DaysIn(nm, ny) THEN
      message$ = monthName$(nm) + STR$(ny) + " has only" + STR$(DaysIn(nm, ny)) + " days."
    ELSE
      d = nd: m = nm: y = ny
      EXIT DO
    END IF
    SOUND 180, 2
  LOOP
  COLOR 0, DESK
  LOCATE 23, 1: PRINT SPACE$(80);
  LOCATE 24, 1: PRINT SPACE$(80);
END SUB

' 0 is Sunday. The first of March of the year 0 was a Wednesday.
FUNCTION WeekDay (n&)
  WeekDay = (n& + 3) MOD 7
END FUNCTION
