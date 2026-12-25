' Title: Star Freight
' Kind: Adventures
' About: Trade between six star ports until you can buy a moon of your own.
' Keys: Up and Down choose. Right buys, Left sells, Enter does it all at once. Esc quits.
' Touch: Tap a good to buy all you can or to sell it all; the arrows move one crate. Tap a planet twice to fly. Buttons: left, right
DEFINT A-Z
CONST DAYS = 60               ' The day when the loan is due
CONST STARTMONEY = 2000
CONST STARTDEBT = 6000        ' Try 0 for an easy start
CONST INTEREST = 1            ' Percent a day
CONST MOONPRICE = 60000       ' What the moon costs: the goal
CONST PIRATES = 18            ' Chance of pirates on a flight, in percent
CONST PORTS = 6, GOODS = 6

DIM SHARED portName$(PORTS), portText$(PORTS, 2), portX(PORTS), portY(PORTS), hue(PORTS), dark(PORTS)
DIM SHARED goodName$(GOODS), usual(GOODS), factor(PORTS, GOODS)
DIM SHARED price(PORTS, GOODS) AS LONG            ' What a port pays now
DIM SHARED noted(PORTS, GOODS) AS LONG, notedDay(PORTS)       ' What you saw there last time
DIM SHARED newsGood(PORTS), newsKind(PORTS), newsUntil(PORTS)
DIM SHARED highNews$(GOODS), lowNews$(GOODS)
DIM SHARED cargo(GOODS), money AS LONG, debt AS LONG
DIM SHARED here, day, hold, engine, shield, over, row, message$, messageColor
DIM SHARED tapX, tapY                             ' Where the screen was touched

RANDOMIZE TIMER
FOR i = 1 TO PORTS
  READ portName$(i), portX(i), portY(i), hue(i), dark(i)
  FOR g = 1 TO GOODS: READ factor(i, g): NEXT
  READ portText$(i, 1), portText$(i, 2)
NEXT
FOR g = 1 TO GOODS: READ goodName$(g), usual(g), highNews$(g), lowNews$(g): NEXT

DO
  SCREEN 9
  PEN ON                      ' A tap or a click arrives as the touch of a light pen
  TitleScreen
  NewGame
  DO
    PortScreen
  LOOP UNTIL over
LOOP WHILE EndScreen
SCREEN 0: WIDTH 80: CLS
END

' Ports: name, place on the map, two colours, and their prices in percent of what is usual, for each of the goods
DATA Halden, 120, 170, 2, 10, 80, 50, 130, 90, 150, 120
DATA "Wheat to the horizon, and one bus a day."
DATA "They grow everything here except machines."
DATA Ruk, 250, 70, 4, 12, 170, 150, 50, 130, 90, 100
DATA "A red mining moon. The bar never closes,"
DATA "and the water in it costs more than the gin."
DATA Selene, 380, 180, 1, 9, 60, 110, 120, 50, 110, 130
DATA "Blue ice, white hospitals, polite people."
DATA "Somebody takes your temperature at the door."
DATA Cinder, 530, 60, 6, 14, 190, 130, 90, 120, 130, 55
DATA "It is so close to its sun that sand melts."
DATA "They have made an art of it: starglass."
DATA Vesper, 230, 192, 5, 13, 110, 120, 100, 160, 100, 170
DATA "Always evening, always a party somewhere."
DATA "They buy what shines, and what cures it."
DATA The Wheel, 540, 182, 8, 7, 120, 160, 150, 110, 55, 90
DATA "A station with eleven thousand mechanics,"
DATA "and not a single field. They dream of bread."
' Goods: name, usual price, and what you hear when they are dear or cheap in a place
DATA Ice, 12, "The reservoirs of @ have cracked. Ice is worth a lot there."
DATA "A comet broke up over @. Ice costs next to nothing there."
DATA Grain, 35, "Beetles have eaten the harvest of @. Grain is costly there."
DATA "A record harvest on @! They hardly know where to put the grain."
DATA Ore, 80, "They are building a cathedral on @ and pay well for ore."
DATA "The miners of @ dig faster than they can sell. Ore is cheap there."
DATA Medicine, 200, "The sneezing fever is on @. Medicine sells at any price."
DATA "A second laboratory has opened on @. Medicine is cheap there."
DATA Robots, 480, "The robots of @ are on strike, and nobody knows how to cook. They need new ones."
DATA "A factory on @ is bankrupt and sells its robots for half the price."
DATA Starglass, 1100, "There will be a royal wedding on @. Everybody needs starglass."
DATA "A new furnace burns on @. Starglass was never so cheap."

FUNCTION Aboard
  n = 0
  FOR g = 1 TO GOODS: n = n + cargo(g): NEXT
  Aboard = n
END FUNCTION

' Buys n of a good, or as many as you can pay for and carry.
SUB Buy (g, most)
  n = most
  IF n > hold - Aboard THEN n = hold - Aboard: Tell "Your hold is full.", 12
  IF n * price(here, g) > money THEN n = money \ price(here, g): Tell "You can't pay for more.", 12
  IF n < 1 THEN SOUND 110, 2: EXIT SUB
  cargo(g) = cargo(g) + n
  money = money - n * price(here, g)
  SOUND 500, 1
  Tell "You buy" + STR$(n) + " " + LCASE$(goodName$(g)) + ".", 11
END SUB

SUB Sell (g, most)
  n = most
  IF n > cargo(g) THEN n = cargo(g)
  IF n < 1 THEN SOUND 110, 2: Tell "You have none to sell.", 12: EXIT SUB
  cargo(g) = cargo(g) - n
  money = money + n * price(here, g)
  SOUND 900, 1
  Tell "You sell" + STR$(n) + " " + LCASE$(goodName$(g)) + ".", 10
END SUB

SUB Center (r, text$)
  LOCATE r, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' 12345 becomes "12,345".
FUNCTION Cash$ (n AS LONG)
  t$ = LTRIM$(STR$(ABS(n)))
  FOR i = LEN(t$) - 3 TO 1 STEP -3: t$ = LEFT$(t$, i) + "," + MID$(t$, i + 1): NEXT
  IF n < 0 THEN t$ = "-" + t$
  Cash$ = t$
END FUNCTION

FUNCTION FlightDays (a, b)
  dx! = portX(a) - portX(b): dy! = (portY(a) - portY(b)) * 1.5
  FlightDays = INT(SQR(dx! * dx! + dy! * dy!) / (50 + engine * 25)) + 1
END FUNCTION

' One line of a list of choices, with a frame around the chosen one.
SUB ShowChoice (r, col, wide, text$, chosen, c)
  LOCATE r, col
  IF chosen THEN COLOR 15 ELSE COLOR c
  PRINT LEFT$(text$ + SPACE$(wide), wide);
  LINE (col * 8 - 12, r * 14 - 14)-((col + wide) * 8 - 5, r * 14 - 1), chosen * -14, B
END SUB

SUB DrawBar
  LINE (0, 16)-(639, 16), 9
  COLOR 15
  LOCATE 1, 1
  PRINT LEFT$(" Day" + STR$(day) + " of" + STR$(DAYS) + "     Credits " + Cash$(money) + "     Debt " + Cash$(debt) + "     Hold" + STR$(Aboard) + " of" + STR$(hold) + SPACE$(80), 79);
END SUB

SUB DrawStars (x1, y1, x2, y2, n)
  FOR i = 1 TO n
    PSET (x1 + RND * (x2 - x1), y1 + RND * (y2 - y1)), VAL(MID$("0708081511", INT(RND * 5) * 2 + 1, 2))
  NEXT
END SUB

' A planet, lit from the left. Port 6 is a station.
SUB DrawPlanet (p, cx, cy, r)
  IF p = 6 THEN
    FOR i = 0 TO 5
      CIRCLE (cx, cy), r - i, 7 + (i > 3), , , .5
    NEXT
    CIRCLE (cx, cy), r * .8, 8, , , .5
    FOR a! = 0 TO 3.1 STEP .523
      x! = COS(a!) * r * .8: y! = SIN(a!) * r * .4
      LINE (cx - x!, cy - y!)-(cx + x!, cy + y!), 8
    NEXT
    FOR a! = 0 TO 6.28 STEP .26
      PSET (cx + COS(a!) * (r - 2), cy + SIN(a!) * (r * .5 - 1)), 14
    NEXT
    LINE (cx - r \ 8, cy - r \ 2)-(cx + r \ 8, cy + r \ 2), 7, BF
    LINE (cx - r \ 8, cy - r \ 2)-(cx + r \ 8, cy + r \ 2), 15, B
    FOR y = cy - r \ 2 + 4 TO cy + r \ 2 - 4 STEP 6
      LINE (cx - r \ 8 + 3, y)-(cx + r \ 8 - 3, y), 14, , &HCCCC
    NEXT
    EXIT SUB
  END IF
  high = r * .73                                     ' Pixels are taller than wide here
  FOR y = -high TO high
    half = r * SQR(1 - (y / high) * (y / high))
    c = hue(p)
    wave! = SIN(y * .21 + p) + SIN(y * .09 * p)
    IF wave! > .5 THEN c = dark(p)
    LINE (cx - half, cy + y)-(cx + half * .35, cy + y), c
    IF y AND 1 THEN pattern = &H5555 ELSE pattern = &HAAAA
    LINE (cx + half * .35, cy + y)-(cx + half, cy + y), 0
    LINE (cx + half * .35, cy + y)-(cx + half * .72, cy + y), c, , pattern
    IF wave! > 1.2 THEN LINE (cx - half * .8, cy + y)-(cx - half * .1, cy + y), 15, , &HF0C3
  NEXT
END SUB

' Your ship. It gets longer when you buy a bigger hold.
SUB DrawShip (x, y)
  boxes = hold \ 10
  LINE (x, y - 4)-(x + 22 + boxes * 16, y + 4), 8, BF
  FOR i = 0 TO boxes - 1
    LINE (x + 14 + i * 16, y - 8)-(x + 27 + i * 16, y + 8), 1 + i MOD 6, BF
    LINE (x + 14 + i * 16, y - 8)-(x + 27 + i * 16, y + 8), 7, B
  NEXT
  nose = x + 16 + boxes * 16
  LINE (nose, y - 9)-(nose + 14, y - 9), 15
  LINE (nose, y - 9)-(nose, y + 9), 15
  LINE (nose, y + 9)-(nose + 14, y + 9), 15
  LINE (nose + 14, y - 9)-(nose + 30, y), 15
  LINE (nose + 14, y + 9)-(nose + 30, y), 15
  PAINT (nose + 4, y), 7, 15
  LINE (nose + 12, y - 5)-(nose + 18, y - 1), 11, BF
  FOR i = 0 TO engine
    LINE (x - 6, y - 8 + i * 6)-(x + 6, y - 4 + i * 6), 7, BF
  NEXT
END SUB

FUNCTION EndScreen
  CLS
  DrawStars 0, 0, 639, 349, 150
  COLOR 15
  SELECT CASE over
    CASE 1
      DrawPlanet 1, 320, 120, 70
      COLOR 14: Center 14, "LITTLE HOPE IS YOURS"
      COLOR 15
      Center 16, "A moon, ninety kilometers across, with a hut, a lamp and a view."
      Center 17, "You plant the first tree on day" + STR$(day) + " and hang your cap on it."
      PLAY "MB T140 L8 O3 G O4 C D E4 G4 E C2"
    CASE 2
      DrawPlanet 5, 320, 120, 70
      COLOR 12: Center 14, "THE LOAN IS DUE"
      COLOR 15
      Center 16, "Madame Voss is waiting at the dock, in a very good coat."
      Center 17, "'Business is business,' she says, and holds out her hand for the keys."
      PLAY "MB T90 L4 O2 G E- C2"
    CASE 3
      DrawPlanet 6, 320, 120, 90
      COLOR 11: Center 14, "THE LOAN IS PAID"
      COLOR 15
      Center 16, "No moon this time, but the ship is yours, and so is tomorrow."
      SELECT CASE money
        CASE IS > 30000: rank$ = "The guild calls you a master trader."
        CASE IS > 10000: rank$ = "The guild calls you a solid trader."
        CASE ELSE: rank$ = "The guild calls you, once a year, for the fee."
      END SELECT
      Center 17, rank$
      PLAY "MB T120 L8 O3 C E G4 E4 C2"
    CASE 4
      DrawPlanet 2, 320, 120, 70
      COLOR 7: Center 14, "YOU HAND IN YOUR LICENSE"
      Center 16, "Space is large, and mostly paperwork."
  END SELECT
  COLOR 11
  Center 20, "Credits " + Cash$(money) + "      Debt " + Cash$(debt)
  COLOR 15: Center 23, "Enter: play again      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' Flies to another port. Something may happen on the way.
SUB Fly (target)
  DIM starX(50), starY(50), speed(50)
  trip = FlightDays(here, target)
  meet = 0
  IF RND * 100 < PIRATES THEN meet = 1 ELSE IF RND < .22 THEN meet = 2
  CLS
  DrawShip 230, 150
  FOR i = 1 TO 50
    starX(i) = RND * 639: starY(i) = 20 + RND * 260: speed(i) = 2 + INT(RND * 9)
  NEXT
  COLOR 7: Center 23, "On the way to " + portName$(target) + ":" + STR$(trip) + " days"
  LINE (170, 330)-(470, 338), 8, B
  FOR f = 1 TO 50
    t# = TIMER
    FOR i = 1 TO 50
      IF POINT(starX(i), starY(i)) = 15 - (speed(i) < 6) * -8 THEN PSET (starX(i), starY(i)), 0
      starX(i) = starX(i) - speed(i)
      IF starX(i) < 0 THEN starX(i) = 639: starY(i) = 20 + RND * 260
      IF POINT(starX(i), starY(i)) = 0 THEN PSET (starX(i), starY(i)), 15 - (speed(i) < 6) * -8
    NEXT
    LINE (212 - RND * 14, 146)-(222, 154), 0, BF
    LINE (200, 142)-(223, 158), 0, BF
    LINE (222 - RND * 20, 146)-(223, 148), 14, BF
    LINE (222 - RND * 20, 152)-(223, 154), 12, BF
    LINE (172, 332)-(172 + f * 296& \ 50, 336), 11, BF
    IF f MOD 4 = 0 THEN SOUND 60 + RND * 20, .5
    IF f = 25 AND meet = 1 THEN MeetPirates
    IF f = 25 AND meet = 2 THEN FindSomething
    DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
  NEXT
  FOR i = 1 TO trip
    day = day + 1
    debt = debt + (debt * INTEREST + 50) \ 100
  NEXT
  here = target
  row = 1
  MakePrices
  Gossip
  IF day >= DAYS THEN
    IF day > DAYS THEN day = DAYS
    IF debt > 0 AND money >= debt THEN money = money - debt: debt = 0
    IF debt > 0 THEN over = 2 ELSE over = 3
  END IF
END SUB

SUB FindSomething
  room = hold - Aboard
  SELECT CASE INT(RND * 3)
    CASE 0
      g = 1 + INT(RND * 4)
      n = 3 + INT(RND * 6): IF n > room THEN n = room
      cargo(g) = cargo(g) + n
      IF n = 0 THEN t$ = "A crate drifts past, but your hold is full." ELSE t$ = "You fish" + STR$(n) + " crates of " + LCASE$(goodName$(g)) + " out of the dark."
    CASE 1
      n = 200 + INT(RND * 6) * 50
      money = money + n
      t$ = "You tow a honeymoon yacht to safety. They pay you " + Cash$(CLNG(n)) + " credits and some cake."
    CASE 2
      n = 100 + INT(RND * 5) * 50
      IF n > money THEN n = money
      money = money - n
      t$ = "Something rattles in the engine. A new part costs " + Cash$(CLNG(n)) + " credits."
  END SELECT
  SOUND 600, 2: SOUND 800, 2
  COLOR 11: Center 4, t$
  COLOR 7: Center 6, "(Press a key.)"
  early = PEN(0)                                 ' Forget a tap that came before anybody could read this
  k$ = WaitKey$
  LINE (0, 40)-(639, 84), 0, BF
END SUB

' You hear a rumour in the harbour. Mostly it is true, and lasts for some days.
SUB Gossip
  IF RND < .6 THEN
    DO: p = 1 + INT(RND * PORTS): LOOP WHILE p = here
    g = 1 + INT(RND * GOODS)
    newsGood(p) = g
    newsUntil(p) = day + 12
    IF RND < .6 THEN
      newsKind(p) = 1: t$ = highNews$(g)
    ELSE
      newsKind(p) = -1: t$ = lowNews$(g)
    END IF
    at = INSTR(t$, "@")
    Tell "News: " + LEFT$(t$, at - 1) + portName$(p) + MID$(t$, at + 1), 14
  ELSE
    Tell "You land on " + portName$(here) + ".", 7
  END IF
END SUB

' Madame Voss: pay her, or buy the moon.
SUB Lender
  choice = 1
  Tell "", 7
  DO
    ClearLeft
    COLOR 13: LOCATE 4, 3: PRINT "MADAME VOSS"
    COLOR 7
    LOCATE 6, 3: PRINT "She owns your loan, two banks and"
    LOCATE 7, 3: PRINT "a small moon by the name of Little Hope."
    LOCATE 9, 3: PRINT "You owe her "; Cash$(debt); " credits."
    LOCATE 10, 3: PRINT "She wants it back by day" + STR$(DAYS) + ", with" + STR$(INTEREST) + "%"
    LOCATE 11, 3: PRINT "a day until then."
    ShowChoice 13, 3, 38, "Pay as much as you can", choice = 1, 7
    ShowChoice 14, 3, 38, "Borrow 1,000 more", choice = 2, 7
    ShowChoice 15, 3, 38, "Buy the moon for " + Cash$(MOONPRICE), choice = 3, 14
    ShowChoice 16, 3, 38, "Goodbye", choice = 4, 7
    DrawBar
    ShowMessage
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = TapLine$(13, choice, tapped)
    IF k$ = "UP" THEN choice = (choice + 2) MOD 4 + 1
    IF k$ = "DOWN" THEN choice = choice MOD 4 + 1
    IF k$ = "ENTER" THEN
      SELECT CASE choice
        CASE 1
          pay& = debt
          IF pay& > money THEN pay& = money
          debt = debt - pay&: money = money - pay&
          IF pay& > 0 THEN SOUND 700, 2
          IF debt = 0 THEN Tell "'Clean hands,' says Madame Voss. 'How rare.' You owe her nothing.", 10 ELSE Tell "You pay " + Cash$(pay&) + ". You still owe " + Cash$(debt) + ".", 7
        CASE 2
          IF debt > 9000 THEN
            Tell "'You are in deep enough, my dear,' says Madame Voss.", 12
          ELSE
            debt = debt + 1000: money = money + 1000: SOUND 500, 2
            Tell "She counts out a thousand credits, twice.", 7
          END IF
        CASE 3
          IF debt > 0 THEN
            Tell "'First your debt, then your dreams,' says Madame Voss.", 12
          ELSEIF money < MOONPRICE THEN
            Tell "'Come back with " + Cash$(MOONPRICE) + ",' she says. 'It isn't going anywhere.'", 12
          ELSE
            money = money - MOONPRICE: over = 1
          END IF
      END SELECT
    END IF
  LOOP UNTIL k$ = "ESC" OR over OR (k$ = "ENTER" AND choice = 4)
  ClearLeft
END SUB

' What a tap means where there are four lines, the first one in row r. Nothing here can be undone, so it takes a
' second tap on the same line. Only the last one, which leaves, needs no more than one.
FUNCTION TapLine$ (r, choice, tapped)
  TapLine$ = ""
  i = tapY \ 14 + 2 - r
  IF tapX > 340 OR i < 0 OR i > 5 THEN EXIT FUNCTION
  IF i < 1 THEN i = 1
  IF i > 4 THEN i = 4
  choice = i
  IF i = tapped OR i = 4 THEN
    TapLine$ = "ENTER": tapped = 0
  ELSE
    tapped = i: Tell "Tap it again if you mean it.", 7
  END IF
END FUNCTION

SUB ClearLeft
  LINE (0, 30)-(376, 260), 0, BF
END SUB

SUB MakePrices
  FOR p = 1 TO PORTS
    IF newsUntil(p) < day THEN newsKind(p) = 0
    FOR g = 1 TO GOODS
      v! = usual(g) / 100 * factor(p, g) * (.8 + RND * .4)
      IF newsGood(p) = g AND newsKind(p) = 1 THEN v! = v! * 1.9
      IF newsGood(p) = g AND newsKind(p) = -1 THEN v! = v! * .5
      price(p, g) = INT(v! + .5)
      IF price(p, g) < 1 THEN price(p, g) = 1
    NEXT
  NEXT
  FOR g = 1 TO GOODS: noted(here, g) = price(here, g): NEXT
  notedDay(here) = day
END SUB

SUB MeetPirates
  gang$ = MID$("Tin Annie   Black GregorThe Twins   Uncle Knife ", INT(RND * 4) * 12 + 1, 12)
  gang$ = RTRIM$(gang$)
  toll& = 150 + money \ 10
  IF toll& > money THEN toll& = money
  SOUND 1200, 2: SOUND 700, 2: SOUND 1200, 2: SOUND 700, 2
  LINE (0, 28)-(639, 112), 0, BF
  FOR i = 0 TO 2                                 ' Their ships
    x = 520 + i * 30: y = 128 + i * 22
    LINE (x, y)-(x + 24, y - 7), 12: LINE (x, y)-(x + 24, y + 7), 12
    LINE (x + 24, y - 7)-(x + 24, y + 7), 12: PAINT (x + 16, y), 4, 12
  NEXT
  COLOR 12: Center 4, gang$ + " and company want a word with you."
  COLOR 7: Center 5, "'Your money or your cargo,' says the radio. It sounds bored."
  choice = 1
  early = PEN(0)
  DO
    ShowChoice 7, 8, 18, "Pay " + Cash$(toll&), choice = 1, 7
    ShowChoice 7, 32, 18, "Run  (" + LTRIM$(STR$(50 + engine * 12)) + "% luck)", choice = 2, 7
    ShowChoice 7, 56, 18, "Fight (" + LTRIM$(STR$(30 + shield * 18)) + "% luck)", choice = 3, 7
    k$ = WaitKey$
    IF k$ = "TAP" AND tapY > 60 AND tapY < 125 THEN choice = 1 - (tapX > 220) - (tapX > 412): k$ = "ENTER"
    IF k$ = "LEFT" AND choice > 1 THEN choice = choice - 1
    IF k$ = "RIGHT" AND choice < 3 THEN choice = choice + 1
  LOOP UNTIL k$ = "ENTER"
  LINE (0, 28)-(639, 112), 0, BF
  c = 10
  IF choice = 1 THEN
    money = money - toll&
    t$ = "They count it, wish you a good flight, and mean it."
  ELSEIF choice = 2 AND RND * 100 < 50 + engine * 12 THEN
    t$ = "You turn off the lights and dive behind a comet. They fly past."
  ELSEIF choice = 3 AND RND * 100 < 30 + shield * 18 THEN
    n = 600 + INT(RND * 10) * 100
    money = money + n
    t$ = "They run! There was a price on them: " + Cash$(CLNG(n)) + " credits for you."
    FOR i = 1 TO 12: LINE (240 + RND * 200, 150)-(520 + RND * 60, 120 + RND * 60), 14: SOUND 1500 - i * 90, .5: NEXT
  ELSE
    c = 12
    lost = 0
    FOR g = 1 TO GOODS
      n = (cargo(g) + 1) \ 2
      cargo(g) = cargo(g) - n: lost = lost + n
    NEXT
    IF lost = 0 THEN
      n = money \ 10: money = money - n
      t$ = "They board you, find no cargo, and take " + Cash$(CLNG(n)) + " credits instead."
    ELSE
      t$ = "They board you and take half of your cargo:" + STR$(lost) + " crates."
    END IF
    FOR i = 1 TO 8: SOUND 100 + RND * 80, 1: NEXT
  END IF
  LINE (400, 112)-(639, 190), 0, BF
  DrawShip 230, 150
  COLOR c: Center 4, t$
  COLOR 7: Center 6, "(Press a key.)"
  early = PEN(0)                                 ' Forget a tap that came before anybody could read this
  k$ = WaitKey$
  LINE (0, 28)-(639, 112), 0, BF
END SUB

SUB NewGame
  money = STARTMONEY: debt = STARTDEBT
  day = 1: hold = 20: engine = 0: shield = 0: over = 0: row = 1
  here = 1
  FOR g = 1 TO GOODS: cargo(g) = 0: NEXT
  FOR p = 1 TO PORTS
    notedDay(p) = 0: newsUntil(p) = 0: newsKind(p) = 0
  NEXT
  MakePrices
  Tell "Buy what is cheap here, green, and sell it where it is costly.", 7
END SUB

SUB PortScreen
  CLS
  DrawStars 380, 20, 639, 270, 70
  DrawPlanet here, 508, 140, 100
  COLOR 15: LOCATE 19, 64 - LEN(portName$(here)) \ 2: PRINT UCASE$(portName$(here));
  LINE (0, 266)-(639, 266), 8
  COLOR 8: LOCATE 25, 3: PRINT "Up, Down: choose   Right: buy   Left: sell   Enter: all of it   Esc: quit";
  redraw = -1
  DO
    IF redraw THEN
      ClearLeft
      COLOR 11
      LOCATE 3, 3: PRINT portText$(here, 1);
      LOCATE 4, 3: PRINT portText$(here, 2);
      COLOR 3
      LOCATE 6, 4: PRINT "Goods          price   usual   aboard";
      redraw = 0
    END IF
    DrawBar
    FOR g = 1 TO GOODS
      c = 7
      IF price(here, g) * 100& < usual(g) * 80& THEN c = 10
      IF price(here, g) * 100& > usual(g) * 125& THEN c = 12
      t$ = LEFT$(goodName$(g) + SPACE$(12), 12) + RIGHT$(SPACE$(8) + Cash$(price(here, g)), 8) + RIGHT$(SPACE$(8) + Cash$(CLNG(usual(g))), 8)
      IF cargo(g) > 0 THEN t$ = t$ + RIGHT$(SPACE$(9) + STR$(cargo(g)), 9)
      ShowChoice 6 + g, 4, 38, t$, row = g, c
    NEXT
    ShowChoice 14, 4, 38, "Shipyard: a better ship", row = 7, 7
    ShowChoice 15, 4, 38, "Madame Voss: your loan, and the moon", row = 8, 7
    ShowChoice 16, 4, 38, "Star map: fly on", row = 9, 14
    ShowMessage
    k$ = WaitKey$
    IF k$ = "TAP" AND tapX < 360 AND tapY > 74 AND tapY < 238 THEN
      r = tapY \ 14 - 5                                  ' The six goods, a gap, and three more lines
      IF r > 7 OR (r = 7 AND tapY < 175) THEN r = r - 1
      row = r: k$ = "ENTER"
      IF r < 1 THEN row = 1
      IF r > 9 THEN row = 9
    END IF
    SELECT CASE k$
      CASE "UP": row = (row + 7) MOD 9 + 1
      CASE "DOWN": row = row MOD 9 + 1
      CASE "RIGHT": IF row <= GOODS THEN Buy row, 1
      CASE "LEFT": IF row <= GOODS THEN Sell row, 1
      CASE "ENTER"
        SELECT CASE row
          CASE IS <= GOODS: IF cargo(row) > 0 THEN Sell row, cargo(row) ELSE Buy row, hold
          CASE 7: Shipyard: redraw = -1
          CASE 8: Lender: redraw = -1
          CASE 9: StarMap: EXIT SUB
        END SELECT
      CASE "ESC"
        Tell "Give up trading? Esc again leaves, any other key stays.", 15
        ShowMessage
        IF WaitKey$ = "ESC" THEN over = 4 ELSE Tell "Back to work.", 7
    END SELECT
  LOOP UNTIL over
END SUB

SUB Shipyard
  choice = 1
  Tell "", 7
  DO
    holdPrice& = hold * 80&
    enginePrice& = (engine + 1) * (engine + 1) * 2500&
    shieldPrice& = (shield + 1) * (shield + 1) * 1200&
    ClearLeft
    COLOR 11: LOCATE 4, 3: PRINT "THE SHIPYARD"
    DrawShip 40, 90
    a$ = LEFT$("Ten more crates of hold" + SPACE$(30), 30) + RIGHT$("  " + Cash$(holdPrice&), 6)
    IF hold >= 80 THEN a$ = "No ship is longer than yours"
    b$ = LEFT$("Engine" + STR$(engine + 2) + ", for shorter trips" + SPACE$(30), 30) + RIGHT$("  " + Cash$(enginePrice&), 6)
    IF engine >= 2 THEN b$ = "Your engine is the best there is"
    c$ = LEFT$("Shield" + STR$(shield + 1) + ", for bad company" + SPACE$(30), 30) + RIGHT$("  " + Cash$(shieldPrice&), 6)
    IF shield >= 3 THEN c$ = "Your shield is the best there is"
    ShowChoice 10, 3, 38, a$, choice = 1, 7
    ShowChoice 11, 3, 38, b$, choice = 2, 7
    ShowChoice 12, 3, 38, c$, choice = 3, 7
    ShowChoice 13, 3, 38, "Leave the yard", choice = 4, 7
    DrawBar
    ShowMessage
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = TapLine$(10, choice, tapped)
    IF k$ = "UP" THEN choice = (choice + 2) MOD 4 + 1
    IF k$ = "DOWN" THEN choice = choice MOD 4 + 1
    IF k$ = "ENTER" AND choice < 4 THEN
      cost& = holdPrice&
      IF choice = 2 THEN cost& = enginePrice&
      IF choice = 3 THEN cost& = shieldPrice&
      IF (choice = 1 AND hold >= 80) OR (choice = 2 AND engine >= 2) OR (choice = 3 AND shield >= 3) THEN
        Tell "'I can't improve on that,' says the smith.", 7
      ELSEIF cost& > money THEN
        SOUND 110, 2
        Tell "'No credits, no rivets,' says the smith.", 12
      ELSE
        money = money - cost&
        IF choice = 1 THEN hold = hold + 10
        IF choice = 2 THEN engine = engine + 1
        IF choice = 3 THEN shield = shield + 1
        SOUND 300, 1: SOUND 200, 1: SOUND 300, 1: SOUND 400, 2
        Tell "Hammering, sparks, and some swearing. It is done.", 10
      END IF
    END IF
  LOOP UNTIL k$ = "ESC" OR (k$ = "ENTER" AND choice = 4)
  ClearLeft
END SUB

' Choose where to go. Shows the prices you saw there last time.
SUB StarMap
  target = here MOD PORTS + 1
  CLS
  DrawStars 0, 20, 639, 236, 120
  FOR p = 1 TO PORTS
    DrawPlanet p, portX(p), portY(p), 14 + (p = 6) * -6
    COLOR 7
    LOCATE portY(p) \ 14 + 3, portX(p) \ 8 + 2 - LEN(portName$(p)) \ 2: PRINT portName$(p);
  NEXT
  COLOR 14: LOCATE portY(here) \ 14 - 1, portX(here) \ 8 - 2: PRINT "you";
  early = PEN(0)
  DO
    DrawBar
    LINE (portX(here), portY(here))-(portX(target), portY(target)), 14, , &H1111
    CIRCLE (portX(target), portY(target)), 26, 14
    LINE (0, 238)-(639, 349), 0, BF
    LINE (0, 238)-(639, 238), 8
    COLOR 14
    LOCATE 19, 3: PRINT "Fly to "; portName$(target); "?"; FlightDays(here, target); "days.";
    IF tapped = target THEN PRINT " Tap it again to go.";
    COLOR 3: LOCATE 20, 3: PRINT "Prices";
    COLOR 7: LOCATE 21, 3: PRINT "Here";
    LOCATE 22, 3
    IF notedDay(target) THEN PRINT "There, on day"; notedDay(target); ELSE PRINT "There, unknown";
    LOCATE 23, 3: PRINT "Aboard";
    FOR g = 1 TO GOODS
      col = 10 + g * 10
      COLOR 3: LOCATE 20, col: PRINT RIGHT$(SPACE$(9) + goodName$(g), 9);
      COLOR 7: LOCATE 21, col: PRINT RIGHT$(SPACE$(9) + Cash$(price(here, g)), 9);
      IF notedDay(target) THEN
        IF noted(target, g) > price(here, g) THEN COLOR 10 ELSE COLOR 12
        LOCATE 22, col: PRINT RIGHT$(SPACE$(9) + Cash$(noted(target, g)), 9);
      ELSE
        LOCATE 22, col: PRINT "        ?";
      END IF
      IF cargo(g) THEN COLOR 15: LOCATE 23, col: PRINT RIGHT$(SPACE$(9) + STR$(cargo(g)), 9);
    NEXT
    COLOR 8: LOCATE 25, 3: PRINT "Arrows: choose a port   Enter: fly   Esc: stay";
    k$ = WaitKey$
    LINE (portX(here), portY(here))-(portX(target), portY(target)), 0, , &H1111
    CIRCLE (portX(target), portY(target)), 26, 0
    DrawPlanet here, portX(here), portY(here), 14 + (here = 6) * -6
    DrawPlanet target, portX(target), portY(target), 14 + (target = 6) * -6
    IF k$ = "TAP" AND tapY < 238 THEN                     ' The first tap shows the prices, and the second one flies
      best = 80
      FOR p = 1 TO PORTS
        far = ABS(portX(p) - tapX) + ABS(portY(p) - tapY)
        IF p <> here AND far < best THEN best = far: goal = p
      NEXT
      IF best < 80 THEN target = goal: IF tapped = goal THEN k$ = "ENTER" ELSE tapped = goal
    ELSEIF k$ = "TAP" AND tapY < 272 THEN
      k$ = "ENTER"                                       ' On "Fly to ...?"
    END IF
    SELECT CASE k$
      CASE "RIGHT", "DOWN": DO: target = target MOD PORTS + 1: LOOP WHILE target = here
      CASE "LEFT", "UP": DO: target = (target + PORTS - 2) MOD PORTS + 1: LOOP WHILE target = here
      CASE "ENTER": Fly target: EXIT SUB
      CASE "ESC": EXIT SUB
    END SELECT
  LOOP
END SUB

SUB Tell (text$, c)
  message$ = text$: messageColor = c
END SUB

SUB ShowMessage
  LINE (0, 280)-(639, 322), 0, BF
  COLOR messageColor
  t$ = message$
  r = 21
  DO WHILE LEN(t$) > 74
    cut = 75
    DO UNTIL MID$(t$, cut, 1) = " ": cut = cut - 1: LOOP
    LOCATE r, 3: PRINT LEFT$(t$, cut - 1);
    t$ = MID$(t$, cut + 1): r = r + 1
  LOOP
  LOCATE r, 3: PRINT t$;
END SUB

SUB TitleScreen
  CLS
  DrawStars 0, 0, 639, 349, 220
  DrawPlanet 4, 470, 120, 110
  DrawPlanet 3, 120, 70, 40
  hold = 40: engine = 2
  DrawShip 150, 190
  LINE (120, 184)-(143, 186), 14, BF
  LINE (104, 190)-(143, 192), 12, BF
  LINE (124, 196)-(143, 198), 14, BF
  COLOR 14: Center 17, "S T A R   F R E I G H T"
  COLOR 7
  Center 19, "You have a small ship, a large debt and sixty days."
  Center 20, "Pay Madame Voss, and then buy the moon that she keeps for you."
  COLOR 11: Center 23, "Press Enter to take off"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  k$ = WaitKey$
  IF k$ = "ESC" THEN SCREEN 0: WIDTH 80: CLS : END
END SUB

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "TAP"
  LOOP WHILE k$ = ""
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
