' Title: The Ember Crown
' Kind: Adventures
' About: Climb down five levels of dungeon and bring back the crown.
' Keys: Arrows walk and fight. Space waits. Enter takes stairs or opens your pack. Esc quits.
' Touch: Tap where you want to go or whom to fight. Tap the list on the right to open your pack.
DEFINT A-Z
CONST LEVELS = 5              ' How deep the dungeon goes. Try 3.
CONST STARTLIFE = 26          ' Try 60 for an easy game.
CONST POTIONS = 1             ' Potions on each level
CONST HEALTIME = 12           ' Turns that it takes to heal one point
CONST W = 58, H = 19          ' The size of the map
CONST MOST = 90               ' Room for this many monsters

' The map holds the code of the character that is drawn there.
CONST ROCK = 0, GROUND = 250, PASSAGE = 177, DOOR = 43, UPSTAIR = 60, DOWNSTAIR = 62
' What can lie on the ground
CONST GOLD = 1, POTION = 2, SCROLL = 3, WEAPON = 4, ARMOUR = 5, CROWN = 6

TYPE Monster
  depth AS INTEGER            ' 0 when it is dead
  x AS INTEGER
  y AS INTEGER
  kind AS INTEGER
  life AS INTEGER
  awake AS INTEGER
END TYPE
TYPE RoomBox
  x1 AS INTEGER
  y1 AS INTEGER
  x2 AS INTEGER
  y2 AS INTEGER
END TYPE

DIM SHARED tile(1 TO LEVELS, 0 TO W + 1, 0 TO H + 1), known(1 TO LEVELS, 0 TO W + 1, 0 TO H + 1)
DIM SHARED thing(1 TO LEVELS, 0 TO W + 1, 0 TO H + 1)
DIM SHARED room(1 TO LEVELS, 0 TO 9) AS RoomBox
DIM SHARED mon(1 TO MOST) AS Monster
DIM SHARED upX(LEVELS), upY(LEVELS), downX(LEVELS), downY(LEVELS)
DIM SHARED kindName$(8), glyph$(8), kindColor(8), kindLife(8), kindHit(8), kindXp(8), firstDepth(8), lastDepth(8)
DIM SHARED weaponName$(5), armourName$(4), msg$(3), msgColor(3)
DIM SHARED depth, px, py, life, maxLife, level, xp, weaponNo, armourNo, potionCount, scrollCount
DIM SHARED money, haveCrown, turns, lit, over, killer$, kills
DIM SHARED tapRow, tapCol, tapWaits        ' Where the screen was touched, and whether that is still to be done

RANDOMIZE TIMER
FOR i = 1 TO 8
  READ kindName$(i), glyph$(i), kindColor(i), kindLife(i), kindHit(i), kindXp(i), firstDepth(i), lastDepth(i)
NEXT
FOR i = 0 TO 5: READ weaponName$(i): NEXT
FOR i = 0 TO 4: READ armourName$(i): NEXT
PEN ON                        ' A tap or a click arrives as the touch of a light pen

DO
  TitleScreen
  NewGame
  PlayGame
LOOP WHILE EndScreen
COLOR 7, 0: CLS
END

' Monsters: name, letter, colour, life, hardest hit, experience, first and last level
DATA a rat,r,6,5,3,2,1,2
DATA a cave bat,b,13,5,4,3,1,3
DATA an imp,i,12,9,5,5,1,4
DATA a spider,s,10,13,7,8,2,5
DATA a skeleton,S,15,17,10,12,3,5
DATA an ogre,O,14,28,14,20,4,5
DATA a wraith,W,11,24,13,22,5,5
DATA the Ash Warden,A,12,70,18,60,9,9
DATA a kitchen knife, a short sword, an axe, a broadsword, a war hammer, a blade of frost
DATA a wool shirt, a leather coat, a chain shirt, a breastplate, a suit of plate

SUB AddMonster (kind, d, x, y)
  FOR i = 1 TO MOST
    IF mon(i).depth = 0 THEN
      mon(i).depth = d
      mon(i).kind = kind
      mon(i).x = x
      mon(i).y = y
      mon(i).life = kindLife(kind)
      mon(i).awake = 0
      EXIT SUB
    END IF
  NEXT
END SUB

' You hit monster m, or miss it.
SUB Attack (m)
  k = mon(m).kind
  mon(m).awake = -1
  IF RND < .15 THEN Tell "You swing at " + kindName$(k) + " and miss.", 7: SOUND 150, 1: EXIT SUB
  hit = 1 + INT(RND * (5 + weaponNo * 2 + level \ 2))
  Flash mon(m).x, mon(m).y, glyph$(k)
  HurtMonster m, hit
  IF mon(m).depth > 0 THEN Tell "You hit " + kindName$(k) + " for" + STR$(hit) + ".", 7
END SUB

' Prints text$ in the middle of a row.
SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

' Digs from a door of one room to a door of the next.
SUB Dig (d, a, b)
  IF room(d, a).x2 < room(d, b).x1 THEN              ' b is to the right
    x1 = room(d, a).x2: y1 = Between(room(d, a).y1 + 1, room(d, a).y2 - 1)
    x2 = room(d, b).x1: y2 = Between(room(d, b).y1 + 1, room(d, b).y2 - 1)
    bend = Between(x1 + 1, x2 - 1)
    FOR x = x1 + 1 TO x2 - 1
      IF x <= bend THEN tile(d, x, y1) = PASSAGE
      IF x >= bend THEN tile(d, x, y2) = PASSAGE
    NEXT
    FOR y = y1 TO y2 STEP SGN(y2 - y1) - (y1 = y2): tile(d, bend, y) = PASSAGE: NEXT
  ELSE                                               ' b is below
    x1 = Between(room(d, a).x1 + 1, room(d, a).x2 - 1): y1 = room(d, a).y2
    x2 = Between(room(d, b).x1 + 1, room(d, b).x2 - 1): y2 = room(d, b).y1
    bend = Between(y1 + 1, y2 - 1)
    FOR y = y1 + 1 TO y2 - 1
      IF y <= bend THEN tile(d, x1, y) = PASSAGE
      IF y >= bend THEN tile(d, x2, y) = PASSAGE
    NEXT
    FOR x = x1 TO x2 STEP SGN(x2 - x1) - (x1 = x2): tile(d, x, bend) = PASSAGE: NEXT
  END IF
  tile(d, x1, y1) = DOOR
  tile(d, x2, y2) = DOOR
END SUB

FUNCTION Between (low, high)
  Between = low + INT(RND * (high - low + 1))
END FUNCTION

' Makes one level: nine rooms in three rows, passages, stairs, things and monsters.
SUB DigLevel (d)
  FOR x = 0 TO W + 1: FOR y = 0 TO H + 1
    tile(d, x, y) = ROCK: known(d, x, y) = 0: thing(d, x, y) = 0
  NEXT y, x
  FOR r = 0 TO 8
    wide = Between(7, 16): high = Between(4, 5)
    x1 = (r MOD 3) * 19 + 2 + INT(RND * (18 - wide))
    y1 = (r \ 3) * 6 + 1 + INT(RND * (6 - high))
    x2 = x1 + wide - 1: y2 = y1 + high - 1
    room(d, r).x1 = x1: room(d, r).y1 = y1: room(d, r).x2 = x2: room(d, r).y2 = y2
    FOR x = x1 TO x2: FOR y = y1 TO y2
      tile(d, x, y) = GROUND
      IF x = x1 OR x = x2 THEN tile(d, x, y) = 186
      IF y = y1 OR y = y2 THEN tile(d, x, y) = 205
    NEXT y, x
    tile(d, x1, y1) = 201: tile(d, x2, y1) = 187
    tile(d, x1, y2) = 200: tile(d, x2, y2) = 188
  NEXT
  FOR r = 0 TO 8
    IF r MOD 3 < 2 THEN Dig d, r, r + 1
  NEXT
  FOR r = 0 TO 3 STEP 3                 ' At least one way from each row to the next
    sure = INT(RND * 3)
    FOR c = 0 TO 2
      IF c = sure OR RND < .4 THEN Dig d, r + c, r + c + 3
    NEXT
  NEXT

  first = INT(RND * 9)
  DO: last = INT(RND * 9): LOOP WHILE ABS(first \ 3 - last \ 3) + ABS(first MOD 3 - last MOD 3) < 2
  FreeSpot d, first, upX(d), upY(d)
  tile(d, upX(d), upY(d)) = UPSTAIR
  FreeSpot d, last, downX(d), downY(d)
  IF d < LEVELS THEN
    tile(d, downX(d), downY(d)) = DOWNSTAIR
  ELSE
    thing(d, downX(d), downY(d)) = CROWN
    FreeSpot d, last, x, y
    AddMonster 8, d, x, y
  END IF
  FOR i = 1 TO 8 + (RND < .5)
    SELECT CASE i
      CASE IS <= POTIONS: kind = POTION
      CASE POTIONS + 1: kind = SCROLL
      CASE POTIONS + 2: kind = WEAPON
      CASE POTIONS + 3: IF RND < .7 THEN kind = ARMOUR ELSE kind = SCROLL
      CASE ELSE: kind = GOLD
    END SELECT
    FreeSpot d, INT(RND * 9), x, y
    thing(d, x, y) = kind
  NEXT
  FOR i = 1 TO 5 + d
    DO: r = INT(RND * 9): LOOP WHILE r = first
    FreeSpot d, r, x, y
    AddMonster PickKind(d), d, x, y
  NEXT
END SUB

' Shows what you can use, and uses it.
SUB OpenPack
  choice = 1
  DO
    COLOR 15, 1
    FOR r = 8 TO 14
      LOCATE r, 14: PRINT CHR$(186); SPACE$(30); CHR$(186);
    NEXT
    LOCATE 7, 14: PRINT CHR$(201); STRING$(30, 205); CHR$(187);
    LOCATE 15, 14: PRINT CHR$(200); STRING$(30, 205); CHR$(188);
    LOCATE 7, 24: PRINT " Your pack ";
    PackLine 1, choice, "Drink a potion           (" + LTRIM$(STR$(potionCount)) + ")"
    PackLine 2, choice, "Read a fire scroll       (" + LTRIM$(STR$(scrollCount)) + ")"
    PackLine 3, choice, "Close the pack"
    COLOR 7, 1
    LOCATE 13, 16: PRINT "Up, Down, then Enter";
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      k$ = "ESC"                          ' Beside the pack
      IF tapRow > 5 AND tapRow < 17 AND tapCol > 11 AND tapCol < 48 THEN
        choice = tapRow - 8: k$ = "ENTER"
        IF choice < 1 THEN choice = 1
        IF choice > 3 THEN choice = 3
      END IF
    END IF
    IF k$ = "UP" AND choice > 1 THEN choice = choice - 1
    IF k$ = "DOWN" AND choice < 3 THEN choice = choice + 1
  LOOP UNTIL k$ = "ENTER" OR k$ = "ESC"
  DrawMap
  IF k$ = "ESC" OR choice = 3 THEN EXIT SUB
  IF choice = 1 THEN Drink ELSE ReadScroll
END SUB

SUB PackLine (n, choice, text$)
  IF n = choice THEN COLOR 0, 7 ELSE COLOR 15, 1
  LOCATE 8 + n, 16: PRINT LEFT$(text$ + SPACE$(28), 28);
END SUB

SUB Drink
  IF potionCount = 0 THEN Tell "You have no potion.", 7: EXIT SUB
  potionCount = potionCount - 1
  life = life + 12 + level * 3
  IF life > maxLife THEN life = maxLife
  SOUND 500, 1: SOUND 700, 1: SOUND 900, 1
  Tell "It tastes of mint and lightning. You feel much better.", 10
  EndTurn
END SUB

' Burns every monster that you can see.
SUB ReadScroll
  IF scrollCount = 0 THEN Tell "You have no scroll.", 7: EXIT SUB
  n = 0
  FOR i = 1 TO MOST
    IF CanSee(i) THEN n = n + 1
  NEXT
  IF n = 0 THEN Tell "There is nothing here to burn. You keep the scroll.", 7: EXIT SUB
  scrollCount = scrollCount - 1
  FOR f = 300 TO 60 STEP -40: SOUND f, .5: NEXT
  Tell "The words catch fire and jump from the page!", 14
  FOR i = 1 TO MOST
    IF CanSee(i) THEN
      Flash mon(i).x, mon(i).y, "*"
      HurtMonster i, 8 + level * 2 + INT(RND * 8)
    END IF
  NEXT
  EndTurn
END SUB

' Draws the whole map of this level.
SUB DrawMap
  FOR y = 1 TO H
    FOR x = 1 TO W
      IF known(depth, x, y) THEN DrawSpot x, y ELSE LOCATE y + 1, x: COLOR 7, 0: PRINT " ";
    NEXT
  NEXT
  FOR i = 1 TO MOST
    IF CanSee(i) THEN DrawSpot mon(i).x, mon(i).y
  NEXT
END SUB

' Draws one place: you, a monster, a thing, or the ground.
SUB DrawSpot (x, y)
  LOCATE y + 1, x
  IF x = px AND y = py THEN COLOR 15, 0: PRINT CHR$(2); : EXIT SUB
  FOR i = 1 TO MOST
    IF mon(i).x = x AND mon(i).y = y THEN
      IF CanSee(i) THEN COLOR kindColor(mon(i).kind), 0: PRINT glyph$(mon(i).kind); : EXIT SUB
    END IF
  NEXT
  IF NOT known(depth, x, y) THEN COLOR 7, 0: PRINT " "; : EXIT SUB
  inRoom = lit >= 0
  IF inRoom THEN inRoom = x >= room(depth, lit).x1 AND x <= room(depth, lit).x2 AND y >= room(depth, lit).y1 AND y <= room(depth, lit).y2
  SELECT CASE thing(depth, x, y)
    CASE GOLD: COLOR 14: PRINT "$";
    CASE POTION: COLOR 13: PRINT "!";
    CASE SCROLL: COLOR 15: PRINT "?";
    CASE WEAPON: COLOR 11: PRINT ")";
    CASE ARMOUR: COLOR 11: PRINT "[";
    CASE CROWN: COLOR 14: PRINT CHR$(234);
    CASE ELSE
      t = tile(depth, x, y)
      SELECT CASE t
        CASE UPSTAIR, DOWNSTAIR: COLOR 0, 6
        CASE DOOR: COLOR 6
        CASE PASSAGE: COLOR 8
        CASE GROUND: IF inRoom THEN COLOR 7 ELSE COLOR 8
        CASE ELSE: IF inRoom THEN COLOR WallColor(depth) ELSE COLOR 8
      END SELECT
      IF t = ROCK THEN PRINT " "; ELSE PRINT CHR$(t);
      COLOR 7, 0
  END SELECT
END SUB

SUB DrawPanel
  COLOR 15, 0
  LOCATE 2, 61: PRINT "Level"; depth; "of"; LEVELS;
  LOCATE 4, 61: COLOR 7: PRINT "Life"; life; "of"; maxLife; "  ";
  full = life * 18& \ maxLife
  IF life > 0 AND full = 0 THEN full = 1
  IF full < 0 THEN full = 0
  LOCATE 5, 61
  IF life * 3 < maxLife THEN COLOR 12 ELSE COLOR 10
  PRINT STRING$(full, 219); : COLOR 8: PRINT STRING$(18 - full, 176);
  LOCATE 7, 61: COLOR 7: PRINT "Skill"; level; "  ";
  full = (xp - XpFor(level)) * 18& \ (XpFor(level + 1) - XpFor(level))
  IF full > 18 THEN full = 18
  LOCATE 8, 61: COLOR 9: PRINT STRING$(full, 219); : COLOR 8: PRINT STRING$(18 - full, 176);
  COLOR 11
  LOCATE 10, 61: PRINT ") "; LEFT$(Tail$(weaponName$(weaponNo)) + SPACE$(16), 16);
  LOCATE 11, 61: PRINT "[ "; LEFT$(Tail$(armourName$(armourNo)) + SPACE$(16), 16);
  LOCATE 12, 61: COLOR 13: PRINT "! "; : PRINT "potions"; potionCount; " ";
  LOCATE 13, 61: COLOR 15: PRINT "? "; : PRINT "fire scrolls"; scrollCount; " ";
  LOCATE 14, 61: COLOR 14: PRINT "$ "; : PRINT "gold"; money;
  LOCATE 16, 61
  IF haveCrown THEN PRINT CHR$(234); " THE CROWN!  "; ELSE COLOR 8: PRINT CHR$(234); " no crown yet";
  COLOR 8
  LOCATE 18, 61: PRINT "< up > down + door";
  LOCATE 19, 61: PRINT "letters: monsters";
END SUB

' Draws the parts of the screen that stay the same.
SUB DrawFrame
  COLOR 7, 0: CLS
  COLOR 14, 4
  LOCATE 1, 1: PRINT SPACE$(80);
  Center 1, "T H E   E M B E R   C R O W N"
  COLOR 8, 0
  LOCATE 21, 1: PRINT STRING$(80, 196);
  COLOR 0, 3
  LOCATE 25, 1: PRINT SPACE$(80);
  Center 25, "Arrows: walk and fight   Space: wait   Enter: stairs, or your pack   Esc: quit"
  COLOR 7, 0
END SUB

' Can you see monster i from where you stand?
FUNCTION CanSee (i)
  CanSee = 0
  IF mon(i).depth <> depth THEN EXIT FUNCTION
  x = mon(i).x: y = mon(i).y
  IF ABS(x - px) <= 1 AND ABS(y - py) <= 1 THEN CanSee = -1: EXIT FUNCTION
  IF lit < 0 THEN EXIT FUNCTION
  CanSee = x >= room(depth, lit).x1 AND x <= room(depth, lit).x2 AND y >= room(depth, lit).y1 AND y <= room(depth, lit).y2
END FUNCTION

' The last screen. Gives -1 to play again.
FUNCTION EndScreen
  COLOR 7, 0: CLS
  score = money + kills * 5 + haveCrown * -1000
  SELECT CASE over
    CASE 1
      DrawCrown 3
      COLOR 15: Center 12, "YOU BRING BACK THE EMBER CROWN"
      COLOR 7
      Center 14, "The first light you see is a shepherd's lamp. She looks at the crown,"
      Center 15, "then at your boots, and asks if you would like some soup."
      PLAY "MB T160 L8 O3 C E G O4 C4 O3 G O4 C2"
    CASE 2
      COLOR 7
      LOCATE 4, 33: PRINT STRING$(15, 220);
      FOR r = 5 TO 15
        LOCATE r, 31 + (r = 5): PRINT STRING$(19 + (r = 5) * -2, 219);
      NEXT
      COLOR 2
      LOCATE 16, 24: PRINT STRING$(34, 178);
      COLOR 15, 0
      COLOR 0, 7
      Center 7, " HERE LIES A "
      Center 8, " BRAVE FOOL "
      Center 10, " Level" + STR$(depth) + " "
      COLOR 7, 0
      Center 18, "Killed by " + killer$ + "."
      IF haveCrown THEN Center 19, "The crown rolls away into the dark, and waits."
      PLAY "MB T80 L4 O2 C C8 C8 C E- D8 D8 C8 C8 O1 B8 O2 C2"
    CASE ELSE
      COLOR 15: Center 10, "You turn around and go home."
      COLOR 7: Center 12, "The dungeon doesn't mind. It has time."
  END SELECT
  COLOR 14
  Center 21, "Score" + STR$(score) + ":" + STR$(money) + " gold," + STR$(kills) + " monsters beaten," + STR$(turns) + " turns"
  COLOR 11: Center 23, "Enter: play again      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

' After whatever you did, the monsters move, and time heals.
SUB EndTurn
  turns = turns + 1
  IF turns MOD HEALTIME = 0 AND life < maxLife THEN life = life + 1
  MoveMonsters
  IF haveCrown THEN chance! = .025 ELSE chance! = .01      ' The way back isn't quiet
  IF RND < chance! THEN
    r = INT(RND * 9)
    IF r <> lit THEN FreeSpot depth, r, x, y: AddMonster PickKind(depth), depth, x, y
  END IF
  DrawPanel
END SUB

SUB Flash (x, y, text$)
  LOCATE y + 1, x: COLOR 15, 4: PRINT text$; : COLOR 7, 0
  SOUND 220, 1
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + .07 AND TIMER >= t#
  DrawSpot x, y
END SUB

' Finds an empty place on the ground of a room, and puts it in x and y.
SUB FreeSpot (d, r, x, y)
  DO
    x = Between(room(d, r).x1 + 1, room(d, r).x2 - 1)
    y = Between(room(d, r).y1 + 1, room(d, r).y2 - 1)
    taken = tile(d, x, y) <> GROUND OR thing(d, x, y) > 0
    FOR i = 1 TO MOST
      IF mon(i).depth = d AND mon(i).x = x AND mon(i).y = y THEN taken = -1
    NEXT
  LOOP WHILE taken
END SUB

SUB HurtMonster (m, hit)
  k = mon(m).kind
  mon(m).awake = -1
  mon(m).life = mon(m).life - hit
  IF mon(m).life > 0 THEN EXIT SUB
  mon(m).depth = 0
  DrawSpot mon(m).x, mon(m).y
  kills = kills + 1
  xp = xp + kindXp(k)
  SOUND 300, 1: SOUND 180, 2
  IF k = 8 THEN
    Tell "The Ash Warden falls apart into cold cinders. The crown is yours to take.", 14
  ELSE
    Tell "You have beaten " + kindName$(k) + ".", 11
  END IF
  DO WHILE xp >= XpFor(level + 1)
    level = level + 1
    maxLife = maxLife + 5
    life = life + 5
    PLAY "MB T200 L16 O4 C E G O5 C"
    Tell "You feel stronger. Your skill is now" + STR$(level) + ".", 10
  LOOP
END SUB

SUB MoveMonsters
  FOR m = 1 TO MOST
    IF mon(m).depth = depth AND life > 0 THEN
      dx = px - mon(m).x: dy = py - mon(m).y
      IF CanSee(m) THEN mon(m).awake = -1
      IF mon(m).awake THEN
        IF ABS(dx) + ABS(dy) = 1 THEN
          MonsterHits m
        ELSE
          IF mon(m).kind = 2 AND RND < .5 THEN dx = INT(RND * 3) - 1: dy = INT(RND * 3) - 1    ' Bats flutter
          IF ABS(dx) >= ABS(dy) THEN
            IF NOT Step1(m, SGN(dx), 0) THEN moved = Step1(m, 0, SGN(dy))
          ELSE
            IF NOT Step1(m, 0, SGN(dy)) THEN moved = Step1(m, SGN(dx), 0)
          END IF
        END IF
      END IF
    END IF
  NEXT
END SUB

SUB MonsterHits (m)
  k = mon(m).kind
  IF RND < .25 THEN Tell "You step aside, and " + kindName$(k) + " misses.", 8: EXIT SUB
  hit = 1 + INT(RND * kindHit(k)) - INT(RND * (armourNo + 1))
  IF hit < 1 THEN Tell "Your " + Tail$(armourName$(armourNo)) + " stops the blow.", 8: EXIT SUB
  life = life - hit
  Flash px, py, CHR$(2)
  SOUND 90, 1
  Tell "You are hit by " + kindName$(k) + " for" + STR$(hit) + ".", 12
  IF life <= 0 THEN life = 0: over = 2: killer$ = kindName$(k)
END SUB

SUB NewGame
  COLOR 7, 0: CLS
  Center 12, "Digging ..."
  FOR i = 1 TO MOST: mon(i).depth = 0: mon(i).x = 0: NEXT
  FOR d = 1 TO LEVELS: DigLevel d: NEXT
  life = STARTLIFE: maxLife = STARTLIFE
  level = 1: xp = 0: weaponNo = 0: armourNo = 0: potionCount = 1: scrollCount = 0
  money = 0: haveCrown = 0: turns = 0: over = 0: kills = 0
  depth = 1: px = upX(1): py = upY(1)
  FOR i = 1 TO 3: msg$(i) = "": NEXT
END SUB

FUNCTION PickKind (d)
  DO: k = INT(RND * 7) + 1: LOOP UNTIL d >= firstDepth(k) AND d <= lastDepth(k)
  PickKind = k
END FUNCTION

' What lies here goes into your pack.
SUB PickUp
  kind = thing(depth, px, py)
  IF kind = 0 THEN EXIT SUB
  thing(depth, px, py) = 0
  SOUND 800, 1: SOUND 1000, 1
  SELECT CASE kind
    CASE GOLD
      n = Between(5, 15) * depth
      money = money + n
      Tell "You find" + STR$(n) + " gold.", 14
    CASE POTION
      potionCount = potionCount + 1
      Tell "You find a potion that glows in its bottle. It heals.", 13
    CASE SCROLL
      scrollCount = scrollCount + 1
      Tell "You find a scroll, warm to the touch. It burns what you can see.", 15
    CASE WEAPON
      IF weaponNo < 5 AND weaponNo <= depth THEN
        weaponNo = weaponNo + 1
        Tell "You find " + weaponName$(weaponNo) + ". Better than what you had.", 11
      ELSE
        money = money + 25: Tell "A fine old blade, but yours is better. You could sell it for 25 gold.", 14
      END IF
    CASE ARMOUR
      IF armourNo < 4 THEN
        armourNo = armourNo + 1
        Tell "You find " + armourName$(armourNo) + " and put it on.", 11
      ELSE
        money = money + 25: Tell "Armor, not as good as yours. It will fetch 25 gold.", 14
      END IF
    CASE CROWN
      haveCrown = -1
      PLAY "MB T160 L8 O4 E G O5 C E"
      Tell "The Ember Crown! It is warm, like bread. Now all of the dungeon is awake.", 14
      Tell "Climb back to the top and get out alive.", 14
      FOR i = 1 TO MOST: mon(i).awake = -1: NEXT
  END SELECT
END SUB

SUB PlayGame
  DrawFrame
  Arrive
  Tell "Somewhere below lies the Ember Crown. Bring it back, and never be cold again.", 7
  Tell "Look for the stairs down, >.", 7
  DO
    DrawPanel
    k$ = WaitKey$
    IF k$ = "TAP" THEN k$ = TapKey$
    SELECT CASE k$
      CASE "UP": MoveBy 0, -1
      CASE "DOWN": MoveBy 0, 1
      CASE "LEFT": MoveBy -1, 0
      CASE "RIGHT": MoveBy 1, 0
      CASE " ": EndTurn
      CASE "ENTER", "<", ">"
        t = tile(depth, px, py)
        IF t = UPSTAIR OR t = DOWNSTAIR THEN
          TakeStairs t
        ELSEIF k$ = "ENTER" THEN
          OpenPack
        END IF
      CASE "P": Drink
      CASE "R": ReadScroll
      CASE "ESC"
        Tell "Give up? Press Esc again to leave, or any other key to go on.", 15
        IF WaitKey$ = "ESC" THEN over = 3 ELSE Tell "On you go.", 7
    END SELECT
  LOOP UNTIL over
  IF over = 2 THEN
    DrawPanel
    PLAY "MB T120 L8 O2 E- D D- C2"
    Tell "You die.  Press a key.", 12
    t# = TIMER
    DO: LOOP WHILE TIMER < t# + .6 AND TIMER >= t#
    DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
    k$ = WaitKey$
  END IF
END SUB

' What a tap means: the words at the bottom, your pack on the right, yourself, or a place to go to.
FUNCTION TapKey$
  TapKey$ = ""
  IF tapRow > 23 THEN
    IF tapCol > 24 AND tapCol < 40 THEN TapKey$ = " "
    IF tapCol >= 40 AND tapCol < 70 THEN TapKey$ = "ENTER"
  ELSEIF tapRow < 22 THEN
    IF tapCol > W + 1 THEN
      OpenPack
    ELSEIF tapRow = py + 1 AND ABS(tapCol - px) <= 1 THEN
      TapKey$ = "ENTER"
    ELSE
      WalkTo tapCol, tapRow - 1
    END IF
  END IF
END FUNCTION

' Walks as near to a place as you know the way, and in the dark as far as a passage goes. Stops when a monster
' comes into sight, and then each tap is one step or one blow. Tapped stairs are taken.
SUB WalkTo (tapX, tapY)
  DIM from(W + 1, H + 1), qx(W * H), qy(W * H)
  qx(1) = px: qy(1) = py: from(px, py) = 9             ' Look for the way to every place that you know
  last = 1: i = 1: best = 32767
  DO WHILE i <= last
    x = qx(i): y = qy(i)
    far = Away(x - tapX, y - tapY)
    IF i > 1 THEN                                      ' Fingers are thick, so whatever is of interest counts for more
      IF thing(depth, x, y) > 0 THEN far = far - 9
      IF tile(depth, x, y) <> GROUND AND tile(depth, x, y) <> PASSAGE THEN far = far - 9
    END IF
    IF far < best THEN best = far: goalX = x: goalY = y
    FOR d = 1 TO 4
      nx = x + (d = 1) - (d = 2): ny = y + (d = 3) - (d = 4)
      IF from(nx, ny) = 0 AND known(depth, nx, ny) THEN
        IF Walkable(nx, ny) THEN last = last + 1: qx(last) = nx: qy(last) = ny: from(nx, ny) = d
      END IF
    NEXT
    i = i + 1
  LOOP
  FOR i = 1 TO MOST
    IF CanSee(i) THEN
      far = Away(mon(i).x - tapX, mon(i).y - tapY) - 9
      IF far < best AND from(mon(i).x, mon(i).y) > 0 THEN best = far: goalX = mon(i).x: goalY = mon(i).y
    END IF
  NEXT

  n = 0: x = goalX: y = goalY
  DO WHILE x <> px OR y <> py                          ' The way back from there, and then forward
    n = n + 1: d = from(x, y): qx(n) = d
    x = x - (d = 1) + (d = 2): y = y - (d = 3) + (d = 4)
  LOOP
  IF n = 0 THEN EXIT SUB
  dark = NOT known(depth, tapX, tapY)
  alone = NOT InSight
  DO
    d = qx(n): oldX = px: oldY = py
    onward = StepBy((d = 1) - (d = 2), (d = 3) - (d = 4))
    n = n - 1
  LOOP WHILE alone AND onward AND n > 0
  DO WHILE alone AND onward AND dark AND tile(depth, px, py) = PASSAGE
    ways = 0
    FOR d = 1 TO 4
      x = px + (d = 1) - (d = 2): y = py + (d = 3) - (d = 4)
      IF Walkable(x, y) AND (x <> oldX OR y <> oldY) THEN ways = ways + 1: nx = x - px: ny = y - py
    NEXT
    IF ways <> 1 THEN EXIT DO
    oldX = px: oldY = py
    onward = StepBy(nx, ny)
  LOOP
  t = tile(depth, px, py)
  IF px = goalX AND py = goalY AND over = 0 AND (t = UPSTAIR OR t = DOWNSTAIR) THEN TakeStairs t
END SUB

' How far apart two places look: a letter is twice as high as wide.
FUNCTION Away (dx, dy)
  Away = dx * dx + dy * dy * 4
END FUNCTION

FUNCTION InSight
  InSight = 0
  FOR i = 1 TO MOST
    IF CanSee(i) THEN InSight = -1
  NEXT
END FUNCTION

' One step of a walk. Gives -1 if you can go on.
FUNCTION StepBy (dx, dy)
  before = life
  MoveBy dx, dy
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
  tapWaits = PEN(0)
  StepBy = over = 0 AND life >= before AND NOT tapWaits AND NOT InSight
END FUNCTION

SUB Arrive
  lit = RoomAt(px, py)
  Reveal
  DrawMap
END SUB

SUB MoveBy (dx, dy)
  x = px + dx: y = py + dy
  FOR m = 1 TO MOST
    IF mon(m).depth = depth AND mon(m).x = x AND mon(m).y = y THEN Attack m: EndTurn: EXIT SUB
  NEXT
  IF NOT Walkable(x, y) THEN EXIT SUB
  oldX = px: oldY = py: oldLit = lit
  px = x: py = y
  lit = RoomAt(px, py)
  Reveal
  IF lit <> oldLit THEN
    IF oldLit >= 0 THEN DrawRoom oldLit
    IF lit >= 0 THEN DrawRoom lit
  END IF
  DrawSpot oldX, oldY
  DrawSpot px, py
  PickUp
  IF tile(depth, px, py) = DOWNSTAIR THEN Tell "Stairs lead down here. Enter takes them.", 7
  IF tile(depth, px, py) = UPSTAIR AND turns > 0 THEN Tell "Stairs lead up here. Enter takes them.", 7
  EndTurn
END SUB

SUB DrawRoom (r)
  FOR y = room(depth, r).y1 TO room(depth, r).y2
    FOR x = room(depth, r).x1 TO room(depth, r).x2: DrawSpot x, y: NEXT
  NEXT
END SUB

' Marks what you can see from here as known, and draws it if it is new.
SUB Reveal
  IF lit >= 0 THEN
    FOR y = room(depth, lit).y1 TO room(depth, lit).y2
      FOR x = room(depth, lit).x1 TO room(depth, lit).x2: known(depth, x, y) = -1: NEXT
    NEXT
  END IF
  FOR x = px - 1 TO px + 1
    FOR y = py - 1 TO py + 1
      IF tile(depth, x, y) <> ROCK AND NOT known(depth, x, y) THEN known(depth, x, y) = -1: DrawSpot x, y
    NEXT
  NEXT
END SUB

' The number of the room around a place, or -1.
FUNCTION RoomAt (x, y)
  RoomAt = -1
  FOR r = 0 TO 8
    IF x >= room(depth, r).x1 AND x <= room(depth, r).x2 THEN
      IF y >= room(depth, r).y1 AND y <= room(depth, r).y2 THEN RoomAt = r
    END IF
  NEXT
END FUNCTION

' Moves a monster if the way is free. Gives -1 if it moved.
FUNCTION Step1 (m, dx, dy)
  Step1 = 0
  IF dx = 0 AND dy = 0 THEN EXIT FUNCTION
  x = mon(m).x + dx: y = mon(m).y + dy
  IF NOT Walkable(x, y) OR (x = px AND y = py) THEN EXIT FUNCTION
  FOR i = 1 TO MOST
    IF mon(i).depth = depth AND mon(i).x = x AND mon(i).y = y THEN EXIT FUNCTION
  NEXT
  oldX = mon(m).x: oldY = mon(m).y
  mon(m).x = x: mon(m).y = y
  DrawSpot oldX, oldY
  DrawSpot x, y
  Step1 = -1
END FUNCTION

' A name without its "a" or "the".
FUNCTION Tail$ (text$)
  Tail$ = MID$(text$, INSTR(text$, " ") + 1)
END FUNCTION

SUB TakeStairs (t)
  IF t = UPSTAIR AND depth = 1 THEN
    IF haveCrown THEN over = 1 ELSE Tell "Daylight, up there. But not without the crown.", 7
    EXIT SUB
  END IF
  FOR f = 1 TO 4: SOUND 200 + (t = DOWNSTAIR) * f * 30 - (t = UPSTAIR) * f * 30, 1: NEXT
  IF t = DOWNSTAIR THEN
    depth = depth + 1: px = upX(depth): py = upY(depth)
  ELSE
    depth = depth - 1: px = downX(depth): py = downY(depth)
  END IF
  FOR i = 1 TO MOST                      ' Nobody stands where you arrive
    IF mon(i).depth = depth AND mon(i).x = px AND mon(i).y = py THEN mon(i).depth = 0
  NEXT
  Arrive
  SELECT CASE depth
    CASE LEVELS: IF haveCrown = 0 THEN Tell "It is hot down here, and something is breathing slowly.", 12
    CASE 2: Tell "The air smells of mushrooms and old iron.", 7
    CASE 3: Tell "Someone has scratched a tally into the wall. It stops at nine.", 7
    CASE 4: Tell "The floor trembles a little, as if the stone were asleep.", 7
    CASE ELSE: Tell "You can smell grass, far above.", 7
  END SELECT
END SUB

' Adds a line to the three at the bottom.
SUB Tell (text$, c)
  FOR i = 1 TO 2: msg$(i) = msg$(i + 1): msgColor(i) = 8: NEXT
  msg$(3) = text$: msgColor(3) = c
  FOR i = 1 TO 3
    LOCATE 21 + i, 2: COLOR msgColor(i), 0
    PRINT LEFT$(msg$(i) + SPACE$(78), 78);
  NEXT
END SUB

SUB DrawCrown (row)
  COLOR 14, 0
  Center row, CHR$(220) + SPACE$(9) + CHR$(220) + SPACE$(9) + CHR$(220)
  Center row + 1, STRING$(3, 219) + SPACE$(6) + STRING$(3, 219) + SPACE$(6) + STRING$(3, 219)
  Center row + 2, STRING$(5, 219) + SPACE$(2) + STRING$(7, 219) + SPACE$(2) + STRING$(5, 219)
  Center row + 3, STRING$(21, 219)
  Center row + 4, STRING$(21, 219)
  COLOR 6
  Center row + 5, STRING$(21, 178)
  COLOR 12, 0
  LOCATE row + 4, 34: PRINT CHR$(219); CHR$(219);
  LOCATE row + 4, 40: PRINT CHR$(219); CHR$(219);
  LOCATE row + 4, 46: PRINT CHR$(219); CHR$(219);
END SUB

' The crown, with sparks that rise from it until you press a key.
SUB TitleScreen
  CONST SPARKS = 24
  DIM sx(SPARKS), sy(SPARKS)
  COLOR 7, 0: CLS
  DrawCrown 7
  COLOR 12: Center 15, "T H E   E M B E R   C R O W N"
  COLOR 7: Center 17, "It lies at the bottom of the dungeon. You are at the top."
  COLOR 8: Center 19, "Arrows walk, and hit what is in the way. Enter takes stairs or opens your pack."
  COLOR 11: Center 22, "Press Enter to go down"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO
    FOR i = 1 TO SPARKS
      IF sy(i) > 0 THEN LOCATE sy(i), sx(i): PRINT " ";
      sy(i) = sy(i) - 1
      IF sy(i) < 1 THEN
        IF RND < .2 THEN sy(i) = 6: sx(i) = 27 + INT(RND * 27) ELSE sy(i) = 0
      ELSE
        IF RND < .5 THEN sx(i) = sx(i) + INT(RND * 3) - 1
        IF sy(i) > 4 THEN COLOR 14 ELSE IF sy(i) > 2 THEN COLOR 12 ELSE COLOR 4
        LOCATE sy(i), sx(i): PRINT CHR$(249);
      END IF
    NEXT
    t# = TIMER
    DO: k$ = INKEY$: IF PEN(0) THEN k$ = "TAP"
    LOOP WHILE k$ = "" AND TIMER < t# + .12 AND TIMER >= t#
    IF k$ = CHR$(27) THEN COLOR 7, 0: CLS : END
  LOOP WHILE k$ = ""
END SUB

FUNCTION Walkable (x, y)
  SELECT CASE tile(depth, x, y)
    CASE GROUND, PASSAGE, DOOR, UPSTAIR, DOWNSTAIR: Walkable = -1
    CASE ELSE: Walkable = 0
  END SELECT
END FUNCTION

' Each level has walls of its own colour.
FUNCTION WallColor (d)
  WallColor = VAL(MID$("07031013120911", ((d - 1) MOD 7) * 2 + 1, 2))
END FUNCTION

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  DO
    k$ = INKEY$
    IF PEN(0) OR tapWaits THEN tapRow = PEN(6): tapCol = PEN(7): tapWaits = 0: k$ = "TAP"
  LOOP WHILE k$ = ""
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "UP"
    CASE CHR$(0) + "P": k$ = "DOWN"
    CASE CHR$(0) + "K": k$ = "LEFT"
    CASE CHR$(0) + "M": k$ = "RIGHT"
    CASE CHR$(13): k$ = "ENTER"
    CASE CHR$(27): k$ = "ESC"
  END SELECT
  WaitKey$ = UCASE$(k$)
END FUNCTION

' The experience that a skill level needs. Each step takes half as much again.
FUNCTION XpFor (n)
  need = 0: part = 10
  FOR i = 2 TO n
    need = need + part
    part = part + part \ 2
  NEXT
  XpFor = need
END FUNCTION
