' Title: Harrow House
' Kind: Adventures
' About: Find a lost will in an old dark house before the sun comes up.
' Keys: Type two words, like TAKE CANDLE, then Enter. Arrow keys walk. Esc quits.
' Touch: Tap a word of the story, a room beside yours on the map, or what you carry. Or type. Buttons: keyboard
DEFINT A-Z
CONST ROOMS = 17, THINGS = 13, NOUNS = 31, VERBCOUNT = 24
CONST TURNTIME = 2            ' Minutes that each turn takes. Try 1 for more time.
CONST DAWN = 480              ' Minutes from ten in the evening to six o'clock
CONST CARRIED = -1            ' The place of a thing that you have with you
CONST TOPROW = 10, LASTROW = 24     ' The part of the screen where the story scrolls

DIM SHARED roomName$(ROOMS), roomText$(ROOMS), exits(ROOMS, 6), seen(ROOMS)
DIM SHARED floorOf(ROOMS), mapCol(ROOMS), mapRow(ROOMS)
DIM SHARED words$(NOUNS), nounName$(NOUNS), look$(NOUNS), place(NOUNS)
DIM SHARED verbs$(VERBCOUNT)
DIM SHARED here, minutes, score, over, lit, lastNoun, asked       ' asked: a question waits for an answer
DIM SHARED doorOpen, gooseFed, ironOpen, ticking, clockOpen, boxOpen, shelfOpen, deskOpen

RANDOMIZE TIMER
ReadWorld
PEN ON                        ' A tap or a click arrives as the touch of a light pen
DO
  TitleScreen
  NewGame
  PlayGame
LOOP WHILE EndScreen
COLOR 7, 0: CLS
PRINT "The door of Harrow House closes softly behind you."
END

' ---- The rooms: name, floor, column and row on the map, exits N S E W U D, text ----
DATA Porch,1,2,3, 2,0,0,0,0,0
DATA "Rain drums on the porch roof. Harrow House leans over you, every window dark. The front door is to the north."
DATA " A cracked flowerpot stands beside the mat, and the cart that brought you has already gone back to the village."
DATA Hall,1,2,2, 5,1,8,3,13,0
DATA "A hall as tall as a church and about as warm. A staircase climbs into the dark. Doors lead west and east,"
DATA " and a glazed one north. Between them stands a grandfather clock."
DATA Library,1,1,2, 0,0,2,0,0,0
DATA "Books from floor to ceiling, with dust on all of them but one shelf. The air smells of leather and mice."
DATA " The hall is east."
DATA Study,1,1,1, 0,3,0,0,0,0
DATA "A secret room no bigger than a ship's cabin, with a cold lamp and a chair still pushed back."
DATA " Aunt Odile's writing desk fills the far wall. The library is south."
DATA Glasshouse,1,2,1, 0,2,6,0,0,0
DATA "Rain runs down a hundred panes of glass. Everything that your aunt planted here has died, except for a fig tree,"
DATA " which has taken over. The hall is south, and a glass door leads east into the garden."
DATA Garden,1,3,1, 0,0,7,5,0,0
DATA "A walled garden gone to nettles, with a stone well in the middle. The glasshouse is west."
DATA " A shed stands to the east."
DATA Shed,1,4,1, 0,0,0,6,0,0
DATA "Spades, sieves and the ghosts of old onions. A workbench runs along one wall."
DATA " The garden is west."
DATA Dining Room,1,3,2, 0,0,9,2,0,0
DATA "The table is laid for twelve, and has been for thirty years. Aunt Odile watches it from a portrait over the"
DATA " fireplace. The hall is west and the kitchen is east."
DATA Kitchen,1,4,2, 0,0,0,8,0,10
DATA "Copper pans hang over an iron stove which is, somehow, still warm. Stone steps lead down into a smell of wet earth."
DATA " The dining room is west."
DATA Cellar,0,2,2, 12,0,0,11,9,0
DATA "Your candle makes a small yellow room inside a large black one. An archway leads west between the barrels."
DATA " In the north wall is an iron door. Steps go up to the kitchen."
DATA Wine Cellar,0,1,2, 0,0,10,0,0,0
DATA "A rack for four hundred bottles, nearly all of them empty. Someone has been thorough."
DATA " The way back is east."
DATA Old Chapel,0,2,1, 0,10,0,0,0,0
DATA "The house was built on something older: a chapel, its one pew facing a bare altar."
DATA " It is very quiet here, and not unkind. The iron door is south."
DATA Landing,2,2,2, 0,0,15,14,17,2
DATA "The stairs come up between two rows of antlers. The nursery is west and your aunt's bedroom is east."
DATA " A ladder goes up to the attic, and the stairs go down to the hall."
DATA Nursery,2,1,2, 0,0,13,0,0,0
DATA "A rocking horse, moving slightly. You decide that it is the draft. On a low table stand a dollhouse"
DATA " and a music box. The landing is east."
DATA Bedroom,2,3,2, 0,0,16,13,0,0
DATA "A four-poster bed with its curtains drawn, and a smell of lavender that has outlived the lavender."
DATA " The landing is west and a bathroom is east."
DATA Bathroom,2,4,2, 0,0,0,15,0,0
DATA "A bath with lion's feet, a tap that ticks, and a mirror gray with dust."
DATA " The bedroom is west."
DATA Attic,2,2,1, 0,0,0,0,0,13
DATA "Rain on slates, close enough to touch. Hat boxes, an empty birdcage, and a trunk with a broken lock."
DATA " The ladder goes down."

' ---- The things: where they start (0 is hidden), words for them, name, text ----
' The first 13 can be carried. The others belong to their room.
DATA 0, KEY BRASS, a brass key
DATA "Long, heavy and cold, with a curl of ivy cut into its handle. There is the same ivy on the front door."
DATA 8, CANDLE LIGHT WAX, a candle
DATA "A good thick beeswax candle, hardly used."
DATA 9, MATCHES MATCH MATCHBOX, a box of matches
DATA "Three are left. One of them will work. One always does."
DATA 9, BREAD LOAF CRUST FOOD, a heel of bread
DATA "Hard as a boot, but bread all the same."
DATA 7, OIL CAN OILCAN, an oil can
DATA "It still gurgles when you tip it."
DATA 12, PENDULUM DISC ROD, a brass pendulum
DATA "A disc of brass on a long rod. It must belong to something tall."
DATA 0, BOOK VOLUME, a red book
DATA "'A History of Locks, Volume Nine', by O. Harrow. The other eight must be somewhere."
DATA 0, WINDER BUTTERFLY, a small winder
DATA "A key shaped like a butterfly, for winding up something small. A toy, perhaps."
DATA 0, RING SIGNET, a signet ring
DATA "Gold, with a hare cut into its face. It is made to be pressed into something."
DATA 0, WILL ENVELOPE PAPER, the will
DATA "'I, Odile Harrow, leave my house, its clocks and its goose to whoever takes the trouble to look for this.' It is signed. Now to get it out of the house, by the front door."
DATA 15, DIARY JOURNAL, a diary
DATA "Mostly weather, and the goose. The last page says: 'They call me late for everything. But look at my portrait! I am on time, and so will my clock be, when it has its heart back.'"
DATA 0, LETTER NOTE, a letter
DATA "'Dear Odile, I return Volume Nine with thanks. Do keep the set together. Did you not say that your library would open up to anyone who does?'"
DATA 11, BOTTLE WINE, a bottle of wine
DATA "The label says 1871. The dust agrees."
DATA 1, POT FLOWERPOT PLANT MAT, the flowerpot
DATA "Nothing has grown in it for years."
DATA -2, DOOR DOORS LOCK GATE HINGES HINGE, the door
DATA "A door."
DATA 2, CLOCK HANDS GRANDFATHER HOOK PANEL, the clock
DATA "A clock."
DATA 8, PORTRAIT PICTURE PAINTING ODILE AUNT WATCH, the portrait
DATA "She looks at you as if you had come about the drains. In one hand she holds a pocket watch, painted so finely that you can read it: nine o'clock exactly."
DATA 3, SHELF BOOKS SHELVES BOOKCASE GAP SET, the bookshelf
DATA "A long set in red leather, the only books here without dust. Volumes One to Eight are in their places. Then there is a gap, as wide as a thumb."
DATA 5, TREE FIG NEST MAGPIE BRANCH, the fig tree
DATA "It has pushed two panes out of the roof. High up, in a magpie's nest, something glitters."
DATA 6, GOOSE BIRD, the goose
DATA "It is the size of a small dog, and it has the eyes of a judge. It also looks hungry."
DATA 6, WELL WATER, the well
DATA "You drop a pebble and count. At six you hear it land. You decide not to lean over any further."
DATA 14, MUSIC BOX MUSICBOX DRAWER, the music box
DATA "A painted box with magpies on the lid. Its little drawer is stuck fast. In the side is a square hole where a winder would go."
DATA 14, "DOLLHOUSE DOLLS DOLL DOLL'S DOLLS' HOUSE MODEL", "the dollhouse"
DATA "It is this house made small, with every chair in its place. That is odd, though: the little one has a room behind the library."
DATA 17, TRUNK CHEST LID, the trunk
DATA "Travel labels from forty cities. The lock is broken, so it would open easily."
DATA 16, MIRROR GLASS DUST WRITING, the mirror
DATA "Someone has written in the dust with a finger: 'THE MAGPIE LOVES MUSIC.' The writing looks fresh."
DATA 4, DESK HOLLOW BUREAU, the desk
DATA "There is no keyhole. In the middle of the lid is a round hollow with a hare standing in it, the wrong way around."
DATA 15, BED CURTAINS SLIPPERS PILLOW, the bed
DATA "You look under it, because somebody has to. Slippers. Only slippers."
DATA 9, STOVE OVEN PANS PAN STEPS, the stove
DATA "Still warm. You would rather not think about who has been cooking."
DATA 12, ALTAR PEW CHAPEL, the altar
DATA "A ring of old candle wax, and one white goose feather. Your aunt came here for the quiet."
DATA 14, HORSE ROCKING, the rocking horse
DATA "It has stopped. It was waiting for you to look."
DATA 7, BENCH WORKBENCH SPADE SPADES SIEVES NAILS, the workbench
DATA "Jars of nails, sorted by size and then by color. You begin to like your aunt."

' ---- The verbs. Add your own words for them here. ----
DATA GO WALK RUN ENTER, LOOK L SEE, EXAMINE X INSPECT SEARCH CHECK READ, TAKE GET GRAB PICK CARRY STEAL
DATA DROP LEAVE THROW, INVENTORY I INV, OPEN LIFT TIP FORCE, UNLOCK, LIGHT BURN STRIKE IGNITE, OIL GREASE
DATA GIVE FEED OFFER, PUT HANG RETURN INSERT PLACE FIX REPAIR PRESS, WIND PLAY CRANK, TURN SET ADJUST ROTATE
DATA CLIMB SHAKE, EAT TASTE, DRINK SIP, USE TRY, WAIT Z REST SLEEP SIT, HELP ?, HINT, QUIT Q EXIT END BYE
DATA HIT KICK KILL BREAK ATTACK PUSH PULL MOVE TOUCH, TALK SAY ASK SHOUT HELLO SING KNOCK LISTEN

' Does what the player's words mean. noun is 0 when there was none.
SUB Act (verb, noun, unknown$)
  IF noun > 0 THEN
    IF NOT Near(noun) THEN Say "You can't see that here.", 7: EXIT SUB
  ELSEIF unknown$ <> "" AND verb <> 6 AND verb < 19 THEN
    Say "You look around for a " + LCASE$(unknown$) + ", but there isn't one that matters.", 7
    EXIT SUB
  ELSEIF verb = 3 OR verb = 4 OR verb = 5 OR (verb >= 7 AND verb <= 18) THEN
    w$ = Word$(verbs$(verb), 1)
    Say LEFT$(w$, 1) + LCASE$(MID$(w$, 2)) + " what?", 7
    EXIT SUB
  END IF

  SELECT CASE verb
    CASE 1: Say "Where to? Say NORTH, SOUTH, EAST, WEST, UP or DOWN.", 7
    CASE 2: IF noun THEN Examine noun ELSE seen(here) = 0: Describe
    CASE 3: Examine noun
    CASE 4: TakeThing noun
    CASE 5
      IF place(noun) = CARRIED THEN
        place(noun) = here
        IF noun = 2 AND lit THEN lit = 0: Say "The candle goes out as it lands.", 7
        Say "You put down " + nounName$(noun) + ".", 7
      ELSE
        Say "You aren't carrying that.", 7
      END IF
    CASE 6
      having$ = ""
      FOR i = 1 TO THINGS
        IF place(i) = CARRIED THEN having$ = having$ + ", " + nounName$(i)
      NEXT
      IF having$ = "" THEN having$ = ", nothing but a wet hat"
      Say "You have " + MID$(having$, 3) + ".", 7
    CASE 7: OpenThing noun
    CASE 8
      IF noun = 15 OR noun = 26 THEN OpenThing noun ELSE Say "That has no lock.", 7
    CASE 9
      IF noun = 2 OR noun = 3 THEN LightCandle ELSE Say "This house has burned once already. Not again.", 7
    CASE 10
      IF noun = 5 AND here = 10 THEN noun = 15
      IF place(5) <> CARRIED THEN
        Say "With what? You have no oil.", 7
      ELSEIF noun = 15 AND here = 10 AND NOT ironOpen THEN
        ironOpen = -1
        exits(10, 1) = 12
        SOUND 90, 3: SOUND 70, 6
        Say "The hinges drink half the can. Then the iron door sighs and swings away from you, into the dark.", 11
        Points 10
      ELSE
        Say "It runs smoothly enough already.", 7
      END IF
    CASE 11
      IF here = 6 AND NOT gooseFed AND (noun = 4 OR noun = 20) THEN
        IF place(4) <> CARRIED THEN Say "You have nothing that a goose would eat.", 7: EXIT SUB
        gooseFed = -1
        place(4) = 0
        SOUND 500, 1: SOUND 400, 2
        Say "The goose takes the bread, and nearly your thumb, and marches off with it behind the well. The way to the shed is free.", 11
        Points 10
      ELSE
        Say "Nobody here wants it.", 7
      END IF
    CASE 12: PutThing noun
    CASE 13
      SELECT CASE noun
        CASE 8, 22: WindBox
        CASE 16: Say "It winds itself, once it has a pendulum. The hands can be turned.", 7
        CASE ELSE: Say "There is nothing on it to wind.", 7
      END SELECT
    CASE 14
      IF noun = 16 THEN
        TurnClock
      ELSEIF noun = 8 OR noun = 22 THEN
        WindBox
      ELSE
        Say "It doesn't turn.", 7
      END IF
    CASE 15
      IF noun <> 19 THEN
        Say "You are a grown person in a wet hat. No.", 7
      ELSEIF look$(19) = "The nest is empty now, and the tree looks relieved." THEN
        Say "You have done that. The tree was very patient.", 7
      ELSE
        look$(19) = "The nest is empty now, and the tree looks relieved."
        place(8) = here
        Say "Leaves, twigs and thirty years of dust come down on you. So does a small brass winder, out of the magpie's nest.", 11
        Points 10
      END IF
    CASE 16
      IF noun = 4 THEN Say "You try. The bread wins. Something with a beak might do better.", 7 ELSE Say "You aren't that hungry.", 7
    CASE 17
      IF noun = 13 THEN
        minutes = minutes + 45
        place(13) = 0
        Say "It is magnificent. You sit down for a moment, to think about how magnificent it is. When you wake up, forty-five minutes have gone.", 13
      ELSE
        Say "No, thank you.", 7
      END IF
    CASE 18
      SELECT CASE noun
        CASE 1: OpenThing 15
        CASE 2, 3: LightCandle
        CASE 4: Act 11, 4, ""
        CASE 5: Act 10, 5, ""
        CASE 6, 7, 9: PutThing noun
        CASE 8: WindBox
        CASE 16: TurnClock
        CASE ELSE: Examine noun
      END SELECT
    CASE 19: Say "You wait. The house waits too. It is better at it.", 7
    CASE 20: ShowHelp
    CASE 21: GiveHint
    CASE 23: Say "Nothing in this house was ever solved by force.", 7
    CASE 24
      IF here = 6 THEN Say "The goose says what geese say.", 7 ELSE Say "Your voice goes up the stairs, looks into the rooms and comes back alone.", 7
  END SELECT
END SUB

' Prints text$ in the middle of a row.
SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2: PRINT text$;
END SUB

FUNCTION Clock$ (m)
  h = (22 + m \ 60) MOD 24
  h12 = h MOD 12
  IF h12 = 0 THEN h12 = 12
  IF h >= 12 THEN half$ = " pm" ELSE half$ = " am"
  Clock$ = LTRIM$(STR$(h12)) + ":" + RIGHT$("0" + LTRIM$(STR$(m MOD 60)), 2) + half$
END FUNCTION

FUNCTION Dark
  Dark = floorOf(here) = 0 AND NOT lit
END FUNCTION

' Tells where you are. The long text comes the first time, and after LOOK.
SUB Describe
  Say "", 7
  Say roomName$(here), 14
  IF Dark THEN
    Say "It is completely dark. You can feel the steps behind you, going up, and that is all you can feel. You could LIGHT something.", 7
    EXIT SUB
  END IF
  IF NOT seen(here) THEN Say roomText$(here), 7
  seen(here) = -1
  IF here = 1 AND NOT doorOpen THEN Say "The door is locked.", 7
  IF here = 2 AND NOT ticking THEN Say "The clock is not ticking.", 7
  IF here = 2 AND ticking THEN Say "The clock ticks like slow footsteps.", 7
  IF here = 3 AND shelfOpen THEN Say "One bookcase stands open like a door, to the north.", 7
  IF here = 6 AND NOT gooseFed THEN Say "Between you and the shed stands a very large goose.", 13
  IF here = 10 AND NOT ironOpen THEN Say "The iron door is shut, and red with rust.", 7
  FOR i = 1 TO THINGS
    IF place(i) = here THEN Say "You can see " + nounName$(i) + " here.", 10
  NEXT
END SUB

' Draws the map and what you carry above the story.
SUB DrawTop
  row = CSRLIN
  VIEW PRINT
  COLOR 15, 1
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "HARROW HOUSE";
  Center 1, roomName$(here)
  LOCATE 1, 57: PRINT "Score"; score;
  LOCATE 1, 71: PRINT RIGHT$("  " + Clock$(minutes), 8);
  COLOR 7, 0
  FOR r = 2 TO 8
    LOCATE r, 1: PRINT SPACE$(80);
    COLOR 8: LOCATE r, 51: PRINT CHR$(179); : COLOR 7
  NEXT
  COLOR 8
  LOCATE 9, 1: PRINT STRING$(80, 196);
  LOCATE 9, 51: PRINT CHR$(193);

  COLOR 3
  LOCATE 2, 3
  SELECT CASE floorOf(here)
    CASE 0: PRINT "Below the house";
    CASE 1: PRINT "Ground floor";
    CASE 2: PRINT "Upstairs";
  END SELECT
  IF NOT Dark THEN
    FOR r = 1 TO ROOMS
      IF floorOf(r) = floorOf(here) AND (seen(r) OR r = here) THEN
        FOR d = 1 TO 6
          IF exits(r, d) > 0 THEN DrawExit r, exits(r, d), d
        NEXT
      END IF
    NEXT
    FOR r = 1 TO ROOMS
      IF floorOf(r) = floorOf(here) AND (seen(r) OR r = here) THEN
        IF r = here THEN COLOR 0, 6 ELSE COLOR 11, 1
        DrawRoom r, roomName$(r)
      END IF
    NEXT
  END IF

  COLOR 3, 0
  LOCATE 2, 53: PRINT "You carry";
  COLOR 10
  n = 0
  FOR i = 1 TO THINGS
    IF place(i) = CARRIED AND n < 12 THEN
      LOCATE 3 + n MOD 6, 53 + (n \ 6) * 14
      PRINT Tail$(nounName$(i));
      IF i = 2 AND lit THEN COLOR 14: PRINT "*"; : COLOR 10
      n = n + 1
    END IF
  NEXT
  VIEW PRINT TOPROW TO LASTROW
  LOCATE row, 1
END SUB

' Draws the way from one room to the next, and a question mark if you haven't been there.
SUB DrawExit (from, dest, d)
  x = mapCol(from) * 12 - 9
  y = mapRow(from) * 2 + 1
  IF floorOf(dest) <> floorOf(from) THEN                 ' Stairs, beside the way to the next room
    COLOR 3, 0
    LOCATE y + (d - 5) * 2 - 1, x + 8: PRINT CHR$(18);
    EXIT SUB
  END IF
  COLOR 8, 0
  IF NOT seen(dest) THEN DrawRoom dest, "?"
  COLOR 3
  SELECT CASE d
    CASE 1: LOCATE y - 1, x + 5: PRINT CHR$(179);
    CASE 2: LOCATE y + 1, x + 5: PRINT CHR$(179);
    CASE 3: LOCATE y, x + 11: PRINT CHR$(196);
    CASE 4: LOCATE y, x - 1: PRINT CHR$(196);
    CASE 5: LOCATE y - 1, x + 5: PRINT CHR$(18);
    CASE 6: LOCATE y + 1, x + 5: PRINT CHR$(18);
  END SELECT
END SUB

SUB DrawRoom (r, text$)
  LOCATE mapRow(r) * 2 + 1, mapCol(r) * 12 - 9
  gap = 11 - LEN(text$)
  PRINT SPACE$(gap \ 2); text$; SPACE$(gap - gap \ 2);
END SUB

' The last screen. Gives -1 to play again.
FUNCTION EndScreen
  VIEW PRINT
  IF over = 1 THEN COLOR 15, 1 ELSE COLOR 7, 0
  CLS
  SELECT CASE over
    CASE 1
      COLOR 14: Center 5, "THE HOUSE IS YOURS"
      COLOR 15
      Center 8, "You walk down the steps with the will under your coat."
      Center 9, "Behind you, for the first time in thirty years, the clock strikes on time."
      Center 11, "At six the lawyers come up the hill. You read it to them on the porch."
      Center 12, "The goose stands next to you the whole time."
      PLAY "MB T140 L8 O3 G O4 C E G4 E8 G2"
    CASE 2
      COLOR 12: Center 5, "SIX O'CLOCK"
      COLOR 7
      Center 8, "A gray light comes in, and with it three lawyers and a wet umbrella."
      Center 9, "'No will?' says the tallest. 'Then the house goes to cousin Percival.'"
      Center 11, "Percival has already asked what one can get for a goose."
      PLAY "MB T90 L4 O2 G E C2"
    CASE ELSE
      COLOR 11: Center 5, "YOU WALK BACK TO THE VILLAGE"
      COLOR 7
      Center 8, "It is a long way and it rains on all of it."
      Center 9, "In an upstairs window of Harrow House, somebody puts out a light."
  END SELECT
  COLOR 11
  Center 15, "Score" + STR$(score) + " of 100, at " + Clock$(minutes)
  SELECT CASE score
    CASE 100: rank$ = "Your aunt would have liked you, and she didn't like anybody."
    CASE IS >= 60: rank$ = "You were close. The house nearly let you see it."
    CASE IS >= 25: rank$ = "A curious guest."
    CASE ELSE: rank$ = "The mice hardly noticed you."
  END SELECT
  Center 16, rank$
  COLOR 15
  Center 20, "Enter: play again      Esc: leave"
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = CHR$(13)
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(27)
  EndScreen = k$ = CHR$(13)
END FUNCTION

SUB Examine (noun)
  SELECT CASE noun
    CASE 14
      IF place(1) = 0 AND NOT doorOpen THEN
        place(1) = here
        Say "You tip the pot. Under it lies a brass key. Nobody in the world has ever hidden a key anywhere else.", 11
        Points 5
        EXIT SUB
      END IF
    CASE 15
      SELECT CASE here
        CASE 1, 2
          IF doorOpen THEN Say "The front door, unlocked now.", 7 ELSE Say "Oak, with ivy carved around a brass lock. It is locked.", 7
        CASE 10
          IF ironOpen THEN
            Say "It stands open, and smells of oil.", 7
          ELSE
            Say "It isn't locked. The hinges have rusted solid, that is all. They want oil.", 7
          END IF
        CASE ELSE: Say "Just a door. This house has plenty.", 7
      END SELECT
      EXIT SUB
    CASE 16
      IF NOT ticking THEN
        Say "The hands have stopped at twenty to three. Behind the glass, where the pendulum should be, is an empty hook.", 7
      ELSEIF NOT clockOpen THEN
        Say "It ticks, and it is quite wrong. You could TURN the hands, if you knew which hour your aunt would like.", 7
      ELSE
        Say "It ticks and tells the truth. The panel in its side hangs open.", 7
      END IF
      EXIT SUB
  END SELECT
  Say look$(noun), 7
  IF noun = 2 AND lit THEN Say "It is burning.", 7
END SUB

' Gives the number of the entry in table$() that has wanted$ in it, or 0.
FUNCTION FindWord (table$(), count, wanted$)
  FindWord = 0
  FOR i = 1 TO count
    IF INSTR(" " + table$(i) + " ", " " + wanted$ + " ") > 0 THEN FindWord = i: EXIT FUNCTION
  NEXT
END FUNCTION

' Looks at what is still to be done, and nudges.
SUB GiveHint
  IF place(1) = 0 AND NOT doorOpen THEN
    h$ = "Where do people hide a key? EXAMINE the things on the porch."
  ELSEIF NOT doorOpen THEN
    h$ = "You know where a key is, and there is a locked door."
  ELSEIF NOT gooseFed THEN
    h$ = "The goose is not wicked. It is hungry. Try the kitchen."
  ELSEIF NOT lit AND NOT ironOpen THEN
    h$ = "Take a candle and some matches. There are places under the kitchen where you'll want them."
  ELSEIF NOT ironOpen THEN
    h$ = "Something in the shed is good for rusty hinges."
  ELSEIF NOT ticking THEN
    h$ = "The hall clock has lost its heart. It lies somewhere quiet, below the house."
  ELSEIF NOT clockOpen THEN
    h$ = "TURN the clock to the hour in your aunt's portrait."
  ELSEIF NOT shelfOpen THEN
    h$ = "Volume Nine belongs with the other eight."
  ELSEIF NOT boxOpen THEN
    h$ = "The music box wants its winder. Ask the fig tree, and don't be gentle."
  ELSEIF NOT deskOpen THEN
    h$ = "A hare on the ring, a hare on the desk."
  ELSE
    h$ = "You have done it all. Take the will and leave by the front door."
  END IF
  minutes = minutes + 10 - TURNTIME        ' The turn itself takes the rest
  Say h$ + " (Thinking took you ten minutes.)", 11
END SUB

SUB LightCandle
  IF lit THEN
    Say "It is burning already.", 7
  ELSEIF place(2) <> CARRIED THEN
    Say "You need a candle in your hand for that.", 7
  ELSEIF place(3) <> CARRIED THEN
    Say "You have nothing to light it with.", 7
  ELSE
    lit = -1
    SOUND 2000, .5: SOUND 1200, 1
    IF INSTR(look$(2), "third") = 0 THEN
      Say "The first match breaks and the second is damp. The third one flares, and the candle catches.", 11
      Points 10
      look$(2) = "A good thick beeswax candle, lit with your third match."
      look$(3) = "Empty, but for one that you had overlooked. One always works."
    ELSE
      Say "There is a match in the box after all. It flares, and the candle catches.", 11
    END IF
    IF floorOf(here) = 0 THEN Describe
  END IF
END SUB

' Is a thing here, or in your pocket? You can't see much in the dark.
FUNCTION Near (noun)
  IF place(noun) = CARRIED THEN Near = -1: EXIT FUNCTION
  IF Dark THEN Near = 0: EXIT FUNCTION
  Near = place(noun) = here
  IF noun = 15 THEN Near = here = 1 OR here = 2 OR here = 10 OR here = 12 OR here = 5
END FUNCTION

SUB NewGame
  RESTORE
  ReadWorld
  FOR i = 1 TO ROOMS: seen(i) = 0: NEXT
  exits(1, 1) = 0            ' Locked
  exits(10, 1) = 0           ' Rusted shut
  here = 1: minutes = 0: score = 0: over = 0: lit = 0: lastNoun = 0
  doorOpen = 0: gooseFed = 0: ironOpen = 0: ticking = 0
  clockOpen = 0: boxOpen = 0: shelfOpen = 0: deskOpen = 0
END SUB

SUB OpenThing (noun)
  SELECT CASE noun
    CASE 15
      IF here = 10 THEN
        IF ironOpen THEN Say "It is open.", 7 ELSE Say "You pull until your shoulders creak. The hinges have rusted solid.", 7
      ELSEIF here <> 1 OR doorOpen THEN
        Say "It is open already.", 7
      ELSEIF place(1) <> CARRIED THEN
        Say "Locked. You will need a key.", 7
      ELSE
        doorOpen = -1
        exits(1, 1) = 2
        SOUND 200, 1: SOUND 150, 2
        Say "The key turns as if it had been oiled this morning. The door opens to the north, and warm stale air comes out to meet you.", 11
        Points 5
      END IF
    CASE 14: Examine 14
    CASE 16
      IF clockOpen THEN Say "It hangs open already.", 7 ELSE Say "There is a panel in its side, but no handle. The clock decides when it opens.", 7
    CASE 22
      IF boxOpen THEN Say "The little drawer is open.", 7 ELSE Say "The drawer won't move. There is only that square hole in the side, for a winder.", 7
    CASE 24
      IF place(12) = 0 THEN
        place(12) = here
        look$(24) = "Travel labels from forty cities, and nothing in it now but the smell of camphor."
        Say "A fur coat, much loved by moths. In its pocket is a letter.", 11
      ELSE
        Say "It is open.", 7
      END IF
    CASE 26
      IF deskOpen THEN
        Say "It is open.", 7
      ELSEIF place(9) <> CARRIED THEN
        Say "No keyhole and no handle: only the round hollow with a hare in it.", 7
      ELSE
        deskOpen = -1
        place(10) = here
        look$(26) = "It is open. It is empty but for a dried rose."
        SOUND 900, 1: SOUND 1200, 2
        Say "You press the ring into the hollow, and the two hares meet, nose to nose. The desk opens. In it, in an envelope with a black edge, is the will.", 11
        Points 5
      END IF
    CASE 10, 12, 11, 7: Examine noun
    CASE 18: Say "It moves a little, and then no further. Something is missing from the row.", 7
    CASE 23: Say "The front swings open. Tiny plates for twelve. Somebody has put a tiny goose in the garden.", 7
    CASE 28: Say "Ashes, still red. You close it again, politely.", 7
    CASE 13: Act 17, 13, ""
    CASE ELSE: Say "That doesn't open.", 7
  END SELECT
END SUB

' Finds the verb and the noun in what was typed.
SUB Parse (text$)
  verb = 0: noun = 0: dir = 0: unknown$ = ""
  n = 1
  w$ = Word$(text$, 1)
  DO WHILE w$ <> ""
    IF INSTR(" THE A AN AT TO ON IN INTO WITH OF MY SOME AND UNDER BEHIND FOR ", " " + w$ + " ") = 0 THEN
      found = 0
      d = INSTR(" N  S  E  W  U  D  NORTHSOUTHEAST WEST UP   DOWN ", " " + w$ + " ")
      IF w$ = "N" OR w$ = "NORTH" THEN d = 1
      IF w$ = "S" OR w$ = "SOUTH" THEN d = 2
      IF w$ = "E" OR w$ = "EAST" THEN d = 3
      IF w$ = "W" OR w$ = "WEST" THEN d = 4
      IF w$ = "U" OR w$ = "UP" OR w$ = "UPSTAIRS" THEN d = 5
      IF w$ = "D" OR w$ = "DOWN" OR w$ = "DOWNSTAIRS" THEN d = 6
      IF d > 0 AND verb <> 4 AND verb <> 5 THEN
        dir = d: found = -1
      ELSEIF d > 0 THEN
        found = -1                               ' The UP of PICK UP
      END IF
      IF verb = 0 AND NOT found THEN
        verb = FindWord(verbs$(), VERBCOUNT, w$)
        IF verb THEN found = -1
      END IF
      IF NOT found AND noun = 0 THEN
        IF w$ = "IT" THEN noun = lastNoun ELSE noun = FindNoun(w$)
        IF noun THEN found = -1
      END IF
      IF NOT found AND unknown$ = "" THEN unknown$ = w$
    END IF
    n = n + 1
    w$ = Word$(text$, n)
  LOOP

  IF noun THEN lastNoun = noun
  IF verb = 22 THEN
    over = 3
  ELSEIF dir > 0 AND (verb <= 1 OR verb = 15) AND noun = 0 THEN
    Walk dir
    minutes = minutes + TURNTIME
  ELSEIF verb = 0 AND noun > 0 THEN
    Say "You want to do what with " + nounName$(noun) + "?", 7
  ELSEIF verb = 0 THEN
    SELECT CASE INT(RND * 3)
      CASE 0: Say "'" + LCASE$(unknown$) + "' means nothing to you, or to the house. HELP shows some words that do.", 7
      CASE 1: Say "You would, if you knew how to " + LCASE$(unknown$) + ".", 7
      CASE 2: Say "The dust muffles your words. Try something simpler, like LOOK or TAKE.", 7
    END SELECT
  ELSE
    Act verb, noun, unknown$
    IF verb <> 20 AND verb <> 6 THEN minutes = minutes + TURNTIME
  END IF
END SUB

' A word can mean more than one thing, so prefer the one that is here.
FUNCTION FindNoun (wanted$)
  FindNoun = 0
  FOR i = 1 TO NOUNS
    IF INSTR(" " + words$(i) + " ", " " + wanted$ + " ") > 0 THEN
      FindNoun = i
      IF Near(i) THEN EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

SUB PlayGame
  COLOR 7, 0
  CLS
  VIEW PRINT TOPROW TO LASTROW
  Say "Your great-aunt Odile is dead, and nobody can find her will. At six in the morning her lawyers will give Harrow House to cousin Percival, who wants to turn it into a parking lot. You have one night to look for it.", 11
  ShowHelp
  Describe
  warned = 0
  DO
    DrawTop
    typed$ = ReadLine$
    IF typed$ <> "" THEN Parse typed$
    IF minutes >= 120 AND warned = 0 THEN
      warned = 1
      IF NOT ticking THEN Say "Far away in the village a bell strikes twelve. Nothing in this house answers.", 9
    ELSEIF minutes >= 420 AND warned < 2 THEN
      warned = 2
      Say "The windows are turning from black to gray. An hour until dawn.", 12
    ELSEIF minutes >= 455 AND warned < 3 THEN
      warned = 3
      Say "You hear a carriage, far down the hill.", 12
    END IF
    IF over = 0 AND minutes >= DAWN THEN over = 2
  LOOP UNTIL over
  IF over < 3 THEN
    DrawTop
    Say "", 7
    Say "(Press a key.)", 15
    DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
    DO: LOOP WHILE INKEY$ = "" AND PEN(0) = 0
  END IF
END SUB

SUB Points (n)
  score = score + n
  SOUND 700, 1: SOUND 1050, 2
END SUB

' Puts a thing where it belongs.
SUB PutThing (noun)
  IF noun = 16 THEN noun = 6
  IF noun = 18 THEN noun = 7
  IF place(noun) <> CARRIED THEN Say "You don't have it.", 7: EXIT SUB
  SELECT CASE noun
    CASE 6
      IF here <> 2 THEN Say "Nothing here is waiting for a pendulum.", 7: EXIT SUB
      ticking = -1
      place(6) = 0
      SOUND 150, 1: SOUND 32767, 6: SOUND 120, 1
      Say "You hang the pendulum on its hook and give it a push. Tick, says the clock. It thinks it over. Tock. The whole house seems to lean in and listen.", 11
      Points 10
    CASE 7
      IF here <> 3 THEN Say "It belongs with the rest of its set.", 7: EXIT SUB
      shelfOpen = -1
      place(7) = 0
      exits(3, 1) = 4
      look$(18) = "Volumes One to Nine, and behind them an open doorway."
      SOUND 60, 5: SOUND 50, 8
      Say "Volume Nine slides home with a click. The click is answered by another, deep in the wall, and the whole bookcase swings away. There is a room behind it, to the north.", 11
      Points 10
    CASE 9
      IF here = 4 THEN OpenThing 26 ELSE Say "You press the hare against this and that. Nothing here knows it.", 7
    CASE 8: WindBox
    CASE 4: Act 11, 4, ""
    CASE ELSE: Act 5, noun, ""
  END SELECT
END SUB

' Reads a line at the bottom. An arrow key on an empty line is a step, and a tap can say a whole sentence.
FUNCTION ReadLine$
  Say "", 7
  row = CSRLIN
  text$ = ""
  early = PEN(0)                 ' Where the last tap was there is something else now
  DO
    COLOR 15, 0
    LOCATE row, 2: PRINT "> "; text$; "_ ";
    DO
      k$ = INKEY$
      IF PEN(0) AND NOT asked THEN
        said$ = Tapped$(PEN(6), PEN(7))
        IF said$ <> "" THEN
          IF text$ <> "" THEN said$ = RTRIM$(text$) + " " + MID$(said$, INSTR(said$, " ") + 1)
          text$ = said$: k$ = CHR$(13)
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": IF text$ = "" THEN text$ = "NORTH": k$ = CHR$(13)
      CASE CHR$(0) + "P": IF text$ = "" THEN text$ = "SOUTH": k$ = CHR$(13)
      CASE CHR$(0) + "M": IF text$ = "" THEN text$ = "EAST": k$ = CHR$(13)
      CASE CHR$(0) + "K": IF text$ = "" THEN text$ = "WEST": k$ = CHR$(13)
      CASE CHR$(8): IF text$ <> "" THEN text$ = LEFT$(text$, LEN(text$) - 1)
      CASE CHR$(27)
        IF text$ = "" THEN
          LOCATE row, 1
          Say "Leave without the will? Esc again leaves, any other key stays.", 15
          DO: k$ = INKEY$: LOOP WHILE k$ = "" AND PEN(0) = 0
          IF k$ = CHR$(27) THEN text$ = "QUIT"
          k$ = CHR$(13)
          ReadLine$ = text$
          EXIT FUNCTION
        END IF
        LOCATE row, 4: PRINT SPACE$(LEN(text$) + 2);
        text$ = ""
      CASE " " TO "~": IF LEN(text$) < 60 THEN text$ = text$ + k$
    END SELECT
  LOOP UNTIL k$ = CHR$(13)
  LOCATE row, 2: PRINT "> "; text$; "  "
  ReadLine$ = UCASE$(text$)
END FUNCTION

' What a tap says: a room on the map, a thing that you carry, or the nearest word of the story that means something here.
FUNCTION Tapped$ (row, col)
  Tapped$ = ""
  IF row = 1 THEN EXIT FUNCTION
  IF row < TOPROW AND col > 51 THEN
    n = row - 3 + ((col - 53) \ 14) * 6
    FOR i = 1 TO THINGS
      IF place(i) = CARRIED THEN
        IF n = 0 THEN Tapped$ = "USE " + Word$(words$(i), 1)
        n = n - 1
      END IF
    NEXT
  ELSEIF row < TOPROW THEN
    IF Dark THEN EXIT FUNCTION
    c = (col + 9) \ 12: r = (PEN(2) + 8) \ 32
    IF c = mapCol(here) AND r = mapRow(here) THEN Tapped$ = "LOOK"
    FOR d = 1 TO 6
      n = exits(here, d)
      IF n > 0 THEN
        IF floorOf(n) = floorOf(here) THEN
          IF mapCol(n) = c AND mapRow(n) = r THEN Tapped$ = WayName$(d)
        ELSEIF row = mapRow(here) * 2 + (d - 5) * 2 AND ABS(col - mapCol(here) * 12 + 1) < 3 THEN
          Tapped$ = WayName$(d)                  ' The sign of the stairs
        END IF
      END IF
    NEXT
  ELSE
    best = 17
    FOR r = row - 1 TO row + 1
      IF r >= TOPROW AND r <= LASTROW THEN
        w$ = ""
        FOR c = 1 TO 81
          c$ = " ": IF c < 81 THEN c$ = UCASE$(CHR$(SCREEN(r, c)))
          IF (c$ >= "A" AND c$ <= "Z") OR c$ = "'" THEN
            w$ = w$ + c$
          ELSEIF w$ <> "" THEN
            far = 0                              ' How far it is from the word, which ends before c
            IF col >= c THEN far = col - c + 1
            IF col < c - LEN(w$) THEN far = c - LEN(w$) - col
            IF far < 5 THEN far = far * far + (r - row) * (r - row) * 4 ELSE far = 99
            IF far < best THEN
              said$ = Meaning$(w$)
              IF said$ <> "" THEN best = far: Tapped$ = said$
            END IF
            w$ = ""
          END IF
        NEXT
      END IF
    NEXT
  END IF
END FUNCTION

' The sentence for a word: a way to go, or something to take, to use, to open or to look at.
FUNCTION Meaning$ (w$)
  Meaning$ = ""
  up = exits(here, 5) > 0: down = exits(here, 6) > 0
  noun = FindNoun(w$)
  SELECT CASE w$
    CASE "NORTH", "SOUTH", "EAST", "WEST": Meaning$ = w$
    CASE "UP": IF up THEN Meaning$ = w$
    CASE "DOWN": IF down THEN Meaning$ = w$
    CASE "STAIRS", "STAIRCASE", "STEPS", "LADDER"
      IF up AND (w$ = "LADDER" OR NOT down) THEN Meaning$ = "UP" ELSE IF down THEN Meaning$ = "DOWN"
    CASE ELSE
      IF noun > 0 THEN IF NOT Near(noun) THEN noun = 0
      IF noun = 15 THEN
        Meaning$ = "OPEN " + w$
      ELSEIF noun > THINGS THEN
        Meaning$ = "EXAMINE " + w$
      ELSEIF noun > 0 THEN
        IF place(noun) = CARRIED THEN Meaning$ = "USE " + w$ ELSE Meaning$ = "TAKE " + w$
      ELSEIF LEN(w$) > 3 THEN                    ' Perhaps it is one of the rooms around
        FOR d = 1 TO 6
          IF exits(here, d) > 0 THEN IF INSTR(UCASE$(roomName$(exits(here, d))), w$) > 0 THEN Meaning$ = WayName$(d)
        NEXT
      END IF
  END SELECT
END FUNCTION

FUNCTION WayName$ (d)
  WayName$ = RTRIM$(MID$("NORTHSOUTHEAST WEST UP   DOWN ", d * 5 - 4, 5))
END FUNCTION

SUB ReadWorld
  FOR i = 1 TO ROOMS
    READ roomName$(i), floorOf(i), mapCol(i), mapRow(i)
    FOR d = 1 TO 6: READ exits(i, d): NEXT
    READ a$, b$
    roomText$(i) = a$ + b$
  NEXT
  FOR i = 1 TO NOUNS
    READ place(i), words$(i), nounName$(i), look$(i)
  NEXT
  FOR i = 1 TO VERBCOUNT: READ verbs$(i): NEXT
END SUB

' Prints text$ in the story, broken between words.
SUB Say (text$, c)
  COLOR c, 0
  rest$ = text$
  DO WHILE LEN(rest$) > 76
    cut = 77
    DO UNTIL MID$(rest$, cut, 1) = " ": cut = cut - 1: LOOP
    PRINT " "; LEFT$(rest$, cut - 1)
    rest$ = MID$(rest$, cut + 1)
  LOOP
  PRINT " "; rest$
END SUB

SUB ShowHelp
  Say "Walk with the arrow keys, or say NORTH, UP, DOWN and so on. Two words do the rest: EXAMINE CLOCK, TAKE CANDLE, OPEN DOOR, GIVE, PUT, TURN, WIND, SHAKE, USE. INVENTORY, LOOK, WAIT and QUIT need only one. HINT helps, but it takes time.", 3
END SUB

' A name without its "a" or "the".
FUNCTION Tail$ (text$)
  Tail$ = MID$(text$, INSTR(text$, " ") + 1)
END FUNCTION

SUB TakeThing (noun)
  IF noun = 14 THEN Examine 14: EXIT SUB
  IF noun > THINGS THEN
    SELECT CASE noun
      CASE 20: Say "The goose looks at your hand, then at you. You put your hand away.", 7
      CASE 16: Say "It weighs more than you do.", 7
      CASE 17: Say "She would never forgive you.", 7
      CASE 18: Say "One is already missing. That is trouble enough.", 7
      CASE 22: Say "It is screwed to the table. Your aunt knew children.", 7
      CASE ELSE: Say "That stays where it is.", 7
    END SELECT
  ELSEIF place(noun) = CARRIED THEN
    Say "You have it already.", 7
  ELSE
    place(noun) = CARRIED
    SOUND 600, 1
    Say "You take " + nounName$(noun) + ".", 10
    IF noun = 10 THEN Say "Your hands are shaking a little. Now for the front door.", 11
  END IF
END SUB

' The house at night. Someone in it carries a light from window to window.
SUB TitleScreen
  VIEW PRINT
  COLOR 15, 1: CLS
  FOR i = 1 TO 40
    LOCATE INT(RND * 14) + 2, INT(RND * 78) + 2
    COLOR 9: PRINT CHR$(250);
  NEXT
  COLOR 14, 1
  LOCATE 3, 66: PRINT CHR$(220); CHR$(219); CHR$(219); CHR$(220);
  LOCATE 4, 66: PRINT CHR$(223); CHR$(219); CHR$(219); CHR$(223);
  COLOR 0, 1
  FOR r = 0 TO 4                    ' The roof
    LOCATE 7 + r, 30 - r * 2: PRINT STRING$(22 + r * 4, 219);
  NEXT
  FOR r = 12 TO 19                  ' The walls
    LOCATE r, 24: PRINT STRING$(34, 219);
  NEXT
  FOR r = 4 TO 6                    ' Chimneys and a tower
    LOCATE r, 33: PRINT STRING$(3, 219);
    LOCATE r, 45: PRINT STRING$(5, 219);
  NEXT
  LOCATE 3, 47: PRINT CHR$(220);
  COLOR 8, 2
  LOCATE 20, 1: PRINT STRING$(80, 176);
  COLOR 7, 0
  FOR r = 21 TO 25: LOCATE r, 1: PRINT SPACE$(80); : NEXT
  COLOR 6, 0
  FOR r = 17 TO 19: LOCATE r, 39: PRINT STRING$(4, 178); : NEXT
  COLOR 15, 0: Center 21, "H A R R O W   H O U S E"
  COLOR 7: Center 22, "One night, one old house, and a will that nobody can find"
  COLOR 11: Center 24, "Press Enter to go up the steps"
  old = 0
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
  DO
    DO: now = INT(RND * 8): LOOP WHILE now = old
    COLOR 8, 0: LOCATE 13 + (old \ 4) * 3, 27 + (old MOD 4) * 8: PRINT STRING$(3, 177);
    FOR i = 0 TO 7
      LOCATE 13 + (i \ 4) * 3, 27 + (i MOD 4) * 8
      IF i = now THEN COLOR 14 ELSE COLOR 8
      PRINT STRING$(3, 219 + (i <> now) * 43);
    NEXT
    old = now
    t# = TIMER
    DO: k$ = INKEY$: IF PEN(0) THEN k$ = " "
    LOOP WHILE k$ = "" AND TIMER < t# + 1.2 AND TIMER >= t#
    IF k$ = CHR$(27) THEN COLOR 7, 0: CLS : END
  LOOP WHILE k$ = ""
END SUB

SUB TurnClock
  IF NOT ticking THEN Say "The hands turn, but a stopped clock has no opinion about the time.", 7: EXIT SUB
  IF clockOpen THEN Say "It is right now. Leave it so.", 7: EXIT SUB
  Say "To which hour, from 1 to 12?", 15
  asked = -1
  answer$ = ReadLine$
  asked = 0
  hour = VAL(answer$)
  IF answer$ = "NINE" THEN hour = 9
  IF hour < 1 OR hour > 12 THEN
    Say "You leave the hands as they are.", 7
  ELSEIF hour = 9 THEN
    clockOpen = -1
    place(7) = here
    PLAY "MB T120 L4 O2 G E F C"
    Say "Nine strokes roll through the house, and upstairs a door closes by itself. A panel in the side of the clock springs open. In it stands a red book.", 11
    Points 10
  ELSE
    SOUND 130, 3
    Say "The clock strikes, and sounds as if it doesn't believe a word of it.", 7
  END IF
END SUB

SUB Walk (d)
  IF d <= 2 THEN                       ' North can also mean up, and south down
    IF exits(here, d) = 0 AND exits(here, d + 4) > 0 AND NOT (here = 10 AND NOT Dark) THEN d = d + 4
  END IF
  target = exits(here, d)
  IF Dark AND d <> 5 THEN
    minutes = minutes + 15
    SOUND 100, 2
    Say "You walk into a barrel, then into another. It takes you a quarter of an hour to find the steps again. You need a light.", 12
    EXIT SUB
  END IF
  IF target = 0 THEN
    IF here = 1 AND d = 1 THEN
      Say "The front door is locked.", 7
    ELSEIF here = 10 AND d = 1 THEN
      Say "The iron door doesn't move. Its hinges have rusted solid.", 7
    ELSEIF here = 1 THEN
      Say "It is five miles to the village, in the rain, and you would have nothing to show for it.", 7
    ELSE
      Say "You can't go that way.", 7
    END IF
    EXIT SUB
  END IF
  IF here = 6 AND d = 3 AND NOT gooseFed THEN
    SOUND 300, 1: SOUND 220, 3
    Say "The goose spreads its wings and hisses like a kettle. You remember that you wanted to stay on this side.", 13
    EXIT SUB
  END IF
  here = target
  SOUND 80, .5
  IF here = 1 AND place(10) = CARRIED THEN over = 1: EXIT SUB
  Describe
END SUB

SUB WindBox
  IF here <> 14 THEN Say "There is nothing here to wind.", 7: EXIT SUB
  IF place(8) <> CARRIED THEN Say "You would need a winder for that.", 7: EXIT SUB
  PLAY "MB T110 L8 O4 E E G4. E E G4. E G > C4 < B4 A A G4"
  IF boxOpen THEN Say "It plays its lullaby again. You let it finish.", 7: EXIT SUB
  boxOpen = -1
  place(9) = here
  look$(22) = "A painted box with magpies on the lid. Its little drawer is open."
  Say "The box shivers and plays a lullaby, a little too slowly. At the last note its drawer slides out. In it lies a signet ring.", 11
  Points 15
END SUB

' The nth word of a text, or nothing.
FUNCTION Word$ (text$, n)
  rest$ = LTRIM$(RTRIM$(text$))
  FOR i = 2 TO n
    gap = INSTR(rest$, " ")
    IF gap = 0 THEN rest$ = "" ELSE rest$ = LTRIM$(MID$(rest$, gap + 1))
  NEXT
  gap = INSTR(rest$, " ")
  IF gap THEN rest$ = LEFT$(rest$, gap - 1)
  Word$ = rest$
END FUNCTION
