' Title: Fortune Teller
' Kind: Fun
' About: Ask the crystal ball. It swirls, it glows, and it always knows.
' Keys: Type a question and press Enter. Enter alone tells your fortune. Esc leaves.
' Touch: Tap the ball to type your question, then press Enter. Buttons: keyboard, enter

' TO TRY: add answers of your own to the DATA at the end. The letter in front
' says when an answer fits: Y for yes, N for no, M for maybe, and the others for
' questions that begin with who, when, where, how many, why, or what and how.
DEFINT A-Z
CONST MOST = 120                ' Room for so many answers
CONST BALLX = 160, BALLY = 74, RADIUS = 54
CONST PHASES = 32               ' Colours of the mist, in four brightnesses
CONST WIDEST = 36               ' Letters in a line
CONST ESC = 27

DIM SHARED answer$(MOST), group$(MOST), used(MOST), answers
DIM SHARED asked$(20), told(20), many       ' What was asked before
DIM SHARED leaving

' The mist: its colours go slowly from what they are to what they shall be.
DIM SHARED low!(2), high!(2), newLow(2), newHigh(2)
DIM SHARED turn!, speed!
DIM SHARED behind(1, 17, 12)                ' The curtain behind the two flames

RANDOMIZE TIMER
ReadAnswers
SCREEN 13
PEN ON
MixColours
PaintRoom
PaintBall

DO
  SetMood "calm"
  Say "Ask me anything, and think of it hard:", 145
  question$ = LTRIM$(RTRIM$(AskQuestion$))
  IF leaving THEN EXIT DO

  Say "The mist begins to move...", 146
  SetMood "wild"
  PLAY "MB T100 O2 L16 MS C E- F# A > C E- F# A > C < A F# E- C < A F# E- MN"
  Watch 3
  IF leaving THEN EXIT DO

  n = AnswerTo(question$)
  Reveal n
  IF leaving THEN EXIT DO
  LOCATE 25, 9: COLOR 146: PRINT "Enter ask more   Esc go";
  DO
    k$ = INKEY$
    IF k$ = CHR$(ESC) THEN leaving = 1
    MoveMist
  LOOP UNTIL leaving OR k$ = CHR$(13) OR k$ = " " OR PEN(0)          ' A tap goes on, too
LOOP UNTIL leaving

SCREEN 0: WIDTH 80
PRINT "The ball grows dark. Good luck to you!"
END

DATA Y, "Yes. The ball is sure, and so am I."
DATA Y, "Yes, and sooner than you dare to hope."
DATA Y, "Yes! Buy the hat to go with it."
DATA Y, "The stars nod. Even the grumpy one nods."
DATA Y, "Yes. You knew that before you came here."
DATA Y, "It will be so, on a day that smells of rain."
DATA Y, "Yes, if you stop asking and start doing."
DATA Y, "I see bells, cake and a very loud uncle. Yes!"
DATA Y, "The mist is golden. It has never been so golden. Yes."
DATA Y, "Yes, but it will cost you a button."
DATA Y, "Yes. Write down the date, you'll want to boast."
DATA Y, "Yes. Even my two aunts agree, for the first time."
DATA Y, "Yes. The third try is the charm."
DATA Y, "Certainly. Your left shoe knows it, too."
DATA N, "No. And be glad of it."
DATA N, "No, not even if you ask politely."
DATA N, "The ball laughs. I'm sorry, it means no."
DATA N, "No. But something better hides behind it."
DATA N, "I see a closed door, and it's painted shut."
DATA N, "Not in this life. Ask your cat, it has nine."
DATA N, "No. The spoon told me already this morning."
DATA N, "The mist turns red. That is a no in every language."
DATA N, "No, and please don't try it at home."
DATA N, "When fish learn to whistle. So: no."
DATA N, "No. You'll laugh about it in seven years."
DATA N, "The stars shake their heads. Mind the sparks."
DATA N, "No. Put the money back into the jar."
DATA N, "I looked twice. It's still no."
DATA M, "Perhaps. A small dog will decide it."
DATA M, "I see a door that is half open. Or half closed."
DATA M, "Half of the stars say yes. The others are asleep."
DATA M, "Toss a coin. While it's in the air, you'll know."
DATA M, "It hangs by a thread. Be kind to spiders."
DATA M, "That depends on what you have for breakfast."
DATA M, "Yes and no. Mostly on Thursdays."
DATA M, "The future is still being painted. Don't touch it."
DATA M, "My left eye sees a yes, my right eye sees a no."
DATA M, "It will be decided over a plate of dumplings."
DATA P, "Somebody whose name has an E in it."
DATA P, "A tall stranger. Or a short one on a ladder."
DATA P, "The one who last borrowed your pen."
DATA P, "You. It was always you."
DATA P, "I see a mustache. The rest is in the dark."
DATA P, "Someone you passed on the stairs today."
DATA P, "Your neighbor, and it's meant kindly."
DATA T, "Before the next full moon. Air the rooms."
DATA T, "On a Tuesday. It's always a Tuesday."
DATA T, "In three days, three weeks or three years. I see a three."
DATA T, "When you have stopped waiting for it."
DATA T, "Sooner than your next haircut."
DATA T, "At the very moment when your hands are full."
DATA T, "It has begun already. Look behind you."
DATA L, "Closer than your nose. Under the big pile."
DATA L, "Near water. It may be a puddle."
DATA L, "In the pocket of the coat that you gave away."
DATA L, "Far in the east, behind a bakery."
DATA L, "Where you looked first, only a bit to the left."
DATA L, "In a town with a crooked tower. Ask for Anna."
DATA L, "At home. It has always been at home."
DATA C, "Seven. It's nearly always seven."
DATA C, "More than you can carry, fewer than you fear."
DATA C, "I count twelve, and one that keeps moving."
DATA C, "Exactly enough. Not one crumb more."
DATA C, "Forty-one. Don't ask me why."
DATA C, "Two. Hold on to both of them."
DATA C, "None at all, but it will feel like a hundred."
DATA W, "Because a butterfly sneezed in Peru."
DATA W, "Because you smiled at the wrong moment. Do it again."
DATA W, "The ball knows, but it blushes."
DATA W, "Because somebody has to, and you were standing there."
DATA W, "For the same reason that cats sit on newspapers."
DATA W, "Because it's Monday somewhere."
DATA W, "Ask rather: why not?"
DATA H, "With patience, string, and a second pair of hands."
DATA H, "Something round. No, that's only the ball."
DATA H, "I see a letter, a key and a sandwich. Begin with the sandwich."
DATA H, "The simple way. You've seen it already."
DATA H, "Slowly at first, and then all at once."
DATA H, "Follow the smell of fresh bread."
DATA H, "It's written on the back of an old ticket."
DATA E, "You said nothing, and yet I hear you. The answer is: call her."
DATA E, "A surprise is on its way. It has short legs."
DATA E, "You'll find something that you didn't know you had lost."
DATA E, "Good news comes by a road that you never take. Take it."
DATA E, "A song will follow you for three days. It's worth it."
DATA E, "Your lucky number is 9, your lucky soup is tomato."
DATA E, "An old friend is thinking of you now. Hence the hiccups."
DATA E, "Soon you will be rich in socks."
DATA E, "Beware of a man with two umbrellas."
DATA E, "Someone is proud of you and hasn't said so. Now you know."
DATA E, "Great things begin tonight. Small ones too: water the plant."
DATA E, "You will travel far, to look for your keys."
DATA "", ""

FUNCTION AnswerTo (q$)
  ' Picks an answer that fits the question. Who asks twice hears the same.
  plain$ = LCASE$(q$)
  DO WHILE plain$ <> "" AND INSTR("?!. ", RIGHT$(plain$, 1)) > 0
    plain$ = LEFT$(plain$, LEN(plain$) - 1)
  LOOP
  IF plain$ <> "" THEN
    FOR i = 1 TO many
      IF asked$(i) = plain$ THEN AnswerTo = -told(i): EXIT FUNCTION
    NEXT
  END IF

  p$ = plain$ + " "
  kind$ = MID$("YYYYNNNNMM", INT(RND * 10) + 1, 1)
  IF LEFT$(p$, 3) = "who" THEN kind$ = "P"
  IF LEFT$(p$, 5) = "when " THEN kind$ = "T"
  IF LEFT$(p$, 9) = "what time" THEN kind$ = "T"
  IF LEFT$(p$, 5) = "where" THEN kind$ = "L"
  IF LEFT$(p$, 4) = "why " THEN kind$ = "W"
  IF LEFT$(p$, 5) = "what " OR LEFT$(p$, 6) = "which " OR LEFT$(p$, 4) = "how " THEN kind$ = "H"
  IF LEFT$(p$, 8) = "how many" OR LEFT$(p$, 8) = "how much" THEN kind$ = "C"
  IF LEFT$(p$, 8) = "how long" OR LEFT$(p$, 7) = "how old" THEN kind$ = "C"
  IF plain$ = "" THEN kind$ = "E"

  ' Is there one of this kind that wasn't used yet?
  free = 0
  FOR i = 1 TO answers
    IF group$(i) = kind$ AND used(i) = 0 THEN free = free + 1
  NEXT
  IF free = 0 THEN
    FOR i = 1 TO answers
      IF group$(i) = kind$ THEN used(i) = 0
    NEXT
  END IF
  DO
    n = INT(RND * answers) + 1
  LOOP UNTIL group$(n) = kind$ AND used(n) = 0
  used(n) = 1

  IF plain$ <> "" THEN
    IF many < 20 THEN many = many + 1
    asked$(many) = plain$: told(many) = n
  END IF
  AnswerTo = n
END FUNCTION

FUNCTION AskQuestion$
  ' Reads the question letter by letter, so that the mist can go on moving.
  text$ = ""
  LOCATE 25, 6: COLOR 146: PRINT "Enter ask the ball   Esc leave";
  DO
    LOCATE 22, 3: COLOR 15: PRINT LEFT$(text$, WIDEST);
    IF LEN(text$) < WIDEST THEN PRINT "_"; SPACE$(WIDEST - LEN(text$));
    LOCATE 23, 3: PRINT MID$(text$, WIDEST + 1); " ";
    DO
      k$ = INKEY$
      IF k$ = "" THEN MoveMist
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(ESC): leaving = 1
      CASE CHR$(8): IF LEN(text$) > 0 THEN text$ = LEFT$(text$, LEN(text$) - 1)
      CASE " " TO "~"
        IF LEN(k$) = 1 AND LEN(text$) < WIDEST * 2 - 2 THEN text$ = text$ + k$
    END SELECT
  LOOP UNTIL leaving OR k$ = CHR$(13)
  AskQuestion$ = text$
END FUNCTION

SUB Candle (c)
  ' The flame is drawn anew each time, a little different.
  x = 36 + c * 248
  high = 11 + RND * 5
  lean! = RND * 2 - 1
  FOR i = 0 TO 17
    y = 84 - i
    wide = 0
    IF i < high THEN wide = 3.4 * SIN((i + 1.5) / (high + 1.5) * 3.14) + .6
    middle = x + lean! * i / 9
    FOR j = -6 TO 6
      aside = ABS(x + j - middle)
      shade = behind(c, i, j + 6)
      IF aside <= wide AND i < high THEN shade = 184
      IF aside <= wide - 1 AND i < high * .7 THEN shade = 185
      PSET (x + j, y), shade
    NEXT
  NEXT
END SUB

SUB MixColours
  FOR i = 16 TO 143: Tint i, 0, 0, 0: NEXT            ' The ball is dark at first
  FOR i = 0 TO 31               ' The curtain, from the dark to the candles
    Tint 150 + i, 5 + i * 1.5, 1 + i * .55, 9 + i * .35
  NEXT
  Tint 184, 63, 38, 6: Tint 185, 63, 62, 34           ' Flames
  Tint 186, 58, 54, 44: Tint 187, 40, 36, 30          ' Wax
  Tint 188, 46, 32, 8: Tint 189, 63, 50, 18: Tint 190, 28, 18, 4   ' Gold
  Tint 191, 9, 4, 20: Tint 192, 15, 8, 30             ' The cloth
  Tint 0, 3, 1, 7
  Tint 145, 63, 54, 24: Tint 146, 36, 32, 52          ' Letters
  Tint 147, 63, 63, 63
END SUB

SUB MoveMist
  ' Turns the colours of the ball. Not a single point has to be drawn for that.
  t# = TIMER
  turn! = turn! + speed!
  IF turn! >= PHASES THEN turn! = turn! - PHASES
  FOR i = 0 TO 2
    low!(i) = low!(i) + (newLow(i) - low!(i)) * .06
    high!(i) = high!(i) + (newHigh(i) - high!(i)) * .06
  NEXT
  FOR p = 0 TO PHASES - 1
    v! = .5 + .5 * SIN((p + turn!) * 6.2832 / PHASES)
    v! = v! * v!
    r! = low!(0) + (high!(0) - low!(0)) * v!
    g! = low!(1) + (high!(1) - low!(1)) * v!
    b! = low!(2) + (high!(2) - low!(2)) * v!
    FOR light = 0 TO 3
      bright! = .34 + light * .22
      Tint 16 + light * PHASES + p, r! * bright!, g! * bright!, b! * bright!
    NEXT
  NEXT
  Candle 0
  Candle 1
  DO: LOOP WHILE TIMER < t# + .04 AND TIMER >= t#
END SUB

SUB PaintBall
  FOR dy = -RADIUS TO RADIUS
    FOR dx = -RADIUS TO RADIUS
      ' Points of SCREEN 13 are higher than wide, so a ball needs more across.
      far! = SQR(CLNG(dx) * dx * .7 + CLNG(dy) * dy)
      IF far! < RADIUS * .84 THEN
        a! = 1.5708
        IF dx <> 0 THEN a! = ATN(dy / dx)
        IF dx < 0 THEN a! = a! + 3.1416
        phase! = a! * PHASES * 2 / 6.2832 + far! * .7
        phase! = phase! + 5 * SIN(dx / 9) + 5 * SIN(dy / 7 + dx / 16) + 64
        ' Brighter above on the left, darker at the rim
        light! = 3.4 - far! / 21 - (dx + dy) / 50 + RND * .7
        IF light! > 3 THEN light! = 3
        IF light! < 0 THEN light! = 0
        PSET (BALLX + dx, BALLY + dy), 16 + INT(light!) * PHASES + phase! MOD PHASES
      END IF
    NEXT
  NEXT
  FOR r = 44 TO 47              ' The light that mirrors in the glass
    CIRCLE (BALLX, BALLY), r, 147, 2.35, 2.75
  NEXT
  CIRCLE (BALLX, BALLY), 55, 189
END SUB

SUB PaintRoom
  ' First the name. The curtain is painted around its letters.
  COLOR 145
  LOCATE 2, 15: PRINT "MADAME MIRA"
  FOR y = 0 TO 149
    FOR x = 0 TO 319
      ' The light falls off from the candles, and the curtain has folds.
      near! = ABS(x - 36)
      IF x > 160 THEN near! = ABS(x - 284)
      glow! = 34 - SQR(near! * near! * .7 + (y - 78!) * (y - 78!)) * .36
      IF glow! < 1 THEN glow! = 1
      glow! = glow! * (.8 + .2 * SIN(x / 5 + SIN(y / 40)))
      IF POINT(x, y) <> 145 THEN PSET (x, y), 150 + INT(glow! * .9)
    NEXT
  NEXT
  FOR y = 122 TO 149            ' The table with its cloth
    wide = 118 + SQR((y - 122) * 60)
    IF wide > 159 THEN wide = 159
    LINE (160 - wide, y)-(160 + wide, y), 191 + (y < 126) * -1
  NEXT
  FOR x = 6 TO 314 STEP 6
    LINE (x, 143)-(x + 3, 147), 188
    LINE (x + 3, 147)-(x + 6, 143), 188
  NEXT
  FOR i = 0 TO 11               ' The stand of the ball
    wide = 20 + i * i \ 5
    LINE (160 - wide, 121 + i)-(160 + wide, 121 + i), 188
    LINE (160 - wide, 121 + i)-(160 - wide \ 3, 121 + i), 189
    LINE (160 + wide - 6, 121 + i)-(160 + wide, 121 + i), 190
  NEXT
  FOR c = 0 TO 1                ' Remember what is behind the flames
    FOR i = 0 TO 17
      FOR j = 0 TO 12
        behind(c, i, j) = POINT(30 + c * 248 + j, 84 - i)
      NEXT
    NEXT
  NEXT
  FOR i = 0 TO 1                ' The candles
    x = 36 + i * 248
    LINE (x - 5, 88)-(x + 5, 124), 186, BF
    LINE (x + 2, 88)-(x + 5, 124), 187, BF
    LINE (x - 10, 124)-(x + 10, 127), 188, BF
    LINE (x, 85)-(x, 88), 190
  NEXT
END SUB

SUB ReadAnswers
  DO
    READ a$, b$
    IF b$ = "" THEN EXIT DO
    answers = answers + 1
    group$(answers) = a$: answer$(answers) = b$
  LOOP
END SUB

SUB Reveal (n)
  ' The mist takes the colour of the answer, then the letters appear.
  again = 0
  IF n < 0 THEN again = 1
  a = ABS(n)
  SELECT CASE group$(a)
    CASE "Y": SetMood "yes"
    CASE "N": SetMood "no"
    CASE ELSE: SetMood "wise"
  END SELECT
  Watch .8
  IF again THEN
    Say "You asked me that before. I told you:", 146
  ELSE
    Say "I see it now:", 146
  END IF
  Watch .6

  ' Break the answer into lines, at a space.
  rest$ = answer$(a)
  row = 21
  DO WHILE rest$ <> "" AND leaving = 0
    row = row + 1
    cut = LEN(rest$)
    IF cut > WIDEST THEN
      cut = WIDEST + 1
      DO WHILE MID$(rest$, cut, 1) <> " ": cut = cut - 1: LOOP
    END IF
    part$ = RTRIM$(LEFT$(rest$, cut))
    rest$ = MID$(rest$, cut + 1)
    FOR i = 1 TO LEN(part$)
      LOCATE row, (40 - LEN(part$)) \ 2 + i: COLOR 147
      PRINT MID$(part$, i, 1);
      IF MID$(part$, i, 1) <> " " AND i MOD 2 = 0 THEN SOUND 900 + RND * 500, .3
      MoveMist
      IF INKEY$ = CHR$(ESC) THEN leaving = 1: EXIT FOR
    NEXT
  LOOP
END SUB

SUB Say (t$, shade)
  FOR row = 20 TO 25
    LOCATE row, 1: PRINT SPACE$(40);
  NEXT
  LOCATE 20, (40 - LEN(t$)) \ 2 + 1: COLOR shade: PRINT t$;
END SUB

SUB SetMood (mood$)
  ' The darkest and the brightest colour of the mist, and how fast it turns
  SELECT CASE mood$
    CASE "calm": Blend 12, 6, 34, 44, 40, 63: speed! = .35
    CASE "wild": Blend 20, 0, 30, 63, 60, 63: speed! = 2.2
    CASE "yes": Blend 4, 26, 6, 63, 60, 20: speed! = .8
    CASE "no": Blend 26, 0, 6, 63, 30, 10: speed! = .8
    CASE "wise": Blend 0, 14, 34, 30, 63, 60: speed! = .6
  END SELECT
END SUB

SUB Blend (r1, g1, b1, r2, g2, b2)
  newLow(0) = r1: newLow(1) = g1: newLow(2) = b1
  newHigh(0) = r2: newHigh(1) = g2: newHigh(2) = b2
END SUB

SUB Tint (shade, r!, g!, b!)
  PALETTE shade, INT(r!) + 256 * INT(g!) + 65536 * INT(b!)
END SUB

SUB Watch (seconds!)
  t# = TIMER
  DO
    MoveMist
    IF INKEY$ = CHR$(ESC) THEN leaving = 1
  LOOP WHILE TIMER < t# + seconds! AND TIMER >= t# AND leaving = 0
END SUB
