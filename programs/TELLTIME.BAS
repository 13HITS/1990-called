' Title: Tell the Time
' Kind: Learning
' About: Read the clock, or set its hands: hours, quarters, then minutes.
' Keys: Arrows and Enter. Space moves the long hand ten minutes when you set the clock. Esc goes back.
' Touch: Tap an answer. To set the clock, turn its two hands with a finger, and tap "Enter when it's right".
DEFINT A-Z
CONST QUESTIONS = 10          ' How many in one round
CONST PASS = 7                ' So many right ones win
CONST LEVELS = 5
CONST MX = 206, MY = 236      ' The middle of the clock
CONST HIDDEN = 1              ' A colour that looks like the background
CONST FACE = 15, SHORT = 4, LONGH = 9         ' Colours of the clock's face and hands

DIM SHARED stepOf(LEVELS), levelName$(LEVELS), hour$(12)
DIM SHARED was(QUESTIONS), gave(QUESTIONS)    ' Times are counted in minutes after 12, from 0 to 719
DIM SHARED shown              ' The time that the hands show, or -1

FOR i = 1 TO LEVELS: READ levelName$(i), stepOf(i): NEXT
DATA Full hours, 60, Half hours, 30, Quarters, 15, Five minutes, 5, Every minute, 1
FOR i = 1 TO 12: READ hour$(i): NEXT
DATA one, two, three, four, five, six, seven, eight, nine, ten, eleven, twelve

RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
level = 1: kind = 1
DO
  Choose kind, level
  IF kind = 0 THEN EXIT DO
  done = PlayRound(kind, level, good)
  IF done > 0 THEN Result done, good, level
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 30: PRINT "Goodbye, see you in time!"
END

SUB Box (y, t$, c)
  ' One of the four answers.
  LINE (420, y)-(619, y + 50), 7, BF
  LINE (420, y)-(619, y + 50), c, B: LINE (421, y + 1)-(618, y + 49), c, B
  Panel y + 2, t$, 3, c
END SUB

SUB Choose (kind, level)
  ' The first page: what to do, and how hard. The clock shows what time it really is.
  CLS
  DrawClock -1
  Panel 24, "TELL THE", 3, 8
  Panel 70, "TIME", 5, 4
  Panel 372, "Up, Down choose what", 1, 8
  Panel 390, "Left, Right how hard", 1, 8
  Panel 416, "Enter starts", 1, 8
  Panel 434, "Esc ends", 1, 8
  IF kind = 0 THEN kind = 1
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    FOR i = 1 TO 3
      y = 126 + i * 40
      LINE (406, y - 3)-(634, y + 33), 0, BF
      IF i = kind THEN LINE (406, y - 3)-(634, y + 33), 7, BF
      Panel y, RTRIM$(MID$("Read the clockSet the hands Some of both  ", i * 14 - 13, 14)), 2, 8 + 4 * (i = kind)
    NEXT
    LINE (400, 300)-(639, 350), 0, BF
    Panel 300, "< Level" + STR$(level) + " >", 1, 8
    Panel 320, levelName$(level), 2, 9
    DO
      Hands INT(TIMER / 60) MOD 720
      k$ = INKEY$
      IF PEN(0) AND PEN(1) > 390 THEN        ' A tap on a line chooses it, and one on the level changes it
        IF PEN(2) > 292 AND PEN(2) < 360 THEN k$ = CHR$(0) + MID$("KM", 1 - (PEN(1) > 519), 1)
        IF PEN(2) > 162 AND PEN(2) < 283 THEN kind = (PEN(2) - 123) \ 40: k$ = CHR$(13)
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": kind = (kind + 1) MOD 3 + 1
      CASE CHR$(0) + "P": kind = kind MOD 3 + 1
      CASE CHR$(0) + "K": IF level > 1 THEN level = level - 1
      CASE CHR$(0) + "M": IF level < LEVELS THEN level = level + 1
      CASE CHR$(27): kind = 0
    END SELECT
  LOOP UNTIL kind = 0 OR k$ = CHR$(13) OR k$ = " "
END SUB

FUNCTION Clock$ (t)
  ' A time in figures, such as 7:05.
  h = t \ 60: IF h = 0 THEN h = 12
  Clock$ = LTRIM$(STR$(h)) + ":" + RIGHT$("0" + LTRIM$(STR$(t MOD 60)), 2)
END FUNCTION

SUB Colours
  Ink 0, 42, 53, 60: Ink HIDDEN, 42, 53, 60  ' A light blue wall
  Ink 7, 55, 60, 63: Ink 8, 8, 12, 26        ' Boxes, and dark letters
  Ink SHORT, 55, 8, 12: Ink LONGH, 6, 20, 52 ' The hands
  Ink FACE, 63, 63, 60: Ink 6, 46, 30, 12    ' The face and its frame
  Ink 2, 2, 36, 10: Ink 14, 63, 50, 10
  Ink 3, 26, 38, 48                          ' Frames that aren't chosen
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(CLNG(r) * r - CLNG(i) * i)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB DrawClock (level)
  ' The clock without its hands. The minutes stand around it until the last level.
  Disc MX, MY, 170, 6: Disc MX, MY, 160, FACE
  FOR i = 0 TO 59
    a! = i * .104720
    IF i MOD 5 = 0 THEN
      FOR j = -1 TO 1
        b! = a! + j * .008
        LINE (MX + 146 * SIN(b!), MY - 146 * COS(b!))-(MX + 157 * SIN(b!), MY - 157 * COS(b!)), 8
      NEXT
      h = i \ 5: IF h = 0 THEN h = 12
      t$ = LTRIM$(STR$(h))
      TextAt MX + 126 * SIN(a!) - LEN(t$) * 8, MY - 126 * COS(a!) - 16, t$, 2, 8
      IF level > 0 AND level < LEVELS THEN
        t$ = LTRIM$(STR$(i))
        TextAt MX + 186 * SIN(a!) - LEN(t$) * 4 + 1, MY - 182 * COS(a!) - 8, t$, 1, LONGH
      END IF
    ELSE
      LINE (MX + 151 * SIN(a!), MY - 151 * COS(a!))-(MX + 157 * SIN(a!), MY - 157 * COS(a!)), 8
    END IF
  NEXT
  shown = -1
END SUB

FUNCTION EscPressed
  ' Waits for Enter, Space or Esc.
  Panel 440, "Press Enter", 1, 8
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  EscPressed = (k$ = CHR$(27))
END FUNCTION

SUB Explain (t)
  ' How to see the time t on the clock.
  h = t \ 60: m = t MOD 60
  IF h = 0 THEN h = 12
  IF m = 0 THEN
    t$ = "exactly on" + STR$(h)
  ELSEIF m < 40 THEN
    t$ = "past" + STR$(h)
  ELSE
    t$ = "almost on" + STR$(h MOD 12 + 1)
  END IF
  Panel 340, "Short hand: " + t$, 1, SHORT
  IF m = 0 THEN
    Panel 360, "Long hand: on 12", 1, LONGH
  ELSEIF m MOD 5 = 0 THEN
    Panel 360, "Long hand: on" + STR$(m \ 5), 1, LONGH
    Panel 378, "5 x" + STR$(m \ 5) + " =" + STR$(m) + " minutes.", 1, LONGH
  ELSE
    Panel 360, "Long hand:" + STR$(m) + " minutes", 1, LONGH
  END IF
END SUB

SUB Hand (a!, size, w, c)
  ' A hand that points to angle a!, w dots to each side.
  sx! = SIN(a!): sy! = -COS(a!)
  x1! = MX - 18 * sx! - w * sy!: y1! = MY - 18 * sy! + w * sx!
  x2! = MX - 18 * sx! + w * sy!: y2! = MY - 18 * sy! - w * sx!
  x3! = MX + (size - 14) * sx! + w * sy!: y3! = MY + (size - 14) * sy! - w * sx!
  x4! = MX + (size - 14) * sx! - w * sy!: y4! = MY + (size - 14) * sy! + w * sx!
  Tri x1!, y1!, x2!, y2!, x3!, y3!, c
  Tri x1!, y1!, x3!, y3!, x4!, y4!, c
  Tri x3!, y3!, x4!, y4!, MX + size * sx!, MY + size * sy!, c
END SUB

SUB Hands (t)
  ' Shows the time t. The short hand moves on with the minutes, too.
  IF t = shown THEN EXIT SUB
  IF shown >= 0 THEN
    Hand (shown MOD 60) * .10472, 108, 4, FACE
    Hand shown * .00872665, 76, 6, FACE
  END IF
  Hand t * .00872665, 76, 6, SHORT
  Hand (t MOD 60) * .10472, 108, 4, LONGH
  Disc MX, MY, 8, 8
  shown = t
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

SUB Panel (y, t$, size, c)
  ' Writes in the middle of the right side.
  s$ = LTRIM$(t$)
  TextAt 520 - LEN(s$) * 4 * size, y, s$, size, c
END SUB

FUNCTION PlayRound (kind, level, good)
  ' Asks ten times. Gives how many were answered; good counts the right ones, and level goes up and down.
  good = 0: row = 0
  oldLevel = -1
  t = 0
  FOR n = 1 TO QUESTIONS
    IF level <> oldLevel THEN CLS : DrawClock level: oldLevel = level
    LINE (400, 0)-(639, 479), 0, BF
    Panel 10, "Level" + STR$(level) + ": " + levelName$(level), 1, 8
    FOR i = 1 TO QUESTIONS
      c = 7
      IF i < n THEN IF was(i) = gave(i) THEN c = 2 ELSE c = 4
      Disc 426 + (i - 1) * 21, 44, 7, c
      CIRCLE (426 + (i - 1) * 21, 44), 8, 8
    NEXT
    old = t
    DO: t = INT(RND * (720 \ stepOf(level))) * stepOf(level)
    LOOP WHILE t = old OR (level > 1 AND t MOD 60 = 0)
    was(n) = t
    IF kind = 1 OR (kind = 3 AND n MOD 2 = 1) THEN
      answer = ReadClock(t)
    ELSE
      answer = SetClock(t, level)
    END IF
    IF answer < 0 THEN PlayRound = n - 1: EXIT FUNCTION
    gave(n) = answer
    IF answer = t THEN
      good = good + 1: row = row + 1
      SOUND 660, 1: SOUND 880, 2
      Panel 340, "Right!", 2, 2
      Panel 376, Words$(t), 1, 8
      IF row MOD 2 = 0 AND level < LEVELS THEN
        level = level + 1
        IF n < QUESTIONS THEN Panel 400, "Now a harder one.", 1, 8
      END IF
    ELSE
      row = 0
      SOUND 150, 4
      Explain t
      Panel 408, Words$(t), 1, 8
      IF level > 1 THEN level = level - 1
    END IF
    IF EscPressed THEN PlayRound = n: EXIT FUNCTION
  NEXT
  PlayRound = QUESTIONS
END FUNCTION

FUNCTION ReadClock (t)
  ' Which of four times does the clock show? The wrong ones are what people often misread.
  DIM choice(4)
  Hands t
  h = t \ 60: m = t MOD 60
  choice(1) = t
  FOR i = 2 TO 4
    try = 0
    DO
      SELECT CASE INT(RND * 6) + try
        CASE 0: c = (m \ 5) * 60 + h * 5                ' The hands mixed up
        CASE 1: c = ((h + 1) MOD 12) * 60 + m           ' The next hour
        CASE 2: c = ((h + 11) MOD 12) * 60 + m          ' The hour before
        CASE 3: c = h * 60 + m \ 5                      ' The number in place of the minutes
        CASE 4: c = h * 60 + (60 - m) MOD 60            ' The other side of the clock
        CASE ELSE: c = INT(RND * 12) * 60 + m
      END SELECT
      try = try + 1
      twice = 0
      FOR j = 1 TO i - 1: IF choice(j) = c THEN twice = 1
      NEXT
    LOOP WHILE twice
    choice(i) = c
  NEXT
  FOR i = 4 TO 2 STEP -1: SWAP choice(i), choice(1 + INT(RND * i)): NEXT
  Panel 66, "What time is it?", 1, 8
  Panel 440, "Up, Down and Enter", 1, 8
  now = 1
  DO
    FOR i = 1 TO 4
      IF i = now THEN Box 32 + i * 60, Clock$(choice(i)), 9 ELSE Box 32 + i * 60, Clock$(choice(i)), 3
    NEXT
    DO
      k$ = INKEY$
      IF PEN(0) AND PEN(1) > 400 THEN        ' A tap on an answer is like its number
        i = (PEN(2) - 27) \ 60
        IF i >= 1 AND i <= 4 THEN k$ = CHR$(48 + i)
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": now = (now + 2) MOD 4 + 1
      CASE CHR$(0) + "P": now = now MOD 4 + 1
      CASE "1", "2", "3", "4": now = VAL(k$): k$ = CHR$(13)
      CASE CHR$(27): ReadClock = -1: EXIT FUNCTION
    END SELECT
  LOOP UNTIL k$ = CHR$(13) OR k$ = " "
  FOR i = 1 TO 4
    c = 3
    IF i = now THEN c = 4
    IF choice(i) = t THEN c = 2
    Box 32 + i * 60, Clock$(choice(i)), c
  NEXT
  LINE (400, 440)-(639, 456), 0, BF
  ReadClock = choice(now)
END FUNCTION

SUB Result (done, good, level)
  LINE (400, 0)-(639, 479), 0, BF
  IF good >= PASS THEN
    Panel 20, "WELL DONE!", 2, 4
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSE
    Panel 20, "KEEP GOING", 2, 4
    PLAY "MB T140 O3 L8 G E L4 C"
  END IF
  Panel 66, STR$(good) + " of" + STR$(done), 3, 8
  Panel 116, "right", 1, 8
  IF good = done AND done = QUESTIONS THEN
    Panel 170, "You never missed", 1, 2: Panel 190, "a minute!", 1, 2
  ELSEIF good < done THEN
    TextAt 420, 150, "It was", 1, 8: TextAt 530, 150, "You said", 1, 8
    y = 176
    FOR i = 1 TO done
      IF was(i) <> gave(i) THEN
        TextAt 420, y, Clock$(was(i)), 1, 2
        TextAt 530, y, Clock$(gave(i)), 1, 4
        y = y + 20
      END IF
    NEXT
  END IF
  Panel 390, "You are at level" + STR$(level) + ",", 1, 8
  Panel 408, LCASE$(levelName$(level)) + ".", 1, 8
  x = EscPressed
END SUB

FUNCTION SetClock (t, level)
  ' Lets you turn the hands to the time t.
  Panel 66, "Set the clock to", 1, 8
  Panel 90, Clock$(t), 5, 8
  Panel 176, Words$(t), 1, 8
  LINE (410, 214)-(629, 330), 7, BF
  Panel 226, "Up, Down: the hour", 1, SHORT
  IF level > 1 THEN
    Panel 250, "Left, Right:" + STR$(stepOf(level)) + " min.", 1, LONGH
    IF level > 3 THEN Panel 274, "Space: 10 minutes", 1, LONGH
  END IF
  Panel 302, "Enter when it's right", 1, 8
  now = 0
  DO
    DO
      Hands now
      k$ = INKEY$
      IF PEN(0) THEN                         ' A finger takes the short hand, or farther out the long one
        far! = SQR((PEN(1) - MX) ^ 2 + (PEN(2) - MY) ^ 2)
        IF far! < 190 THEN holds = 1 - (far! > 88 AND level > 1)
        IF PEN(1) > 400 AND PEN(2) > 288 THEN k$ = CHR$(13)
      END IF
      IF holds THEN
        old = now: now = Turned(now, holds, stepOf(level))
        IF now <> old THEN SOUND 1500, .1
        IF PEN(3) = 0 THEN holds = 0
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H": turn = 60
      CASE CHR$(0) + "P": turn = -60
      CASE CHR$(0) + "M": turn = stepOf(level)
      CASE CHR$(0) + "K": turn = -stepOf(level)
      CASE " ": IF level > 3 THEN turn = 10 ELSE turn = 0
      CASE CHR$(27): SetClock = -1: EXIT FUNCTION
      CASE ELSE: turn = 0
    END SELECT
    IF turn <> 0 THEN SOUND 1500, .1
    now = (now + turn + 720) MOD 720
  LOOP UNTIL k$ = CHR$(13)
  LINE (400, 214)-(639, 330), 0, BF
  IF now <> t THEN
    Panel 230, "You set it to", 1, 8
    Panel 256, Clock$(now), 3, 4
    start# = TIMER: DO: LOOP UNTIL TIMER > start# + 1.2 OR TIMER < start#
    way = (t - now + 720) MOD 720
    IF way > 360 THEN way = way - 720        ' The hands turn to the right time by the short way
    DO WHILE way <> 0
      IF ABS(way) > 20 THEN way = way - 5 * SGN(way) ELSE way = way - SGN(way)
      Hands (t - way + 720) MOD 720
    LOOP
  END IF
  SetClock = now
END FUNCTION

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      from = -1
      FOR dx = 0 TO 8
        IF dx < 8 THEN dot = (POINT(dx, 464 + dy) = HIDDEN) ELSE dot = 0
        IF dot THEN
          IF from < 0 THEN from = dx
        ELSEIF from >= 0 THEN
          LINE (xs + from * size, y + dy * size)-(xs + dx * size - 1, y + dy * size + size - 1), c, BF
          from = -1
        END IF
      NEXT
    NEXT
  NEXT
END SUB

SUB Tri (x1!, y1!, x2!, y2!, x3!, y3!, c)
  ' Fills a triangle line by line: at each height it looks where the three sides are.
  top! = y1!: low! = y1!
  IF y2! < top! THEN top! = y2!
  IF y3! < top! THEN top! = y3!
  IF y2! > low! THEN low! = y2!
  IF y3! > low! THEN low! = y3!
  FOR yy = INT(top!) TO INT(low!)
    h! = yy + .5
    a! = 9999: b! = -9999
    IF (y1! <= h!) <> (y2! <= h!) THEN Widen a!, b!, x1! + (h! - y1!) * (x2! - x1!) / (y2! - y1!)
    IF (y2! <= h!) <> (y3! <= h!) THEN Widen a!, b!, x2! + (h! - y2!) * (x3! - x2!) / (y3! - y2!)
    IF (y3! <= h!) <> (y1! <= h!) THEN Widen a!, b!, x3! + (h! - y3!) * (x1! - x3!) / (y1! - y3!)
    IF a! <= b! THEN LINE (a!, yy)-(b!, yy), c
  NEXT
END SUB

FUNCTION Turned (t, which, size)
  ' The time t after a finger has turned the short hand, which is 1, or the long one, by so many minutes each.
  x! = PEN(4) - MX: y! = MY - PEN(5)
  IF y! = 0 THEN y! = .1
  a! = ATN(x! / y!) * 57.2958                ' The way that the finger points, in degrees from the 12
  IF y! < 0 THEN a! = a! + 180
  IF a! < 0 THEN a! = a! + 360
  m = t MOD 60
  IF which = 1 THEN
    way = INT((a! - m / 2) / 30 + .5) * 60 + m - t
  ELSE
    way = INT(a! / 6 / size + .5) * size - m
    IF way > 30 THEN way = way - 60          ' Over the 12, and the short hand goes along
    IF way < -30 THEN way = way + 60
  END IF
  Turned = (t + way + 720) MOD 720
END FUNCTION

SUB Widen (a!, b!, x!)
  IF x! < a! THEN a! = x!
  IF x! > b! THEN b! = x!
END SUB

FUNCTION Words$ (t)
  ' A time in words, such as twenty to four.
  m = t MOD 60
  this$ = hour$((t \ 60 + 11) MOD 12 + 1)
  after$ = hour$((t \ 60) MOD 12 + 1)
  SELECT CASE m
    CASE 0: Words$ = this$ + " o'clock"
    CASE 5: Words$ = "five past " + this$
    CASE 10: Words$ = "ten past " + this$
    CASE 15: Words$ = "quarter past " + this$
    CASE 20: Words$ = "twenty past " + this$
    CASE 25: Words$ = "twenty-five past " + this$
    CASE 30: Words$ = "half past " + this$
    CASE 35: Words$ = "twenty-five to " + after$
    CASE 40: Words$ = "twenty to " + after$
    CASE 45: Words$ = "quarter to " + after$
    CASE 50: Words$ = "ten to " + after$
    CASE 55: Words$ = "five to " + after$
    CASE 1: Words$ = "1 minute past " + this$
    CASE 59: Words$ = "1 minute to " + after$
    CASE IS < 30: Words$ = LTRIM$(STR$(m)) + " minutes past " + this$
    CASE ELSE: Words$ = LTRIM$(STR$(60 - m)) + " minutes to " + after$
  END SELECT
END FUNCTION
