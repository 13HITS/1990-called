' Title: Crown and Barley
' Kind: Adventures
' About: Rule a small kingdom for ten years. Feed it, and keep your crown.
' Keys: Up and Down choose, Left and Right change (hold them), Enter goes on. Esc quits.
' Touch: Tap a line to choose it, then its right half for more or its left half for less. Enter goes on. Buttons: enter
DEFINT A-Z
CONST YEARS = 10              ' How long you reign
CONST NEEDS = 20              ' Bushels that a person eats in a year
CONST TILLS = 10              ' Acres that a person can sow
CONST BUILDPRICE = 600        ' Bushels for a building. Try 300.
CONST EVENTS = 12
CONST SPRING = 1, SUMMER = 2, AUTUMN = 3, WINTER = 4

DIM SHARED people, land, mood, grain AS LONG, year, price
DIM SHARED food AS LONG, sown, deal, build, bonus, over
DIM SHARED built(4), buildName$(4), buildUse$(4)       ' Barn, mill, wall, healer
DIM SHARED told(EVENTS), special, woodSold
DIM SHARED line1$(EVENTS), line2$(EVENTS), choice$(EVENTS, 2), result$(EVENTS, 2)
DIM SHARED getGrain(EVENTS, 2), getPeople(EVENTS, 2), getMood(EVENTS, 2), getSpecial(EVENTS, 2)
DIM SHARED houseX(30), houseY(30), deaths, starvedAll
DIM SHARED tapX, tapY, tapTime#, holding       ' Where the screen was touched, and whether a finger that stays there repeats

RANDOMIZE TIMER
FOR i = 0 TO 4: READ buildName$(i), buildUse$(i): NEXT
FOR i = 1 TO EVENTS
  READ line1$(i), line2$(i)
  FOR j = 1 TO 2: READ choice$(i, j), getGrain(i, j), getPeople(i, j), getMood(i, j), getSpecial(i, j), result$(i, j): NEXT
NEXT

SCREEN 9
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  NewGame
  TitleScreen
  DO
    year = year + 1
    Plan
    IF over = 0 THEN DrawLand SUMMER: Visitor
    IF over = 0 THEN DrawLand AUTUMN: Harvest
  LOOP UNTIL over OR year = YEARS
LOOP WHILE EndScreen
SCREEN 0: WIDTH 80: CLS
END

' What you can build, and what it is good for
DATA nothing, "No new building this year. Each of them costs grain, and stays for good."
DATA a barn with cats, "A barn keeps out the rain, and its cats keep out the rats."
DATA a mill, "A mill makes a sixth more out of every harvest."
DATA a wall, "A wall is the only thing that raiders respect."
DATA "a healer's house", "When the plague comes, a healer saves most of your people."

' Visitors: two lines of text, then two answers, each with what it brings: grain, people, mood,
' something special (1 better fields for good, 2 no raid, 3 a raid is likely, 4 ponds, 5 floods, 6 a dry year), and a comment.
DATA "Two brothers quarrel over a cow. The elder has a paper that says"
DATA "it is his. The younger has the cow."
DATA "Give it to the elder", 0, 0, -3, 0, "'Law is law,' people say, and look at the younger one's children."
DATA "Give it to the younger", 0, 0, 4, 0, "The cow is content, and so is everyone who ever lost a paper."
DATA "Forty strangers stand at the gate with bundles and tired children."
DATA "Their own village has burned down."
DATA "Let them in", 0, 40, 5, 0, "They know how to make bricks, and songs."
DATA "Send them away", 0, 0, -8, 0, "The gate stays shut. It is a very quiet evening in the castle."
DATA "Duke Osric sends a chest and a letter. The chest is empty."
DATA "The letter says that 400 bushels would fill it nicely."
DATA "Fill the chest", -400, 0, -4, 2, "The duke writes a warm letter of thanks. He will be back."
DATA "Send it back", 0, 0, 6, 3, "You put a thistle in it. The whole kingdom hears of the thistle."
DATA "A smith has drawn a plow with two blades. She needs 250 bushels"
DATA "to build it. Everybody tells you that it can't work."
DATA "Pay the smith", -250, 0, 0, 1, "It works. Your fields will give more from now on."
DATA "Laugh politely", 0, 0, -1, 0, "She shrugs, and sells the drawing to the duke."
DATA "Old Marta says the summer will be dry. She has been right nine times"
DATA "and wrong twice. Digging ponds would cost 150 bushels."
DATA "Dig ponds", -150, 0, 0, 4, "Twelve ponds, and a great many frogs."
DATA "Wait and see", 0, 0, 0, 6, "You look at the sky. The sky looks back."
DATA "A traveling theater asks for 120 bushels and one evening"
DATA "of everybody's time."
DATA "Let them play", -120, 0, 9, 0, "Their king is a fool who falls into a well. You laugh the loudest."
DATA "Not this year", 0, 0, -4, 0, "They play in the duke's town. When the wind is right, you hear the laughter."
DATA "A merchant offers 500 bushels for the old oak wood"
DATA "on the hill above the village."
DATA "Sell the wood", 500, 0, -4, 5, "The hill looks bare. When it rains now, the water comes straight down."
DATA "Keep the wood", 0, 0, 3, 0, "In autumn there are mushrooms in it, and pigs, and quiet."
DATA "Somebody has stolen bread from your kitchen. He is nine years old,"
DATA "and he is still chewing."
DATA "Give him work", -20, 0, 6, 0, "He turns out to be good with horses."
DATA "Lock him up", 0, 0, -7, 0, "He is out within the hour. Nobody will say who opened the door."
DATA "The miller says that the tax is too high. He says so every year."
DATA "This year he has brought two hundred friends."
DATA "Lower the tax", -300, 0, 10, 0, "They carry you around the square. It is higher than it looks."
DATA "Raise an eyebrow", 0, 0, -9, 0, "They go home, slowly, looking back."
DATA "A monk wants to write down all of the laws, so that everybody"
DATA "can read them. He needs 100 bushels and a quiet room."
DATA "Let him write", -100, 0, 7, 0, "It turns out that there were three laws against whistling."
DATA "Better not", 0, 0, -4, 0, "'What is it that we shouldn't read?' people ask."
DATA "A bear has moved into the orchard. The hunters want to shoot it."
DATA "The children have given it a name."
DATA "Shoot the bear", 0, 0, -5, 0, "There is bear stew. Nobody under twelve will touch it."
DATA "Leave it be", -60, 0, 5, 0, "It eats a cartload of apples, and scares away every fox for miles."
DATA "The duke's daughter has run away, to you. She plays chess,"
DATA "and has brought no other luggage."
DATA "Let her stay", 0, 1, 6, 3, "She beats you in nineteen moves. The duke is not amused."
DATA "Send her home", 0, 0, -5, 2, "She leaves without a word. The chessboard stays as it was."

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

SUB ClearPanel (title$)
  LINE (0, 176)-(639, 349), 0, BF
  LINE (0, 176)-(639, 178), 6, BF
  COLOR 14: LOCATE 14, 3: PRINT title$;
END SUB

FUNCTION Num$ (n AS LONG)
  t$ = LTRIM$(STR$(ABS(n)))
  IF LEN(t$) > 3 THEN t$ = LEFT$(t$, LEN(t$) - 3) + "," + RIGHT$(t$, 3)
  IF n < 0 THEN t$ = "-" + t$
  Num$ = t$
END FUNCTION

FUNCTION YearName$
  n$ = MID$("first  second third  fourth fifth  sixth  seventheighth ninth  tenth  ", (year - 1) * 7 + 1, 7)
  IF year > 10 THEN n$ = STR$(year) + "th"
  IF year > 20 THEN n$ = STR$(year) + MID$("thstndrdthththththth", (year MOD 10) * 2 + 1, 2)
  YearName$ = LTRIM$(RTRIM$(n$))
END FUNCTION

' ---- The picture: what you see from the hill ----

SUB DrawLand (season)
  SELECT CASE season
    CASE SPRING: sky = 11: ground = 2: dots = 10
    CASE SUMMER: sky = 9: ground = 10: dots = 2
    CASE AUTUMN: sky = 3: ground = 6: dots = 14
    CASE WINTER: sky = 7: ground = 15: dots = 7
  END SELECT
  LINE (0, 0)-(639, 80), sky, BF
  IF season = SPRING OR season = SUMMER THEN Disc 560, 26, 18, 14
  IF season <> SUMMER THEN Disc 250, 22, 16, 15: Disc 276, 18, 20, 15: Disc 302, 24, 14, 15
  Disc 420, 122, 170, 8 - (season = WINTER) * 7            ' Hills
  Disc 200, 118, 130, 2 - (season = WINTER) * 13
  Disc 610, 120, 120, 2 - (season = WINTER) * 13
  LINE (0, 80)-(639, 175), ground, BF
  Disc 90, 118, 110, ground
  FOR i = 1 TO 250: PSET (RND * 639, 82 + RND * 92), dots: NEXT
  IF NOT woodSold THEN
    FOR i = 0 TO 16
      x = 180 + i * 12: y = 66 + (i MOD 3) * 5
      LINE (x, y)-(x, y + 8), 6
      c = 2: IF season = AUTUMN THEN c = 6 + (i AND 1) * 6
      IF season < WINTER THEN Disc x, y - 3, 8, 0: Disc x, y - 3, 7, c: Disc x - 2, y - 5, 2, 10 ELSE LINE (x - 4, y - 8)-(x, y), 6: LINE (x + 4, y - 8)-(x, y), 6
    NEXT
  END IF
  FOR y = 80 TO 175                                        ' The river
    x = 596 + SIN(y * .07) * 14
    LINE (x, y)-(x + 8 + (y - 80) \ 4, y), 1 - (y MOD 9 = 0) * 8
  NEXT
  DrawFields season, dots
  DrawCastle
  IF built(1) THEN                                         ' Barn
    LINE (232, 84)-(262, 100), 4, BF: LINE (232, 84)-(262, 100), 0, B
    LINE (228, 84)-(247, 74), 8: LINE (266, 84)-(247, 74), 8: LINE (228, 84)-(266, 84), 8: PAINT (247, 80), 8, 8
    LINE (243, 90)-(251, 100), 6, BF
  END IF
  IF built(2) THEN                                         ' Mill
    LINE (196, 70)-(210, 102), 15, BF: LINE (196, 70)-(210, 102), 8, B
    LINE (196, 69)-(210, 66), 4, BF
    LINE (185, 60)-(221, 82), 6: LINE (221, 60)-(185, 82), 6
    LINE (186, 64)-(196, 71), 7: LINE (220, 78)-(210, 71), 7
  END IF
  FOR i = 1 TO 30                                          ' One house for each eight people
    IF i * 8 <= people + 4 THEN DrawHouse houseX(i), houseY(i), season
  NEXT
  IF built(4) THEN                                         ' The healer lives by the river
    LINE (566, 88)-(588, 102), 15, BF: LINE (566, 88)-(588, 102), 8, B: LINE (562, 88)-(592, 84), 2, BF
    LINE (575, 91)-(579, 100), 2, BF: LINE (571, 94)-(583, 97), 2, BF
  END IF
END SUB

SUB DrawCastle
  LINE (56, 34)-(124, 78), 7, BF: LINE (56, 34)-(124, 78), 8, B
  FOR i = 0 TO 5: LINE (57 + i * 12, 30)-(63 + i * 12, 34), 7, BF: NEXT
  FOR i = 0 TO 1
    x = 44 + i * 78
    LINE (x, 20)-(x + 16, 80), 7, BF: LINE (x, 20)-(x + 16, 80), 8, B
    LINE (x - 3, 20)-(x + 8, 6), 4: LINE (x + 19, 20)-(x + 8, 6), 4: LINE (x - 3, 20)-(x + 19, 20), 4
    PAINT (x + 8, 14), 4, 4
    LINE (x + 6, 32)-(x + 10, 42), 0, BF
    LINE (x + 8, 6)-(x + 8, 0), 8: LINE (x + 9, 0)-(x + 18, 3), 14, BF
  NEXT
  LINE (82, 58)-(98, 78), 6, BF: LINE (82, 58)-(98, 78), 0, B
  LINE (70, 44)-(74, 52), 14, BF: LINE (88, 44)-(92, 52), 14, BF: LINE (106, 44)-(110, 52), 14, BF
  IF built(3) THEN
    LINE (14, 82)-(168, 100), 8, BF
    FOR i = 0 TO 12: LINE (14 + i * 12, 78)-(20 + i * 12, 82), 8, BF: NEXT
    FOR y = 86 TO 98 STEP 5: LINE (14, y)-(168, y), 7, , &HDDDD: NEXT
    LINE (84, 84)-(98, 100), 6, BF
  END IF
END SUB

' Forty fields, each of forty acres. What is sown has stripes.
SUB DrawFields (season, dots)
  DIM edge(4)
  edge(0) = 90: edge(1) = 103: edge(2) = 120: edge(3) = 143: edge(4) = 173
  FOR r = 0 TO 3
    FOR c = 0 TO 9
      n = r * 10 + c + 1
      IF n * 40 <= land THEN
        FOR y = edge(r) + 1 TO edge(r + 1) - 2
          wide! = 21 + (y - 90) * .22
          x1 = 392 + (c - 5) * wide! + 1: x2 = 392 + (c - 4) * wide! - 2
          IF n * 40 <= sown THEN
            SELECT CASE season
              CASE SPRING: c1 = 6: c2 = 10
              CASE SUMMER: c1 = 2: c2 = 14
              CASE AUTUMN: c1 = 14: c2 = 14: IF y MOD 5 = 0 THEN c1 = 6
              CASE WINTER: c1 = 15: c2 = 7
            END SELECT
          ELSE
            c1 = 2: c2 = 2
            IF season = WINTER THEN c1 = 7: c2 = 15
          END IF
          IF y AND 1 THEN LINE (x1, y)-(x2, y), c1 ELSE LINE (x1, y)-(x2, y), c2
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB DrawHouse (x, y, season)
  LINE (x, y)-(x + 14, y + 9), 15 - (season = WINTER) * -8, BF
  LINE (x, y)-(x + 14, y + 9), 8, B
  FOR i = 0 TO 5
    c = 4: IF season = WINTER AND i > 1 THEN c = 15          ' Snow on the roof
    LINE (x - 3 + i, y - i)-(x + 17 - i, y - i), c
  NEXT
  IF season = WINTER THEN LINE (x + 1, y - 6)-(x + 13, y - 6), 8
  LINE (x + 6, y + 4)-(x + 9, y + 9), 6, BF
END SUB

SUB Disc (x, y, r, c)
  high = r * .73                               ' Pixels are taller than wide here
  FOR dy = -high TO high
    IF y + dy < 80 OR r < 60 THEN
      part! = 1 - (dy / high) * (dy / high)
      half = r * SQR(ABS(part!))
      LINE (x - half, y + dy)-(x + half, y + dy), c
    END IF
  NEXT
END SUB

' ---- The year ----

SUB NewGame
  people = 100: land = 1000: grain = 2800: mood = 55
  year = 0: over = 0: bonus = 0: woodSold = 0: deaths = 0: starvedAll = 0: sown = 800
  FOR i = 1 TO 4: built(i) = 0: NEXT
  FOR i = 1 TO EVENTS: told(i) = 0: NEXT
  FOR i = 1 TO 30                              ' Where the houses stand, from back to front
    houseX(i) = 12 + (i * 47) MOD 176
    houseY(i) = 106 + i * 2
  NEXT
END SUB

' Bushels that are left in the barn if you go on with this plan.
FUNCTION LeftOver&
  cost& = food + sown \ 2 + CLNG(deal) * price
  IF build > 0 THEN cost& = cost& + BUILDPRICE
  LeftOver& = grain - cost&
END FUNCTION

FUNCTION MostSown
  m& = land + deal
  IF CLNG(people) * TILLS < m& THEN m& = CLNG(people) * TILLS
  MostSown = m&
END FUNCTION

' Spring: land, food, seed, and something to build.
SUB Plan
  price = 17 + INT(RND * 10)
  deal = 0: build = 0: special = 0
  food = CLNG(people) * NEEDS
  IF food > grain THEN food = grain
  sown = MostSown
  IF LeftOver& < 0 THEN sown = (grain - food) * 2
  DrawLand SPRING
  ClearPanel "Spring of the " + YearName$ + " year"
  COLOR 8: LOCATE 25, 3: PRINT "Up, Down: choose    Left, Right: change    Enter: rule    Esc: quit";
  row = 1: lastKey$ = "": lastTime# = 0
  early = PEN(0)
  DO
    COLOR 7
    LOCATE 16, 3: PRINT "People     "; RIGHT$(SPACE$(8) + Num$(CLNG(people)), 8);
    LOCATE 17, 3: PRINT "Land       "; RIGHT$(SPACE$(8) + Num$(CLNG(land)), 8); " acres";
    LOCATE 18, 3: PRINT "Grain      "; RIGHT$(SPACE$(8) + Num$(grain), 8); " bushels";
    feeling$ = MoodWord$
    COLOR 11: LOCATE 19, 3: PRINT "They " + feeling$ + " you.";
    LINE (278, 186)-(278, 306), 8
    IF deal < 0 THEN a$ = "Sell" + STR$(-deal) + " acres" ELSE a$ = "Buy" + STR$(deal) + " acres"
    PlanRow 16, row = 1, a$ + " at" + STR$(price), -CLNG(deal) * price
    PlanRow 17, row = 2, "Bread for" + STR$(food \ NEEDS) + " people", -food
    PlanRow 18, row = 3, "Sow " + Num$(CLNG(sown)) + " acres", -CLNG(sown \ 2)
    PlanRow 19, row = 4, "Build " + buildName$(build), BUILDPRICE * CLNG(build > 0)
    COLOR 15: LOCATE 21, 38: PRINT "Left in the barn"; : LOCATE 21, 68: PRINT RIGHT$(SPACE$(10) + Num$(LeftOver&), 10);
    SELECT CASE row
      CASE 1: h$ = "Land gives room for barley. An acre costs a different price each year."
      CASE 2: h$ = "A person eats 20 bushels a year. Whoever gets less will not see the spring."
      CASE 3: h$ = "Two acres take one bushel of seed. A person can look after ten acres."
      CASE 4: h$ = buildUse$(build)
    END SELECT
    COLOR 3
    IF row < 3 AND food < people * CLNG(NEEDS) THEN
      COLOR 12: h$ = "Not everybody will have enough to eat. You can sell land to buy more grain."
    END IF
    LOCATE 23, 3: PRINT LEFT$(h$ + SPACE$(76), 76);
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = PlanKey$(row)
    IF k$ = lastKey$ AND TIMER - lastTime# < .25 THEN held = held + 1 ELSE held = 0
    lastKey$ = k$: lastTime# = TIMER
    faster = 1 + held \ 6                              ' Hold a key, and it goes faster
    SELECT CASE k$
      CASE "UP": row = (row + 2) MOD 4 + 1
      CASE "DOWN": row = row MOD 4 + 1
      CASE "LEFT": Change row, -faster
      CASE "RIGHT": Change row, faster
      CASE "ESC"
        IF GiveUp THEN EXIT SUB
    END SELECT
  LOOP UNTIL k$ = "ENTER"
  grain = LeftOver&
  land = land + deal
  IF build > 0 THEN built(build) = -1: PLAY "MB T200 L16 O2 C C C O3 C"
END SUB

' What a tap on the plan means: it chooses a line, and on the chosen one the left half is for less, the right one for more.
FUNCTION PlanKey$ (row)
  PlanKey$ = ""
  IF tapY >= 322 THEN
    IF tapX > 340 AND tapX < 470 THEN PlanKey$ = "ENTER"
  ELSEIF tapY > 190 AND tapY < 280 AND tapX > 270 THEN
    r = (tapY - 196) \ 14
    IF r < 1 THEN r = 1
    IF r > 4 THEN r = 4
    IF r <> row THEN row = r ELSE IF tapX < 450 THEN PlanKey$ = "LEFT" ELSE PlanKey$ = "RIGHT"
    holding = -1
  END IF
END FUNCTION

SUB PlanRow (r, chosen, text$, cost AS LONG)
  IF chosen THEN COLOR 15 ELSE COLOR 7
  LOCATE r, 38: PRINT LEFT$(text$ + SPACE$(30), 30);
  IF cost < 0 THEN COLOR 12 ELSE COLOR 10
  IF cost = 0 THEN COLOR 8
  LOCATE r, 68: PRINT RIGHT$(SPACE$(10) + Num$(cost), 10);
  LOCATE r, 36: COLOR 14: IF chosen THEN PRINT CHR$(16);  ELSE PRINT " ";
END SUB

' Changes one part of the plan, but never more than there is grain for.
SUB Change (row, n)
  oldDeal = deal: oldFood& = food: oldSown = sown: oldBuild = build
  SELECT CASE row
    CASE 1
      deal = deal + n * 10
      IF land + deal < 0 THEN deal = -land
      IF land + deal > 1600 THEN deal = 1600 - land     ' The sea, and the duke
      IF sown > MostSown THEN sown = MostSown
    CASE 2
      food = food + n * CLNG(NEEDS)
      IF food < 0 THEN food = 0
      IF food > people * CLNG(NEEDS) * 3 \ 2 THEN food = people * CLNG(NEEDS) * 3 \ 2
    CASE 3
      sown = sown + n * 10
      IF sown < 0 THEN sown = 0
      IF sown > MostSown THEN sown = MostSown
    CASE 4
      DO
        build = (build + SGN(n) + 5) MOD 5
        ok = build = 0
        IF NOT ok THEN ok = NOT built(build)
      LOOP UNTIL ok
      IF LeftOver& < 0 AND build > 0 THEN build = 0: SOUND 110, 2
  END SELECT
  IF LeftOver& < 0 THEN
    deal = oldDeal: food = oldFood&: sown = oldSown: build = oldBuild
    SOUND 110, 1
  END IF
END SUB

FUNCTION MoodWord$
  SELECT CASE mood
    CASE IS < 20: MoodWord$ = "hate"
    CASE IS < 38: MoodWord$ = "grumble about"
    CASE IS < 55: MoodWord$ = "put up with"
    CASE IS < 75: MoodWord$ = "like"
    CASE ELSE: MoodWord$ = "love"
  END SELECT
END FUNCTION

SUB AddMood (n)
  mood = mood + n
  IF mood > 100 THEN mood = 100
  IF mood < 0 THEN mood = 0
END SUB

' Summer: somebody comes to the castle, and you decide.
SUB Visitor
  DO: e = 1 + INT(RND * EVENTS): LOOP WHILE told(e)
  told(e) = -1
  IF year MOD EVENTS = 0 THEN FOR i = 1 TO EVENTS: told(i) = 0: NEXT
  ClearPanel "Summer"
  COLOR 15
  LOCATE 16, 5: PRINT line1$(e);
  LOCATE 17, 5: PRINT line2$(e);
  COLOR 8: LOCATE 25, 3: PRINT "Left, Right: choose    Enter: decide";
  pick = 1
  IF getGrain(e, 1) + grain < 0 THEN pick = 2
  early = PEN(0)
  DO
    FOR j = 1 TO 2
      IF j = pick THEN COLOR 14 ELSE COLOR 7
      LOCATE 20, 12 + (j - 1) * 34: PRINT choice$(e, j);
      LINE (74 + (j - 1) * 272, 260)-(306 + (j - 1) * 272, 285), (j = pick) * -14, B
    NEXT
    k$ = WaitKey$
    IF k$ = "TAP" AND tapY > 240 AND tapY < 305 THEN pick = 1 - (tapX > 326): k$ = "ENTER"
    IF k$ = "LEFT" OR k$ = "UP" THEN pick = 1
    IF k$ = "RIGHT" OR k$ = "DOWN" THEN pick = 2
    IF k$ = "ESC" THEN IF GiveUp THEN EXIT SUB
    IF k$ = "ENTER" AND getGrain(e, pick) + grain < 0 THEN
      COLOR 12: LOCATE 22, 5: PRINT "There isn't that much grain left in the barn.";
      SOUND 110, 2: k$ = "": pick = 2
    END IF
  LOOP UNTIL k$ = "ENTER"
  LINE (0, 250)-(639, 349), 0, BF
  grain = grain + getGrain(e, pick)
  people = people + getPeople(e, pick)
  AddMood getMood(e, pick)
  special = getSpecial(e, pick)
  IF special = 1 THEN bonus = bonus + 15
  IF special = 5 THEN woodSold = -1
  COLOR 11: LOCATE 20, 5: PRINT result$(e, pick);
  SOUND 500, 1: SOUND 400 + getMood(e, pick) * 20, 2
  PressEnter
END SUB

' Esc was pressed. Does the player mean it?
FUNCTION GiveUp
  COLOR 15: LOCATE 23, 3: PRINT LEFT$("Give up the crown? Esc again: yes. Any other key: no." + SPACE$(76), 76);
  GiveUp = 0
  IF WaitKey$ = "ESC" THEN over = 4: GiveUp = -1
  LOCATE 23, 3: PRINT SPACE$(76);
END FUNCTION

SUB PressEnter
  COLOR 8: LOCATE 25, 3: PRINT "Enter: go on" + SPACE$(50);
  early = PEN(0)                               ' Forget a tap that came before all of this was there
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
END SUB

' Autumn and winter: the harvest, disasters, hunger, children.
SUB Harvest
  ClearPanel "Autumn and winter of the " + YearName$ + " year"
  row = 16
  yield! = 2.9 + RND * 2.8                       ' Bushels for each acre
  yield! = yield! * (100 + bonus + built(2) * -17) / 100
  dry = 12: IF special = 6 THEN dry = 75
  wet = 8: IF woodSold THEN wet = 25
  IF special = 4 THEN dry = 0
  IF RND * 100 < dry THEN
    yield! = yield! * .6: Report row, "No rain fell from May to August. The barley stands knee-high and gray.", 12
  ELSEIF RND * 100 < wet THEN
    yield! = yield! * .65: Report row, "The river came over its banks, and took a third of the harvest with it.", 12
  ELSEIF yield! > 5 THEN
    Report row, "What a summer! The carts sink into the road under the barley.", 10
  END IF
  crop& = sown * yield!
  grain = grain + crop&
  Report row, "The harvest: " + Num$(crop&) + " bushels from " + Num$(CLNG(sown)) + " acres.", 15

  IF RND < .4 THEN
    IF built(1) THEN
      Report row, "Rats came to the barn. The cats had a wonderful winter.", 7
    ELSE
      lost& = grain * (.08 + RND * .15): grain = grain - lost&
      Report row, "Rats got into the grain and ate " + Num$(lost&) + " bushels.", 12
    END IF
  END IF
  raid = 12: IF special = 2 THEN raid = 0
  IF special = 3 THEN raid = 50
  IF RND * 100 < raid THEN
    IF built(3) THEN
      Report row, "Duke Osric's riders came, looked at the wall for a while, and left.", 10
    ELSE
      lost& = grain * .25: grain = grain - lost&
      killed = 2 + people \ 25: people = people - killed: deaths = deaths + killed
      Report row, "Duke Osric's riders took " + Num$(lost&) + " bushels, and" + STR$(killed) + " lives.", 12
      AddMood -4
    END IF
  END IF

  starved = people - food \ NEEDS
  IF starved < 0 THEN starved = 0
  before = people
  IF starved > 0 THEN
    people = people - starved: deaths = deaths + starved: starvedAll = starvedAll + starved
    Report row, STR$(starved) + " people starved. Nobody rings the bells.", 12
    AddMood -8 - starved * 100& \ before
  ELSEIF food >= people * CLNG(NEEDS) * 6 \ 5 THEN
    Report row, "There was second bread for everybody, and somebody invented cake.", 10
    AddMood 8
  ELSE
    AddMood 3
  END IF
  IF RND < .09 THEN
    IF built(4) THEN killed = people \ 14 ELSE killed = people * (.2 + RND * .15)
    people = people - killed: deaths = deaths + killed
    t$ = "The plague came in December and took" + STR$(killed) + " people."
    IF built(4) THEN t$ = "The plague came, but the healer was ready. It took only" + STR$(killed) + " people."
    Report row, t$, 13
  END IF
  IF people < 10 THEN
    Report row, "There is hardly anybody left to rule.", 12
    over = 2
    PressEnter
    EXIT SUB
  END IF
  born = people * (.03 + RND * .05) + 1
  IF mood > 60 AND land \ people >= 7 THEN born = born + 4 + INT(RND * 8): t$ = " children and newcomers." ELSE t$ = " children were born."
  people = people + born
  Report row, LTRIM$(STR$(born)) + t$, 7
  IF mood < 6 THEN over = 3
  IF starved * 100& > before * 45& THEN over = 2       ' That is too much for anybody
  PressEnter
END SUB

SUB Report (row, text$, c)
  COLOR c: LOCATE row, 5: PRINT LTRIM$(text$);
  row = row + 1
  SOUND 200 + (c = 12) * 100, 1
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + .4 AND TIMER >= t#
END SUB

' ---- Beginning and end ----

SUB TitleScreen
  people = 160
  DrawLand SUMMER
  people = 100
  LINE (0, 176)-(639, 349), 0, BF
  LINE (0, 176)-(639, 178), 6, BF
  COLOR 14: Center 15, "C R O W N   A N D   B A R L E Y"
  COLOR 7
  Center 17, "Your uncle has fallen off his horse, and now you are king or queen of this:"
  Center 18, "a castle, a hundred people, a thousand acres and one neighbor, who is a duke."
  Center 20, "You have ten years to show what you can do with it."
  COLOR 11: Center 23, "Press Enter to put on the crown"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  IF WaitKey$ = "ESC" THEN SCREEN 0: WIDTH 80: CLS : END
END SUB

' Your place in the history books. Gives -1 to play again.
FUNCTION EndScreen
  DrawLand WINTER
  IF over = 2 OR over = 3 THEN
    FOR i = 1 TO 60                             ' The castle burns
      x = 46 + RND * 90: h = 10 + RND * 22
      LINE (x, 80)-(x + 3, 80 - h), 12: LINE (x + 3, 80 - h)-(x + 6, 80), 14
    NEXT
  END IF
  buildings = -built(1) - built(2) - built(3) - built(4)
  points = mood + people \ 3 + land \ 25 + buildings * 10 - starvedAll \ 2
  IF points < 0 THEN points = 0
  SELECT CASE over
    CASE 2
      ClearPanel "The end of your reign"
      COLOR 12: Center 16, "They came with torches, and they were hungry."
      COLOR 7: Center 17, "You leave by the kitchen door, in the cook's coat. It suits you."
      called$ = "the Brief"
    CASE 3
      ClearPanel "The end of your reign"
      COLOR 12: Center 16, "One morning nobody brings breakfast. By noon there is a new king: the miller."
      COLOR 7: Center 17, "He lets you go, and even lends you a cow."
      called$ = "the Unloved"
    CASE 4
      ClearPanel "The end of your reign"
      COLOR 7: Center 16, "You put the crown on the kitchen table and go to see the sea."
      called$ = "the Sensible"
    CASE ELSE
      ClearPanel "After" + STR$(YEARS) + " years"
      SELECT CASE points
        CASE IS >= 230: called$ = "the Great": t$ = "They have named a square after you, a bridge, and most of the cats."
        CASE IS >= 180: called$ = "the Good": t$ = "In the villages they put your picture next to the stove, where it is warm."
        CASE IS >= 120: called$ = "the Careful": t$ = "Nobody writes songs about you, but everybody has a roof."
        CASE ELSE: called$ = "the Hungry": t$ = "People are polite when you ride by, and count their children afterwards."
      END SELECT
      COLOR 10: Center 16, "You have kept your crown!"
      COLOR 7: Center 17, t$
      PLAY "MB T140 L8 O3 G G G O4 E- C4 O3 G4 O4 C2"
  END SELECT
  IF over = 2 OR over = 3 THEN PLAY "MB T90 L4 O2 E- D C2"
  COLOR 15: Center 19, "History will call you " + called$ + "."
  COLOR 11
  Center 21, Num$(CLNG(people)) + " people, " + Num$(CLNG(land)) + " acres," + STR$(buildings) + " new buildings," + STR$(starvedAll) + " starved.   Score" + STR$(points)
  COLOR 8: Center 24, "Enter: rule again      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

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
