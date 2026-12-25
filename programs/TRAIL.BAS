' Title: The Long Way West
' Kind: Adventures
' About: Bring four people, some oxen and a wagon 1400 miles across the land.
' Keys: Arrows choose and change, Enter goes on, Space stops the wagon and shoots. Esc quits.
' Touch: Tap to stop, and tap what to do or to buy; the arrow gives it back. On a hunt, hold to walk, let go to fire. Buttons: left
DEFINT A-Z
CONST STARTMONEY = 200        ' Dollars to spend in the first store. Try 400.
CONST HUNTTIME = 25           ' Seconds that a hunt lasts
CONST CARRY = 150             ' Pounds of meat that you can carry back
CONST SNOWDAY = 150           ' Days after the 15th of May until the snow comes
CONST PEOPLE = 4, STOPS = 9, GOODS = 5
CONST FOOD = 1, BULLETS = 2, OXEN = 3, WHEELS = 4, MEDICINE = 5
CONST TOWN = 1, RIVER = 2, FORT = 3, SIGHT = 4, VALLEY = 5

DIM SHARED person$(PEOPLE), health(PEOPLE), sick(PEOPLE), illness$(PEOPLE)
DIM SHARED stopName$(STOPS), stopMile(STOPS), stopKind(STOPS), stopText$(STOPS), mapX(STOPS), mapY(STOPS)
DIM SHARED have(GOODS), goodName$(GOODS), cost(GOODS), pack(GOODS), unit$(GOODS)
DIM SHARED money, miles, day, pace, ration, nextStop, over, land, shift, warned
DIM SHARED paceName$(3), rationName$(3)
DIM SHARED tapX, tapY                                  ' Where the screen was touched

RANDOMIZE TIMER
FOR i = 1 TO PEOPLE: READ person$(i): NEXT
FOR i = 0 TO STOPS: READ stopName$(i), stopMile(i), stopKind(i), mapX(i), mapY(i), stopText$(i): NEXT
FOR i = 1 TO GOODS: READ goodName$(i), cost(i), pack(i), unit$(i): NEXT
FOR i = 1 TO 3: READ paceName$(i): NEXT
FOR i = 1 TO 3: READ rationName$(i): NEXT

' Who travels with you. Put your own friends here.
DATA Ada, Ben, Clara, Dan
' Places: name, miles from the start, kind, where it is on the map, and what you find there
DATA Maple Ford, 0, 1, 296, 104, "The last town. Even the dogs wish you luck."
DATA the Big Muddy, 130, 2, 268, 96, "Brown water, wide as a lake, and in no hurry."
DATA Fort Bellamy, 310, 3, 232, 108, "Four log walls, one cannon, and a cook who is proud of his beans."
DATA Needle Rock, 460, 4, 202, 88, "You have seen it for three days. Everybody scratches a name into it, and so do you."
DATA Elk River, 610, 2, 172, 74, "Clear and cold, and quicker than it looks."
DATA Fort Harker, 780, 3, 140, 86, "They sell everything here, at the price of everything else."
DATA the High Pass, 940, 4, 108, 62, "From up here all the water runs west. So will you."
DATA Cold River, 1090, 2, 82, 78, "It comes straight out of the snow, and it sounds angry."
DATA Fort Linden, 1230, 3, 58, 104, "A garden, a school, a barber. You had forgotten about barbers."
DATA Green Valley, 1400, 5, 26, 92, "Green Valley!"
' Things to buy: name, price in dollars, how much you get for it, unit
DATA Food, 2, 20, "lb", Bullets, 2, 20, "", Oxen, 20, 1, "", Spare wheels, 10, 1, "", Medicine, 6, 1, ""
DATA "steady", "fast", "grueling"
DATA "plenty", "small", "scraps"

SCREEN 7, , 1, 0              ' Draw on page 1, show page 0. Page 2 keeps the background.
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  IF over = 0 THEN NewGame: Journey
LOOP WHILE EndScreen
SCREEN 0: WIDTH 80: CLS
END

SUB Center (row, text$)
  LOCATE row, 21 - LEN(text$) \ 2: PRINT text$;
END SUB

FUNCTION Num$ (n)
  Num$ = LTRIM$(STR$(n))
END FUNCTION

' The date, counted from the 15th of May.
FUNCTION TheDate$
  d = day + 15: m = 1
  DO WHILE d > VAL(MID$("3130313130313031", m * 2 - 1, 2))
    d = d - VAL(MID$("3130313130313031", m * 2 - 1, 2)): m = m + 1
  LOOP
  TheDate$ = RTRIM$(MID$("May  June July Aug. Sept.Oct. Nov. Dec. ", m * 5 - 4, 5)) + STR$(d)
END FUNCTION

' The colour of somebody's shirt.
FUNCTION Shirt (i)
  Shirt = VAL(MID$("09121315", ((i - 1) MOD 4) * 2 + 1, 2))
END FUNCTION

FUNCTION Alive
  n = 0
  FOR i = 1 TO PEOPLE: n = n - (health(i) > 0): NEXT
  Alive = n
END FUNCTION

SUB NewGame
  FOR i = 1 TO PEOPLE: health(i) = 90 + RND * 10: sick(i) = 0: NEXT
  FOR i = 1 TO GOODS: have(i) = 0: NEXT
  have(OXEN) = 2: have(FOOD) = 60
  money = STARTMONEY: miles = 0: day = 0: pace = 1: ration = 1: nextStop = 1: over = 0: warned = 0
  Store
END SUB

' ---- On the way ----

SUB Journey
  DrawLand
  DO WHILE over = 0
    OneDay
    IF over = 0 AND miles >= stopMile(nextStop) THEN
      miles = stopMile(nextStop)
      ArriveAtStop
      IF over = 0 THEN nextStop = nextStop + 1: DrawLand
    END IF
  LOOP
END SUB

SUB OneDay
  day = day + 1
  speed = 10 + pace * 4
  IF have(OXEN) < 4 THEN speed = speed * (have(OXEN) + 2) \ 6
  IF land = 3 THEN speed = speed * 3 \ 4                 ' Mountains
  IF day > SNOWDAY THEN speed = speed \ 2
  miles = miles + speed + INT(RND * 3)
  IF miles > stopMile(nextStop) THEN miles = stopMile(nextStop)
  LiveOneDay 0
  IF day = SNOWDAY + 1 THEN DrawLand                     ' The land turns white
  FOR f = 1 TO 8
    t# = TIMER
    shift = shift + pace + 1
    PCOPY 2, 1
    DrawRoadside
    DrawWagon 130, 86, shift \ 2
    DrawPanel ""
    PCOPY 1, 0
    k$ = INKEY$
    IF k$ = " " OR k$ = CHR$(13) OR PEN(0) THEN stopping = -1
    IF k$ = CHR$(27) THEN AskToLeave
    DO: LOOP WHILE TIMER < t# + .05 AND TIMER >= t#
    IF over THEN EXIT SUB
  NEXT
  CheckParty
  IF over THEN EXIT SUB
  IF RND < .17 THEN Adventure
  IF have(FOOD) >= 60 THEN warned = 0
  IF have(FOOD) < 60 AND warned = 0 THEN
    warned = 1: Happens "There is hardly any food left. Make camp and hunt, or give everybody less."
  END IF
  CheckParty
  IF stopping AND over = 0 THEN CampMenu
END SUB

' What a day does to the food and to everybody's health.
SUB LiveOneDay (resting)
  eaten = Alive * (4 - ration)
  hungry = have(FOOD) < eaten
  have(FOOD) = have(FOOD) - eaten: IF have(FOOD) < 0 THEN have(FOOD) = 0
  FOR i = 1 TO PEOPLE
    IF health(i) > 0 THEN
      change = 2 - ration                                ' 1, 0 or -1
      IF resting THEN change = change + 4 ELSE change = change - (pace - 1) * 2
      IF hungry THEN change = change - 5
      IF day > SNOWDAY THEN change = change - 4
      IF sick(i) > 0 THEN sick(i) = sick(i) - 1: change = change - 5 + resting * -2
      health(i) = health(i) + change
      IF health(i) > 100 THEN health(i) = 100
      IF health(i) < 0 THEN health(i) = 0
      IF health(i) = 0 THEN sick(i) = -1                 ' Somebody to bury
    END IF
  NEXT
END SUB

SUB CheckParty
  FOR i = 1 TO PEOPLE
    IF health(i) = 0 AND sick(i) = -1 THEN
      sick(i) = 0
      PLAY "MB T90 L4 O2 G E- C2"
      Happens person$(i) + " has died. You put up a cross of wagon wood, and stand there for a while."
    END IF
  NEXT
  IF Alive = 0 THEN over = 2
  IF over = 0 AND have(OXEN) = 0 THEN
    Happens "The last ox is gone. Nobody can pull this wagon, not even all of you."
    over = 3
  END IF
END SUB

' Things that happen on the way. Add your own!
SUB Adventure
  who = 1 + INT(RND * PEOPLE)
  DO WHILE health(who) = 0: who = who MOD PEOPLE + 1: LOOP
  SELECT CASE INT(RND * 13)
    CASE 0, 1, 2
      illness$(who) = MID$("a fever     a bad cough a snakebite the shakes  ", INT(RND * 4) * 12 + 1, 12)
      t$ = person$(who) + " has " + RTRIM$(illness$(who)) + "."
      IF have(MEDICINE) > 0 THEN
        have(MEDICINE) = have(MEDICINE) - 1: sick(who) = 2
        t$ = t$ + " You have medicine, and it helps."
      ELSE
        sick(who) = 7 + INT(RND * 5)
        t$ = t$ + " You have no medicine. Rest would be good."
      END IF
    CASE 3
      IF have(WHEELS) > 0 THEN
        have(WHEELS) = have(WHEELS) - 1
        t$ = "A wheel breaks on a stone. You put on a spare one before the tea is cold."
      ELSE
        t$ = "A wheel breaks, and you have no spare one. Mending it takes four days."
        FOR i = 1 TO 4: day = day + 1: LiveOneDay -1: NEXT
      END IF
    CASE 4
      IF have(OXEN) > 1 THEN
        have(OXEN) = have(OXEN) - 1
        t$ = "One of the oxen lies down in the grass and doesn't get up again."
      ELSE
        t$ = "The ox is limping. You walk next to it and tell it about Green Valley."
      END IF
    CASE 5
      t$ = "Hail, as large as plums. You sit under the wagon for a day and count holes."
      day = day + 1: LiveOneDay -1
    CASE 6
      n = 30 + INT(RND * 4) * 10: have(FOOD) = have(FOOD) + n
      t$ = "An empty wagon by the road, and nobody near. You take the flour, " + Num$(n) + " pounds. You leave the doll."
    CASE 7
      n = 15 + INT(RND * 4) * 5: have(FOOD) = have(FOOD) + n
      t$ = "Berries! You pick " + Num$(n) + " pounds, and everybody's teeth are blue."
    CASE 8
      n = have(FOOD) \ 8: have(FOOD) = have(FOOD) - n
      t$ = "At night somebody takes " + Num$(n) + " pounds of your food, and is polite enough to close the lid."
    CASE 9
      have(BULLETS) = have(BULLETS) + 20
      t$ = "A family on its way back east gives you 20 bullets. They don't say why they turned around."
    CASE 10
      t$ = "The road divides, and the better one is the wrong one. You lose two days."
      FOR i = 1 TO 2: day = day + 1: LiveOneDay 0: NEXT
    CASE 11
      t$ = "Somebody plays the fiddle at the next fire. Everybody sleeps better."
      FOR i = 1 TO PEOPLE: IF health(i) > 0 AND health(i) < 90 THEN health(i) = health(i) + 10
      NEXT
      PLAY "MB T160 L8 O3 G E G O4 C O3 G E D C4"
    CASE 12
      t$ = "Buffalo cross the road, from breakfast until noon. " + person$(who) + " counts two thousand."
  END SELECT
  Happens t$
END SUB

' Shows what has happened and waits for Enter.
SUB Happens (text$)
  PCOPY 2, 1
  DrawRoadside
  DrawWagon 130, 86, shift \ 2
  DrawPanel text$
  COLOR 8: LOCATE 25, 2: PRINT "Enter: go on";
  PCOPY 1, 0
  SOUND 330, 1: SOUND 440, 1
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " " OR k$ = "TAP"
END SUB

SUB AskToLeave
  DrawPanel "Turn around and go home? Esc again: yes. Any other key: no."
  PCOPY 1, 0
  IF WaitKey$ = "ESC" THEN over = 4
END SUB

' The camp: what shall we do today?
SUB CampMenu
  row = 1
  DO
    PCOPY 2, 1
    DrawFire
    DrawWagon 130, 86, 0
    DrawPanel "-"
    MenuRow 20, row = 1, "Travel on"
    MenuRow 21, row = 2, "Hunt for food"
    MenuRow 22, row = 3, "Rest for two days"
    MenuRow 23, row = 4, "Pace: " + CHR$(17) + " " + paceName$(pace) + " " + CHR$(16)
    MenuRow 24, row = 5, "Meals: " + CHR$(17) + " " + rationName$(ration) + " " + CHR$(16)
    MenuRow 25, row = 6, "Look at the map"
    PCOPY 1, 0
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      k$ = TapRow$(20, 6, row)
      IF k$ = "ENTER" AND (row = 4 OR row = 5) AND tapX > 64 AND tapX < 92 THEN k$ = "LEFT"      ' The arrow
    END IF
    SELECT CASE k$
      CASE "UP": row = (row + 4) MOD 6 + 1
      CASE "DOWN": row = row MOD 6 + 1
      CASE "LEFT", "RIGHT"
        IF k$ = "LEFT" THEN d = 1 ELSE d = 0
        IF row = 4 THEN pace = (pace + d) MOD 3 + 1
        IF row = 5 THEN ration = (ration + d) MOD 3 + 1
      CASE "ENTER", " "
        SELECT CASE row
          CASE 1: EXIT DO
          CASE 2: Hunt: DrawLand
          CASE 3
            FOR i = 1 TO 2: day = day + 1: LiveOneDay -1: NEXT
            SOUND 300, 2: SOUND 250, 2
            CheckParty
          CASE 4: pace = pace MOD 3 + 1
          CASE 5: ration = ration MOD 3 + 1
          CASE 6: ShowMap
        END SELECT
      CASE "ESC": AskToLeave
    END SELECT
  LOOP UNTIL over
END SUB

SUB MenuRow (r, chosen, text$)
  IF chosen THEN COLOR 14: LOCATE r, 2: PRINT CHR$(16); ELSE COLOR 7
  LOCATE r, 4: PRINT text$;
END SUB

' What a tap on a menu means. Its first line is in row r of the screen, and there are count lines.
FUNCTION TapRow$ (r, count, row)
  TapRow$ = ""
  i = tapY \ 8 + 2 - r
  IF i < 0 OR i > count + 1 THEN EXIT FUNCTION
  row = i: TapRow$ = "ENTER"
  IF i < 1 THEN row = 1
  IF i > count THEN row = count
END FUNCTION

' ---- Places ----

SUB ArriveAtStop
  k = stopKind(nextStop)
  IF k = VALLEY THEN over = 1: EXIT SUB
  PCOPY 2, 1
  DrawStop k
  DrawWagon 190, 86, 0
  DrawPanel "You come to " + stopName$(nextStop) + ". " + stopText$(nextStop)
  COLOR 8: LOCATE 25, 2: PRINT "Enter: go on";
  PCOPY 1, 0
  PLAY "MB T160 L8 O3 C E G"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " " OR k$ = "TAP"
  IF k = FORT THEN Store
  IF k = RIVER THEN CrossRiver
  IF over = 0 THEN CheckParty
  IF over = 0 AND k <> RIVER THEN CampMenu
END SUB

SUB CrossRiver
  depth = 15 + INT(RND * 40)                             ' In tenths of feet
  IF depth > 25 THEN row = 2 ELSE row = 1
  DO
    PCOPY 2, 1
    DrawStop RIVER
    DrawWagon 190, 86, 0
    DrawPanel "-"
    COLOR 11: LOCATE 20, 2: PRINT "The water is " + Num$(depth \ 10) + "." + Num$(depth MOD 10) + " feet deep today.";
    MenuRow 21, row = 1, "Drive through it"
    MenuRow 22, row = 2, "Float the wagon across"
    MenuRow 23, row = 3, "Take the ferry for $12"
    MenuRow 24, row = 4, "Wait for a day"
    IF tapped THEN COLOR 11: LOCATE 25, 2: PRINT "Tap it again if you are sure.";
    PCOPY 1, 0
    k$ = WaitKey$
    IF k$ = "TAP" THEN                                   ' The wrong line can cost a life here, so it takes two taps
      k$ = TapRow$(21, 4, row)
      IF k$ = "ENTER" AND row <> tapped THEN tapped = row: k$ = "" ELSE tapped = 0
    END IF
    IF k$ = "UP" THEN row = (row + 2) MOD 4 + 1
    IF k$ = "DOWN" THEN row = row MOD 4 + 1
    IF k$ = "ESC" THEN AskToLeave: IF over THEN EXIT SUB
    IF k$ = "ENTER" OR k$ = " " THEN
      SELECT CASE row
        CASE 1: danger = (depth - 22) * 3: IF danger < 3 THEN danger = 3
        CASE 2: danger = 12 + depth \ 8
        CASE 3
          IF money < 12 THEN SOUND 110, 3: k$ = "" ELSE money = money - 12: danger = 1: day = day + 1: LiveOneDay -1
        CASE 4
          day = day + 1: LiveOneDay -1: k$ = ""
          depth = depth + INT(RND * 17) - 10
          IF depth < 10 THEN depth = 10
      END SELECT
    END IF
    IF row = 4 THEN CheckParty: IF over THEN EXIT SUB
  LOOP UNTIL k$ = "ENTER" OR k$ = " "
  bad = RND * 100 < danger
  FOR x = 190 TO 20 STEP -3                              ' Across, or nearly
    t# = TIMER
    PCOPY 2, 1
    DrawStop RIVER
    wet = x < 130 AND x > 24
    dip = 0: IF wet THEN dip = 4 + depth \ 10 + SIN(x * .3) * 2
    IF bad AND x < 80 THEN dip = dip + (80 - x) \ 5
    DrawWagon x, 86 + dip, x \ 3
    IF wet THEN LINE (x - 70, 88)-(x + 40, 103), 1, BF: LINE (x - 70, 88)-(x + 40, 88), 9, , &HF3F3
    DrawPanel ""
    PCOPY 1, 0
    IF wet AND x MOD 5 = 0 THEN SOUND 100 + RND * 60, .4
    DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
  NEXT
  IF bad THEN
    FOR i = 1 TO GOODS - 1
      IF i <> OXEN THEN have(i) = have(i) * (.5 + RND * .4)
    NEXT
    who = 1 + INT(RND * PEOPLE)
    t$ = "The wagon tips over! You save what you can carry."
    IF RND < .4 AND have(OXEN) > 1 THEN have(OXEN) = have(OXEN) - 1: t$ = t$ + " An ox drowns."
    IF health(who) > 0 THEN
      health(who) = health(who) - 45
      IF health(who) <= 0 THEN health(who) = 0: sick(who) = -1 ELSE t$ = t$ + " " + person$(who) + " nearly does."
    END IF
    SOUND 80, 8
  ELSE
    t$ = "You are across, and hardly wet."
  END IF
  Happens t$
END SUB

SUB Store
  row = 1
  extra = 0: IF nextStop > 1 OR miles > 0 THEN extra = nextStop \ 3 + 1        ' Forts charge more
  DO
    LINE (0, 0)-(319, 199), 0, BF
    LINE (0, 0)-(319, 30), 6, BF                         ' A striped roof
    FOR i = 0 TO 319 STEP 32: LINE (i, 12)-(i + 15, 30), 15, BF: LINE (i + 16, 12)-(i + 31, 30), 4, BF: NEXT
    LINE (0, 30)-(319, 31), 8, BF
    COLOR 14: IF miles = 0 THEN Center 6, "The store in Maple Ford" ELSE Center 6, "The store in " + stopName$(nextStop)
    COLOR 11: Center 8, "You have " + CHR$(36) + Num$(money) + ". Oxen pull, wheels break."
    COLOR 3: LOCATE 10, 4: PRINT "What you need     Price       Have";
    FOR i = 1 TO GOODS
      IF i = row THEN COLOR 15: LOCATE 10 + i * 2, 2: PRINT CHR$(16); ELSE COLOR 7
      LOCATE 10 + i * 2, 4: PRINT goodName$(i);
      p$ = CHR$(36) + Num$(cost(i) + extra)
      IF pack(i) > 1 THEN p$ = p$ + " for" + STR$(pack(i))
      LOCATE 10 + i * 2, 22: PRINT p$;
      LOCATE 10 + i * 2, 33: PRINT RIGHT$("    " + STR$(have(i)), 5);
    NEXT
    IF row = 6 THEN COLOR 15: LOCATE 22, 2: PRINT CHR$(16); ELSE COLOR 14
    LOCATE 22, 4: PRINT "Go on west";
    COLOR 3
    LOCATE 23, 2
    SELECT CASE row
      CASE FOOD: PRINT "Four people eat 12 pounds a day.";
      CASE BULLETS: PRINT "For hunting. Meat is free that way.";
      CASE OXEN: PRINT "Four oxen go fast. Two go slowly.";
      CASE WHEELS: PRINT "Without a spare one you lose days.";
      CASE MEDICINE: PRINT "It can save somebody's life.";
      CASE ELSE: PRINT "Enter closes the shop door behind you.";
    END SELECT
    COLOR 8: LOCATE 25, 2: PRINT "Right: buy  Left: give back  Enter: go";
    PCOPY 1, 0
    k$ = WaitKey$
    IF k$ = "TAP" AND tapY > 75 AND tapY < 188 THEN
      row = (tapY - 68) \ 16: k$ = "RIGHT"
      IF row < 1 THEN row = 1
      IF row > 5 THEN IF tapY < 167 THEN row = 5 ELSE row = 6: k$ = "ENTER"
    END IF
    SELECT CASE k$
      CASE "UP": row = (row + 4) MOD 6 + 1
      CASE "DOWN": row = row MOD 6 + 1
      CASE "RIGHT"
        IF row < 6 THEN
          IF money >= cost(row) + extra AND have(row) < 990 THEN
            money = money - cost(row) - extra: have(row) = have(row) + pack(row): SOUND 600, .5
          ELSE
            SOUND 110, 1
          END IF
        END IF
      CASE "LEFT"
        least = 0: IF row = OXEN THEN least = 1
        IF row < 6 THEN
          IF have(row) - pack(row) >= least THEN
            money = money + cost(row): have(row) = have(row) - pack(row): SOUND 400, .5
          ELSE
            SOUND 110, 1
          END IF
        END IF
      CASE "ENTER", " "
        IF row = 6 OR k$ = "ENTER" THEN EXIT DO
      CASE "ESC"
        COLOR 15: LOCATE 23, 2: PRINT LEFT$("Go home? Esc again: yes." + SPACE$(38), 38);
        PCOPY 1, 0
        IF WaitKey$ = "ESC" THEN over = 4: EXIT DO
    END SELECT
  LOOP
END SUB

' ---- The hunt: move with Left and Right, shoot with Space ----

SUB Hunt
  CONST BEASTS = 5
  DIM bx(BEASTS), by(BEASTS), bv(BEASTS), kind(BEASTS)
  IF have(BULLETS) = 0 THEN SOUND 110, 3: EXIT SUB
  day = day + 1
  LINE (0, 0)-(319, 199), 2, BF
  LINE (0, 0)-(319, 26), 11, BF
  FOR i = 0 TO 12: Disc i * 28, 30, 13 + (i * 7) MOD 9, 2: NEXT
  FOR i = 1 TO 300: PSET (RND * 319, 30 + RND * 150), 10: NEXT
  FOR i = 1 TO 7                                         ' Bushes that hide what runs behind them
    x = i * 44 - 20 + RND * 16: y = 60 + RND * 85
    Disc x, y, 7, 10: Disc x + 7, y + 2, 5, 10: LINE (x - 1, y + 3)-(x + 1, y + 9), 6, BF
  NEXT
  LINE (0, 183)-(319, 199), 0, BF
  PCOPY 1, 2
  px = 160: shotY = 0: meat = 0: dx = 0
  start# = TIMER
  early = PEN(0)
  DO
    t# = TIMER
    PCOPY 2, 1
    k$ = INKEY$
    IF PEN(0) THEN aim = -1
    IF k$ <> "" THEN aim = 0
    IF aim THEN                                          ' You walk to the finger, and fire there when it lets go
      dx = PEN(4) - 5
      IF dx < 8 THEN dx = 8
      IF dx > 308 THEN dx = 308
      dx = dx - px
      IF dx = 0 AND shotY = 0 AND NOT PEN(3) THEN aim = 0: k$ = " "
      IF ABS(dx) > 4 THEN dx = SGN(dx) * 4
    END IF
    IF k$ = CHR$(0) + "K" THEN dx = -4
    IF k$ = CHR$(0) + "M" THEN dx = 4
    IF k$ = CHR$(0) + "P" OR k$ = CHR$(0) + "H" THEN dx = 0
    IF k$ = " " AND shotY = 0 AND have(BULLETS) > 0 THEN
      shotX = px + 5: shotY = 160: have(BULLETS) = have(BULLETS) - 1
      SOUND 200, .5: SOUND 90, 1
    END IF
    px = px + dx
    IF px < 8 THEN px = 8: dx = 0
    IF px > 308 THEN px = 308: dx = 0
    FOR i = 1 TO BEASTS
      IF bv(i) = 0 THEN
        IF RND < .03 THEN
          kind(i) = 1 + INT(RND * 3): IF RND < .4 THEN kind(i) = 1
          bv(i) = 9 - kind(i) * 2 + INT(RND * 2)
          bx(i) = -20: by(i) = 44 + i * 19
          IF RND < .5 THEN bx(i) = 340: bv(i) = -bv(i)
        END IF
      ELSE
        bx(i) = bx(i) + bv(i)
        IF bx(i) < -30 OR bx(i) > 350 THEN bv(i) = 0
        DrawBeast kind(i), bx(i), by(i), SGN(bv(i)), bx(i) \ 8
        wide = 5 + kind(i) * 5
        IF shotY > 0 AND ABS(shotX - bx(i)) < wide AND ABS(shotY - by(i)) < 9 THEN
          meat = meat + VAL(MID$("006050140", kind(i) * 3 - 2, 3))
          bv(i) = 0: shotY = 0
          SOUND 500, 1: SOUND 700, 1
        END IF
      END IF
    NEXT
    IF shotY > 0 THEN
      LINE (shotX, shotY)-(shotX, shotY + 5), 14
      shotY = shotY - 9: IF shotY < 30 THEN shotY = 0
    END IF
    LINE (px - 4, 168)-(px + 4, 182), 4, BF              ' You, with a hat and a rifle
    Disc px, 164, 4, 6
    LINE (px - 6, 160)-(px + 6, 161), 8, BF: LINE (px - 3, 156)-(px + 3, 160), 8, BF
    LINE (px + 5, 160)-(px + 5, 176), 15
    left1 = HUNTTIME - (t# - start#)
    COLOR 15: LOCATE 25, 1: PRINT " Time" + STR$(left1) + "   Bullets" + STR$(have(BULLETS)) + "   Meat" + STR$(meat) + " lb  ";
    COLOR 14: LOCATE 24, 1: PRINT "Left, Right: walk  Up: stop  Space: fire";
    PCOPY 1, 0
    DO: LOOP WHILE TIMER < t# + .045 AND TIMER >= t#
  LOOP UNTIL left1 <= 0 OR k$ = CHR$(27) OR (have(BULLETS) = 0 AND shotY = 0) OR TIMER < start#
  taken = meat: IF taken > CARRY THEN taken = CARRY
  have(FOOD) = have(FOOD) + taken
  LiveOneDay -1
  LINE (0, 80)-(319, 112), 0, BF
  COLOR 14
  IF meat = 0 THEN
    Center 12, "Nothing but fresh air."
  ELSEIF meat > CARRY THEN
    Center 12, "You carry back" + STR$(taken) + " of" + STR$(meat) + " pounds."
  ELSE
    Center 12, "You carry back" + STR$(meat) + " pounds of meat."
  END IF
  COLOR 7: Center 13, "Enter: go on"
  PCOPY 1, 0
  t# = TIMER                                             ' A tap that was meant for a rabbit doesn't count here
  DO: LOOP UNTIL INKEY$ = ""
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR (k$ = "TAP" AND ABS(TIMER - t#) > .8)
END SUB

SUB DrawBeast (kind, x, y, d, gait)
  legs = (gait AND 1) * 2
  SELECT CASE kind
    CASE 1                                               ' Rabbit
      LINE (x - 5, y)-(x + 4, y + 5), 7, BF: LINE (x + d * 5, y - 3)-(x + d * 8, y + 1), 7, BF
      LINE (x + d * 5, y - 8)-(x + d * 5, y - 3), 15: PSET (x - d * 7, y + 1), 15
      LINE (x - 4, y + 6)-(x - 4 - legs, y + 8), 7: LINE (x + 3, y + 6)-(x + 3 + legs, y + 8), 7
    CASE 2                                               ' Deer
      LINE (x - 9, y - 3)-(x + 9, y + 4), 6, BF: LINE (x + d * 9, y - 10)-(x + d * 12, y - 1), 6, BF
      LINE (x + d * 12, y - 10)-(x + d * 17, y - 7), 6, BF
      LINE (x + d * 10, y - 11)-(x + d * 6, y - 17), 15: LINE (x + d * 11, y - 11)-(x + d * 15, y - 17), 15
      FOR i = -8 TO 8 STEP 5: LINE (x + i, y + 5)-(x + i + legs - 1, y + 11), 6: NEXT
    CASE 3                                               ' Bison
      LINE (x - 14, y - 4)-(x + 12, y + 6), 8, BF: Disc x + d * 8, y - 3, 10, 8
      Disc x + d * 17, y + 2, 6, 0: LINE (x + d * 16, y - 6)-(x + d * 20, y - 9), 15
      FOR i = -12 TO 12 STEP 8: LINE (x + i, y + 7)-(x + i + legs, y + 12), 0, BF: NEXT
  END SELECT
END SUB

' ---- Pictures ----

SUB Disc (x, y, r, c)
  high = r * .84
  FOR dy = -high TO high
    part! = r * r - dy * dy * 1.4
    IF part! > 0 THEN half = SQR(part!) ELSE half = 0
    LINE (x - half, y + dy)-(x + half, y + dy), c
  NEXT
END SUB

' The land that you go through now: plains, dry hills or mountains. It ends up on page 2.
SUB DrawLand
  land = VAL(MID$("0111223331", nextStop + 1, 1)): IF land = 0 THEN land = 1
  winter = day > SNOWDAY
  IF winter THEN sky = 7 ELSE sky = 11
  LINE (0, 0)-(319, 70), sky, BF
  IF NOT winter THEN Disc 270, 16, 10, 14
  SELECT CASE land
    CASE 1
      FOR i = 0 TO 5: Disc i * 70 - 10, 74, 44, 2: NEXT
      ground = 10: dots = 2
    CASE 2
      FOR i = 0 TO 4: LINE (i * 74 - 10, 44 + (i MOD 2) * 8)-(i * 74 + 40, 72), 6, BF: LINE (i * 74 - 10, 44 + (i MOD 2) * 8)-(i * 74 + 40, 47 + (i MOD 2) * 8), 12, BF: NEXT
      ground = 14: dots = 6
    CASE 3
      FOR i = 0 TO 4
        x = i * 76 + 8: top = 14 + (i * 13) MOD 22
        FOR y = top TO 72
          LINE (x - (y - top) * .9, y)-(x + (y - top) * .9, y), 8
          IF y < top + 14 THEN LINE (x - (y - top) * .9, y)-(x + (y - top) * .7, y), 15
        NEXT
      NEXT
      ground = 2: dots = 10
  END SELECT
  IF winter THEN ground = 15: dots = 7
  LINE (0, 68)-(319, 103), ground, BF
  FOR i = 1 TO 120: PSET (RND * 319, 69 + RND * 34), dots: NEXT
  LINE (0, 90)-(319, 98), 6, BF                          ' The road
  LINE (0, 102)-(319, 199), 0, BF
  LINE (0, 102)-(319, 102), 6
  PCOPY 1, 2
END SUB

' Bushes and stones that glide past as the wagon moves west.
SUB DrawRoadside
  FOR i = 0 TO 4
    x = (shift + i * 83) MOD 380 - 30
    SELECT CASE i MOD 3
      CASE 0: Disc x, 72, 6, 2: LINE (x - 1, 75)-(x + 1, 80), 6, BF
      CASE 1: LINE (x, 99)-(x + 7, 102), 8, BF: LINE (x + 1, 98)-(x + 5, 98), 7
      CASE 2: LINE (x, 76)-(x + 3, 70), 6: LINE (x + 3, 70)-(x + 7, 76), 6
    END SELECT
  NEXT
  FOR i = 0 TO 7: x = (shift * 2 + i * 43) MOD 340 - 10: LINE (x, 93 + i MOD 3 * 2)-(x + 6, 93 + i MOD 3 * 2), 8: NEXT
END SUB

' The wagon goes to the left, and so does everybody else here.
SUB DrawWagon (x, y, turn)
  LINE (x - 20, y - 14)-(x + 22, y - 4), 6, BF
  LINE (x - 20, y - 9)-(x + 22, y - 9), 8
  FOR dy = 0 TO 17                                       ' The cover
    half = 24 - dy * dy \ 36
    LINE (x + 1 - half, y - 15 - dy)-(x + 1 + half, y - 15 - dy), 15
  NEXT
  FOR i = -14 TO 16 STEP 10: LINE (x + i, y - 31)-(x + i, y - 15), 7: NEXT
  FOR i = 0 TO 1                                         ' Wheels
    wx = x - 13 + i * 28
    CIRCLE (wx, y - 1), 8, 8: CIRCLE (wx, y - 1), 7, 6
    FOR a = 0 TO 2
      ang! = turn * -.35 + a * 1.047
      LINE (wx - COS(ang!) * 7, y - 1 - SIN(ang!) * 6)-(wx + COS(ang!) * 7, y - 1 + SIN(ang!) * 6), 6
    NEXT
  NEXT
  LINE (x - 66, y - 7)-(x - 20, y - 7), 6                ' The pole, and the oxen
  pairs = (have(OXEN) + 1) \ 2: IF pairs > 3 THEN pairs = 3
  FOR i = 1 TO pairs
    ox = x - 14 - i * 26
    c = 7: IF i MOD 2 THEN c = 4
    LINE (ox, y - 15)-(ox + 17, y - 6), c, BF
    LINE (ox - 7, y - 17)-(ox - 1, y - 10), c, BF
    LINE (ox - 5, y - 18)-(ox - 9, y - 21), 15: PSET (ox - 5, y - 15), 0
    IF c = 7 THEN LINE (ox + 6, y - 13)-(ox + 11, y - 9), 8, BF
    gait = (turn + i) AND 3
    LINE (ox + 2, y - 5)-(ox + 1 + gait, y + 4), c: LINE (ox + 14, y - 5)-(ox + 16 - gait, y + 4), c
    LINE (ox + 5, y - 5)-(ox + 7 - gait, y + 4), 8: LINE (ox + 11, y - 5)-(ox + 9 + gait, y + 4), 8
  NEXT
END SUB

SUB DrawFire
  FOR i = 1 TO 14
    LINE (222 + RND * 14, 94)-(229 + RND * 4 - 2, 80 + RND * 9), 12 + (i MOD 2) * 2
  NEXT
  LINE (218, 95)-(240, 97), 6, BF
  FOR i = 0 TO PEOPLE - 1                                ' Everybody who is still here sits round it
    IF health(i + 1) > 0 THEN
      x = 200 + i * 19 + (i > 1) * -4
      Disc x, 82, 3, 6: LINE (x - 3, 85)-(x + 3, 93), Shirt(i + 1), BF
    END IF
  NEXT
END SUB

SUB DrawStop (k)
  SELECT CASE k
    CASE RIVER
      LINE (24, 69)-(130, 103), 1, BF
      FOR i = 0 TO 11: y = 71 + i * 3: LINE (26 + (i * 31 + day * 7) MOD 80, y)-(40 + (i * 31 + day * 7) MOD 80, y), 9: NEXT
    CASE FORT
      LINE (10, 40)-(120, 82), 6, BF
      FOR x = 10 TO 118 STEP 6: LINE (x, 36)-(x + 4, 82), 6, BF: LINE (x + 5, 38)-(x + 5, 82), 0: NEXT
      LINE (52, 52)-(76, 82), 0, BF: LINE (54, 54)-(74, 82), 8, BF
      LINE (4, 24)-(24, 50), 6, BF: LINE (106, 24)-(126, 50), 6, BF
      LINE (64, 8)-(64, 36), 7: LINE (65, 8)-(84, 18), 4, BF: LINE (65, 12)-(84, 14), 15, BF
    CASE SIGHT
      IF land = 3 THEN                                   ' A heap of stones with a flag, on the pass
        FOR i = 0 TO 5: Disc 70 + (i MOD 3 - 1) * 9, 80 - (i \ 3) * 7, 7, 7 + (i AND 1): NEXT
        LINE (70, 40)-(70, 70), 6: LINE (71, 40)-(88, 50), 14, BF
        EXIT SUB
      END IF
      FOR y = 10 TO 82
        half = 3 + (y - 10) \ 9: IF y > 60 THEN half = half + (y - 60)
        LINE (70 - half, y)-(70 + half, y), 6: LINE (70 - half, y)-(70 - half \ 2, y), 12
      NEXT
  END SELECT
END SUB

' Everything below the picture. text$ is a message, "" for none, or "-" to leave room for a menu.
SUB DrawPanel (text$)
  LINE (0, 104)-(319, 199), 0, BF
  COLOR 14: LOCATE 14, 2: PRINT TheDate$;
  COLOR 7: LOCATE 14, 12: PRINT Num$(stopMile(nextStop) - miles) + " miles to " + stopName$(nextStop);
  FOR i = 1 TO PEOPLE
    col = 2 + ((i - 1) MOD 2) * 20: r = 15 + (i - 1) \ 2
    LOCATE r, col
    IF health(i) = 0 THEN
      COLOR 8: PRINT person$(i) + " " + CHR$(197);
    ELSE
      IF sick(i) > 0 THEN COLOR 13 ELSE COLOR 15
      PRINT person$(i);
      x = col * 8 + 42: y = r * 8 - 7
      c = 10: IF health(i) < 60 THEN c = 14
      IF health(i) < 30 THEN c = 12
      LINE (x, y)-(x + 80, y + 5), 8, B
      LINE (x + 1, y + 1)-(x + 1 + health(i) * 78& \ 100, y + 4), c, BF
    END IF
  NEXT
  IF have(FOOD) = 0 THEN COLOR 12 ELSE COLOR 11
  LOCATE 18, 2: PRINT "Food" + STR$(have(FOOD)) + "  Shots" + STR$(have(BULLETS)) + "  Oxen" + STR$(have(OXEN)) + "  " + CHR$(36) + Num$(money);
  IF text$ = "-" THEN EXIT SUB
  IF text$ = "" THEN COLOR 8: LOCATE 25, 2: PRINT "Space: make camp          Esc: go home"; : EXIT SUB
  COLOR 15
  rest$ = text$: r = 20
  DO WHILE LEN(rest$) > 38
    cut = 39
    DO UNTIL MID$(rest$, cut, 1) = " ": cut = cut - 1: LOOP
    LOCATE r, 2: PRINT LEFT$(rest$, cut - 1);
    rest$ = MID$(rest$, cut + 1): r = r + 1
  LOOP
  LOCATE r, 2: PRINT rest$;
END SUB

SUB ShowMap
  LINE (0, 0)-(319, 199), 6, BF
  LINE (6, 6)-(313, 193), 14, BF: LINE (6, 6)-(313, 193), 8, B
  FOR i = 0 TO 7                                         ' Mountains
    x = 90 + (i MOD 4) * 14 + i: y = 34 + i * 12
    IF y < 58 OR y > 90 THEN LINE (x - 7, y + 8)-(x, y), 8: LINE (x, y)-(x + 7, y + 8), 8
  NEXT
  FOR i = 0 TO 5: LINE (270 - i * 13, 130 + i * 6)-(278 - i * 13, 130 + i * 6), 2: Disc 274 - i * 13, 126 + i * 6, 4, 2: NEXT
  LINE (7, 30)-(14, 170), 9, BF                          ' The sea
  FOR i = 1 TO STOPS
    LINE (mapX(i - 1), mapY(i - 1))-(mapX(i), mapY(i)), 4, , &HCCCC
    IF stopKind(i) = RIVER THEN FOR y = 14 TO 180: PSET (mapX(i) + SIN(y * .08) * 7 - SIN(mapY(i) * .08) * 7, y), 1: PSET STEP(1, 0), 1: NEXT
  NEXT
  FOR i = 0 TO STOPS
    Disc mapX(i), mapY(i), 3, 4
    IF i < nextStop THEN Disc mapX(i), mapY(i), 1, 15
  NEXT
  i = nextStop
  part! = (miles - stopMile(i - 1)) / (stopMile(i) - stopMile(i - 1))
  x = mapX(i - 1) + (mapX(i) - mapX(i - 1)) * part!: y = mapY(i - 1) + (mapY(i) - mapY(i - 1)) * part!
  LINE (x - 6, y - 12)-(x + 5, y - 5), 15, BF: LINE (x - 6, y - 12)-(x + 5, y - 5), 0, B
  LINE (x, y - 4)-(x, y - 1), 0
  COLOR 15
  Center 3, " The way to Green Valley "
  Center 21, Num$(miles) + " miles behind you"
  Center 22, Num$(stopMile(STOPS) - miles) + " miles to go"
  IF miles = stopMile(nextStop) THEN Center 23, "You are here: " + stopName$(nextStop) ELSE Center 23, "Next: " + stopName$(nextStop)
  PCOPY 1, 0
  k$ = WaitKey$
END SUB

' ---- Beginning and end ----

SUB TitleScreen
  over = 0: day = 0: nextStop = 1: have(OXEN) = 6: shift = 0
  DrawLand
  LINE (0, 106)-(319, 199), 0, BF
  COLOR 14: Center 16, "THE LONG WAY WEST"
  COLOR 7
  Center 18, "Four people, one wagon, 1400 miles."
  Center 19, "It is the 15th of May. In the middle"
  Center 20, "of October the snow will come."
  COLOR 11: Center 23, "Press Enter to pack the wagon"
  PCOPY 1, 2
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO
    t# = TIMER
    PCOPY 2, 1
    shift = shift + 2
    DrawRoadside
    DrawWagon 200, 86, shift \ 2
    PCOPY 1, 0
    DO: k$ = INKEY$: IF PEN(0) THEN k$ = "TAP"
    LOOP WHILE k$ = "" AND TIMER < t# + .05 AND TIMER >= t#
  LOOP WHILE k$ = ""
  IF k$ = CHR$(27) THEN over = 5
END SUB

' Gives -1 to play again.
FUNCTION EndScreen
  EndScreen = 0
  IF over = 5 THEN EXIT FUNCTION
  LINE (0, 0)-(319, 199), 0, BF
  score = 0
  SELECT CASE over
    CASE 1
      LINE (0, 0)-(319, 70), 11, BF: Disc 60, 20, 12, 14
      FOR i = 0 TO 5: Disc i * 66, 78, 50, 2: NEXT
      LINE (0, 72)-(319, 110), 10, BF: LINE (0, 111)-(319, 199), 0, BF
      LINE (150, 50)-(200, 82), 6, BF: LINE (170, 62)-(180, 82), 0, BF: LINE (156, 58)-(164, 66), 14, BF: LINE (186, 58)-(194, 66), 14, BF
      FOR i = 0 TO 15: LINE (142 + i * 2, 50 - i)-(208 - i * 2, 50 - i), 4: NEXT
      LINE (190, 30)-(195, 40), 8, BF
      FOR i = 0 TO 4: LINE (220 + i * 18, 84)-(230 + i * 18, 104), 2, BF: LINE (222 + i * 18, 80)-(228 + i * 18, 100), 14, BF: NEXT
      FOR i = 1 TO PEOPLE
        IF health(i) > 0 THEN x = 40 + i * 22: Disc x, 84, 4, 6: LINE (x - 4, 88)-(x + 4, 102), Shirt(i), BF
      NEXT
      score = Alive * 250 + have(FOOD) \ 2 + money * 2 + have(OXEN) * 20
      IF day < 130 THEN score = score + (130 - day) * 5
      COLOR 10: Center 16, "You have reached Green Valley!"
      COLOR 7
      IF Alive = PEOPLE THEN Center 18, "All of you. Not many wagons can say so." ELSE Center 18, "You plant a tree for those who can't."
      Center 19, "You build a house with too many windows."
      PLAY "MB T140 L8 O3 G O4 C C D E4 C4 E G2"
    CASE 2, 3
      LINE (0, 0)-(319, 70), 1, BF: LINE (0, 70)-(319, 110), 2, BF
      FOR i = 1 TO 40: PSET (RND * 319, RND * 60), 15: NEXT
      FOR i = 0 TO PEOPLE - 1
        IF health(i + 1) = 0 THEN x = 60 + i * 60: LINE (x, 60)-(x + 4, 90), 6, BF: LINE (x - 8, 68)-(x + 12, 72), 6, BF
      NEXT
      COLOR 12: IF over = 2 THEN Center 16, "Nobody is left." ELSE Center 16, "The wagon stays where it is."
      COLOR 7: Center 18, "Grass grows through the wheels."
      Center 19, "In spring other wagons go around it."
    CASE ELSE
      LINE (0, 0)-(319, 70), 11, BF: LINE (0, 70)-(319, 110), 10, BF: LINE (0, 92)-(319, 100), 6, BF
      DrawWagon 190, 88, 0
      COLOR 7: Center 16, "You turn the wagon around."
      Center 18, "It is a long way back, too, but you"
      Center 19, "know where the berries are."
  END SELECT
  COLOR 14: Center 21, "Miles" + STR$(miles) + "   " + TheDate$ + "   Score" + STR$(score)
  COLOR 11: Center 24, "Enter: again      Esc: leave"
  PCOPY 1, 0
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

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
    CASE CHR$(13): k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = k$
END FUNCTION
