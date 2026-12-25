' Title: Typist
' Kind: Tools
' About: Learn to type with ten fingers, with the next key lit up.
' Keys: Up, Down and Enter choose a lesson. Then type what you see. Esc goes back, and ends.
' Touch: Tap a lesson, and type what you see on your phone's keys. Buttons: keyboard
DEFINT A-Z

' Things to try: change GOAL, or put your own words and sentences in the DATA.
CONST LESSONS = 9
CONST LINESEACH = 5                        ' How many lines a lesson has
CONST WIDEST = 46                          ' How long a line may get
CONST GOAL = 92                            ' Per cent right to pass a lesson
CONST KEYTOP = 12, KEYLEFT = 5             ' Where the keyboard is
CONST BAR = 5                              ' The colour of the bars

DIM SHARED title$(LESSONS), keys$(LESSONS), hint$(LESSONS)
DIM SHARED bestSpeed(LESSONS), bestRight(LESSONS), passed(LESSONS)
DIM SHARED keyRow(127), keyCol(127), finger(127)     ' For each character
DIM SHARED fingerName$(9), missed(127)
DIM SHARED rowKeys$(4), rowShift$(4), rowFingers$(4), rowAt(4)
DIM SHARED text$(LINESEACH), speed, right   ' The last exercise
DIM SHARED problem                         ' The number of the last error

FOR i = 1 TO 4: READ rowKeys$(i), rowShift$(i), rowFingers$(i), rowAt(i): NEXT
FOR i = 1 TO 9: READ fingerName$(i): NEXT
FOR i = 1 TO LESSONS: READ title$(i), keys$(i), hint$(i): NEXT
FOR r = 1 TO 4                             ' Which finger types what, and where
  FOR i = 1 TO LEN(rowKeys$(r))
    both$ = MID$(rowKeys$(r), i, 1) + MID$(rowShift$(r), i, 1)
    FOR j = 1 TO LEN(both$)
      c = ASC(MID$(both$, j, 1))
      keyRow(c) = r
      keyCol(c) = i
      finger(c) = VAL(MID$(rowFingers$(r), i, 1))
    NEXT
  NEXT
NEXT
finger(32) = 5

ON ERROR GOTO Trouble
RANDOMIZE TIMER
SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click, as a light pen
LoadBest
lesson = 1
DO
  Choose lesson
  IF lesson = 0 THEN EXIT DO
  DO
    MakeText lesson
    done = Practice(lesson)
    IF NOT done THEN EXIT DO
    again = ShowResult(lesson)
  LOOP WHILE again
LOOP
COLOR 7, 0: CLS
PRINT "Ten minutes every day are worth more than an hour on Sunday."
END

Trouble:
  problem = ERR
  RESUME NEXT

' The keyboard: the keys of a row, the same with Shift, the finger for each
' (1 to 4 on the left hand, 6 to 9 on the right) and where the row begins.
DATA "`1234567890-=", "~!@#$%^&*()_+", 1123446678999, 0
DATA "qwertyuiop[]\", "QWERTYUIOP{}|", 1234466789999, 7
DATA "asdfghjkl;'", "ASDFGHJKL:", 12344667899, 9
DATA "zxcvbnm,./", "ZXCVBNM<>?", 1234466789, 11
DATA left little finger, left ring finger, left middle finger, left index finger
DATA thumb
DATA right index finger, right middle finger, right ring finger, right little finger

' The lessons: a title, the keys to practise or the word WORDS, and some advice.
' A lesson of WORDS takes its words from the DATA behind the label with its number.
DATA The home row, "asdfjkl;gh", "Rest your fingers on A S D F and J K L ;"
DATA Words of the home row, WORDS, "Don't look down. The dots on F and J tell you where you are."
DATA The upper row, "qwertyuiop", "Reach up, and come back to the home row after each key."
DATA The lower row, "zxcvbnm,.", "Only the finger moves. The hand stays."
DATA Figures, "1234567890", "It's a long way up. Go slowly."
DATA Short words, WORDS, "These words are half of all that people write."
DATA Capitals, WORDS, "The other hand's little finger holds Shift."
DATA Long words, WORDS, "An even rhythm is faster than a hurry."
DATA Sentences, WORDS, "Now everything together."

Words2:
DATA a, sad, lad, asks, dad, had, half, a, glass, flask, all, fall, shall, hall
DATA lads, dash, flash, ask, flag, gas, has, salad, hash, gall, glad, alas, slash, END
Words6:
DATA the, of, and, to, in, is, you, that, it, he, was, for, on, are, as, with
DATA his, they, at, be, this, have, from, or, one, had, by, word, but, not
DATA what, all, were, we, when, your, can, said, there, use, an, each, which
DATA she, do, how, their, if, will, up, other, about, out, many, then, them, END
Words7:
DATA Anna, Berlin, Cairo, David, Egypt, France, Greta, Hanoi, India, James
DATA Kenya, London, Maria, Norway, Oscar, Paris, Quebec, Rome, Sofia, Tokyo
DATA Utah, Vienna, Wales, Xavier, York, Zurich, Monday, Friday, April, October, END
Words8:
DATA understand, different, important, question, mountain, together, keyboard
DATA beautiful, adventure, knowledge, yesterday, wonderful, government, dictionary
DATA telephone, chocolate, umbrella, language, remember, breakfast, necessary, END
Words9:
DATA "The quick brown fox jumps over the lazy dog."
DATA "A stitch in time saves nine.", "Every cloud has a silver lining."
DATA "Pack my box with five dozen liquor jugs."
DATA "The early bird catches the worm.", "Look before you leap."
DATA "Actions speak louder than words.", "Rome wasn't built in a day."
DATA "When in Rome, do as the Romans do.", "Too many cooks spoil the broth."
DATA "All that glitters is not gold.", "Where there's a will, there's a way."
DATA "Don't count your chickens before they hatch.", END

SUB Bars (keys$)
  COLOR 7, 0: CLS
  COLOR 15, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "TYPIST";
  LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  FOR i = 1 TO LEN(keys$)                  ' A ~ switches the bright colour
    c$ = MID$(keys$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 14 ELSE COLOR 7
      PRINT c$;
    END IF
  NEXT
  COLOR 7, 0
END SUB

SUB Center (row, t$)
  LOCATE row, 41 - LEN(t$) \ 2: PRINT t$;
END SUB

' The menu. Gives the number of the lesson, or 0 to end.
SUB Choose (lesson)
  Bars "~" + CHR$(24) + " " + CHR$(25) + "~ lesson   ~Enter~ begin   ~Esc~ end"
  COLOR 13: Center 3, "Learn to type with ten fingers"
  COLOR 8: LOCATE 5, 45: PRINT "words a minute   right";
  DO
    FOR i = 1 TO LESSONS
      IF i = lesson THEN COLOR 15, BAR ELSE COLOR 7, 0
      LOCATE 5 + i, 12: PRINT SPACE$(57);
      LOCATE 5 + i, 14: PRINT LTRIM$(STR$(i)); "  "; title$(i);
      IF bestRight(i) > 0 THEN
        LOCATE 5 + i, 52: PRINT USING "###          ###%"; bestSpeed(i); bestRight(i);
        IF passed(i) THEN COLOR 10: LOCATE 5 + i, 42: PRINT CHR$(251);
      END IF
    NEXT
    COLOR 11, 0
    LOCATE 17, 1: PRINT SPACE$(80);
    Center 17, hint$(lesson)
    DO
      k$ = INKEY$
      IF PEN(0) AND PEN(6) > 4 AND PEN(6) < 17 THEN     ' The nearest lesson begins
        lesson = PEN(6) - 5: k$ = CHR$(13)
        IF lesson < 1 THEN lesson = 1
        IF lesson > LESSONS THEN lesson = LESSONS
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
    CASE CHR$(0) + "H": lesson = lesson - 1
    CASE CHR$(0) + "P": lesson = lesson + 1
    CASE "1" TO "9": lesson = VAL(k$)
    CASE CHR$(27): lesson = 0: EXIT SUB
    END SELECT
    IF lesson < 1 THEN lesson = LESSONS
    IF lesson > LESSONS THEN lesson = 1
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
END SUB

SUB DrawKeyboard
  FOR r = 1 TO 4
    FOR i = 1 TO LEN(rowKeys$(r))
      DrawKey ASC(MID$(rowKeys$(r), i, 1)), 0
    NEXT
  NEXT
  DrawKey 32, 0
  Cap KEYTOP, KEYLEFT + 65, 6, 0, 8, CHR$(27)
  Cap KEYTOP + 2, KEYLEFT, 6, 0, 8, "Tab"
  Cap KEYTOP + 4, KEYLEFT, 8, 0, 8, "Caps"
  Cap KEYTOP + 4, KEYLEFT + 64, 7, 0, 8, "Enter"
  DrawShift 0, 0
END SUB

' One key of the keyboard. Its colour says which finger types it.
SUB DrawKey (c, lit)
  f = finger(c)
  SELECT CASE f
  CASE 1, 9: back = 5
  CASE 2, 8: back = 1
  CASE 3, 7: back = 2
  CASE 4: back = 3
  CASE 6: back = 6
  END SELECT
  IF c = 32 THEN
    IF lit THEN Cap KEYTOP + 8, KEYLEFT + 20, 29, 7, 0, "Space" ELSE Cap KEYTOP + 8, KEYLEFT + 20, 29, 0, 8, "Space"
    EXIT SUB
  END IF
  r = keyRow(c)
  t$ = MID$(rowKeys$(r), keyCol(c), 1)
  ' A key shows its letter, and other keys what they give without Shift
  IF lit THEN back = 7: ink = 0 ELSE ink = 15
  Cap KEYTOP + (r - 1) * 2, KEYLEFT + rowAt(r) + (keyCol(c) - 1) * 5, 4, back, ink, UCASE$(t$)
END SUB

' Lights the Shift key of one hand
SUB DrawShift (leftOne, rightOne)
  IF leftOne THEN Cap KEYTOP + 6, KEYLEFT, 10, 7, 0, "Shift" ELSE Cap KEYTOP + 6, KEYLEFT, 10, 0, 8, "Shift"
  IF rightOne THEN Cap KEYTOP + 6, KEYLEFT + 61, 10, 7, 0, "Shift" ELSE Cap KEYTOP + 6, KEYLEFT + 61, 10, 0, 8, "Shift"
END SUB

' A key's cap: a line of text, and half a line under it
SUB Cap (row, col, size, back, ink, t$)
  COLOR ink, back
  LOCATE row, col: PRINT SPACE$(size);
  LOCATE row, col + (size - LEN(t$)) \ 2: PRINT t$;
  IF back = 0 THEN COLOR 8, 0 ELSE COLOR back, 0
  LOCATE row + 1, col: PRINT STRING$(size, 223);
END SUB

' The best results are in a file, for the next time
SUB LoadBest
  problem = 0
  OPEN "TYPIST.DAT" FOR INPUT AS #1
  IF problem > 0 THEN EXIT SUB             ' There is none yet
  FOR i = 1 TO LESSONS
    IF NOT EOF(1) THEN INPUT #1, bestSpeed(i), bestRight(i), passed(i)
  NEXT
  CLOSE #1
END SUB

SUB SaveBest
  OPEN "TYPIST.DAT" FOR OUTPUT AS #1
  FOR i = 1 TO LESSONS
    WRITE #1, bestSpeed(i), bestRight(i), passed(i)
  NEXT
  CLOSE #1
END SUB

' Fills TEXT$() with something to type
SUB MakeText (lesson)
  DIM word$(60)
  IF keys$(lesson) = "WORDS" THEN
    SELECT CASE lesson
    CASE 2: RESTORE Words2
    CASE 6: RESTORE Words6
    CASE 7: RESTORE Words7
    CASE 8: RESTORE Words8
    CASE 9: RESTORE Words9
    END SELECT
    READ t$
    DO UNTIL t$ = "END"
      words = words + 1: word$(words) = t$
      READ t$
    LOOP
    FOR i = 1 TO words                     ' Shuffle them
      SWAP word$(i), word$(INT(RND * words) + 1)
    NEXT
  END IF
  n = 0
  FOR i = 1 TO LINESEACH
    text$(i) = ""
    DO
      IF words > 0 THEN
        n = n MOD words + 1: t$ = word$(n)
      ELSE
        t$ = ""
        FOR j = 1 TO 3 + INT(RND * 3)
          t$ = t$ + MID$(keys$(lesson), INT(RND * LEN(keys$(lesson))) + 1, 1)
        NEXT
        ' An easy start: each key three times
        IF i = 1 THEN t$ = STRING$(3, t$)
      END IF
      IF LEN(text$(i)) + LEN(t$) >= WIDEST THEN EXIT DO
      IF text$(i) <> "" THEN text$(i) = text$(i) + " "
      text$(i) = text$(i) + t$
      IF lesson = 9 THEN EXIT DO           ' A sentence has a line for itself
    LOOP
  NEXT
END SUB

' Lets the user type all lines. False if it was broken off.
FUNCTION Practice (lesson)
  Practice = 0
  Bars "Type the lines above. The lit key comes next.   ~Esc~ back"
  COLOR 15, BAR: Center 1, title$(lesson)
  DrawKeyboard
  FOR i = 0 TO 127: missed(i) = 0: NEXT
  begun = 0: good = 0: wrong = 0
  ShowSpeed 0#, 0, 0
  FOR i = 1 TO LINESEACH
    COLOR 7, 0
    FOR row = 5 TO 7: LOCATE row, 1: PRINT SPACE$(80);: NEXT
    x = 41 - LEN(text$(i)) \ 2
    COLOR 15: LOCATE 5, x: PRINT text$(i);
    IF i < LINESEACH THEN COLOR 8: Center 7, text$(i + 1)
    COLOR 8: LOCATE 3, 63: PRINT USING "line # of #"; i; LINESEACH;
    FOR j = 1 TO LEN(text$(i))
      want = ASC(MID$(text$(i), j, 1))
      COLOR 0, 7: LOCATE 5, x + j - 1: PRINT CHR$(want);
      DrawKey want, -1
      shifted = 0
      IF want <> 32 THEN shifted = (MID$(rowKeys$(keyRow(want)), keyCol(want), 1) <> CHR$(want))
      IF shifted THEN DrawShift finger(want) > 5, finger(want) < 5
      COLOR 11, 0
      LOCATE 9, 1: PRINT SPACE$(80);
      t$ = "Use your " + fingerName$(finger(want))
      IF shifted THEN t$ = t$ + ", and hold Shift with the other hand"
      Center 9, t$
      slip = 0
      DO
        DO
          k$ = INKEY$
          IF begun THEN ShowSpeed began#, good, wrong
        LOOP WHILE k$ = ""
        IF k$ = CHR$(27) THEN EXIT FUNCTION
        IF k$ >= " " AND LEN(k$) = 1 THEN
          IF NOT begun THEN began# = TIMER: begun = -1
          IF k$ = CHR$(want) THEN EXIT DO
          IF NOT slip THEN wrong = wrong + 1: missed(want) = missed(want) + 1
          slip = -1
          SOUND 150, 1
          COLOR 15, 4: LOCATE 5, x + j - 1: PRINT CHR$(want);
        END IF
      LOOP
      good = good + 1
      DrawKey want, 0
      IF shifted THEN DrawShift 0, 0
      IF slip THEN COLOR 12, 0 ELSE COLOR 10, 0
      IF slip AND want = 32 THEN want = 95
      LOCATE 5, x + j - 1: PRINT CHR$(want);
    NEXT
    SOUND 900, .5
  NEXT
  ShowSpeed 0#, good, wrong                ' Works out the last figures
  Practice = -1
END FUNCTION

' The end of an exercise. True if another one shall follow at once.
FUNCTION ShowResult (lesson)
  Bars "~Enter~ go on   ~R~ the same again   ~Esc~ all lessons"
  COLOR 15, BAR: Center 1, title$(lesson)
  won = (right >= GOAL)
  IF won THEN
    COLOR 10, 0: Center 5, "Well done!"
    PLAY "MB T200 O3 L8 C E G > L4 C"
  ELSE
    COLOR 14, 0: Center 5, "Slower is better."
    PLAY "MB T160 O2 L8 G E L4 C"
  END IF
  COLOR 7
  LOCATE 8, 30: PRINT "Speed"; TAB(44); : COLOR 15: PRINT USING "### words a minute"; speed;
  COLOR 7
  LOCATE 9, 30: PRINT "Right"; TAB(44); : COLOR 15: PRINT USING "### %"; right;
  IF NOT won THEN COLOR 7: Center 11, "You need" + STR$(GOAL) + " % to pass. Type at a speed at which nothing goes wrong."

  ' The keys that went wrong most, the worst first
  t$ = ""
  FOR i = 1 TO 5
    worst = 0
    FOR c = 33 TO 126
      IF missed(c) > missed(worst) THEN worst = c
    NEXT
    IF worst > 0 THEN t$ = t$ + "    " + CHR$(worst) + " (" + LTRIM$(STR$(missed(worst))) + ")": missed(worst) = 0
  NEXT
  IF t$ <> "" THEN
    COLOR 7: Center 14, "These keys went wrong, so watch them:"
    COLOR 12: Center 16, LTRIM$(t$)
  END IF
  better = won AND (speed > bestSpeed(lesson) OR NOT passed(lesson))
  IF better OR bestRight(lesson) = 0 THEN
    IF bestRight(lesson) > 0 THEN COLOR 11: Center 19, "That is your best so far."
    bestSpeed(lesson) = speed: bestRight(lesson) = right
  END IF
  IF won THEN passed(lesson) = -1
  SaveBest
  tap = PEN(0)                             ' Those before were for the keyboard
  DO
    k$ = UCASE$(INKEY$)
    IF PEN(0) THEN
      k$ = CHR$(13)
      IF PEN(6) > 22 AND PEN(7) > 13 AND PEN(7) < 34 THEN k$ = "R"
    END IF
  LOOP UNTIL k$ = CHR$(13) OR k$ = "R" OR k$ = CHR$(27)
  ShowResult = (k$ <> CHR$(27))
  IF k$ = CHR$(13) AND won THEN
    IF lesson < LESSONS THEN lesson = lesson + 1 ELSE ShowResult = 0
  END IF
END FUNCTION

' Words a minute (five letters count as a word) and how much was right. With
' BEGAN = 0 it only works out the result, for the time that it saw last.
SUB ShowSpeed (began#, good, wrong) STATIC
  IF good = 0 THEN seconds# = 0
  IF began# > 0 THEN
    seconds# = TIMER - began#
    IF seconds# < 0 THEN seconds# = seconds# + 86400
  END IF
  speed = 0: right = 100
  IF seconds# > 1 THEN speed = good / 5 / (seconds# / 60)
  IF good > 0 THEN right = INT(100& * good / (good + wrong))
  IF INT(seconds# * 2) = lastShown AND began# > 0 THEN EXIT SUB
  lastShown = INT(seconds# * 2)
  COLOR 7, 0: LOCATE 3, 9
  PRINT USING "### words a minute      ###% right"; speed; right;
END SUB
