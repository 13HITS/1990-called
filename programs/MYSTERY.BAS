' Title: The Pell House Affair
' Kind: Adventures
' About: Question five guests and work out who did it, where and how.
' Keys: Arrow keys choose, Enter does it, Space marks a box in the notebook. Esc goes back or quits.
' Touch: Tap a line of the menu. In the notebook, tap a box to go there, and again to mark it.
DEFINT A-Z
CONST GUESTS = 5, ROOMS = 5, THINGS = 5
CONST TENMINUTES = 10         ' What a question or a search costs. Try 5.
CONST MIDNIGHT = 150          ' Minutes from half past nine until the inspector comes
CONST ORDERS = 120            ' The number of ways to put five things in a row
CONST MOSTCLUES = 15

TYPE Clue                     ' "The one with a also has b (or c)", or not
  kind AS INTEGER             ' 1 guest-room, 2 guest-thing, 3 room-thing, 4 room-guest, 5 thing-guest, 6 thing-room
  mode AS INTEGER             ' 1 it is b, 2 it is b or c, 3 it isn't b
  a AS INTEGER
  b AS INTEGER
  c AS INTEGER
END TYPE

DIM SHARED perm(ORDERS, 5), inverse(ORDERS, 5)         ' All orders, and where each number stands in them
DIM SHARED okRoom(ORDERS), okThing(ORDERS), okPair(ORDERS, ORDERS)      ' What the clues still allow
DIM SHARED clues(MOSTCLUES) AS Clue, clueCount
DIM SHARED trueRoom(5), trueThing(5), killer, roomPair, thingPair
DIM SHARED guest$(5), guestName$(5), about$(5, 2), room$(5), roomAbout$(5, 2), thing$(5), thingName$(5)
DIM SHARED roomProof$(5), thingProof$(5), chatter$(8), findings$(5)
DIM SHARED slot(15), asked(10), heard$(17), heardCount, minutes, over
DIM SHARED grid(5, 15)                                 ' Your notebook: 0 empty, 1 no, 2 yes
DIM SHARED tapRow, tapCol                              ' Where the screen was touched

RANDOMIZE TIMER
FOR i = 1 TO 5: READ guest$(i), guestName$(i), about$(i, 1), about$(i, 2): NEXT
FOR i = 1 TO 5: READ room$(i), roomAbout$(i, 1), roomAbout$(i, 2): NEXT
FOR i = 1 TO 5: READ thing$(i), thingName$(i): NEXT
FOR i = 1 TO 5: READ roomProof$(i): NEXT
FOR i = 1 TO 5: READ thingProof$(i): NEXT
FOR i = 1 TO 8: READ chatter$(i): NEXT
FOR i = 1 TO 5: READ findings$(i): NEXT
MakeOrders
PEN ON                        ' A tap or a click arrives as the touch of a light pen

DO
  TitleScreen
  NewCase
  PlayCase
LOOP WHILE EndScreen
COLOR 7, 0: CLS
END

DATA "the doctor", "Dr. Amos Finch", "Physician. He has treated Lord Pell for", "years, mostly for imaginary diseases."
DATA "Mrs. Crane", "Mrs. Odette Crane", "Soprano. In 1911 she broke a window in", "this house, with a high C."
DATA "the captain", "Captain Rolf Harker", "Explorer. So far he has been lost on", "four continents."
DATA "Miss Quill", "Miss Ida Quill", "Novelist. She has killed thirty people,", "all of them on paper."
DATA "Mr. Thorne", "Mr. Basil Thorne", "The nephew, who inherits everything. He", "only mentions it now and then."
DATA "library", "Eleven thousand books, and a fire that", "somebody has kept burning."
DATA "attic", "Trunks, dust, old newspapers, and one", "chair that faces the wall."
DATA "cellar", "Barrels, dust, a floor of bare earth, and", "a step that everybody forgets."
DATA "greenhouse", "Orchids in black earth. The panes are", "white with steam."
DATA "kitchen", "Pots steam on a hot stove. The cook has", "gone to bed, on principle."
DATA "telescope", "the brass telescope", "bust", "the marble bust of Homer", "pheasant", "the frozen pheasant"
DATA "bottle", "the full bottle of sherry", "cord", "the curtain cord"
' Proof 1 points to the rooms (or things) 1 and 2, proof 2 to 2 and 3, and so on. Proof 5 points to 5 and 1.
DATA "He holds a scrap of old paper: from the library or the attic."
DATA "There is dust all over his coat: from the attic or the cellar."
DATA "There is earth on his shoes: from the cellar or the greenhouse."
DATA "His glasses are steamed up: from the greenhouse or the kitchen."
DATA "His back is still warm: from the fire in the kitchen or the library."
DATA "The mark is of metal or stone: the telescope or the bust did it."
DATA "It was something very heavy: the bust or the frozen pheasant."
DATA "His collar is wet: from the frozen pheasant or the sherry bottle."
DATA "It came from the dining room, like the sherry bottle and the cord."
DATA "It was longer than an arm: the curtain cord or the telescope."
DATA "'I never cared for the soup in this house.'"
DATA "'You have something on your tie. No, the other side.'"
DATA "'The poor man. He owed me eleven pounds.'"
DATA "'At nine? I was thinking about something else entirely.'"
DATA "'I would rather talk about it when I have eaten.'"
DATA "'I heard the clock strike. Then I heard it again. It may have been an echo.'"
DATA "'Ask the others. They always know more about me than I do.'"
DATA "'Is this going to be in the newspapers? With a picture?'"
DATA "A cracker, very old, and a mouse who thinks that it is his."
DATA "A button. After a while you see that it is your own."
DATA "A love letter, but it is from 1884."
DATA "Nothing. You look again, more slowly. Still nothing."
DATA "Somebody's spectacles. They make everything look smaller."

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

SUB Bar (row, text$)
  COLOR 15, 4
  LOCATE row, 1: PRINT SPACE$(80);
  LOCATE row, 3: PRINT text$;
  COLOR 7, 0
END SUB

SUB Box (r1, c1, r2, c2, title$)
  COLOR 4, 0
  LOCATE r1, c1: PRINT CHR$(218); STRING$(c2 - c1 - 1, 196); CHR$(191);
  FOR r = r1 + 1 TO r2 - 1
    LOCATE r, c1: PRINT CHR$(179); SPACE$(c2 - c1 - 1); CHR$(179);
  NEXT
  LOCATE r2, c1: PRINT CHR$(192); STRING$(c2 - c1 - 1, 196); CHR$(217);
  IF title$ <> "" THEN COLOR 14: LOCATE r1, c1 + 2: PRINT " " + title$ + " ";
  COLOR 7
END SUB

' ---- Making a case that can be solved ----

' Writes down all 120 orders of the numbers 1 to 5.
SUB MakeOrders
  n = 0
  FOR a = 1 TO 5: FOR b = 1 TO 5: FOR c = 1 TO 5: FOR d = 1 TO 5
    IF a <> b AND a <> c AND a <> d AND b <> c AND b <> d AND c <> d THEN
      n = n + 1
      perm(n, 1) = a: perm(n, 2) = b: perm(n, 3) = c: perm(n, 4) = d: perm(n, 5) = 15 - a - b - c - d
      FOR i = 1 TO 5: inverse(n, perm(n, i)) = i: NEXT
    END IF
  NEXT d, c, b, a
END SUB

' At nine every guest was in another room, with another thing. Choose who, where and what at random,
' and then add true clues until only one answer is left.
SUB NewCase
  COLOR 7, 0: CLS
  Center 12, "The guests take off their coats ..."
  DO
    i = 1 + INT(RND * ORDERS): j = 1 + INT(RND * ORDERS)
    FOR p = 1 TO 5: trueRoom(p) = perm(i, p): trueThing(p) = perm(j, p): NEXT
    killer = 1 + INT(RND * 5)
    roomPair = (trueRoom(killer) + INT(RND * 2) + 3) MOD 5 + 1
    thingPair = (trueThing(killer) + INT(RND * 2) + 3) MOD 5 + 1
    fits = 0
    FOR p = 1 TO 5
      IF InPair(trueRoom(p), roomPair) AND InPair(trueThing(p), thingPair) THEN fits = fits + 1
    NEXT
    IF fits = 1 THEN solved = AddClues ELSE solved = 0
  LOOP UNTIL solved

  FOR i = 1 TO 15: slot(i) = 0: NEXT
  FOR i = 1 TO clueCount: GiveAway i: NEXT
  FOR i = 1 TO 10: asked(i) = 0: NEXT
  FOR p = 1 TO 5: FOR i = 1 TO 15: grid(p, i) = 0: NEXT i, p
  heard$(1) = "Body: " + roomProof$(roomPair)
  heard$(2) = "Body: " + thingProof$(thingPair)
  heardCount = 2: minutes = 0: over = 0
END SUB

' Pair 1 is 1 and 2, pair 5 is 5 and 1.
FUNCTION InPair (n, pair)
  InPair = n = pair OR n = pair MOD 5 + 1
END FUNCTION

FUNCTION AddClues
  FOR i = 1 TO ORDERS
    okRoom(i) = -1: okThing(i) = -1
    FOR j = 1 TO ORDERS: okPair(i, j) = -1: NEXT
  NEXT
  clueCount = 0
  leftOver = ORDERS * ORDERS
  tries = 0
  DO WHILE leftOver > 1 AND clueCount < MOSTCLUES AND tries < 60
    tries = tries + 1
    n = clueCount + 1
    MakeClue clues(n), n
    now = TryClue(clues(n))
    IF now < leftOver THEN
      leftOver = now: clueCount = n
      FOR i = 1 TO ORDERS                        ' Cross out for good what the clue rules out
        IF clues(n).kind = 1 OR clues(n).kind = 4 THEN okRoom(i) = okRoom(i) AND Allows(clues(n), i, 1)
        IF clues(n).kind = 2 OR clues(n).kind = 5 THEN okThing(i) = okThing(i) AND Allows(clues(n), 1, i)
      NEXT
      IF clues(n).kind = 3 OR clues(n).kind = 6 THEN
        FOR i = 1 TO ORDERS
          IF okRoom(i) THEN
            FOR j = 1 TO ORDERS
              IF okThing(j) THEN IF NOT Allows(clues(n), i, j) THEN okPair(i, j) = 0
            NEXT
          END IF
        NEXT
      END IF
      COLOR 4: LOCATE 14, 33 + clueCount: PRINT CHR$(249);
    END IF
  LOOP
  AddClues = leftOver = 1
END FUNCTION

' A true statement about two of the three lists.
SUB MakeClue (c AS Clue, n)
  r! = RND
  c.mode = 2: IF r! < .25 THEN c.mode = 1
  IF r! > .8 THEN c.mode = 3
  IF n > 9 AND RND < .6 THEN c.mode = 1
  IF c.mode = 2 THEN c.kind = 1 + INT(RND * 6) ELSE c.kind = 1 + INT(RND * 3)
  c.a = 1 + INT(RND * 5)
  SELECT CASE c.kind
    CASE 1: c.b = trueRoom(c.a)
    CASE 2: c.b = trueThing(c.a)
    CASE 3: c.b = trueThing(WhoWas(trueRoom(), c.a))
    CASE 4: c.b = WhoWas(trueRoom(), c.a)
    CASE 5: c.b = WhoWas(trueThing(), c.a)
    CASE 6: c.b = trueRoom(WhoWas(trueThing(), c.a))
  END SELECT
  DO: other = 1 + INT(RND * 5): LOOP WHILE other = c.b
  SELECT CASE c.mode
    CASE 1: c.c = c.b
    CASE 2: IF RND < .5 THEN c.c = other ELSE c.c = c.b: c.b = other
    CASE 3: c.b = other: c.c = other
  END SELECT
END SUB

FUNCTION WhoWas (order(), n)
  FOR p = 1 TO 5
    IF order(p) = n THEN WhoWas = p
  NEXT
END FUNCTION

' Is the clue true if the rooms are in order i and the things in order j?
FUNCTION Allows (c AS Clue, i, j)
  SELECT CASE c.kind
    CASE 1: v = perm(i, c.a)
    CASE 2: v = perm(j, c.a)
    CASE 3: v = perm(j, inverse(i, c.a))
    CASE 4: v = inverse(i, c.a)
    CASE 5: v = inverse(j, c.a)
    CASE 6: v = perm(i, inverse(j, c.a))
  END SELECT
  IF c.mode = 3 THEN Allows = v <> c.b ELSE Allows = v = c.b OR v = c.c
END FUNCTION

' How many answers would be left with this clue?
FUNCTION TryClue (c AS Clue)
  n = 0
  FOR i = 1 TO ORDERS
    fine = okRoom(i)
    IF fine AND (c.kind = 1 OR c.kind = 4) THEN fine = Allows(c, i, 1)
    IF fine THEN
      FOR j = 1 TO ORDERS
        IF okThing(j) THEN
          IF okPair(i, j) THEN
            IF c.kind = 1 OR c.kind = 4 THEN
              n = n + 1
            ELSEIF Allows(c, i, j) THEN
              n = n + 1
            END IF
          END IF
        END IF
      NEXT
    END IF
  NEXT
  TryClue = n
END FUNCTION

' Decides who tells you clue i, or in which room you find it. Slots 1 to 10 are two answers
' for each guest, and 11 to 15 are the rooms.
SUB GiveAway (i)
  want = 0
  SELECT CASE clues(i).kind
    CASE 1, 2
      p = clues(i).a * 2 - 1
      IF RND < .6 THEN want = p: IF slot(p) THEN want = p + 1
    CASE 3, 4: want = 10 + clues(i).a
    CASE 6: want = 10 + clues(i).b
  END SELECT
  IF want > 0 THEN IF slot(want) THEN want = 0
  IF want = 0 THEN
    DO: want = 1 + INT(RND * 15): LOOP WHILE slot(want)
  END IF
  slot(want) = i
END SUB

' Puts a clue into words. speaker is a guest, or 0.
FUNCTION ClueText$ (c AS Clue, speaker)
  who$ = guest$(c.a)
  IF c.a = speaker AND c.kind < 3 THEN who$ = "I"
  SELECT CASE c.kind
    CASE 1
      IF c.mode = 1 THEN t$ = who$ + " was in the " + room$(c.b) + "."
      IF c.mode = 2 THEN t$ = who$ + " was in the " + room$(c.b) + " or the " + room$(c.c) + "."
      IF c.mode = 3 THEN t$ = who$ + " was not in the " + room$(c.b) + "."
    CASE 2
      IF c.mode = 1 THEN t$ = who$ + " had the " + thing$(c.b) + "."
      IF c.mode = 2 THEN t$ = who$ + " had the " + thing$(c.b) + " or the " + thing$(c.c) + "."
      IF c.mode = 3 THEN t$ = who$ + " did not have the " + thing$(c.b) + "."
    CASE 3
      IF c.mode = 1 THEN t$ = "the " + thing$(c.b) + " was in the " + room$(c.a) + "."
      IF c.mode = 2 THEN t$ = "the thing in the " + room$(c.a) + " was the " + thing$(c.b) + " or the " + thing$(c.c) + "."
      IF c.mode = 3 THEN t$ = "the " + thing$(c.b) + " was not in the " + room$(c.a) + "."
    CASE 4
      IF c.b = speaker THEN SWAP c.b, c.c                ' "Miss Quill or I" sounds better
      t$ = "in the " + room$(c.a) + " was " + WhoIs$(c.b, speaker) + " or " + WhoIs$(c.c, speaker) + "."
    CASE 5
      t$ = "the " + thing$(c.a) + " was with " + Whom$(c.b, speaker) + " or " + Whom$(c.c, speaker) + "."
    CASE 6
      t$ = "the " + thing$(c.a) + " was in the " + room$(c.b) + " or the " + room$(c.c) + "."
  END SELECT
  ClueText$ = UCASE$(LEFT$(t$, 1)) + MID$(t$, 2)
END FUNCTION

FUNCTION WhoIs$ (p, speaker)
  IF p = speaker THEN WhoIs$ = "I" ELSE WhoIs$ = guest$(p)
END FUNCTION

FUNCTION Whom$ (p, speaker)
  IF p = speaker THEN Whom$ = "me" ELSE Whom$ = guest$(p)
END FUNCTION

' ---- Playing ----

FUNCTION Clock$
  m = 30 + minutes: h = 9 + m \ 60
  Clock$ = LTRIM$(STR$(h)) + ":" + RIGHT$("0" + LTRIM$(STR$(m MOD 60)), 2) + MID$(" pm am", 1 - (h = 12) * 3, 3)
END FUNCTION

SUB PlayCase
  COLOR 7, 0: CLS
  a$ = "Lord Pell lies in the hall, but somebody has carried him there."
  b$ = "At nine he went to say goodnight to his guests. Each of them was alone, each in"
  b$ = b$ + " a different room, and each had a different thing at hand."
  Say a$, b$, "Nobody lies in this house. It is bad manners. They only leave things out."
  row = 1
  DO
    DrawMenu row
    IF minutes >= MIDNIGHT THEN
      IF NOT rang THEN                           ' Leave the last answer there until it has been read
        rang = -1
        DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
        k$ = WaitKey$
      END IF
      Say "The doorbell. The inspector shakes the rain from his hat.", "'Well?' he says. 'Who was it?'", ""
      WaitEnter
      Accuse
      IF over = 0 THEN
        Say "The inspector looks at his watch. Leave the case to him?", "Esc: yes. Any other key: no.", ""
        IF WaitKey$ = "ESC" THEN over = 3
      END IF
    END IF
    IF over = 0 AND minutes < MIDNIGHT THEN
      k$ = WaitKey$
      IF k$ = "TAP" AND tapRow > 2 AND tapRow < 17 AND tapCol < 36 THEN
        row = Within(tapRow - 3, 1, 12): k$ = "ENTER"
      END IF
      SELECT CASE k$
        CASE "UP": row = (row + 10) MOD 12 + 1
        CASE "DOWN": row = row MOD 12 + 1
        CASE "LEFT": IF row > 5 AND row < 11 THEN row = row - 5
        CASE "RIGHT": IF row < 6 THEN row = row + 5
        CASE "ENTER", " "
          SELECT CASE row
            CASE 1 TO 5: Question row
            CASE 6 TO 10: SearchRoom row - 5
            CASE 11: Notebook: COLOR 7, 0: CLS : ShowLast
            CASE 12: Accuse
          END SELECT
        CASE "N": Notebook: COLOR 7, 0: CLS : ShowLast
        CASE "ESC"
          Say "Leave the case to the inspector? Esc again: yes. Any other key: no.", "", ""
          IF WaitKey$ = "ESC" THEN over = 3 ELSE ShowLast
      END SELECT
    END IF
  LOOP UNTIL over
END SUB

SUB DrawMenu (row)
  Bar 1, "THE PELL HOUSE AFFAIR"
  COLOR 15, 4: LOCATE 1, 36: PRINT Clock$;
  LOCATE 1, 52: PRINT "The inspector comes at 12:00";
  Box 3, 2, 16, 34, "What will you do?"
  FOR i = 1 TO 5
    MenuLine 3 + i, 4, row = i, "Question " + guest$(i), 2 - (asked(i) MOD 3)
    MenuLine 8 + i, 4, row = 5 + i, "Search the " + room$(i), 1 - asked(5 + i)
  NEXT
  COLOR 7, 0
  MenuLine 14, 4, row = 11, "Open your notebook", 9
  MenuLine 15, 4, row = 12, "ACCUSE SOMEBODY", 9
  Box 3, 36, 16, 79, ""
  FOR i = 3 TO 16: LOCATE i, 35: PRINT " "; : NEXT          ' The gap between the two, where another box may have been
  SELECT CASE row
    CASE 1 TO 5
      COLOR 14: LOCATE 5, 38: PRINT guestName$(row);
      COLOR 7: LOCATE 7, 38: PRINT about$(row, 1); : LOCATE 8, 38: PRINT about$(row, 2);
      DrawFace row
    CASE 6 TO 10
      COLOR 14: LOCATE 5, 38: PRINT "The " + room$(row - 5);
      COLOR 7: LOCATE 7, 38: PRINT roomAbout$(row - 5, 1); : LOCATE 8, 38: PRINT roomAbout$(row - 5, 2);
    CASE 11
      COLOR 14: LOCATE 5, 38: PRINT "Your notebook"
      COLOR 7: LOCATE 7, 38: PRINT "All that you have heard, and a grid to"; : LOCATE 8, 38: PRINT "work it out. It takes no time.";
    CASE 12
      COLOR 14: LOCATE 5, 38: PRINT "Accuse somebody"
      COLOR 7: LOCATE 7, 38: PRINT "You can do this only once. Be sure of"; : LOCATE 8, 38: PRINT "the guest, the room and the thing.";
  END SELECT
  COLOR 8: LOCATE 25, 3: PRINT "Up, Down: choose   Enter: do it   N: notebook   Esc: quit";
END SUB

' One line of the menu, with dots for how often you can still do it.
SUB MenuLine (r, c, chosen, text$, dotsLeft)
  IF chosen THEN COLOR 15, 4 ELSE COLOR 7, 0
  IF dotsLeft < 1 AND NOT chosen THEN COLOR 8, 0
  LOCATE r, c: PRINT LEFT$(" " + text$ + SPACE$(29), 29);
  IF dotsLeft < 9 THEN LOCATE r, c + 26: PRINT LEFT$(STRING$(dotsLeft, 249) + "  ", 2);
  COLOR 7, 0
END SUB

' A small portrait, made of letters.
SUB DrawFace (p)
  COLOR 6
  LOCATE 10, 54: PRINT CHR$(220); STRING$(5, 219); CHR$(220);
  FOR r = 11 TO 13: LOCATE r, 54: PRINT STRING$(7, 219); : NEXT
  LOCATE 14, 55: PRINT CHR$(223); STRING$(3, 219); CHR$(223);
  COLOR 15, 6: LOCATE 11, 55: PRINT "o"; : LOCATE 11, 59: PRINT "o";
  COLOR 4, 6: LOCATE 13, 56: PRINT MID$("---ooo^^^---~~~", p * 3 - 2, 3);
  COLOR 7, 0
  SELECT CASE p
    CASE 1: COLOR 15, 6: LOCATE 11, 54: PRINT "("; : LOCATE 11, 57: PRINT "="; : LOCATE 11, 60: PRINT ")"; : COLOR 7, 0: LOCATE 9, 55: PRINT STRING$(5, 220);
    CASE 2: COLOR 14: LOCATE 9, 53: PRINT CHR$(220); STRING$(7, 219); CHR$(220); : LOCATE 10, 53: PRINT CHR$(219); : LOCATE 10, 61: PRINT CHR$(219); : LOCATE 11, 53: PRINT CHR$(223); : LOCATE 11, 61: PRINT CHR$(223);
    CASE 3: COLOR 7: LOCATE 9, 52: PRINT CHR$(220); CHR$(220); STRING$(7, 219); CHR$(220); CHR$(220); : COLOR 7, 6: LOCATE 12, 55: PRINT CHR$(223); CHR$(223); " "; CHR$(223); CHR$(223);
    CASE 4: COLOR 4: LOCATE 9, 54: PRINT STRING$(7, 219); : LOCATE 9, 61: PRINT CHR$(219); CHR$(219); : LOCATE 10, 61: PRINT CHR$(223); : COLOR 14: LOCATE 13, 62: PRINT "/";
    CASE 5: COLOR 8: LOCATE 9, 54: PRINT CHR$(220); STRING$(6, 219); : COLOR 0, 6: LOCATE 12, 57: PRINT "~";
  END SELECT
  COLOR 7, 0
END SUB

SUB Question (p)
  IF asked(p) = 2 THEN
    Say guestName$(p) + " has told you everything there is to tell.", "", ""
    SOUND 110, 2
    EXIT SUB
  END IF
  asked(p) = asked(p) + 1
  minutes = minutes + TENMINUTES
  i = slot((p - 1) * 2 + asked(p))
  SOUND 400, 1: SOUND 500, 1
  IF i = 0 THEN
    Say guestName$(p) + ":", chatter$(1 + INT(RND * 8)), "(Nothing for your notebook.)"
  ELSE
    t$ = ClueText$(clues(i), p)
    Note Tail$(guestName$(p)) + ": " + t$
    Say guestName$(p) + ":", "'" + t$ + "'", "(You write it down.)"
  END IF
END SUB

SUB SearchRoom (r)
  IF asked(5 + r) = 1 THEN
    Say "You have turned over everything in the " + room$(r) + " already.", "", ""
    SOUND 110, 2
    EXIT SUB
  END IF
  asked(5 + r) = 1
  minutes = minutes + TENMINUTES
  i = slot(10 + r)
  SOUND 200, 1: SOUND 250, 1
  IF i = 0 THEN
    Say "You search the " + room$(r) + ". You find:", findings$(1 + INT(RND * 5)), "(Nothing for your notebook.)"
  ELSE
    t$ = ClueText$(clues(i), 0)
    Note UCASE$(LEFT$(room$(r), 1)) + MID$(room$(r), 2) + ": " + t$
    Say "You search the " + room$(r) + ". Crumbs and a warm chair tell you:", t$, "(You write it down.)"
  END IF
END SUB

' The last word of a name.
FUNCTION Tail$ (text$)
  t$ = text$
  DO WHILE INSTR(t$, " ") > 0: t$ = MID$(t$, INSTR(t$, " ") + 1): LOOP
  Tail$ = t$
END FUNCTION

SUB Note (text$)
  heardCount = heardCount + 1
  heard$(heardCount) = text$
END SUB

' The box at the bottom, with up to three paragraphs.
SUB Say (a$, b$, c$)
  Box 17, 2, 24, 79, ""
  r = 18
  Wrap a$, r, 15
  Wrap b$, r, 14
  Wrap c$, r, 8
END SUB

SUB ShowLast
  Say "You put your notebook away.", "", ""
END SUB

SUB Wrap (text$, r, c)
  IF text$ = "" THEN EXIT SUB
  COLOR c, 0
  rest$ = text$
  DO WHILE LEN(rest$) > 74
    cut = 75
    DO UNTIL MID$(rest$, cut, 1) = " ": cut = cut - 1: LOOP
    LOCATE r, 4: PRINT LEFT$(rest$, cut - 1);
    rest$ = MID$(rest$, cut + 1): r = r + 1
  LOOP
  LOCATE r, 4: PRINT rest$;
  r = r + 1
END SUB

' ---- The notebook ----

SUB Notebook
  row = 1: col = 1
  COLOR 7, 0: CLS
  Bar 1, "NOTEBOOK    Arrows: move   Space: no, yes, empty   Enter: back"
  COLOR 3
  LOCATE 2, 12: PRINT "Li At Ce Gr Ki   Te Bu Ph Bo Co";
  LOCATE 2, 60: PRINT "Te Bu Ph Bo Co";
  FOR i = 1 TO 5
    COLOR 7
    LOCATE 2 + i, 2: PRINT Tail$(guestName$(i));
    LOCATE 2 + i, 48: PRINT room$(i);
  NEXT
  COLOR 4: LOCATE 8, 1: PRINT STRING$(80, 196);
  FOR i = 1 TO heardCount
    colon = INSTR(heard$(i), ":")
    COLOR 11: LOCATE 8 + i, 1: PRINT LEFT$(heard$(i), colon);
    COLOR 7: IF i < 3 THEN COLOR 14
    LOCATE 8 + i, 13: PRINT MID$(heard$(i), colon + 2);
  NEXT
  DO
    FOR r = 1 TO 5: FOR c = 1 TO 15: DrawMark r, c, r = row AND c = col: NEXT c, r
    k$ = WaitKey$
    IF k$ = "TAP" THEN
      best = 9
      FOR i = 1 TO 15                            ' The nearest column
        far = ABS((tapCol - MarkCol(i)) * 2 - 1)
        IF far < best THEN best = far: c = i
      NEXT
      r = Within(tapRow - 2, 1, 5)
      IF tapRow = 1 OR tapRow > 8 THEN
        k$ = "ENTER"
      ELSEIF best < 9 THEN
        IF r = row AND c = col THEN k$ = " " ELSE row = r: col = c
      END IF
    END IF
    SELECT CASE k$
      CASE "UP": row = (row + 3) MOD 5 + 1
      CASE "DOWN": row = row MOD 5 + 1
      CASE "LEFT": col = (col + 13) MOD 15 + 1
      CASE "RIGHT": col = col MOD 15 + 1
      CASE " "
        grid(row, col) = (grid(row, col) + 1) MOD 3
        SOUND 500 + grid(row, col) * 200, .5
        IF grid(row, col) = 2 THEN               ' A yes means no for all others in its row and column
          first = ((col - 1) \ 5) * 5
          FOR i = 1 TO 5
            IF first + i <> col AND grid(row, first + i) = 0 THEN grid(row, first + i) = 1
            IF i <> row AND grid(i, col) = 0 THEN grid(i, col) = 1
          NEXT
        END IF
    END SELECT
  LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "N"
END SUB

' Where the boxes of column c are on the screen.
FUNCTION MarkCol (c)
  MarkCol = 12 + (c - 1) * 3 + ((c - 1) \ 5) * 2
  IF c > 10 THEN MarkCol = 60 + (c - 11) * 3
END FUNCTION

FUNCTION Within (n, low, high)
  Within = n
  IF n < low THEN Within = low
  IF n > high THEN Within = high
END FUNCTION

SUB DrawMark (r, c, chosen)
  back = 0: IF chosen THEN back = 4
  LOCATE 2 + r, MarkCol(c)
  SELECT CASE grid(r, c)
    CASE 0: COLOR 8, back: PRINT CHR$(250); " ";
    CASE 1: COLOR 12, back: PRINT "x ";
    CASE 2: COLOR 10, back: PRINT CHR$(251); " ";
  END SELECT
  COLOR 7, 0
END SUB

' ---- The end of the case ----

SUB Accuse
  p = Pick("Who was it?", 1): IF p = 0 THEN ShowLast: EXIT SUB
  r = Pick("In which room?", 2): IF r = 0 THEN ShowLast: EXIT SUB
  t = Pick("With what?", 3): IF t = 0 THEN ShowLast: EXIT SUB
  IF p = killer AND r = trueRoom(p) AND t = trueThing(p) THEN over = 1 ELSE over = 2
  COLOR 7, 0: CLS
  Bar 1, "THE PELL HOUSE AFFAIR"
  COLOR 15
  Center 6, "You ask everybody to come to the library. The clock ticks."
  t# = TIMER: DO: LOOP WHILE TIMER < t# + 1.2 AND TIMER >= t#
  Center 8, "'It was " + guestName$(p) + ",' you say,"
  SOUND 200, 3
  t# = TIMER: DO: LOOP WHILE TIMER < t# + 1.2 AND TIMER >= t#
  Center 9, "'in the " + room$(r) + ", with " + thingName$(t) + ".'"
  SOUND 150, 5
  t# = TIMER: DO: LOOP WHILE TIMER < t# + 1.2 AND TIMER >= t#
  COLOR 8: Center 24, "Press Enter"
  WaitEnter
END SUB

' A list of five to choose from. Gives 0 for Esc. You can accuse only once, so it takes a second tap on the same line.
FUNCTION Pick (title$, which)
  row = 1: tapped = 0
  DO
    Box 5, 24, 13, 58, title$
    FOR i = 1 TO 5
      SELECT CASE which
        CASE 1: t$ = guestName$(i)
        CASE 2: t$ = "The " + room$(i)
        CASE 3: t$ = "T" + MID$(thingName$(i), 2)
      END SELECT
      MenuLine 6 + i, 27, i = row, t$, 9
    NEXT
    IF tapped THEN COLOR 14: LOCATE 12, 28: PRINT "Tap it again if you are sure.";
    k$ = WaitKey$
    IF k$ = "TAP" AND tapRow > 4 AND tapRow < 15 AND tapCol > 22 AND tapCol < 60 THEN
      row = Within(tapRow - 6, 1, 5)
      IF row = tapped THEN k$ = "ENTER" ELSE tapped = row
    END IF
    IF k$ = "UP" THEN row = (row + 3) MOD 5 + 1
    IF k$ = "DOWN" THEN row = row MOD 5 + 1
  LOOP UNTIL k$ = "ENTER" OR k$ = " " OR k$ = "ESC"
  IF k$ = "ESC" THEN Pick = 0 ELSE Pick = row
END FUNCTION

' Gives -1 for a new case.
FUNCTION EndScreen
  COLOR 7, 0: CLS
  Bar 1, "THE PELL HOUSE AFFAIR"
  SELECT CASE over
    CASE 1
      COLOR 10: Center 5, "CASE SOLVED"
      COLOR 15
      Center 7, guestName$(killer) + " looks at you for a long time."
      Center 8, "'It would have worked,' says " + guest$(killer) + ", 'in a larger house.'"
      saved = MIDNIGHT - minutes
      SELECT CASE saved
        CASE IS >= 60: rank$ = "The inspector hasn't even left the station. A master stroke!"
        CASE IS >= 20: rank$ = "When the inspector comes, there is only tea left to do. Fine work."
        CASE ELSE: rank$ = "The inspector nods, which he does twice a year."
      END SELECT
      COLOR 14: Center 10, rank$
      PLAY "MB T140 L8 O3 C E G O4 C4 O3 G O4 C2"
    CASE 2
      COLOR 12: Center 5, "THE WRONG ANSWER"
      COLOR 15
      Center 7, "There is a silence, and then somebody laughs, politely."
      Center 8, "In the morning one of the guests has gone, and so has the silver."
      PLAY "MB T90 L4 O2 G E- C2"
    CASE ELSE
      COLOR 7: Center 6, "You take your hat. The inspector will manage, or he won't."
  END SELECT
  COLOR 7
  Center 13, "This is where everybody was at nine:"
  FOR p = 1 TO 5
    IF p = killer THEN COLOR 12 ELSE COLOR 7
    LOCATE 14 + p, 16: PRINT guestName$(p);
    LOCATE 14 + p, 38: PRINT "the " + room$(trueRoom(p));
    LOCATE 14 + p, 53: PRINT thingName$(trueThing(p));
  NEXT
  COLOR 11: Center 23, "Enter: a new case      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = "TAP"
  EndScreen = k$ <> "ESC"
END FUNCTION

SUB WaitEnter
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO: k$ = WaitKey$: LOOP UNTIL k$ = "ENTER" OR k$ = "ESC" OR k$ = " " OR k$ = "TAP"
END SUB

' The house in the rain. Lights go on and off.
SUB TitleScreen
  COLOR 7, 0: CLS
  COLOR 4
  FOR r = 5 TO 7: LOCATE r, 32 - r * 2: PRINT STRING$(17 + r * 4, 219); : NEXT
  COLOR 8
  FOR r = 8 TO 16: LOCATE r, 20: PRINT STRING$(41, 219); : NEXT
  FOR r = 3 TO 5: LOCATE r, 28: PRINT STRING$(3, 219); : NEXT
  COLOR 6
  FOR r = 14 TO 16: LOCATE r, 38: PRINT STRING$(5, 219); : NEXT
  COLOR 14, 6: LOCATE 15, 42: PRINT CHR$(249); : COLOR 7, 0
  COLOR 2: LOCATE 17, 1: PRINT STRING$(80, 178);
  COLOR 12: Center 19, "T H E   P E L L   H O U S E   A F F A I R"
  COLOR 7
  Center 21, "Five guests, five rooms, five things to hold in your hand, and one body."
  Center 22, "The clues always lead to one answer. Every case is a new one."
  COLOR 11: Center 24, "Press Enter to ring the bell"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DIM lamp(9)
  DO
    i = INT(RND * 10)
    lamp(i) = NOT lamp(i)
    FOR j = 0 TO 9
      LOCATE 9 + (j \ 5) * 3, 23 + (j MOD 5) * 8
      IF lamp(j) THEN COLOR 14, 0 ELSE COLOR 0, 0
      PRINT STRING$(3, 219);
    NEXT
    FOR n = 1 TO 6
      LOCATE 1 + INT(RND * 3), 1 + INT(RND * 79): COLOR 9, 0: PRINT "/";
      LOCATE 1 + INT(RND * 3), 1 + INT(RND * 79): PRINT " ";
    NEXT
    t# = TIMER
    DO: k$ = INKEY$: IF PEN(0) THEN k$ = "TAP"
    LOOP WHILE k$ = "" AND TIMER < t# + .35 AND TIMER >= t#
  LOOP WHILE k$ = ""
  IF k$ = CHR$(27) THEN COLOR 7, 0: CLS : END
END SUB

' Waits for a key or a tap, and gives it a name.
FUNCTION WaitKey$
  DO
    k$ = INKEY$
    IF PEN(0) THEN tapRow = PEN(6): tapCol = PEN(7): k$ = "TAP"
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
