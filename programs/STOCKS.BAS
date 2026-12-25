' Title: Thirty Days on the Exchange
' Kind: Adventures
' About: Read the news, buy low, sell high, and beat seven other investors.
' Keys: Arrows choose a company, Enter trades, Space ends the day. Esc quits.
' Touch: Tap a chart to trade, pull the bar to how many, and press Enter. Space ends the day. Buttons: enter, space
DEFINT A-Z
CONST DAYS = 30
CONST STARTCASH = 1000
CONST TRUST = 75              ' How often the news is right, in percent. Try 100, or 50.
CONST FIRMS = 6, HEADLINES = 34, RIVALS = 7
CONST BEFORE = 12             ' Days on the charts before you start
CONST CHARTW = 208, CHARTH = 128

DIM SHARED firm$(FIRMS), trade$(FIRMS), wild(FIRMS), first(FIRMS), hue(FIRMS)
DIM SHARED price!(FIRMS, BEFORE + DAYS + 1), owned(FIRMS), paid AS LONG
DIM SHARED newsFirm(HEADLINES), effect(HEADLINES), news$(HEADLINES), used(HEADLINES)
DIM SHARED rival$(RIVALS), rivalMoney(RIVALS) AS LONG
DIM SHARED cash AS LONG, day, chosen, today1, today2, quit, message$
DIM SHARED tapX, tapY, tapTime#, holding       ' Where the screen was touched. holding: a finger that stays repeats (1) or pulls (2).

RANDOMIZE TIMER
FOR i = 1 TO FIRMS: READ firm$(i), trade$(i), first(i), wild(i), hue(i): NEXT
FOR i = 1 TO RIVALS: READ rival$(i): NEXT
FOR i = 1 TO HEADLINES: READ newsFirm(i), effect(i), news$(i): NEXT

SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  NewGame
  DO
    TradeDay
    IF NOT quit THEN day = day + 1: IF day <= DAYS THEN NightFalls
  LOOP UNTIL quit OR day > DAYS
  again = 0
  IF NOT quit THEN again = EndScreen
LOOP WHILE again
SCREEN 0: WIDTH 80: CLS
END

' Companies: name, what they sell, first price, how wild the price is in percent, colour
DATA Fogg & Daughters, "umbrellas", 42, 3, 11
DATA Teapot Steamships, "passengers and mail", 85, 3, 9
DATA Mole Mining, "copper", 31, 5, 6
DATA Grand Cookie, "cookies", 64, 2, 14
DATA Zephyr Airships, "travel by air", 120, 7, 13
DATA Inkwell Press, "newspapers", 53, 3, 10
DATA Augusta Penny, Old Mr. Threadgold, The Baron, Sister Constance, "Colm, the barber", Professor Null, A cat named Broker
' The news: which company (0 is all of them), what it does to the price in percent, and the text
DATA 1, 18, "The almanac promises forty days of rain. Everybody looks at the sky."
DATA 1, -16, "Sunshine breaks all records. Children ask what umbrellas are for."
DATA 1, 13, "A prince is seen under a Fogg umbrella. It wasn't even raining."
DATA 1, -14, "Fogg's new pocket umbrella opens by itself, in pockets."
DATA 1, 10, "The daughters take over the firm from old Mr. Fogg. About time, they say."
DATA 2, 15, "A Teapot steamer crosses the ocean in six days, and is early for dinner."
DATA 2, -18, "A Teapot steamer runs aground. The captain calls it a visit."
DATA 2, 12, "The canal lowers its tolls. Steamships line up around the bend."
DATA 2, -12, "Coal costs more again. Steamship owners look thoughtful."
DATA 2, 9, "The post office gives all overseas letters to Teapot Steamships."
DATA 3, 20, "Mole Mining finds copper under its own canteen."
DATA 3, -17, "There is water in the deepest Mole mine, and the pumps are on strike."
DATA 3, 14, "The telephone comes to every village. That takes a lot of copper wire."
DATA 3, -13, "A professor makes wire out of sugar. It works until it rains."
DATA 3, -9, "The miners ask for Saturdays. The owners ask what Saturdays are."
DATA 4, 11, "Doctors advise a cookie a day. The study was paid for in cookies."
DATA 4, -12, "Somebody finds a button in a Grand Cookie. Then somebody finds a shoe."
DATA 4, 13, "The army orders eleven million cookies and won't say why."
DATA 4, -10, "Sugar is expensive. Grand Cookie makes the holes bigger."
DATA 4, 9, "The cookie tin with the kitten on it is sold out by noon."
DATA 5, 27, "An airship flies around the world. The passengers complain about the tea."
DATA 5, -28, "An airship leaves without its passengers, and without its mast."
DATA 5, 21, "The mayor wants a landing place for airships on top of the town hall."
DATA 5, -22, "The price of gas goes up. The airships do not."
DATA 5, 16, "A film star gets married in an airship, nine hundred meters up."
DATA 6, 11, "Inkwell's new crossword brings work to a stop in three ministries."
DATA 6, -13, "The Inkwell papers print the wrong winner. Twice."
DATA 6, 14, "There will be an election. Everybody buys three newspapers, to be sure."
DATA 6, -11, "Paper is scarce. The Sunday edition is a postcard."
DATA 6, 10, "Inkwell starts a serial about a detective and his goat."
DATA 0, 8, "The bank lowers its interest. Brokers dance on the steps."
DATA 0, -8, "The bank raises its interest. Brokers sit down on the steps."
DATA 0, -11, "Somebody shouts 'Sell!' He meant his bicycle, but now it is too late."
DATA 0, 7, "A good harvest and a mild winter. The whole exchange hums."

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

FUNCTION Dollars$ (n AS LONG)
  t$ = LTRIM$(STR$(ABS(n)))
  FOR i = LEN(t$) - 3 TO 1 STEP -3: t$ = LEFT$(t$, i) + "," + MID$(t$, i + 1): NEXT
  IF n < 0 THEN t$ = "-" + t$
  Dollars$ = CHR$(36) + t$
END FUNCTION

' Today's price of a share, in whole dollars.
FUNCTION PriceNow (f)
  PriceNow = INT(price!(f, BEFORE + day) + .5)
END FUNCTION

FUNCTION Worth&
  total& = cash
  FOR f = 1 TO FIRMS: total& = total& + CLNG(owned(f)) * PriceNow(f): NEXT
  Worth& = total&
END FUNCTION

' ---- The market ----

SUB NewGame
  cash = STARTCASH: day = 1: chosen = 1: quit = 0
  FOR i = 1 TO HEADLINES: used(i) = 0: NEXT
  FOR i = 1 TO RIVALS: rivalMoney(i) = STARTCASH: NEXT
  FOR f = 1 TO FIRMS
    owned(f) = 0
    price!(f, 1) = first(f)
    FOR d = 2 TO BEFORE + 1: price!(f, d) = Moved!(price!(f, d - 1), f, 0): NEXT
  NEXT
  MorningNews
  message$ = "Good news lifts a price. Buy before the others do."
END SUB

' A price after one day, with a push from the news in percent.
FUNCTION Moved! (p!, f, extra!)
  q! = p! * (1 + extra! / 100 + (RND + RND - 1) * wild(f) / 100)
  IF q! < 2 THEN q! = 2
  IF q! > 900 THEN q! = 900
  Moved! = q!
END FUNCTION

FUNCTION PickNews
  left1 = 0
  FOR i = 1 TO HEADLINES: left1 = left1 - (used(i) = 0): NEXT
  IF left1 < 3 THEN FOR i = 1 TO HEADLINES: used(i) = 0: NEXT
  DO: n = 1 + INT(RND * HEADLINES): LOOP WHILE used(n)
  used(n) = -1
  PickNews = n
END FUNCTION

' The paper comes. A part of what it does to the prices has happened before you can blink.
SUB MorningNews
  today1 = PickNews
  today2 = 0
  IF RND < .45 THEN
    today2 = PickNews
    IF newsFirm(today2) = newsFirm(today1) OR newsFirm(today1) = 0 OR newsFirm(today2) = 0 THEN used(today2) = 0: today2 = 0
  END IF
  FOR f = 1 TO FIRMS
    price!(f, BEFORE + day) = price!(f, BEFORE + day) * (1 + Push!(f) * .35 / 100)
  NEXT
END SUB

' What today's news does to a company, in percent.
FUNCTION Push! (f)
  p! = 0
  IF newsFirm(today1) = f OR newsFirm(today1) = 0 THEN p! = effect(today1)
  IF today2 > 0 THEN IF newsFirm(today2) = f THEN p! = p! + effect(today2)
  Push! = p!
END FUNCTION

' From one day to the next. day has just been counted up.
SUB NightFalls
  FOR f = 1 TO FIRMS
    p! = Push!(f) * .65
    IF p! <> 0 AND RND * 100 > TRUST THEN p! = p! * -.6       ' Sometimes the paper is wrong
    price!(f, BEFORE + day) = Moved!(price!(f, BEFORE + day - 1), f, p!)
  NEXT
  FOR i = 1 TO RIVALS
    luck! = (RND * 11 - 5 + i * .15) / 100
    rivalMoney(i) = rivalMoney(i) * (1 + luck!)
  NEXT
  MorningNews
  SOUND 500, 2: SOUND 660, 2
  message$ = "Day" + STR$(day) + ". You are number" + STR$(Rank) + " of" + STR$(RIVALS + 1) + "."
END SUB

FUNCTION Rank
  r = 1: mine& = Worth&
  FOR i = 1 TO RIVALS: r = r - (rivalMoney(i) > mine&): NEXT
  Rank = r
END FUNCTION

' ---- Playing a day ----

SUB TradeDay
  CLS
  FOR f = 1 TO FIRMS: DrawChart f: NEXT
  COLOR 7
  LINE (8, 272)-(631, 326), 1, B: LINE (8, 272)-(631, 287), 1, BF
  COLOR 14: LOCATE 18, 3: PRINT " THE MORNING PAPER ";
  COLOR 15: LOCATE 19, 3: PRINT news$(today1);
  IF today2 > 0 THEN LOCATE 20, 3: PRINT news$(today2);
  COLOR 8: LOCATE 29, 3: PRINT "Arrows: choose    Enter: buy or sell    Space: end the day    Esc: quit";
  early = PEN(0)                                         ' Forget a tap from the day before
  DO
    DrawTop
    DrawFrame chosen, 15
    ShowFirm
    k$ = WaitKey$
    DrawFrame chosen, 8
    IF k$ = "TAP" THEN                                   ' A chart, or the words at the bottom
      IF tapY < 274 THEN
        chosen = Within((tapX - 8) \ CHARTW, 0, 2) + 1 - 3 * (tapY >= 17 + CHARTH): k$ = "ENTER"
        DrawFrame chosen, 15: ShowFirm
      ELSEIF tapY > 436 THEN
        IF tapX > 150 AND tapX < 320 THEN k$ = "ENTER"
        IF tapX >= 320 AND tapX < 495 THEN k$ = " "
      END IF
    END IF
    SELECT CASE k$
      CASE "LEFT": chosen = (chosen + FIRMS - 2) MOD FIRMS + 1
      CASE "RIGHT": chosen = chosen MOD FIRMS + 1
      CASE "UP", "DOWN": chosen = (chosen + 2) MOD FIRMS + 1
      CASE "ENTER": TradeShares
      CASE "ESC"
        message$ = "Leave the exchange? Esc again: yes. Any other key: no."
        ShowFirm
        IF WaitKey$ = "ESC" THEN quit = -1 ELSE message$ = "The doors stay open until four."
    END SELECT
  LOOP UNTIL k$ = " " OR quit
END SUB

SUB DrawTop
  COLOR 15: LOCATE 1, 2
  t$ = "Day" + STR$(day) + " of" + STR$(DAYS) + "     Cash " + Dollars$(cash) + "     Shares " + Dollars$(Worth& - cash) + "     Together " + Dollars$(Worth&)
  PRINT LEFT$(t$ + SPACE$(78), 78);
END SUB

SUB ShowFirm
  f = chosen
  COLOR hue(f): LOCATE 22, 3: PRINT LEFT$(firm$(f) + ", " + trade$(f) + SPACE$(39), 39);
  COLOR 7
  LOCATE 23, 3: PRINT "One share costs"; LEFT$(STR$(PriceNow(f)) + SPACE$(8), 8);
  LOCATE 24, 3: PRINT "You own"; LEFT$(STR$(owned(f)) + " shares, worth " + Dollars$(CLNG(owned(f)) * PriceNow(f)) + SPACE$(30), 30);
  COLOR 11: LOCATE 27, 3: PRINT LEFT$(message$ + SPACE$(76), 76);
END SUB

' Left and Right choose how many to buy or sell, Enter does it.
SUB TradeShares
  f = chosen
  p = PriceNow(f)
  most& = cash \ p
  IF most& > 9000 - owned(f) THEN most& = 9000 - owned(f)
  n = 0: held = 0: lastKey$ = "": lastTime# = 0
  LINE (330, 329)-(631, 408), 0, BF
  LINE (332, 330)-(631, 406), 14, B
  DO
    COLOR 15: LOCATE 22, 44
    IF n > 0 THEN
      t$ = "Buy" + STR$(n) + " for " + Dollars$(CLNG(n) * p)
    ELSEIF n < 0 THEN
      t$ = "Sell" + STR$(-n) + " for " + Dollars$(-CLNG(n) * p)
    ELSE
      t$ = "How many?"
    END IF
    PRINT LEFT$(t$ + SPACE$(33), 33);
    LINE (344, 355)-(608, 365), 8, BF                    ' All that you can sell, and all that you can buy
    zero = 344 + 264& * owned(f) \ (owned(f) + most& + 1)
    x = zero + 264& * n \ (owned(f) + most& + 1)
    IF n > 0 THEN LINE (zero, 355)-(x, 365), 10, BF
    IF n < 0 THEN LINE (x, 355)-(zero, 365), 12, BF
    LINE (zero, 353)-(zero, 367), 15
    COLOR 7: LOCATE 24, 44: PRINT "Left: sell  Right: buy  Enter: ok";
    COLOR 8: LOCATE 25, 44: PRINT "Up: all you can   Down: sell all";
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      IF tapX < 326 OR tapY < 322 OR tapY > 436 THEN
        k$ = "ESC"                                       ' Beside the window
      ELSEIF tapY < 349 THEN
        IF n <> 0 THEN k$ = "ENTER"
      ELSEIF tapY < 370 THEN                             ' The bar goes where the finger is
        n = (tapX - zero) * (owned(f) + most& + 1) / 264
        IF n > most& THEN n = most&
        IF n < -owned(f) THEN n = -owned(f)
        holding = 2: tapTime# = 0
      ELSEIF tapY < 385 THEN
        IF tapX > 528 THEN k$ = "ENTER" ELSE IF tapX > 432 THEN k$ = "RIGHT" ELSE k$ = "LEFT"
        holding = 1
      ELSE
        IF tapX < 476 THEN k$ = "UP" ELSE k$ = "DOWN"
      END IF
    END IF
    IF k$ = lastKey$ AND TIMER - lastTime# < .25 THEN held = held + 1 ELSE held = 0
    lastKey$ = k$: lastTime# = TIMER
    size = 1 + held \ 5: IF size > 1 THEN size = size * size        ' Hold the key to go faster
    IF size > 100 THEN size = 100
    SELECT CASE k$
      CASE "RIGHT": n = n + size: IF n > most& THEN n = most&
      CASE "LEFT": n = n - size: IF n < -owned(f) THEN n = -owned(f)
      CASE "UP": n = most&
      CASE "DOWN": n = -owned(f)
    END SELECT
  LOOP UNTIL k$ = "ENTER" OR k$ = "ESC"
  LINE (330, 329)-(631, 408), 0, BF
  IF k$ = "ESC" OR n = 0 THEN message$ = "You think about it, and leave it as it is.": EXIT SUB
  owned(f) = owned(f) + n
  cash = cash - CLNG(n) * p
  IF n > 0 THEN
    message$ = "You buy" + STR$(n) + " shares of " + firm$(f) + "."
    SOUND 400, 1: SOUND 600, 1
  ELSE
    message$ = "You sell" + STR$(-n) + " shares of " + firm$(f) + "."
    SOUND 600, 1: SOUND 400, 1
  END IF
  DrawChart f
END SUB

FUNCTION Within (n, low, high)
  Within = n
  IF n < low THEN Within = low
  IF n > high THEN Within = high
END FUNCTION

' ---- Charts ----

SUB DrawFrame (f, c)
  x = 8 + ((f - 1) MOD 3) * CHARTW: y = 17 + ((f - 1) \ 3) * CHARTH
  LINE (x, y)-(x + CHARTW - 4, y + CHARTH - 4), c, B
END SUB

SUB DrawChart (f)
  x0 = 8 + ((f - 1) MOD 3) * CHARTW: y0 = 17 + ((f - 1) \ 3) * CHARTH
  LINE (x0, y0)-(x0 + CHARTW - 4, y0 + CHARTH - 4), 0, BF
  DrawFrame f, 8
  row = 2 + ((f - 1) \ 3) * 8: col = 3 + ((f - 1) MOD 3) * 26
  COLOR hue(f): LOCATE row + 1, col: PRINT firm$(f);
  now = BEFORE + day
  change! = (price!(f, now) / price!(f, now - 1) - 1) * 100
  COLOR 15: LOCATE row + 1, col + 19: PRINT RIGHT$("    " + LTRIM$(STR$(PriceNow(f))), 4);
  IF owned(f) > 0 THEN COLOR 7: LOCATE row + 2, col: PRINT "own" + STR$(owned(f));
  IF change! >= 0 THEN COLOR 10: s$ = "+" ELSE COLOR 12: s$ = "-"
  IF ABS(change!) < .5 THEN COLOR 7: s$ = ""
  LOCATE row + 2, col + 18: PRINT RIGHT$("     " + s$ + LTRIM$(STR$(INT(ABS(change!) + .5))) + "%", 5);

  low! = 9999: high! = 0
  FOR d = 1 TO now
    IF price!(f, d) < low! THEN low! = price!(f, d)
    IF price!(f, d) > high! THEN high! = price!(f, d)
  NEXT
  IF high! < low! * 1.3 THEN high! = low! * 1.3          ' A quiet price shouldn't look wild
  bottom = y0 + CHARTH - 10: tall = CHARTH - 62
  FOR i = 0 TO 2
    y = bottom - i * tall \ 2
    LINE (x0 + 6, y)-(x0 + CHARTW - 10, y), 8, , &H1111
  NEXT
  LINE (x0 + 8 + BEFORE * 4.5, bottom - tall)-(x0 + 8 + BEFORE * 4.5, bottom), 8, , &H3333    ' Your first day
  FOR d = 1 TO now
    x = x0 + 8 + (d - 1) * 4.5
    y = bottom - (price!(f, d) - low!) / (high! - low!) * tall
    LINE (x, y)-(x, bottom), hue(f), , &H1111
    IF d > 1 THEN LINE (oldX, oldY)-(x, y), hue(f): LINE (oldX, oldY + 1)-(x, y + 1), hue(f)
    oldX = x: oldY = y
  NEXT
  CIRCLE (x, y), 3, 15: PAINT (x, y), 15, 15
END SUB

' ---- Beginning and end ----

SUB TitleScreen
  CLS
  FOR i = 0 TO 4: LINE (140 - i * 9, 190 + i * 7)-(500 + i * 9, 196 + i * 7), 7 + (i AND 1), BF: NEXT
  LINE (150, 90)-(490, 190), 8, BF                       ' The exchange, with its columns
  FOR i = 0 TO 6
    x = 164 + i * 48
    LINE (x, 96)-(x + 22, 188), 7, BF
    LINE (x + 4, 96)-(x + 4, 188), 15: LINE (x + 16, 96)-(x + 16, 188), 8
    LINE (x - 4, 90)-(x + 26, 96), 15, BF: LINE (x - 4, 184)-(x + 26, 190), 15, BF
  NEXT
  LINE (140, 78)-(500, 90), 7, BF
  LINE (140, 78)-(320, 22), 15: LINE (320, 22)-(500, 78), 15: LINE (140, 78)-(500, 78), 15
  PAINT (320, 60), 7, 15
  CIRCLE (320, 56), 14, 8: PAINT (320, 56), 14, 8
  LINE (320, 56)-(320, 46), 0: LINE (320, 56)-(328, 58), 0
  LINE (0, 226)-(639, 229), 8, BF
  COLOR 14: Center 17, "THIRTY DAYS ON THE EXCHANGE"
  COLOR 7
  Center 19, "An aunt has left you " + Dollars$(STARTCASH) + " and a subscription to the morning paper."
  Center 20, "Good news lifts a price, now and overnight. Three times out of four."
  Center 22, "Seven others have started today, too. One of them is a cat."
  COLOR 11: Center 25, "Press Enter to climb the steps"
  oldY = 440: y = 440
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  x = 0
  DO                                                     ' A price that never rests
    x = x + 4
    IF x > 636 THEN x = 4: oldY = y
    LINE (x - 3, 412)-(x + 12, 476), 0, BF
    y = y + RND * 15 - 7.5
    IF y < 418 THEN y = 422
    IF y > 470 THEN y = 466
    IF y > oldY THEN c = 12 ELSE c = 10
    LINE (x - 4, oldY)-(x, y), c: LINE (x - 4, oldY + 1)-(x, y + 1), c
    oldY = y
    t# = TIMER
    DO: k$ = INKEY$: IF PEN(0) THEN k$ = "TAP"
    LOOP WHILE k$ = "" AND TIMER < t# + .05 AND TIMER >= t#
  LOOP WHILE k$ = ""
  IF k$ = CHR$(27) THEN SCREEN 0: WIDTH 80: CLS : END
END SUB

' The ranking. Gives -1 to play again.
FUNCTION EndScreen
  DIM who$(RIVALS + 1), rich(RIVALS + 1) AS LONG
  day = DAYS                                             ' Shares count at the last price
  FOR i = 1 TO RIVALS: who$(i) = rival$(i): rich(i) = rivalMoney(i): NEXT
  who$(RIVALS + 1) = "You": rich(RIVALS + 1) = Worth&
  FOR i = 1 TO RIVALS                                    ' Sort them, the richest first
    FOR j = i + 1 TO RIVALS + 1
      IF rich(j) > rich(i) THEN SWAP rich(i), rich(j): SWAP who$(i), who$(j)
    NEXT
  NEXT
  CLS
  COLOR 14: Center 2, "THE BELL RINGS FOR THE LAST TIME"
  FOR i = RIVALS + 1 TO 1 STEP -1                        ' From the last place up to the first
    y = 48 + i * 32
    IF who$(i) = "You" THEN c = 14: place = i ELSE c = 3
    size = rich(i) * 300 / (rich(1) + 1)
    COLOR 15: IF c = 3 THEN COLOR 7
    LOCATE 4 + i * 2, 4: PRINT LTRIM$(STR$(i)) + "."; : LOCATE 4 + i * 2, 8: PRINT who$(i);
    LINE (240, y)-(240 + size, y + 13), c, BF
    LOCATE 4 + i * 2, 70: PRINT RIGHT$(SPACE$(9) + Dollars$(rich(i)), 9);
    SOUND 300 + (9 - i) * 60, 1
    t# = TIMER: DO: LOOP WHILE TIMER < t# + .3 AND TIMER >= t#
  NEXT
  SELECT CASE place
    CASE 1: c = 10: t$ = "First! They ring the bell once more, only for you.": PLAY "MB T140 L8 O3 C E G O4 C4 O3 G O4 C2"
    CASE 2, 3: c = 10: t$ = "On the winners' steps. People ask you for advice now.": PLAY "MB T140 L8 O3 C E G O4 C2"
    CASE 4, 5: c = 11: t$ = "In the middle, with the sensible people. Your aunt would nod."
    CASE 6, 7: c = 12: t$ = "Not your month. The brokers are very kind about it.": PLAY "MB T100 L8 O2 E D C2"
    CASE ELSE: c = 12: t$ = "Last of all. The cat looks at you with pity.": PLAY "MB T100 L4 O2 E- D C2"
  END SELECT
  COLOR c: Center 24, t$
  IF rich(place) >= STARTCASH THEN t$ = "You have made " + Dollars$(rich(place) - STARTCASH) + " in thirty days." ELSE t$ = "You have lost " + Dollars$(STARTCASH - rich(place)) + ". The paper was worth it."
  COLOR 7: Center 25, t$
  COLOR 11: Center 28, "Enter: thirty more days      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): tapTime# = TIMER + .4: k$ = "TAP"
    IF holding AND PEN(3) AND TIMER > tapTime# THEN
      IF holding = 2 THEN tapX = PEN(4)
      tapTime# = TIMER + .05: k$ = "TAP"
    END IF
  LOOP WHILE k$ = ""
  holding = 0
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "UP"
    CASE CHR$(0) + "P": k$ = "DOWN"
    CASE CHR$(0) + "K": k$ = "LEFT"
    CASE CHR$(0) + "M": k$ = "RIGHT"
    CASE CHR$(13): k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = k$
END FUNCTION
