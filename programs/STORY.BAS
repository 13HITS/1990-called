' Title: Story Mill
' Kind: Fun
' About: You put in some words, and a silly story comes out.
' Keys: Up, Down and Enter choose a story, type words. Space grinds them once more. Esc leaves.
' Touch: Tap a story, type your words, and press Enter after each. Buttons: keyboard, enter, space

' TO TRY: write a story of your own. In the DATA below, #3 stands for the third
' word, and @3 for the same word with "a" or "an" before it.
DEFINT A-Z
CONST STORIES = 10
CONST KINDS = 15
CONST WORDCOUNT = 8             ' Every story needs so many words
CONST SAMPLES = 6
CONST ESC = 27
CONST PAPER = 7, INK = 0, RED = 4, BLUE = 1

DIM SHARED title$(STORIES), needs$(STORIES), text$(STORIES)
DIM SHARED code$(KINDS), ask$(KINDS), sample$(KINDS, SAMPLES)
DIM SHARED word$(WORDCOUNT)

RANDOMIZE TIMER
ReadData
SCREEN 0: WIDTH 80, 25
PEN ON                          ' A tap or a click arrives as the touch of a light pen
chosen = 1
DO
  story = Menu(chosen)
  IF story = 0 THEN EXIT DO
  IF WordsAsked(story) THEN
    times = 1
    DO
      TellStory story, times
      t# = TIMER
      DO
        k$ = INKEY$             ' A tap goes on, too, but not one right after the last word
        IF PEN(0) AND ABS(TIMER - t#) > .7 THEN k$ = CHR$(13)
      LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(ESC) OR k$ = " "
      IF k$ <> " " THEN EXIT DO
      GrindAgain
      times = times + 1
    LOOP
    chosen = story MOD STORIES + 1
  END IF
LOOP
COLOR 7, 0: CLS
PRINT "The mill stands still. Come back when you have new words!"
END

' ---- The kinds of words: the code, the question, and what the mill takes
' itself when nothing is typed.
DATA NAME, "The name of someone you know"
DATA "Otto", "Matilda", "Uncle Bert", "Priscilla", "Gustav", "Aunt Rose"
DATA ANIMAL, "An animal"
DATA "hamster", "ostrich", "goat", "walrus", "hedgehog", "elephant"
DATA ANIMALS, "Animals, more than one"
DATA "penguins", "llamas", "snails", "otters", "bees", "camels"
DATA THING, "A thing you can carry"
DATA "umbrella", "teapot", "trombone", "garden gnome", "accordion", "bucket"
DATA THINGS, "Things, more than one"
DATA "spoons", "slippers", "doorknobs", "balloons", "buttons", "false teeth"
DATA FOOD, "Something to eat"
DATA "porridge", "onion soup", "spaghetti", "cheese", "cold cabbage", "marmalade"
DATA PLACE, "A town or a country"
DATA "Lapland", "Peru", "Venice", "Timbuktu", "Liverpool", "Transylvania"
DATA LIKE, "What something can be, like 'wobbly'"
DATA "sticky", "enormous", "elegant", "sleepy", "invisible", "hairy"
DATA DO, "What you can do, like 'dance'"
DATA "sneeze", "yodel", "juggle", "hop", "snore", "whistle"
DATA DOING, "What you can do, with -ing, like 'dancing'"
DATA "yodeling", "knitting", "juggling", "sleepwalking", "gardening", "sneezing"
DATA BODY, "A part of the body"
DATA "elbow", "nose", "left knee", "chin", "big toe", "earlobe"
DATA COLOR, "A color"
DATA "purple", "pink", "pale green", "orange", "silver", "striped"
DATA NUMBER, "A number"
DATA "7", "42", "99", "1000", "13", "312"
DATA JOB, "A job"
DATA "plumber", "opera singer", "astronaut", "beekeeper", "dentist", "pirate"
DATA SHOUT, "What you shout when you hit your thumb"
DATA "Fiddlesticks", "Yikes", "Holy macaroni", "Ouch", "Good grief", "Hooray"

' ---- The stories: the title, the kinds of the eight words, and the text up
' to an empty line.
Tales:
DATA "The Royal Breakfast", "NAME LIKE FOOD ANIMAL BODY NUMBER THING SHOUT"
DATA "King #1 the #2 woke up one morning and wanted just one thing: a big"
DATA "bowl of #3. But the royal cook had given the last of the #3 to @4, and"
DATA "now the #4 was asleep on the throne. The king scratched his #5 and"
DATA "thought about it for #6 minutes. Then he put his crown on the #4, lay"
DATA "down in the kitchen and hugged @7. Since that day the #4 has ruled the"
DATA "country, and nobody has noticed. When there is trouble, it only says"
DATA "'#8!', and that has always been enough.", ""

DATA "Greetings from the Beach", "PLACE LIKE NUMBER ANIMALS FOOD DOING BODY NAME"
DATA "Dear all, greetings from #1! The weather is #2, and so is the bed. I"
DATA "share my room with #3 #4, who snore. For breakfast there is #5, for"
DATA "lunch there is #5, and in the evening we get a surprise, which is #5."
DATA "Yesterday I went #6 and hurt my #7. The doctor said it was a very #2"
DATA "#7 and took a picture of it for the wall. Tomorrow we are all going #6"
DATA "again. Please water the plants, and don't open the door to #8. I wish"
DATA "you were here, instead of me!", ""

DATA "The Haunted House", "LIKE THING NAME DOING ANIMAL SHOUT FOOD NUMBER"
DATA "At midnight something knocked at the #1 old house on the hill. #3 took"
DATA "a candle and @2 and went to look. The stairs creaked. The wind howled."
DATA "From the cellar came the sound of somebody #4. 'Who is there?'"
DATA "whispered #3. The door flew open, and there stood the ghost of @5, #8"
DATA "feet tall. '#6!' it wailed. 'A hundred years I have been waiting here,"
DATA "and nobody ever brought me any #7!' So they sat down in the kitchen and"
DATA "ate until sunrise. Now the ghost comes every Friday, and it has learned"
DATA "to do the dishes.", ""

DATA "The Great Invention", "NAME JOB THING THINGS COLOR DO NUMBER ANIMAL"
DATA "Professor #1, who is really @2, has done it at last. The machine in the"
DATA "garage is as big as a bus and painted #5. You put @3 in at the top,"
DATA "pull the lever, and #7 #4 come out at the bottom. Nobody knows what"
DATA "they are for. On Monday the machine began to #6 all by itself. On"
DATA "Tuesday it sent a bill to the neighbors. On Wednesday it married @8 in"
DATA "a quiet ceremony. 'It only needs a little more oil,' says the"
DATA "Professor, who is already working on a bigger one.", ""

DATA "Breaking News", "PLACE ANIMALS NUMBER THINGS JOB NAME LIKE SHOUT"
DATA "Good evening, here is the news. Today #3 #2 escaped from the zoo of #1."
DATA "They took the bus and paid with #4. 'They were very #7,' said the"
DATA "driver, who used to be @5. The mayor, #6, asked everybody to stay calm"
DATA "and then hid in a cupboard, from where '#8!' could be heard until"
DATA "dinner. The #2 were last seen in the library, reading. The police ask"
DATA "you not to disturb them before the last chapter. And now the weather:"
DATA "it will rain #4.", ""

DATA "How to Bake a Cake", "FOOD NUMBER THINGS BODY LIKE DO ANIMAL COLOR"
DATA "Take #2 eggs, a pound of #1 and a handful of #3. Stir everything with"
DATA "your #4 until it is #5. If the dough begins to #6, tap it with a spoon"
DATA "and be firm. Bake it until the smoke is #8. Let it cool down, or run."
DATA "Decorate the cake with more #3 and a small #7 made of sugar. A real #7"
DATA "will do, if you ask it nicely. This serves four people, or one person"
DATA "with @5 stomach. A tip: it keeps for years, and you can also use it to"
DATA "repair the roof.", ""

DATA "A Love Letter", "NAME BODY FOOD LIKE ANIMAL DO NUMBER THING"
DATA "My dearest #1, since I saw your #2 at the bus stop, I can't eat, I"
DATA "can't sleep, and I can't #6. Your eyes are like two plates of #3. Your"
DATA "voice is as sweet as @5 in the rain. I have written you #7 letters and"
DATA "sent them all to the wrong address, which is why the dentist wants to"
DATA "marry me now. Meet me tonight under the #4 old tree. You will know me"
DATA "by the #8 behind my left ear. Yours forever, or at least until"
DATA "Thursday. P.S. Please bring back my ladder.", ""

DATA "The Inspector's Last Case", "NAME LIKE THING FOOD ANIMAL BODY PLACE SHOUT"
DATA "It was @2 night when @3 disappeared from the museum of #7. Inspector #1"
DATA "looked at the floor and found a crumb of #4. 'Aha!' said the Inspector,"
DATA "and ate it. There were three suspects: the gardener, the countess, and"
DATA "@5 with a false beard. 'One of you has @2 #6,' said the Inspector, 'and"
DATA "that gives you away!' '#8!' cried the #5 and jumped out of the window."
DATA "The #3 was found in the beard. Only the countess was disappointed,"
DATA "because she had such a good alibi.", ""

DATA "Our School Trip", "PLACE NAME ANIMAL THINGS LIKE NUMBER FOOD DOING"
DATA "Last week our class went to #1. The bus was #5, and #2 sang all the way."
DATA "First we saw a museum with #6 #4, and our teacher told us something"
DATA "about each of them. Then we were allowed to feed the #3. It didn't want"
DATA "any #7, so it ate the teacher's notes and, a little later, the map. We"
DATA "came home two days late. When people ask me what I have learned, I say:"
DATA "never go #8 with @3. I give the trip nine points out of ten. The bus"
DATA "driver gives it none.", ""

DATA "The Final", "NAME DOING NUMBER ANIMAL THING LIKE SHOUT COLOR"
DATA "Welcome to the world championship in #2! In the #8 shorts you see #1,"
DATA "who has trained for this moment for #3 years, mostly at night. And here"
DATA "is the favorite: @4 from Finland! What a start! #1 takes the lead,"
DATA "stumbles over @5 and gets up again. The crowd goes mad. '#7!' they"
DATA "roar. The #4 looks tired now. They are neck and neck... and it's over!"
DATA "#1 wins by a nose, and a very #6 nose it is. The medal is made of"
DATA "chocolate, so please hurry with the photographs.", ""

SUB Centre (row, from, wide, t$)
  ' Prints in the middle of so many columns.
  LOCATE row, from + (wide - LEN(t$)) \ 2: PRINT t$;
END SUB

SUB DrawBook (pages)
  ' An open book of two pages, or one large page, on a blue table.
  COLOR 9, BLUE: CLS
  FOR row = 3 TO 22
    LOCATE row, 6
    COLOR INK, RED: PRINT " ";              ' The cover
    COLOR INK, PAPER: PRINT SPACE$(66);
    COLOR INK, RED: PRINT " ";
    COLOR 8, INK: IF row > 3 THEN PRINT "  ";
    IF pages = 2 THEN
      COLOR 8, PAPER
      LOCATE row, 38: PRINT CHR$(176); CHR$(177); CHR$(178); CHR$(177); CHR$(176);
    END IF
  NEXT
  LOCATE 23, 8: COLOR 8, INK: PRINT SPACE$(68);
  LOCATE 2, 6: COLOR RED, BLUE: PRINT STRING$(68, 220);
END SUB

SUB Keys (t$)
  COLOR 15, BLUE
  LOCATE 25, 1: PRINT SPACE$(79);
  Centre 25, 1, 80, t$
END SUB

FUNCTION Menu (first)
  ' Gives the number of the story, or 0 to leave.
  DrawBook 2
  COLOR RED, PAPER
  Centre 6, 7, 31, "T H E"
  Centre 8, 7, 31, "S T O R Y   M I L L"
  COLOR INK, PAPER
  Centre 10, 7, 31, "You put in some words,"
  Centre 11, 7, 31, "and a silly story comes out."
  Keys CHR$(24) + CHR$(25) + " choose     Enter begin     Esc leave"
  choice = first
  early = PEN(0)                ' Forget the taps that came too early
  touching = 0
  DO
    FOR i = 1 TO STORIES + 1
      LOCATE 5 + i + (i > STORIES) * -1, 44
      IF i = choice THEN COLOR 15, RED ELSE COLOR INK, PAPER
      t$ = "Surprise me!"
      IF i <= STORIES THEN t$ = title$(i)
      PRINT " "; t$; SPACE$(27 - LEN(t$));
    NEXT
    DO
      TurnMill 16, 22, .3
      k$ = INKEY$
      IF PEN(0) THEN touching = (PEN(7) > 40)
      IF touching THEN          ' The line under the finger is chosen, and begins when the finger goes up
        i = PEN(8) - 5
        IF i > STORIES THEN i = STORIES + 1
        IF i < 1 THEN i = 1
        IF i <> choice THEN
          choice = i: k$ = "moved"
        ELSEIF PEN(3) = 0 THEN
          k$ = CHR$(13)
        END IF
      END IF
    LOOP WHILE k$ = ""
    IF k$ = CHR$(0) + "H" THEN choice = choice - 1
    IF k$ = CHR$(0) + "P" THEN choice = choice + 1
    IF choice < 1 THEN choice = STORIES + 1
    IF choice > STORIES + 1 THEN choice = 1
  LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(ESC)
  IF choice > STORIES THEN choice = INT(RND * STORIES) + 1
  IF k$ = CHR$(ESC) THEN choice = 0
  Menu = choice
END FUNCTION

SUB ReadData
  FOR i = 1 TO KINDS
    READ code$(i), ask$(i)
    FOR j = 1 TO SAMPLES
      READ sample$(i, j)
    NEXT
  NEXT
  FOR i = 1 TO STORIES
    READ title$(i), needs$(i)
    DO
      READ part$
      IF part$ <> "" THEN text$(i) = text$(i) + part$ + " "
    LOOP UNTIL part$ = ""
  NEXT
END SUB

FUNCTION ReadWord$ (row, col, wide)
  ' Reads a word letter by letter. Esc gives CHR$(27).
  t$ = ""
  DO
    LOCATE row, col: COLOR 15, BLUE
    PRINT " "; t$;
    COLOR 14: PRINT "_";
    PRINT SPACE$(wide - LEN(t$));
    DO
      TurnMill 17, 58, .5
      k$ = INKEY$
    LOOP WHILE k$ = ""
    IF k$ = CHR$(8) AND LEN(t$) > 0 THEN t$ = LEFT$(t$, LEN(t$) - 1)
    IF LEN(k$) = 1 AND k$ >= " " AND k$ <= "~" AND LEN(t$) < wide THEN t$ = t$ + k$
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(ESC)
  ReadWord$ = LTRIM$(RTRIM$(t$))
  IF k$ = CHR$(ESC) THEN ReadWord$ = k$
END FUNCTION

SUB GrindAgain
  ' Every word moves on by a few places, so none stays where it was.
  DIM old$(WORDCOUNT)
  FOR i = 1 TO WORDCOUNT: old$(i) = word$(i): NEXT
  move = INT(RND * (WORDCOUNT - 1)) + 1
  FOR i = 1 TO WORDCOUNT
    word$(i) = old$((i + move - 1) MOD WORDCOUNT + 1)
  NEXT
  FOR i = 1 TO 6: SOUND 80 + (i MOD 3) * 25, 1.5: NEXT
END SUB

SUB TellStory (story, times)
  ' First put the words in. CHR$(1) and CHR$(2) tell where they begin and end.
  t$ = text$(story)
  full$ = ""
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "#" OR c$ = "@" THEN
      i = i + 1
      w$ = word$(VAL(MID$(t$, i, 1)))
      IF c$ = "@" THEN
        IF INSTR("aeiouAEIOU", LEFT$(w$, 1)) > 0 THEN full$ = full$ + "an " ELSE full$ = full$ + "a "
      END IF
      full$ = full$ + CHR$(1) + w$ + CHR$(2)
    ELSE
      full$ = full$ + c$
    END IF
  NEXT

  DrawBook 1
  COLOR RED, PAPER
  h$ = title$(story)
  IF times > 1 THEN h$ = h$ + ", ground" + STR$(times) + " times"
  Centre 5, 7, 66, h$
  Centre 6, 7, 66, STRING$(LEN(h$), 196)
  Keys "Any key: faster"

  ' Then print it word by word, and begin a new line when a word doesn't fit.
  row = 8: col = 12
  shade = INK
  hurry = 0
  i = 1
  DO WHILE i <= LEN(full$)
    blank = INSTR(i, full$, " ")
    size = 0
    FOR j = i TO blank - 1
      IF MID$(full$, j, 1) > CHR$(2) THEN size = size + 1
    NEXT
    IF col + size > 70 THEN row = row + 1: col = 12
    FOR j = i TO blank
      c$ = MID$(full$, j, 1)
      SELECT CASE c$
        CASE CHR$(1): shade = RED: SOUND 700 + RND * 600, .6
        CASE CHR$(2): shade = INK
        CASE ELSE
          IF col < 72 THEN LOCATE row, col: COLOR shade, PAPER: PRINT c$;
          col = col + 1
          IF hurry = 0 THEN
            t# = TIMER
            DO: LOOP WHILE TIMER < t# + .022 AND TIMER >= t#
            IF INKEY$ <> "" OR PEN(0) THEN hurry = 1
          END IF
      END SELECT
    NEXT
    i = blank + 1
  LOOP

  PLAY "MB T180 O3 L16 G > C E L8 G"
  Keys "Space: grind the words once more     Enter: another story"
END SUB

SUB TurnMill (row, col, seconds!) STATIC
  ' Draws the mill with its sails upright or slanted, in turns.
  IF TIMER < last# + seconds! AND TIMER >= last# THEN EXIT SUB
  last# = TIMER
  slanted = 1 - slanted
  COLOR INK, PAPER
  FOR i = -3 TO 4
    LOCATE row + i, col - 8: PRINT SPACE$(18);
  NEXT
  COLOR RED, PAPER
  FOR i = 0 TO 4
    LOCATE row + i, col - 1 - i \ 2: PRINT STRING$(4 + (i \ 2) * 2, 219);
  NEXT
  LOCATE row - 1, col - 1: PRINT STRING$(4, 220);
  LOCATE row + 4, col: COLOR INK, RED: PRINT CHR$(219); CHR$(219);
  COLOR 8, PAPER
  FOR i = 1 TO 3
    IF slanted THEN
      Sail row - i, col - 2 * i: Sail row - i, col + 2 * i
      Sail row + i, col - 2 * i: Sail row + i, col + 2 * i
    ELSE
      Sail row - i, col: Sail row + i, col
      Sail row, col - 2 * i: Sail row, col + 2 * i
    END IF
  NEXT
  LOCATE row, col: COLOR INK, PAPER: PRINT CHR$(219); CHR$(219);
END SUB

SUB Sail (row, col)
  LOCATE row, col: PRINT CHR$(178); CHR$(178);
END SUB

FUNCTION WordsAsked (story)
  ' Asks for the eight words. Gives 0 if Esc was pressed.
  WordsAsked = 0
  DrawBook 2
  COLOR RED, PAPER
  Centre 5, 7, 31, "Your words"
  Keys "Enter alone: the mill takes a word of its own     Esc back"
  codes$ = needs$(story) + " "
  FOR i = 1 TO WORDCOUNT
    blank = INSTR(codes$, " ")
    c$ = LEFT$(codes$, blank - 1)
    codes$ = MID$(codes$, blank + 1)
    FOR kind = 1 TO KINDS
      IF code$(kind) = c$ THEN EXIT FOR
    NEXT

    COLOR 8, PAPER
    Centre 5, 43, 30, "Word" + STR$(i) + " of" + STR$(WORDCOUNT)
    ' The question may need two lines.
    FOR row = 8 TO 10: LOCATE row, 43: PRINT SPACE$(29); : NEXT
    COLOR INK, PAPER
    q$ = ask$(kind)
    IF LEN(q$) > 28 THEN
      cut = 29
      DO WHILE MID$(q$, cut, 1) <> " ": cut = cut - 1: LOOP
      LOCATE 8, 44: PRINT LEFT$(q$, cut);
      LOCATE 9, 44: PRINT MID$(q$, cut + 1);
    ELSE
      LOCATE 8, 44: PRINT q$;
    END IF

    w$ = ReadWord$(12, 44, 22)
    IF w$ = CHR$(ESC) THEN EXIT FUNCTION
    IF w$ = "" THEN w$ = sample$(kind, INT(RND * SAMPLES) + 1)
    word$(i) = w$
    SOUND 400 + i * 60, 1
    LOCATE 6 + i, 11: COLOR 8, PAPER: PRINT LTRIM$(STR$(i)); ". ";
    COLOR BLUE, PAPER: PRINT w$;
  NEXT
  WordsAsked = 1

  ' The mill turns fast and grinds the words.
  COLOR 8, PAPER
  Centre 5, 43, 30, "The mill is grinding..."
  FOR i = 1 TO 16
    SOUND 80 + (i MOD 4) * 25, 1
    t# = TIMER
    DO: TurnMill 17, 58, .1: LOOP WHILE TIMER < t# + .1 AND TIMER >= t#
  NEXT
  DO: LOOP UNTIL INKEY$ = "" AND PEN(0) = 0
END FUNCTION
