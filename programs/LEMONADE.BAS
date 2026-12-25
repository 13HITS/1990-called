' Title: Lemonade Summer
' Kind: Adventures
' About: Run a lemonade stand for two weeks and save up for a red bicycle.
' Keys: Up and Down choose, Left and Right change, Enter opens the stand. Esc quits.
' Touch: Tap a line to choose it, and then the arrows beside its number. Tap your stand to open it.
DEFINT A-Z
CONST DAYS = 14               ' Length of the summer
CONST STARTCENTS = 500        ' The money in your jar, in cents
CONST BICYCLE = 3500          ' What the bicycle costs, in cents. Try 5000.
CONST SIGNPRICE = 40          ' What one sign costs, in cents
CONST FRAMES = 150            ' Length of a day at the stand

CONST HOT = 1, SUNNY = 2, CLOUDY = 3, RAINY = 4, STORMY = 5
TYPE Person                   ' Somebody who walks past the stand
  x AS INTEGER
  speed AS INTEGER            ' 0 when nobody is there
  shirt AS INTEGER
  hair AS INTEGER
  stopped AS INTEGER          ' How long he or she still stands at the counter
  glass AS INTEGER
END TYPE
DIM SHARED walker(6) AS Person
DIM SHARED sky(5), weather$(5), people(5), goodPrice(5)
DIM SHARED cents AS LONG, day, glassCost, glasses, signs, price, quit
DIM SHARED sold, special, note$
DIM SHARED tapX, tapY, tapTime#, holding      ' Where the screen was touched, and whether a finger that stays there repeats

RANDOMIZE TIMER
FOR i = 1 TO 5: READ weather$(i), sky(i), people(i), goodPrice(i): NEXT

SCREEN 7, , 1, 0              ' Draw on page 1, show page 0. Page 2 keeps the background.
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  IF NOT quit THEN
    cents = STARTCENTS: glasses = 20: signs = 1: price = 25
    FOR day = 1 TO DAYS
      IF NOT quit THEN OneDay
    NEXT
    again = 0
    IF NOT quit THEN again = EndScreen
  END IF
LOOP WHILE again AND NOT quit
SCREEN 0: WIDTH 80: CLS
END

' The weather: name, colour of the sky, people in the street, and what they like to pay
DATA "a heat wave", 11, 80, 60
DATA "sunshine", 9, 55, 40
DATA "clouds", 7, 38, 27
DATA "rain", 8, 18, 18
DATA "thunder", 1, 7, 14

' Letters several times as big, made from the dots of small ones.
SUB BigText (text$, x, y, size, c)
  LOCATE 25, 1: COLOR 15: PRINT text$;
  FOR dy = 0 TO 7
    FOR dx = 0 TO LEN(text$) * 8 - 1
      IF POINT(dx, 192 + dy) THEN
        LINE (x + dx * size, y + dy * size)-(x + dx * size + size - 1, y + dy * size + size - 1), c, BF
      END IF
    NEXT
  NEXT
  LINE (0, 192)-(319, 199), 0, BF
END SUB

SUB Center (row, text$)
  LOCATE row, 21 - LEN(text$) \ 2: PRINT text$;
END SUB

' 1235 becomes "$12.35".
FUNCTION Dollars$ (n AS LONG)
  t$ = "$" + LTRIM$(STR$(ABS(n) \ 100)) + "." + RIGHT$("0" + LTRIM$(STR$(ABS(n) MOD 100)), 2)
  IF n < 0 THEN t$ = "-" + t$
  Dollars$ = t$
END FUNCTION

' The street with your stand, under today's sky. It ends up on page 2 as well.
SUB DrawStreet (weather)
  LINE (0, 0)-(319, 75), sky(weather), BF
  IF weather <= SUNNY THEN
    size = 14 + (weather = HOT) * -6
    Disc 40, 26, size, 14
    FOR a! = 0 TO 6.2 STEP .52
      LINE (40 + COS(a!) * (size + 4), 26 + SIN(a!) * (size + 2))-(40 + COS(a!) * (size + 10), 26 + SIN(a!) * (size + 8)), 14
    NEXT
  END IF
  c = 15
  IF weather >= RAINY THEN c = 7
  IF weather <> HOT THEN Cloud 120, 18, c: Cloud 285, 24, c
  IF weather >= CLOUDY THEN Cloud 30, 20, c: Cloud 190, 14, c: Cloud 240, 26, c

  House 2, 40, 58, 12, 4
  House 70, 46, 48, 14, 6
  House 250, 36, 64, 13, 5
  LINE (0, 76)-(319, 92), 2, BF                 ' Grass
  FOR i = 1 TO 60: PSET (RND * 319, 77 + RND * 14), 10: NEXT
  LINE (138, 48)-(144, 80), 6, BF               ' A tree
  FOR i = 1 TO 9: Disc 127 + RND * 28, 33 + RND * 18, 9, 2: NEXT
  FOR i = 1 TO 30: PSET (125 + RND * 32, 30 + RND * 24), 10: NEXT
  LINE (0, 93)-(319, 119), 7, BF                ' Pavement
  FOR x = 0 TO 319 STEP 32: LINE (x, 93)-(x - 10, 119), 8: NEXT
  LINE (0, 93)-(319, 93), 15

  FOR i = 1 TO signs                            ' Your signs
    x = 8 + i * 17 + (i > 7) * -92
    LINE (x + 6, 84)-(x + 6, 92), 6
    LINE (x, 74)-(x + 12, 84), 14, BF
    LINE (x, 74)-(x + 12, 84), 6, B
    LINE (x + 3, 77)-(x + 9, 77), 4: LINE (x + 3, 80)-(x + 8, 80), 4
  NEXT

  Disc 212, 66, 7, 12                           ' You
  LINE (205, 60)-(219, 62), 6, BF: LINE (207, 58)-(217, 60), 6, BF
  PSET (209, 66), 0: PSET (215, 66), 0
  LINE (210, 69)-(214, 69), 4
  LINE (204, 72)-(220, 90), 9, BF

  LINE (180, 40)-(182, 88), 6, BF: LINE (246, 40)-(248, 88), 6, BF      ' The stand
  FOR i = 0 TO 9
    LINE (174 + i * 8, 34)-(181 + i * 8, 46), 15 + (i MOD 2) * -11, BF
    CIRCLE (177 + i * 8, 46), 4, 15 + (i MOD 2) * -11, 3.14, 6.28
    PAINT (177 + i * 8, 47), 15 + (i MOD 2) * -11, 15 + (i MOD 2) * -11
  NEXT
  LINE (174, 34)-(253, 34), 8
  LINE (174, 80)-(253, 84), 14, BF
  LINE (176, 85)-(251, 104), 6, BF
  FOR y = 90 TO 100 STEP 5: LINE (176, y)-(251, y), 0, , &H7F7F: NEXT
  LINE (226, 64)-(238, 79), 14, BF: LINE (226, 64)-(238, 79), 15, B    ' The jug
  CIRCLE (240, 71), 4, 15, 4.7, 1.6
  LINE (228, 66)-(231, 68), 15, BF
  FOR x = 186 TO 198 STEP 6: LINE (x, 74)-(x + 3, 79), 14, BF: LINE (x, 72)-(x + 3, 73), 15, BF: NEXT
  COLOR 15: LOCATE 12, 24: PRINT "LEMONADE";
  PCOPY 1, 2
END SUB

SUB Cloud (x, y, c)
  FOR i = -2 TO 2: Disc x + i * 9, y, 11 - ABS(i) * 2, c: NEXT
  LINE (x - 24, y + 2)-(x + 24, y + 8), c, BF
END SUB

' A filled circle. Pixels are a little taller than wide in this mode.
SUB Disc (x, y, r, c)
  high = r * .84
  FOR dy = -high TO high
    square! = r * r - dy * dy * 1.4
    IF square! > 0 THEN half = SQR(square!) ELSE half = 0
    LINE (x - half, y + dy)-(x + half, y + dy), c
  NEXT
END SUB

SUB House (x, y, wide, c, roof)
  LINE (x, y)-(x + wide, 76), c, BF
  FOR i = 0 TO 13
    LINE (x - 4 + i * (wide + 8) / 28, y - i)-(x + wide + 4 - i * (wide + 8) / 28, y - i), roof
  NEXT
  FOR i = 0 TO 1
    LINE (x + 6 + i * (wide - 22), y + 6)-(x + 16 + i * (wide - 22), y + 16), 14, BF
    LINE (x + 6 + i * (wide - 22), y + 6)-(x + 16 + i * (wide - 22), y + 16), 15, B
  NEXT
  LINE (x + wide \ 2 - 4, 60)-(x + wide \ 2 + 4, 76), roof, BF
END SUB

SUB DrawPerson (p AS Person, frame)
  x = p.x
  IF p.stopped > 0 THEN swing = 0 ELSE swing = (frame \ 2 MOD 4) - 2: IF swing < 0 THEN swing = -swing
  Disc x, 82, 5, 6
  LINE (x - 4, 77)-(x + 4, 79), p.hair, BF
  LINE (x - 5, 88)-(x + 5, 101), p.shirt, BF
  LINE (x - 4, 102)-(x - 2 - swing, 114), 1, BF
  LINE (x + 2 + swing, 102)-(x + 4, 114), 1, BF
  IF p.glass THEN LINE (x + 6, 90)-(x + 9, 95), 14, BF: LINE (x + 6, 88)-(x + 9, 89), 15, BF
END SUB

' The bicycle. Its price is on a tag, until it is yours.
SUB DrawBicycle (x, y, tagged)
  FOR i = 0 TO 2
    CIRCLE (x - 36, y), 24 - i, 8 - (i = 1) * 7: CIRCLE (x + 36, y), 24 - i, 8 - (i = 1) * 7
  NEXT
  FOR a! = 0 TO 3.1 STEP .39
    LINE (x - 36 - COS(a!) * 21, y - SIN(a!) * 17)-(x - 36 + COS(a!) * 21, y + SIN(a!) * 17), 7
    LINE (x + 36 - COS(a!) * 21, y - SIN(a!) * 17)-(x + 36 + COS(a!) * 21, y + SIN(a!) * 17), 7
  NEXT
  FOR i = 0 TO 2
    LINE (x - 36, y + i - 1)-(x - 14, y - 28 + i), 12
    LINE (x - 14, y - 28 + i)-(x + 24, y - 28 + i), 12
    LINE (x + 24 + i, y - 28)-(x - 4 + i, y), 12
    LINE (x - 36, y + i - 1)-(x - 4, y + i - 1), 12
    LINE (x - 4 + i, y)-(x - 17 + i, y - 36), 12
    LINE (x + 36 + i, y)-(x + 22 + i, y - 42), 12
  NEXT
  LINE (x - 26, y - 40)-(x - 8, y - 37), 15, BF
  LINE (x + 14, y - 45)-(x + 26, y - 42), 15, BF
  CIRCLE (x - 4, y), 6, 15
  IF tagged THEN COLOR 14: LOCATE (y - 20) \ 8, (x + 66) \ 8: PRINT Dollars$(BICYCLE);
END SUB

SUB ClearPanel
  LINE (0, 120)-(319, 199), 0, BF
  LINE (0, 120)-(319, 121), 14, BF
END SUB

' Gives -1 to play again.
FUNCTION EndScreen
  CLS
  LINE (0, 0)-(319, 119), 1, BF
  LINE (0, 90)-(319, 119), 8, BF
  LINE (30, 6)-(290, 88), 11, BF: LINE (30, 6)-(290, 88), 15, B
  FOR i = 0 TO 6: LINE (30 + i * 8, 88)-(120 + i * 8, 6), 15, , &H8888: NEXT
  won = cents >= BICYCLE
  DrawBicycle 160, 80, NOT won
  IF won THEN
    COLOR 10: Center 17, "The bicycle is yours!"
    COLOR 15
    Center 19, "You have " + Dollars$(cents) + " and pay in coins."
    Center 20, "Mr. Bell counts them twice."
    Center 21, "Then you ring the bell all the way home."
    PLAY "MB T160 L8 O3 G O4 C E G E G4"
  ELSE
    COLOR 12: Center 17, "The summer is over."
    COLOR 15
    Center 19, "You saved " + Dollars$(cents) + ". That is " + Dollars$(BICYCLE - cents) + " short."
    Center 20, "Mr. Bell says he won't sell it"
    Center 21, "before next summer. Probably."
    PLAY "MB T100 L8 O3 E D C2"
  END IF
  COLOR 7: Center 24, "Enter: play again   Esc: leave"
  PCOPY 1, 0
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' Morning, noon and evening.
SUB OneDay
  weather = PickWeather
  forecast = weather
  IF RND < .25 THEN forecast = PickWeather
  glassCost = 8 + INT(RND * 8)
  IF cents < glassCost * 5 THEN cents = cents + 100: loan = -1
  Morning forecast, loan
  IF quit THEN EXIT SUB
  Sales weather
  cents = cents - glasses * glassCost - signs * SIGNPRICE
  OpenStand weather
  IF quit THEN EXIT SUB
  Evening
END SUB

FUNCTION PickWeather
  r = INT(RND * 100)
  SELECT CASE r
    CASE IS < 20: PickWeather = HOT
    CASE IS < 55: PickWeather = SUNNY
    CASE IS < 80: PickWeather = CLOUDY
    CASE IS < 94: PickWeather = RAINY
    CASE ELSE: PickWeather = STORMY
  END SELECT
END FUNCTION

' Decide what to make, how many signs to put up, and the price.
SUB Morning (forecast, loan)
  row = 1
  shown = -1
  early = PEN(0)
  DO
    DO WHILE glasses * glassCost + signs * SIGNPRICE > cents      ' You can't spend more than you have
      IF signs > 0 AND glasses <= 10 THEN signs = signs - 1 ELSE glasses = glasses - 5
    LOOP
    IF shown <> signs THEN DrawStreet forecast: shown = signs ELSE PCOPY 2, 1
    ClearPanel
    COLOR 15
    LOCATE 17, 2: PRINT "Day" + STR$(day) + " of" + STR$(DAYS);
    LOCATE 17, 19: COLOR 14: PRINT "Your jar: " + Dollars$(cents);
    COLOR 11: LOCATE 18, 2
    IF loan THEN PRINT "Grandma puts a dollar in your jar."; ELSE PRINT "They expect " + weather$(forecast) + ".";
    Choice 20, row = 1, "Glasses to make", STR$(glasses), Dollars$(glasses * CLNG(glassCost))
    Choice 21, row = 2, "Signs to put up", STR$(signs), Dollars$(signs * CLNG(SIGNPRICE))
    Choice 22, row = 3, "Price of a glass", STR$(price) + CHR$(155), ""
    COLOR 7: LOCATE 24, 2: PRINT "Arrows: change   Enter: open the stand";
    PCOPY 1, 0
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = StandKey$(row)
    SELECT CASE k$
      CASE "UP": row = (row + 1) MOD 3 + 1
      CASE "DOWN": row = row MOD 3 + 1
      CASE "LEFT", "RIGHT"
        IF k$ = "LEFT" THEN d = -1 ELSE d = 1
        SOUND 400 + d * 60, .5
        IF row = 1 THEN glasses = Within(glasses + d * 5, 5, 150)
        IF row = 2 THEN signs = Within(signs + d, 0, 9)
        IF row = 3 THEN price = Within(price + d * 5, 5, 200)
        IF d > 0 AND glasses * glassCost + signs * SIGNPRICE > cents THEN    ' Too dear: take it back
          IF row = 1 THEN glasses = glasses - 5
          IF row = 2 THEN signs = signs - 1
          SOUND 110, 1
        END IF
      CASE "ESC": quit = AskToLeave
    END SELECT
  LOOP UNTIL k$ = "ENTER" OR quit
END SUB

' What a tap in the morning means: your stand opens, a line is chosen, and the arrows beside its number change that.
FUNCTION StandKey$ (row)
  StandKey$ = ""
  IF tapY < 110 THEN
    IF tapX > 160 AND tapX < 265 AND tapY > 25 THEN StandKey$ = "ENTER"
  ELSEIF tapY > 182 THEN
    IF tapX > 130 THEN StandKey$ = "ENTER"
  ELSEIF tapY > 140 THEN
    r = Within((tapY - 144) \ 8, 1, 3)
    IF r <> row THEN row = r ELSE IF tapX > 200 THEN StandKey$ = "RIGHT" ELSE IF tapX > 125 THEN StandKey$ = "LEFT"
    holding = -1
  END IF
END FUNCTION

SUB Choice (row, chosen, label$, value$, cost$)
  IF chosen THEN COLOR 15 ELSE COLOR 7
  LOCATE row, 4: PRINT label$;
  LOCATE row, 28 - LEN(value$): PRINT value$;
  IF chosen THEN COLOR 14: LOCATE row, 2: PRINT CHR$(16); : LOCATE row, 22: PRINT CHR$(17); : LOCATE row, 29: PRINT CHR$(16);
  COLOR 3: LOCATE row, 38 - LEN(cost$): PRINT cost$;
END SUB

FUNCTION Within (n, low, high)
  Within = n
  IF n < low THEN Within = low
  IF n > high THEN Within = high
END FUNCTION

FUNCTION AskToLeave
  ClearPanel
  COLOR 15: Center 19, "Close the stand for good?"
  COLOR 7: Center 21, "Esc again leaves."
  Center 22, "Any other key goes on."
  PCOPY 1, 0
  AskToLeave = WaitKey$ = "ESC"
END FUNCTION

' Works out how many glasses you sell today, and what else happens.
SUB Sales (weather)
  passing = people(weather) * (.8 + RND * .4)
  special = 0: note$ = ""
  like = goodPrice(weather)
  IF RND < .3 THEN special = 1 + INT(RND * 5)
  SELECT CASE special
    CASE 1: passing = passing + 30: note$ = "A school class came past, all of it."
    CASE 2: passing = passing \ 2: note$ = "They dug up the street today."
    CASE 3: like = like * 2 \ 3: note$ = "Percy sells juice across the road."
    CASE 4: like = like + 15: note$ = "The ice cream truck broke down."
    CASE 5: passing = passing + 15: note$ = "A brass band played in the park."
  END SELECT
  notice! = 1 - .65 * .72 ^ signs              ' More signs help, but each one less than the last
  wanted! = passing * notice! / (1 + (price / like) ^ 3)
  sold = INT(wanted! * 1.25 + RND)
  IF sold > passing THEN sold = passing
  IF sold > glasses THEN sold = glasses
END SUB

' The day itself: people walk past, and some of them buy.
SUB OpenStand (weather)
  DrawStreet weather
  FOR i = 1 TO 6: walker(i).speed = 0: NEXT
  crowd! = people(weather) / 500
  served = 0
  FOR f = 1 TO FRAMES
    t# = TIMER
    PCOPY 2, 1
    IF RND < crowd! + .02 THEN
      FOR i = 1 TO 6
        IF walker(i).speed = 0 THEN
          walker(i).speed = 3 + INT(RND * 3)
          walker(i).x = -10
          IF RND < .5 THEN walker(i).x = 330: walker(i).speed = -walker(i).speed
          walker(i).shirt = 9 + INT(RND * 6): walker(i).hair = VAL(MID$("0614080400", INT(RND * 5) * 2 + 1, 2))
          walker(i).stopped = 0: walker(i).glass = 0
          EXIT FOR
        END IF
      NEXT
    END IF
    due = sold * CLNG(f) \ (FRAMES - 10)
    IF due > sold THEN due = sold
    FOR i = 1 TO 6
      IF walker(i).speed <> 0 THEN
        IF walker(i).stopped > 0 THEN
          walker(i).stopped = walker(i).stopped - 1
          IF walker(i).stopped = 1 THEN walker(i).glass = -1
        ELSE
          walker(i).x = walker(i).x + walker(i).speed
          IF ABS(walker(i).x - 212) < 26 AND walker(i).glass = 0 AND served < due THEN walker(i).stopped = 9
        END IF
        DrawPerson walker(i), f + i
        IF walker(i).x < -12 OR walker(i).x > 332 THEN walker(i).speed = 0
      END IF
    NEXT
    IF weather >= RAINY THEN
      FOR i = 1 TO 50
        x = RND * 319: y = RND * 112
        LINE (x, y)-(x - 2, y + 6), 11
      NEXT
    END IF
    IF weather = STORMY AND RND < .05 THEN
      x = 20 + RND * 280: LINE (x, 0)-(x + 12, 18), 15: LINE -(x - 2, 24), 15: LINE -(x + 10, 50), 15
      SOUND 50, 4
    END IF
    IF served < due THEN served = due: SOUND 1400, .5: SOUND 1900, .5
    ClearPanel
    COLOR 15: LOCATE 17, 2: PRINT "Day" + STR$(day) + ": " + weather$(weather);
    COLOR 14: LOCATE 19, 2: PRINT "Sold" + STR$(served) + " of" + STR$(glasses) + " at" + STR$(price) + CHR$(155);
    LOCATE 19, 26: PRINT Dollars$(CLNG(served) * price);
    COLOR 11
    IF f > FRAMES \ 3 AND note$ <> "" THEN Center 21, note$
    IF served = glasses THEN COLOR 10: Center 22, "Sold out!"
    COLOR 8: Center 24, "Enter: go to the evening"
    PCOPY 1, 0
    k$ = INKEY$
    IF PEN(0) AND f > 10 THEN k$ = " "             ' Not the second tap on the stand
    IF k$ = CHR$(13) OR k$ = " " THEN EXIT FOR
    IF k$ = CHR$(27) THEN quit = AskToLeave: IF quit THEN EXIT SUB
    DO: LOOP WHILE TIMER < t# + .045 AND TIMER >= t#
  NEXT
END SUB

SUB Evening
  income& = CLNG(sold) * price
  cents = cents + income&
  gain& = income& - glasses * CLNG(glassCost) - signs * CLNG(SIGNPRICE)
  PCOPY 2, 1
  ClearPanel
  COLOR 15
  LOCATE 17, 2: PRINT "The evening of day" + STR$(day);
  COLOR 7
  LOCATE 18, 2: PRINT "Sold" + STR$(sold) + " glasses"; : LOCATE 18, 26: PRINT RIGHT$(SPACE$(9) + Dollars$(income&), 9);
  LOCATE 19, 2: PRINT "Lemons and signs"; : LOCATE 19, 26: PRINT RIGHT$(SPACE$(9) + Dollars$(gain& - income&), 9);
  IF gain& >= 0 THEN COLOR 10 ELSE COLOR 12
  LOCATE 20, 2: IF gain& >= 0 THEN PRINT "Profit"; ELSE PRINT "Loss";
  LOCATE 20, 26: PRINT RIGHT$(SPACE$(9) + Dollars$(gain&), 9);
  COLOR 14: LOCATE 21, 2: PRINT "In your jar"; : LOCATE 21, 26: PRINT RIGHT$(SPACE$(9) + Dollars$(cents), 9);
  COLOR 11
  IF sold = glasses THEN
    Center 23, "You ran out! More glasses next time?"
  ELSEIF sold * 3 < glasses THEN
    IF price > 30 THEN Center 23, "'For a lemon?' says Mrs. Finch." ELSE Center 23, "You water the roses with the rest."
  ELSEIF signs = 0 THEN
    Center 23, "'You were open?' says the mailman."
  ELSE
    Center 23, "Not a bad day. The jug is nearly dry."
  END IF
  IF gain& > 0 THEN PLAY "MB T200 L16 O4 C E G" ELSE PLAY "MB T140 L16 O3 E C"
  COLOR 8: Center 25, "Press Enter"
  PCOPY 1, 0
  early = PEN(0)
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  IF k$ = "ESC" THEN quit = AskToLeave
END SUB

SUB TitleScreen
  signs = 3
  CLS
  DrawStreet SUNNY
  LINE (0, 120)-(319, 199), 0, BF
  BigText "LEMONADE", 33, 124, 4, 14
  COLOR 15: Center 21, "Two weeks of summer. One red bicycle"
  Center 22, "in Mr. Bell's window, for " + Dollars$(BICYCLE) + "."
  COLOR 11: Center 24, "Press Enter to squeeze some lemons"
  PCOPY 1, 0
  early = PEN(0)
  k$ = WaitKey$
  quit = k$ = "ESC"
END SUB

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): tapTime# = TIMER + .4: k$ = "TAP"
    IF holding AND PEN(3) AND TIMER > tapTime# THEN tapTime# = TIMER + .05: k$ = "TAP"
  LOOP WHILE k$ = ""
  holding = 0
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "UP"
    CASE CHR$(0) + "P": k$ = "DOWN"
    CASE CHR$(0) + "K": k$ = "LEFT"
    CASE CHR$(0) + "M": k$ = "RIGHT"
    CASE CHR$(13), " ": k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = k$
END FUNCTION
