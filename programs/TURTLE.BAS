' Title: Turtle
' Kind: Learning
' About: Tell a turtle where to walk, and it draws. With tasks to solve.
' Keys: Type commands and press Enter. Up shows examples and earlier lines. Esc stops, then ends.
' Touch: Tap a command at the right, or several to make a line. A tap on the line runs it. Buttons: keyboard
CLEAR , , 30000               ' Room for procedures that call themselves
DEFINT A-Z
CONST WIDE = 448, HIGH = 366  ' The size of the picture in dots
CONST MOST = 3000             ' Room for so many words in all procedures
CONST PROCS = 40, VARS = 800, DEEP = 180
CONST LINES = 30              ' How many earlier lines Up can show
CONST EXAMPLES = 9, TASKS = 8
' The words that can't be names of procedures
CONST COMMANDS$ = " FORWARD FD BACK BK RIGHT RT LEFT LT PENUP PU PENDOWN PD COLOR COLOUR CIRCLE FILL HOME CLEAR HIDE SHOW SPEED REPEAT REPCOUNT RANDOM MAKE IF STOP EXAMPLE TASK HINT SHOWME LIST NEW HELP "
CONST HIDDEN = 1              ' While the title is up, a colour that looks like the background

' The words of all procedures, and after them those of the line that runs: where a [ ends, how many words there are,
' how many of them stay, and the word that is next.
DIM SHARED tok$(MOST), match(MOST), total, kept, ip
DIM SHARED pName$(PROCS), pArgs(PROCS), pFirst(PROCS), pLast(PROCS), procCount
DIM SHARED vName$(VARS), vValue!(VARS), varCount       ' Names that stand for a number now
DIM SHARED fault$, who$, leave, depth, repeats, defining
DIM SHARED tx!, ty!, heading!, down, tint, speed, visible, onScreen, ux, uy, under(400)
DIM SHARED tasking, taskNo, solved, solution$, hint$, tracing, samples, sx(300), sy(300)
DIM SHARED old$(LINES), oldCount

RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
Hello
DO
  l$ = ReadLine$
  IF l$ = CHR$(27) THEN EXIT DO
  Obey l$
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 28: PRINT "The turtle waves goodbye."
END

firstLines:                   ' What Up shows at the start: the last one comes first
DATA EXAMPLE 8, EXAMPLE 7, REPEAT 60 [ FORWARD REPCOUNT * 3 RIGHT 91 ], REPEAT 8 [ CIRCLE 50 RIGHT 45 ]
DATA RIGHT 18 REPEAT 5 [ FORWARD 150 RIGHT 144 ], REPEAT 4 [ FORWARD 100 RIGHT 90 ]

exampleLines:                 ' How many lines an example has, and the lines. Add your own, and count it in EXAMPLES.
DATA 1, REPEAT 4 [ FORWARD 120 RIGHT 90 ]
DATA 2, COLOR YELLOW RIGHT 18, REPEAT 5 [ FORWARD 160 RIGHT 144 ]
DATA 2, SPEED 9, REPEAT 12 [ COLOR REPCOUNT + 3 CIRCLE 45 RIGHT 30 ]
DATA 2, SPEED 10, REPEAT 36 [ COLOR REPCOUNT REPEAT 4 [ FORWARD 110 RIGHT 90 ] RIGHT 10 ]
DATA 2, SPEED 10, REPEAT 110 [ COLOR REPCOUNT / 8 FORWARD REPCOUNT * 2.8 RIGHT 121 ]
DATA 9, "TO BOX :A", "REPEAT 4 [ FORWARD :A RIGHT 90 ]", "END"
DATA "TO ROOF :A", "REPEAT 3 [ FORWARD :A RIGHT 120 ]", "END"
DATA "PENUP BACK 60 LEFT 90 FORWARD 50 RIGHT 90 PENDOWN", "COLOR ORANGE BOX 100 FORWARD 100 RIGHT 30"
DATA "COLOR RED ROOF 100 PENUP RIGHT 30 FORWARD 30 FILL"
DATA 8, "TO TREE :N", "IF :N < 6 [ STOP ]", "COLOR ORANGE IF :N < 20 [ COLOR LIME ]"
DATA "FORWARD :N LEFT 28 TREE :N * 0.75 RIGHT 56 TREE :N * 0.75", "LEFT 28 PENUP BACK :N PENDOWN", "END"
DATA "SPEED 10 PENUP BACK 150 PENDOWN", "TREE 80"
DATA 7, "TO SIDE :N :K", "IF :K = 0 [ FORWARD :N STOP ]", "SIDE :N / 3 :K - 1 LEFT 60 SIDE :N / 3 :K - 1 RIGHT 120"
DATA "SIDE :N / 3 :K - 1 LEFT 60 SIDE :N / 3 :K - 1", "END"
DATA "SPEED 10 COLOR SKY PU LEFT 90 FORWARD 130 RIGHT 90 FORWARD 75 RIGHT 90 PD", "REPEAT 3 [ SIDE 260 4 RIGHT 120 ]"
DATA 7, "TO STAR :N", "REPEAT 5 [ FORWARD :N RIGHT 144 ]", "END", "SPEED 10 PENUP"
DATA "REPEAT 60 [ HOME RT RANDOM 360 FD 60 + RANDOM 120 PD STAR 6 + RANDOM 20 PU ]"
DATA "HOME LEFT 90 FORWARD 40 RIGHT 90 COLOR YELLOW PENDOWN CIRCLE 40", "PENUP RIGHT 90 FORWARD 40 FILL HIDE"

taskLines:                    ' What to draw, a hint, and one way to do it
DATA "a square. Its sides are 100.", "Go forward 100 and turn right by 90, four times."
DATA "REPEAT 4 [ FORWARD 100 RIGHT 90 ]"
DATA "a triangle. First turn right by 30. Its sides are 120.", "Going round, you turn by 360 in all. So it's 120 at each corner."
DATA "RIGHT 30 REPEAT 3 [ FORWARD 120 RIGHT 120 ]"
DATA "three stairs, 40 high and 40 wide.", "Forward, right, forward, left: that's one stair."
DATA "REPEAT 3 [ FORWARD 40 RIGHT 90 FORWARD 40 LEFT 90 ]"
DATA "two squares with sides of 50. The second begins 80 to the right.", "PENUP walks without a line. PENDOWN draws again."
DATA "REPEAT 4 [ FORWARD 50 RIGHT 90 ] PENUP RIGHT 90 FORWARD 80 LEFT 90 PENDOWN REPEAT 4 [ FORWARD 50 RIGHT 90 ]"
DATA "a cell of a honeycomb. It has six sides of 70.", "Six corners, and 360 / 6 at each of them."
DATA "REPEAT 6 [ FORWARD 70 RIGHT 60 ]"
DATA "a star. First turn right by 18. Its lines are 150.", "Five lines, and 144 at every point."
DATA "RIGHT 18 REPEAT 5 [ FORWARD 150 RIGHT 144 ]"
DATA "a window: four squares of 60 around the turtle.", "A REPEAT inside a REPEAT. Turn by 90 after every square."
DATA "REPEAT 4 [ REPEAT 4 [ FORWARD 60 RIGHT 90 ] RIGHT 90 ]"
DATA "a flower of six circles. CIRCLE 45 draws one.", "Turn by 60 after every circle."
DATA "REPEAT 6 [ CIRCLE 45 RIGHT 60 ]"

sideLines:                    ' The commands beside the picture
DATA "FORWARD 50", "  or FD 50", "BACK 50", "     or BK 50", "RIGHT 90", "    or RT 90", "LEFT 90", "     or LT 90"
DATA "PENUP", "       or PU", "PENDOWN", "     or PD", "COLOR RED", "   or 1 to 15", "SPEED 6", "     1 to 10"
DATA "CIRCLE 40", "", "FILL", "        a shape", "HOME  CLEAR", "", "HIDE  SHOW", "", "", ""
DATA "REPEAT 4 [ ... ]", "", "REPCOUNT  RANDOM 100", "", "MAKE :N 7", "", "IF :N < 5 [ STOP ]", ""
DATA "TO BOX :N ... END", "", "", "", "1 to 9", "      examples", "TASK  HINT  SHOWME", "", "LIST  NEW  HELP", ""
DATA "Esc", "         stops"

SUB CallProc (w$)
  ' Runs a procedure that was made with TO.
  FOR p = procCount TO 1 STEP -1
    IF pName$(p) = w$ THEN EXIT FOR
  NEXT
  IF p = 0 THEN fault$ = "I don't know how to " + w$ + "." + Guess$(w$): EXIT SUB
  IF depth >= DEEP OR varCount + pArgs(p) > VARS THEN
    fault$ = w$ + " calls itself too often. IF ... [ STOP ] can end it."
    EXIT SUB
  END IF
  FOR i = 1 TO pArgs(p)
    who$ = w$
    vValue!(varCount + i) = Value!(0)
    IF fault$ <> "" THEN EXIT SUB
    vName$(varCount + i) = tok$(pFirst(p) - pArgs(p) - 1 + i)
  NEXT
  back = ip: oldVars = varCount
  varCount = varCount + pArgs(p): depth = depth + 1
  RunWords pFirst(p), pLast(p)
  varCount = oldVars: depth = depth - 1
  leave = 0
  ip = back
END SUB

SUB CheckTask
  ' Is every part of the grey picture drawn over?
  LiftTurtle
  FOR i = 1 TO samples
    hit = 0
    FOR dx = -1 TO 1
      FOR dy = -1 TO 1
        c = POINT(sx(i) + dx, sy(i) + dy)
        IF c > 0 AND c <> 8 THEN hit = 1
      NEXT
    NEXT
    good = good + hit
  NEXT
  PutTurtle
  IF good = samples THEN
    solved = solved + 1
    PLAY "MB T200 O3 L16 G > C E G L8 E L4 > C"
    Say "Yes, that's it!", 10
    start# = TIMER: DO: LOOP UNTIL TIMER > start# + 1.5 OR TIMER < start#
    NextTask
  ELSEIF good > samples \ 5 THEN
    Say "Not all of the gray lines are covered yet. HINT helps, CLEAR starts again.", 14
  END IF
END SUB

SUB Colours
  Ink 0, 3, 6, 15: Ink 1, 12, 20, 60: Ink 2, 6, 36, 14: Ink 3, 4, 38, 40
  Ink 4, 54, 8, 8: Ink 5, 40, 14, 50: Ink 6, 62, 34, 4: Ink 7, 44, 48, 54
  Ink 8, 24, 28, 36: Ink 9, 26, 38, 63: Ink 10, 26, 58, 22: Ink 11, 24, 56, 62
  Ink 12, 63, 26, 22: Ink 13, 62, 34, 54: Ink 14, 63, 56, 14: Ink 15, 63, 63, 63
END SUB

SUB Cut (l$)
  ' Cuts a line into words and puts them behind the others.
  DIM opened(50)
  s$ = UCASE$(l$) + " "
  i = 1
  DO WHILE i <= LEN(s$)
    c$ = MID$(s$, i, 1): n = 0
    SELECT CASE c$
      CASE " ", ",", CHR$(9): i = i + 1
      CASE ";": EXIT DO                      ' The rest is a remark
      CASE "[", "]", "(", ")", "+", "-", "*", "/", "=": n = 1
      CASE "<", ">": n = 1: IF INSTR("=>", MID$(s$, i + 1, 1)) > 0 THEN n = 2
      CASE "A" TO "Z", "0" TO "9", ".", ":", CHR$(34)
        n = 1
        DO WHILE INSTR(" ,;[]()+-*/=<>:", MID$(s$, i + n, 1)) = 0: n = n + 1: LOOP
      CASE ELSE: fault$ = "I can't read " + c$ + " .": EXIT SUB
    END SELECT
    IF n > 0 THEN
      IF total >= MOST - 2 THEN fault$ = "I can't keep any more. NEW makes room.": EXIT SUB
      total = total + 1
      tok$(total) = MID$(s$, i, n): match(total) = 0
      IF c$ = CHR$(34) THEN tok$(total) = ":" + MID$(s$, i + 1, n - 1)     ' "N is the same as :N
      IF c$ = "-" AND i > 1 THEN             ' BOX 30 -90 has two numbers, and BOX 30 - 90 has one
        IF MID$(s$, i - 1, 1) = " " AND MID$(s$, i + 1, 1) <> " " THEN match(total) = -1
      END IF
      IF c$ = "[" THEN
        IF open1 = 50 THEN fault$ = "That's too many [ for me.": EXIT SUB
        open1 = open1 + 1: opened(open1) = total
      ELSEIF c$ = "]" THEN
        IF open1 = 0 THEN fault$ = "There is a ] without its [ .": EXIT SUB
        match(opened(open1)) = total: open1 = open1 - 1
      END IF
      i = i + n
    END IF
  LOOP
  IF open1 > 0 THEN fault$ = "There is a [ without its ] in this line."
  tok$(total + 1) = ""
END SUB

SUB Define (first)
  ' Takes in a line of a new procedure, from TO up to END.
  body = first
  IF defining = 0 THEN
    w$ = tok$(first + 1)
    IF w$ = "" OR INSTR(":.0123456789[]()+-*/=<>", LEFT$(w$ + ":", 1)) > 0 THEN fault$ = "TO needs a name: TO BOX": EXIT SUB
    IF w$ = "TO" OR w$ = "END" OR w$ = "RED" OR INSTR(COMMANDS$, " " + w$ + " ") > 0 THEN fault$ = w$ + " is a word of mine. Take another name.": EXIT SUB
    IF procCount = PROCS THEN fault$ = "I know enough now. NEW makes me forget it all.": EXIT SUB
    p = procCount + 1
    pName$(p) = w$: pArgs(p) = 0
    body = first + 2
    DO WHILE LEFT$(tok$(body), 1) = ":": body = body + 1: pArgs(p) = pArgs(p) + 1: LOOP
    pFirst(p) = body
    defining = 1
  END IF
  FOR i = body TO total
    IF tok$(i) = "TO" THEN
      fault$ = "END must come before the next TO."
      IF body > first THEN defining = 0
      EXIT SUB
    END IF
    IF tok$(i) = "END" THEN
      procCount = procCount + 1
      pLast(procCount) = i - 1
      kept = i: total = i: defining = 0
      Say "Now I know how to " + pName$(procCount) + ".", 10
      EXIT SUB
    END IF
  NEXT
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(r * r - i * i + r)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB Example (n)
  IF n < 1 OR n > EXAMPLES THEN Say "There are examples from 1 to" + STR$(EXAMPLES) + ".", 12: EXIT SUB
  RESTORE exampleLines
  FOR i = 1 TO n - 1
    READ k: FOR j = 1 TO k: READ t$: NEXT
  NEXT
  tasking = 0
  Fresh
  READ k
  FOR j = 1 TO k
    READ t$
    Say "  " + t$, 11
    Obey t$
    IF fault$ <> "" THEN EXIT SUB
  NEXT
END SUB

SUB Fresh
  ' An empty picture with the turtle in the middle.
  LINE (0, 0)-(WIDE - 1, HIGH - 1), 0, BF
  onScreen = 0
  Middle
END SUB

FUNCTION Guess$ (w$)
  ' A command that looks like the wrong word w$: they begin and end alike, but for two letters.
  all$ = MID$(COMMANDS$, 2)
  DO WHILE all$ <> "" AND LEN(w$) > 3
    n = INSTR(all$, " ")
    t$ = LEFT$(all$, n - 1): all$ = MID$(all$, n + 1)
    longer = LEN(t$): IF LEN(w$) > longer THEN longer = LEN(w$)
    shorter = LEN(t$) + LEN(w$) - longer
    same = 0
    DO WHILE same < shorter AND MID$(t$, same + 1, 1) = MID$(w$, same + 1, 1): same = same + 1: LOOP
    i = 0
    DO WHILE same + i < shorter
      IF MID$(t$, LEN(t$) - i, 1) <> MID$(w$, LEN(w$) - i, 1) THEN EXIT DO
      i = i + 1
    LOOP
    IF same + i >= longer - 2 AND same + i > 1 THEN Guess$ = " Do you mean " + t$ + "?": EXIT FUNCTION
  LOOP
END FUNCTION

SUB Hello
  ' The title, the commands beside the picture, and a drawing to begin with.
  CLS
  Ink HIDDEN, 3, 6, 15
  TextAt 104, 12, "TURTLE", 5, 14
  LOCATE 30, 1: PRINT " ";
  Ink HIDDEN, 12, 20, 60
  RESTORE sideLines
  FOR i = 1 TO 23
    READ t$, u$
    COLOR 14: LOCATE i, 58: PRINT t$;
    COLOR 7: PRINT u$;
  NEXT
  LINE (WIDE, 0)-(WIDE, HIGH), 8: LINE (0, HIGH)-(639, HIGH), 8
  RESTORE firstLines
  FOR i = 1 TO 6: READ t$: Remember t$: NEXT
  VIEW SCREEN (0, 0)-(WIDE - 1, HIGH - 1)
  VIEW PRINT 24 TO 30
  Say "Hello! I'm the turtle. I walk where you tell me, and my pen draws a line.", 10
  Say "Type 1 and press Enter to see me walk. Or press Up, and then Enter.", 15
  Say "TASK gives you something to draw.", 15
  Middle
  ty! = 226
  FOR i = 1 TO 24
    tint = 9 + i MOD 6
    Ring 56
    Turn 15
  NEXT
  tint = 15
  LiftTurtle
  PutTurtle
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

SUB LiftTurtle
  ' Takes the turtle off the picture, and what was under it comes back.
  IF onScreen THEN PUT (ux, uy), under, PSET
  onScreen = 0
END SUB

SUB ListProcs (w$)
  ' The names of all procedures, or all of the one called w$.
  FOR p = 1 TO procCount
    IF w$ = "" OR w$ = pName$(p) THEN
      t$ = "TO " + pName$(p)
      FOR i = pFirst(p) - pArgs(p) TO pFirst(p) - 1: t$ = t$ + " " + tok$(i): NEXT
      IF w$ <> "" THEN
        FOR i = pFirst(p) TO pLast(p) + 1
          IF LEN(t$) + LEN(tok$(i)) > 74 THEN Say t$, 11: t$ = " "
          t$ = t$ + " " + tok$(i)
        NEXT
      END IF
      Say t$, 11
      n = n + 1
    END IF
  NEXT
  IF n = 0 THEN Say "Nothing to show. TO makes something new, and example 6 shows how.", 15
  IF n > 0 AND w$ = "" THEN Say "LIST and a name shows all of it.", 15
END SUB

SUB Middle
  tx! = WIDE / 2: ty! = HIGH / 2: heading! = 0
  down = 1: tint = 15: speed = 6: visible = 1
END SUB

SUB NextTask
  taskNo = taskNo + 1
  IF taskNo > TASKS THEN
    Fresh
    PutTurtle
    PLAY "MB T160 O3 L8 G > C E G L4 E L2 > C"
    Say "That was the last task. You did" + STR$(solved) + " of" + STR$(TASKS) + " on your own.", 14
    IF solved = TASKS THEN Say "Nobody could do better!", 10 ELSE Say "TASK begins again, if you want to do them all.", 15
    tasking = 0: taskNo = 0
  ELSE
    ShowTask
  END IF
END SUB

SUB Obey (l$)
  ' Does what a line says.
  fault$ = "": leave = 0: depth = 0
  first = total + 1
  Cut l$
  IF fault$ = "" AND first <= total THEN
    w$ = tok$(first)
    alone = (first = total)
    IF defining OR w$ = "TO" THEN
      Define first
      IF fault$ = "" THEN EXIT SUB
    ELSEIF alone AND VAL(w$) > 0 THEN
      total = first - 1: Example VAL(w$): EXIT SUB
    ELSEIF INSTR(" EXAMPLE TASK HINT SHOWME LIST NEW HELP ", " " + w$ + " ") > 0 THEN
      n$ = tok$(first + 1)
      total = first - 1
      Special w$, n$
      EXIT SUB
    ELSE
      RunWords first, total
      LiftTurtle
      PutTurtle
      IF tx! < 0 OR tx! >= WIDE OR ty! < 0 OR ty! >= HIGH THEN Say "I've left the picture. HOME brings me back.", 14
    END IF
  END IF
  total = first - 1
  IF fault$ <> "" THEN
    SOUND 160, 2
    Say fault$, 12
  ELSEIF tasking AND first <= total + 1 THEN
    CheckTask
  END IF
END SUB

SUB PutTurtle
  ' Draws the turtle, and keeps what is under it. The dot on its back shows the pen.
  IF visible = 0 OR tx! < -15 OR ty! < -15 OR tx! > WIDE + 15 OR ty! > HIGH + 15 THEN EXIT SUB
  ux = tx! - 18: uy = ty! - 18
  IF ux < 0 THEN ux = 0
  IF uy < 0 THEN uy = 0
  IF ux > WIDE - 37 THEN ux = WIDE - 37
  IF uy > HIGH - 37 THEN uy = HIGH - 37
  GET (ux, uy)-(ux + 36, uy + 36), under
  onScreen = 1
  a! = heading! * .0174533
  FOR i = 0 TO 3
    b! = a! + .7 + i * 1.5708
    Disc tx! + 10 * SIN(b!), ty! - 10 * COS(b!), 3, 10
  NEXT
  Disc tx! + 13 * SIN(a!), ty! - 13 * COS(a!), 4, 10
  Disc (tx!), (ty!), 9, 2
  CIRCLE (tx!, ty!), 9, 0
  IF down THEN Disc (tx!), (ty!), 3, tint
END SUB

FUNCTION ReadLine$
  ' Reads a line, with Left, Right, Backspace, Delete, and Up and Down for earlier ones.
  t$ = "": at = 1: look = oldCount + 1
  row = CSRLIN
  DO
    LOCATE row, 1
    COLOR 14: IF defining THEN PRINT "> ";  ELSE PRINT "? ";
    COLOR 15: PRINT LEFT$(t$, at - 1);
    c$ = MID$(t$ + "_", at, 1): IF c$ = " " THEN c$ = "_"
    COLOR 14: PRINT c$;
    COLOR 15: PRINT LEFT$(MID$(t$, at + 1) + SPACE$(77), 77 - at);
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        c$ = TapWord$
        IF PEN(2) > HIGH THEN                ' On the lines below: runs this one, or brings an earlier one
          IF t$ = "" THEN k$ = CHR$(0) + "H" ELSE k$ = CHR$(13)
        ELSEIF t$ = "" AND defining = 0 AND INSTR("CLEAR NEW REPEAT ] TO END IF MAKE REPCOUNT RANDOM ", LEFT$(c$, INSTR(c$ + " ", " "))) = 0 THEN
          t$ = c$: k$ = CHR$(13)
        ELSEIF c$ <> "" AND LEN(t$) + LEN(c$) < 73 THEN
          IF at > 1 THEN IF MID$(t$, at - 1, 1) <> " " THEN c$ = " " + c$
          t$ = LEFT$(t$, at - 1) + c$ + " " + MID$(t$, at): at = at + LEN(c$) + 1: k$ = "TAP"
        END IF
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(27)
        IF t$ <> "" THEN
          t$ = "": at = 1
        ELSEIF defining THEN
          defining = 0: total = kept
          Say "I've forgotten this one.", 14
          row = CSRLIN
        ELSE
          ReadLine$ = CHR$(27): EXIT FUNCTION
        END IF
      CASE CHR$(8)
        IF at > 1 THEN t$ = LEFT$(t$, at - 2) + MID$(t$, at): at = at - 1
      CASE CHR$(0) + "S": t$ = LEFT$(t$, at - 1) + MID$(t$, at + 1)
      CASE CHR$(0) + "K": IF at > 1 THEN at = at - 1
      CASE CHR$(0) + "M": IF at <= LEN(t$) THEN at = at + 1
      CASE CHR$(0) + "G": at = 1
      CASE CHR$(0) + "O": at = LEN(t$) + 1
      CASE CHR$(0) + "H": IF look > 1 THEN look = look - 1: t$ = old$(look): at = LEN(t$) + 1
      CASE CHR$(0) + "P"
        IF look < oldCount THEN look = look + 1: t$ = old$(look) ELSE look = oldCount + 1: t$ = ""
        at = LEN(t$) + 1
      CASE " " TO "~"
        IF LEN(k$) = 1 AND LEN(t$) < 74 THEN t$ = LEFT$(t$, at - 1) + UCASE$(k$) + MID$(t$, at): at = at + 1
    END SELECT
  LOOP UNTIL k$ = CHR$(13)
  LOCATE row, 3: COLOR 15: PRINT LEFT$(t$ + SPACE$(77), 77)
  IF t$ <> "" THEN Remember t$
  ReadLine$ = t$
END FUNCTION

SUB Remember (t$)
  IF oldCount > 0 THEN IF old$(oldCount) = t$ THEN EXIT SUB
  IF oldCount = LINES THEN
    FOR i = 1 TO LINES - 1: old$(i) = old$(i + 1): NEXT
  ELSE
    oldCount = oldCount + 1
  END IF
  old$(oldCount) = t$
END SUB

SUB Ring (r!)
  ' A circle that begins and ends at the turtle and lies to its right.
  a! = (heading! + 90) * .0174533
  mx! = tx! + r! * SIN(a!): my! = ty! - r! * COS(a!)
  IF ABS(r!) > 1000 THEN fault$ = "That circle is too big.": EXIT SUB
  LiftTurtle
  IF down THEN CIRCLE (mx!, my!), ABS(r!), tint
  FOR i = 0 TO 330 STEP 30: Sample mx! + r! * SIN(i * .0174533), my! - r! * COS(i * .0174533): NEXT
  IF speed < 10 THEN PutTurtle: start# = TIMER: DO: LOOP UNTIL TIMER > start# + .05 OR TIMER < start#
END SUB

SUB RunText (t$)
  ' Runs a line of the program itself.
  first = total + 1
  Cut t$
  RunWords first, total
  total = first - 1
END SUB

SUB RunWords (first, last)
  ' Runs the words from first to last. REPEAT, IF and procedures call this again for what is inside them.
  ip = first
  DO WHILE ip <= last AND fault$ = "" AND leave = 0
    IF INKEY$ = CHR$(27) THEN fault$ = "Stopped.": EXIT SUB
    w$ = tok$(ip): who$ = w$
    ip = ip + 1
    SELECT CASE w$
      CASE "FORWARD", "FD": n! = Value!(0): Walk n!
      CASE "BACK", "BK": n! = Value!(0): Walk -n!
      CASE "RIGHT", "RT": n! = Value!(0): Turn n!
      CASE "LEFT", "LT": n! = Value!(0): Turn -n!
      CASE "CIRCLE": n! = Value!(0): IF fault$ = "" THEN Ring n!
      CASE "PENUP", "PU": down = 0
      CASE "PENDOWN", "PD": down = 1
      CASE "HIDE": LiftTurtle: visible = 0
      CASE "SHOW": visible = 1
      CASE "FILL"
        LiftTurtle
        IF tx! >= 0 AND tx! < WIDE AND ty! >= 0 AND ty! < HIGH THEN PAINT (tx!, ty!), tint, tint
      CASE "HOME": LiftTurtle: tx! = WIDE / 2: ty! = HIGH / 2: heading! = 0
      CASE "CLEAR": IF tasking THEN ShowTask ELSE Fresh
      CASE "COLOR", "COLOUR"
        n! = Value!(0)
        IF n! < 1 THEN tint = 0 ELSE IF n! < 30000 THEN tint = (INT(n!) - 1) MOD 15 + 1
      CASE "SPEED"
        n! = Value!(0)
        IF n! < 1 THEN n! = 1
        IF n! > 10 THEN n! = 10
        speed = n!
      CASE "REPEAT"
        n! = Value!(0)
        IF fault$ = "" THEN
          closing = match(ip): body = ip + 1: oldRepeats = repeats
          IF closing = 0 THEN
            fault$ = "REPEAT needs [ and ] around what it repeats."
          ELSEIF n! > 10000 THEN
            fault$ = "That's too often. 10000 times is enough."
          ELSE
            FOR i = 1 TO INT(n!)
              repeats = i
              RunWords body, closing - 1
              IF fault$ <> "" OR leave THEN EXIT FOR
            NEXT
            repeats = oldRepeats
            ip = closing + 1
          END IF
        END IF
      CASE "IF"
        a! = Value!(0): sign$ = tok$(ip): ip = ip + 1
        IF fault$ = "" AND INSTR(" < > = <= >= <> ", " " + sign$ + " ") = 0 THEN fault$ = "IF needs < or > or = between two numbers."
        b! = Value!(0)
        IF fault$ = "" THEN
          closing = match(ip): body = ip + 1
          yes = (a! < b! AND INSTR(sign$, "<") > 0) OR (a! > b! AND INSTR(sign$, ">") > 0) OR (a! = b! AND INSTR(sign$, "=") > 0)
          IF closing = 0 THEN fault$ = "IF needs [ and ] around what to do then." ELSE IF yes THEN RunWords body, closing - 1
          ip = closing + 1
        END IF
      CASE "STOP": leave = 1
      CASE "MAKE"
        v$ = tok$(ip): ip = ip + 1
        IF LEFT$(v$, 1) <> ":" THEN fault$ = "MAKE needs a name and a number: MAKE :N 7"
        n! = Value!(0)
        IF fault$ = "" THEN
          FOR i = varCount TO 1 STEP -1: IF vName$(i) = v$ THEN EXIT FOR
          NEXT
          IF i = 0 THEN
            IF varCount = VARS THEN fault$ = "Too many names." ELSE varCount = varCount + 1: i = varCount: vName$(i) = v$
          END IF
          vValue!(i) = n!
        END IF
      CASE "END": EXIT SUB
      CASE "TO", "EXAMPLE", "TASK", "HINT", "SHOWME", "LIST", "NEW", "HELP": fault$ = w$ + " must be the first word of a line."
      CASE ELSE
        IF INSTR("[]()+-*/=<>", LEFT$(w$, 1)) > 0 THEN
          fault$ = "I didn't expect a " + w$ + " here."
        ELSEIF VAL(w$) > 0 OR w$ = "0" OR LEFT$(w$, 1) = ":" THEN
          fault$ = "What shall I do with " + w$ + "?"
        ELSE
          CallProc w$
        END IF
    END SELECT
  LOOP
END SUB

SUB Sample (x!, y!)
  ' While a task draws its grey picture, this remembers points of it for CheckTask.
  IF tracing AND down AND samples < 300 THEN samples = samples + 1: sx(samples) = x!: sy(samples) = y!
END SUB

SUB Say (t$, c)
  COLOR c
  LOCATE CSRLIN, 1
  PRINT LEFT$(t$, 79)
END SUB

SUB ShowTask
  ' Draws the grey picture of the task.
  RESTORE taskLines
  FOR i = 1 TO taskNo: READ t$, hint$, solution$: NEXT
  Fresh
  visible = 0: speed = 10: tint = 8: tracing = 1: samples = 0
  RunText solution$
  tracing = 0
  Middle
  PutTurtle
  Say "Task" + STR$(taskNo) + ": draw " + t$, 14
END SUB

SUB Special (w$, n$)
  ' The commands that have a line of their own.
  SELECT CASE w$
    CASE "EXAMPLE": Example VAL(n$)
    CASE "TASK"
      IF tasking = 0 THEN solved = 0: taskNo = 0
      IF VAL(n$) > 0 AND VAL(n$) <= TASKS THEN taskNo = VAL(n$) - 1 ELSE IF tasking THEN taskNo = taskNo - 1
      IF tasking = 0 THEN Say "Draw over the gray lines. HINT helps you, and SHOWME shows how it goes.", 15
      tasking = 1
      NextTask
    CASE "HINT": IF tasking THEN Say hint$, 11 ELSE Say "TASK gives you a task first.", 15
    CASE "SHOWME"
      IF tasking THEN
        ShowTask
        Say "  " + solution$, 11
        RunText solution$
        LiftTurtle
        PutTurtle
        Say "That was one way. Now press Enter for the next task.", 15
        early = PEN(0)
        DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
        NextTask
      ELSE
        Say "TASK gives you a task first.", 15
      END IF
    CASE "LIST": ListProcs n$
    CASE "NEW"
      procCount = 0: varCount = 0: kept = 0: total = 0: tasking = 0
      Fresh
      PutTurtle
      Say "All is new. I've forgotten what you taught me.", 15
    CASE "HELP"
      Say "The commands stand at the right. You can write several in one line.", 15
      Say "REPEAT 4 [ FORWARD 50 RIGHT 90 ] does what is in the brackets four times.", 15
      Say "TO BOX, then some lines, then END: now BOX is a new command. LIST shows them.", 15
      Say "TO BOX :N makes one with a number, and :N is that number. BOX 80 uses it.", 15
  END SELECT
END SUB

FUNCTION TapWord$
  ' The command beside the picture that was tapped, or nothing. Some lines there have several.
  STATIC shown
  IF PEN(1) < WIDE OR PEN(2) > HIGH THEN EXIT FUNCTION
  RESTORE sideLines
  FOR i = 1 TO PEN(6): READ t$, u$: NEXT
  c = PEN(7) - 57
  n = INSTR(t$, " ...")
  IF n > 0 THEN IF c > n THEN t$ = MID$(t$, n + 5) ELSE t$ = LEFT$(t$, n - 1)
  n = INSTR(t$, "  ")
  DO WHILE n > 0 AND c > n
    t$ = MID$(t$, n + 2): c = c - n - 1
    n = INSTR(t$, "  ")
  LOOP
  IF n > 0 THEN t$ = LEFT$(t$, n - 1)
  IF t$ = "COLOR RED" AND c > 10 THEN t$ = "COLOR" + STR$(tint MOD 15 + 1)
  IF t$ = "1 to 9" THEN shown = shown MOD EXAMPLES + 1: t$ = "EXAMPLE" + STR$(shown)
  IF t$ <> "Esc" THEN TapWord$ = t$
END FUNCTION

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      FOR dx = 0 TO 7
        IF POINT(dx, 464 + dy) = HIDDEN THEN LINE (xs + dx * size, y + dy * size)-STEP(size - 1, size - 1), c, BF
      NEXT
    NEXT
  NEXT
END SUB

FUNCTION TintOf (t$)
  ' The number of a colour's name, or -1.
  n = INSTR("BLACK  BLUE   GREEN  TEAL   RED    PURPLE ORANGE GREY   GRAY   SKY    LIME   PINK   YELLOW WHITE  ", LEFT$(t$ + SPACE$(7), 7))
  IF n = 0 OR n MOD 7 <> 1 OR LEN(t$) > 6 THEN TintOf = -1 ELSE TintOf = VAL(MID$("0009020312050607071110131415", (n \ 7) * 2 + 1, 2))
END FUNCTION

SUB Turn (n!)
  IF fault$ <> "" THEN EXIT SUB
  heading! = heading! + n!
  heading! = heading! - 360 * INT(heading! / 360)
  IF speed < 10 THEN
    LiftTurtle
    PutTurtle
    start# = TIMER: DO: LOOP UNTIL TIMER > start# + (10 - speed) * .008 OR TIMER < start#
  END IF
END SUB

FUNCTION Value! (rank)
  ' Works out the number that comes next, such as 50 or :N * 2 + 1. rank says which signs belong to it:
  ' 0 all of them, 1 only * and /, 2 none.
  IF fault$ <> "" THEN EXIT FUNCTION
  t$ = tok$(ip)
  ip = ip + 1
  SELECT CASE LEFT$(t$, 1)
    CASE "0" TO "9", ".": v! = VAL(t$)
    CASE "-": v! = -Value!(2)
    CASE "("
      v! = Value!(0)
      IF tok$(ip) = ")" THEN ip = ip + 1 ELSE IF fault$ = "" THEN fault$ = "There is a ( without its ) ."
    CASE ":"
      FOR i = varCount TO 1 STEP -1: IF vName$(i) = t$ THEN EXIT FOR
      NEXT
      IF i = 0 THEN fault$ = "There's no number called " + t$ + " here." ELSE v! = vValue!(i)
    CASE ELSE
      IF t$ = "RANDOM" THEN
        v! = INT(RND * Value!(2))
      ELSEIF t$ = "REPCOUNT" THEN
        v! = repeats
      ELSEIF TintOf(t$) >= 0 THEN
        v! = TintOf(t$)
      ELSE
        ip = ip - 1
        fault$ = who$ + " needs a number after it"
        IF t$ = "" OR t$ = "]" OR t$ = "END" THEN fault$ = fault$ + "." ELSE fault$ = fault$ + ", not " + t$ + "."
      END IF
  END SELECT
  DO WHILE fault$ = ""
    sign$ = tok$(ip)
    SELECT CASE sign$
      CASE "+", "-": p = 1: IF match(ip) = -1 THEN p = 0
      CASE "*", "/": p = 2
      CASE ELSE: p = 0
    END SELECT
    IF p <= rank THEN EXIT DO
    ip = ip + 1
    n! = Value!(p)
    IF fault$ = "" THEN
      SELECT CASE sign$
        CASE "+": v! = v! + n!
        CASE "-": v! = v! - n!
        CASE "*": v! = v! * n!
        CASE "/": IF n! = 0 THEN fault$ = "I can't divide by 0." ELSE v! = v! / n!
      END SELECT
      IF ABS(v!) > 1E+09 THEN fault$ = "This number gets too big for me."
    END IF
  LOOP
  Value! = v!
END FUNCTION

SUB Walk (n!)
  ' Walks n! dots, drawing if the pen is down.
  IF fault$ <> "" THEN EXIT SUB
  a! = heading! * .0174533
  IF ABS(n!) > 2000 THEN fault$ = "That's too far. The picture is" + STR$(WIDE) + " wide.": EXIT SUB
  x! = tx! + n! * SIN(a!): y! = ty! - n! * COS(a!)
  IF ABS(x!) > 4000 OR ABS(y!) > 4000 THEN fault$ = "I'm too far away. HOME brings me back.": EXIT SUB
  LiftTurtle
  IF tracing THEN
    FOR i = 1 TO ABS(n!) STEP 9: Sample tx! + i * SGN(n!) * SIN(a!), ty! - i * SGN(n!) * COS(a!): NEXT
  END IF
  IF speed = 10 OR visible = 0 THEN
    IF down THEN LINE (tx!, ty!)-(x!, y!), tint
  ELSE
    ' Dot by dot, and the turtle shows itself on the way.
    ax! = CINT(tx!): ay! = CINT(ty!): bx! = CINT(x!) - ax!: by! = CINT(y!) - ay!
    n = ABS(bx!): IF ABS(by!) > n THEN n = ABS(by!)
    leg = speed * speed \ 4 + 1
    FOR i = 0 TO n
      IF n > 0 THEN tx! = ax! + bx! * i / n: ty! = ay! + by! * i / n
      IF down THEN PSET (tx!, ty!), tint
      IF i MOD leg = 0 THEN
        PutTurtle
        IF INKEY$ = CHR$(27) THEN fault$ = "Stopped.": EXIT SUB
        start# = TIMER: DO: LOOP UNTIL TIMER > start# + .008 OR TIMER < start#
        LiftTurtle
      END IF
    NEXT
  END IF
  tx! = x!: ty! = y!
  IF speed < 10 THEN PutTurtle
END SUB
