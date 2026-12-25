' Title: Grapher
' Kind: Science
' About: Type a formula in x and see its curve. Up to three at once.
' Keys: Enter types a formula, Space next example, arrows and + - move and zoom, T traces, Esc ends.
' Touch: Slide along a curve to read it. Tap a formula to change it, or a word in the last line. Buttons: arrows, +, -, space
'
' SUB Sum and the SUBs that it calls read a formula and turn it into a list of
' steps, such as "put x, put 2, multiply". FUNCTION Value goes through that list
' for each dot of the curve.
'
' Things to try: examples of your own in the DATA lines, or a new function: add
' its name to the list of names, and what it does to FUNCTION Value.
DEFINT A-Z
CONST PI = 3.14159265358979#
CONST CURVES = 3, MOSTSTEPS = 80, LONGEST = 48
CONST TOP = 16, BOTTOM = 399            ' The part of the screen for curves
CONST FUNCTIONS = 18, NAMES = 21        ' Of the names: functions, pi, e and x
CONST NUMBER = 30, THEX = 31, PLUS = 32, MINUS = 33, TIMES = 34, OVER = 35, POWER = 36, NEGATE = 37

DIM SHARED formula$(CURVES), codeOf(CURVES, MOSTSTEPS), numberOf#(CURVES, MOSTSTEPS)
DIM SHARED steps(CURVES), ink(CURVES), word$(NAMES)
DIM SHARED pile#(MOSTSTEPS)            ' For working one out
DIM SHARED source$, at, problem$, badAt, into, depth        ' For reading a formula
DIM SHARED midX#, midY#, unit#, trace#, tracing, caption$, examples
DIM SHARED early$, unfinished           ' A key that came while drawing
DIM SHARED patch(160), patchX(CURVES), patchY(CURVES)
DIM SHARED tapped                       ' The column in which a formula was tapped

FOR i = 1 TO NAMES: READ word$(i): NEXT
ink(1) = 14: ink(2) = 11: ink(3) = 13
CountExamples
example = 1

SCREEN 12
PEN ON                                          ' A finger or the mouse, as a light pen
PALETTE 0, 65536 * 9 + 256 * 1 + 1
PALETTE 1, 65536 * 22 + 256 * 11 + 8            ' The grid
PALETTE 3, 65536 * 40 + 256 * 28 + 22           ' The axes
PALETTE 7, 65536 * 50 + 256 * 44 + 40           ' Quiet texts
LoadExample example
DrawAll

DO
  IF early$ <> "" THEN
    k$ = early$: early$ = ""
  ELSE
    DO
      k$ = INKEY$
      IF PEN(0) THEN k$ = Tap$
    LOOP WHILE k$ = ""
  END IF
  again = -1
  SELECT CASE k$
    CASE CHR$(0) + "K": IF tracing THEN MoveTrace -4: again = 0 ELSE midX# = midX# - 64 * unit#
    CASE CHR$(0) + "M": IF tracing THEN MoveTrace 4: again = 0 ELSE midX# = midX# + 64 * unit#
    CASE CHR$(0) + "H": midY# = midY# + 64 * unit#
    CASE CHR$(0) + "P": midY# = midY# - 64 * unit#
    CASE "+", "="                ' Not so far that the numbers can't follow
      IF unit# > .0000001 AND (ABS(midX#) + ABS(midY#)) / unit# < 1000000 THEN unit# = unit# / 2
    CASE "-": IF unit# < 100000 THEN unit# = unit# * 2
    CASE "0": midX# = 0: midY# = 0: unit# = 20 / 640
    CASE "t", "T"
      tracing = NOT tracing
      trace# = midX#
    CASE " "
      example = example MOD examples + 1
      LoadExample example
    CASE CHR$(13): EditFormulas 1
    CASE "1", "2", "3": EditFormulas VAL(k$)
    CASE ELSE: again = 0
  END SELECT
  IF again OR unfinished THEN DrawAll
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "y = the end"
END

' Longer names first, so that "asin" isn't taken for "a" and "sin"
DATA asin, acos, atan, sinh, cosh, tanh, sqrt, cbrt, sin, cos, tan, sqr, abs, exp, log, int, sgn, ln, pi, e, x

' Each example: three formulas, how wide the picture is, and what there is to see
Examples:
DATA "x*sin(x)", "x", "-x", 40, "x*sin(x) swings between the lines y = x and y = -x."
DATA "sin(x)", "x - x^3/6", "x - x^3/6 + x^5/120", 14, "The more of such terms you add, the longer it stays with sin(x)."
DATA "x^3/4 - 2x", "3x^2/4 - 2", "", 14, "The blue curve is the slope of the yellow one: 0 where that turns."
DATA "sqrt(9-x^2)", "-sqrt(9-x^2)", "abs(x)-3", 14, "Two halves make a circle: outside of it there is no square root."
DATA "exp(x)", "ln(x)", "x", 14, "exp and ln undo each other: they are mirror images in the line y = x."
DATA "tan(x)", "1/x", "", 14, "Some curves run off to infinity, and come back from the other side."
DATA "sin(8x)*exp(-x^2/6)", "exp(-x^2/6)", "-exp(-x^2/6)", 14, "A wave inside a bell curve. Physicists call it a wave packet."
DATA "sqrt(1-(abs(x)-1)^2)", "acos(1-abs(x))-pi", "", 12, "Even a formula can have a heart."
DATA ""

SUB Atom
  ' A number, x, pi, e, a function or something in brackets
  c$ = Ahead$
  IF c$ = "" THEN
    Fail "The formula stops too early."
  ELSEIF INSTR("0123456789.", c$) THEN
    start = at
    DO WHILE at <= LEN(source$)
      IF INSTR("0123456789.", MID$(source$, at, 1)) = 0 THEN EXIT DO
      at = at + 1
    LOOP
    n$ = MID$(source$, start, at - start)
    IF INSTR(INSTR(n$, ".") + 1, n$, ".") > 0 AND INSTR(n$, ".") > 0 OR n$ = "." OR LEN(n$) > 15 THEN
      at = start
      Fail "This isn't a number: " + n$
    ELSE
      AddStep NUMBER, VAL(n$)
    END IF
  ELSEIF c$ = "(" THEN
    Brackets
  ELSEIF c$ >= "a" AND c$ <= "z" THEN
    FOR i = 1 TO NAMES
      IF MID$(source$, at, LEN(word$(i))) = word$(i) THEN EXIT FOR
    NEXT
    IF i > NAMES THEN
      n$ = ""
      DO WHILE at + LEN(n$) <= LEN(source$)
        l$ = MID$(source$, at + LEN(n$), 1)
        IF l$ < "a" OR l$ > "z" THEN EXIT DO
        n$ = n$ + l$
      LOOP
      Fail "I don't know " + CHR$(34) + n$ + CHR$(34) + ". Try sin, cos, tan, sqrt, abs, exp, ln, log or pi."
    ELSE
      at = at + LEN(word$(i))
      SELECT CASE word$(i)
        CASE "x": AddStep THEX, 0
        CASE "pi": AddStep NUMBER, PI
        CASE "e": AddStep NUMBER, EXP(1#)
        CASE ELSE
          IF Ahead$ <> "(" THEN
            Fail "After " + word$(i) + " comes a bracket, as in " + word$(i) + "(x)."
          ELSE
            Brackets
            AddStep i, 0
          END IF
      END SELECT
    END IF
  ELSEIF c$ = ")" THEN
    Fail "Something is missing before this bracket."
  ELSEIF c$ = "," THEN
    Fail "Write 1.5 with a point, please."
  ELSEIF INSTR("+-*/^", c$) THEN
    Fail "Something is missing before this " + c$
  ELSE
    Fail "I can't read this sign: " + c$
  END IF
END SUB

SUB AddStep (code, amount#)
  IF steps(into) = MOSTSTEPS THEN
    Fail "This formula is too long for me."
  ELSE
    steps(into) = steps(into) + 1
    codeOf(into, steps(into)) = code
    numberOf#(into, steps(into)) = amount#
  END IF
END SUB

FUNCTION Ahead$
  ' The next sign that isn't a space
  DO WHILE MID$(source$, at, 1) = " ": at = at + 1: LOOP
  Ahead$ = MID$(source$, at, 1)
END FUNCTION

SUB Brackets
  depth = depth + 1
  IF depth > 10 THEN Fail "That's too many brackets inside brackets.": EXIT SUB
  at = at + 1
  Sum
  IF problem$ = "" THEN
    IF Ahead$ = ")" THEN
      at = at + 1
    ELSEIF Ahead$ = "" THEN
      Fail "One bracket is still open. Close it with )."
    ELSE
      Leftover
    END IF
  END IF
  depth = depth - 1
END SUB

SUB CountExamples
  RESTORE Examples
  DO
    READ a$
    IF a$ = "" THEN EXIT DO
    READ b$, c$, wide, d$
    examples = examples + 1
  LOOP
END SUB

SUB DrawAll
  ' The grid with its numbers, and then the curves. Stops early for a key.
  VIEW SCREEN (0, TOP)-(639, BOTTOM)
  LINE (0, TOP)-(639, BOTTOM), 0, BF
  VIEW
  COLOR 14: LOCATE 1, 2: PRINT "GRAPHER";
  COLOR 7: LOCATE 1, 11: PRINT LEFT$(caption$ + SPACE$(69), 69);
  ' A step between two lines is 1, 2 or 5, or 10 times as much, and so on
  gap# = 1
  DO WHILE gap# / unit# < 72: gap# = gap# * 10: LOOP
  DO WHILE gap# / unit# > 720: gap# = gap# / 10: LOOP
  IF gap# / 5 / unit# >= 72 THEN
    gap# = gap# / 5
  ELSEIF gap# / 2 / unit# >= 72 THEN
    gap# = gap# / 2
  END IF
  zeroX# = 320 - midX# / unit#
  zeroY# = (TOP + BOTTOM) / 2 + midY# / unit#
  first& = INT((midX# - 320 * unit#) / gap#)
  FOR i& = first& TO first& + 11
    px# = zeroX# + i& * gap# / unit#
    IF px# >= 0 AND px# < 640 THEN LINE (px#, TOP)-(px#, BOTTOM), 1
  NEXT
  first2& = INT((midY# - 200 * unit#) / gap#)
  FOR i& = first2& TO first2& + 9
    py# = zeroY# - i& * gap# / unit#
    IF py# >= TOP AND py# <= BOTTOM THEN LINE (0, py#)-(639, py#), 1
  NEXT
  IF zeroX# >= 0 AND zeroX# < 640 THEN LINE (zeroX#, TOP)-(zeroX#, BOTTOM), 3
  IF zeroY# >= TOP AND zeroY# <= BOTTOM THEN LINE (0, zeroY#)-(639, zeroY#), 3
  ' Numbers go beside the axes, or at the edge if an axis is out of sight
  COLOR 3
  row = 25
  IF zeroY# < TOP THEN
    row = 2
  ELSEIF zeroY# < BOTTOM - 20 THEN
    row = INT(zeroY# + 2) \ 16 + 2
  END IF
  FOR i& = first& TO first& + 11
    a$ = Short$(i& * gap#)
    px# = zeroX# + i& * gap# / unit#
    column = INT(px# / 8 - LEN(a$) / 2 + 1.5)
    IF i& <> 0 AND px# > 8 AND column > 0 AND column + LEN(a$) < 81 THEN LOCATE row, column: PRINT a$;
  NEXT
  FOR i& = first2& TO first2& + 9
    a$ = Short$(i& * gap#)
    py# = zeroY# - i& * gap# / unit#
    column = 1
    IF zeroX# > 639 THEN
      column = 81 - LEN(a$)
    ELSEIF zeroX# > 8 * LEN(a$) + 8 THEN
      column = INT(zeroX# / 8) - LEN(a$)
    END IF
    row = INT(py# / 16) + 1
    IF i& <> 0 AND py# > TOP + 8 AND py# < BOTTOM - 8 THEN LOCATE row, column: PRINT a$;
  NEXT

  FOR c = 1 TO CURVES: ShowFormula c, 0: NEXT
  ShowKeys
  FOR c = 1 TO CURVES
    IF steps(c) > 0 THEN DrawCurve c
    IF early$ <> "" THEN EXIT FOR
  NEXT
  unfinished = early$ <> ""
  patchX(1) = -1: patchX(2) = -1: patchX(3) = -1
  IF tracing THEN MoveTrace 0
END SUB

SUB DrawCurve (c)
  VIEW SCREEN (0, TOP)-(639, BOTTOM)
  center# = (TOP + BOTTOM) / 2
  before = 0
  FOR px = 0 TO 639
    x# = midX# + (px - 320) * unit#
    y# = Value#(c, x#, ok)
    IF ok THEN
      py# = center# - (y# - midY#) / unit#
      IF py# < -2000 THEN py# = -2000
      IF py# > 2400 THEN py# = 2400
      joined = before
      IF joined AND ABS(py# - oldY#) > 8 THEN joined = NOT Jumps(c, x# - unit#, x#)
      IF joined THEN LINE (px - 1, oldY#)-(px, py#), ink(c) ELSE PSET (px, py#), ink(c)
      oldY# = py#
    END IF
    before = ok
    IF px MOD 80 = 79 THEN
      early$ = INKEY$
      IF early$ <> "" THEN EXIT FOR
    END IF
  NEXT
  VIEW
END SUB

SUB EditFormulas (first)
  ' Up and Down go to another formula, Enter is done, Esc leaves it as it was.
  ' After a tap INPUT$ waits for the first key, as phones show their keyboard for that.
  c = first
  old$ = formula$(c)
  spot = LEN(formula$(c)) + 1
  LOCATE 29, 1: PRINT SPACE$(80);
  COLOR 7: LOCATE 30, 1: PRINT SPACE$(79);
  LOCATE 30, 2: PRINT "Enter done   "; CHR$(24); CHR$(25); " another formula   Esc leave it   Delete all for no curve";
  DO
    f$ = formula$(c)
    IF tapped > 0 AND tapped < spot + 6 THEN spot = tapped - 6
    IF spot < 1 THEN spot = 1
    ShowFormula c, spot
    goal = 0
    IF tapped > 0 THEN
      k$ = INPUT$(1): tapped = 0
    ELSE
      DO
        k$ = INKEY$
        IF PEN(0) THEN                  ' Another formula, or done
          k$ = CHR$(13)
          IF PEN(2) > BOTTOM AND PEN(2) < 448 THEN
            goal = PEN(6) - 25: tapped = PEN(7)
            IF goal = c THEN k$ = CHR$(0): spot = LEN(f$) + 1
          END IF
        END IF
      LOOP WHILE k$ = ""
    END IF
    leaving = 0
    SELECT CASE k$
      CASE CHR$(0) + "K": IF spot > 1 THEN spot = spot - 1
      CASE CHR$(0) + "M": IF spot <= LEN(f$) THEN spot = spot + 1
      CASE CHR$(0) + "G": spot = 1
      CASE CHR$(0) + "O": spot = LEN(f$) + 1
      CASE CHR$(0) + "S": formula$(c) = LEFT$(f$, spot - 1) + MID$(f$, spot + 1)
      CASE CHR$(8)
        IF spot > 1 THEN formula$(c) = LEFT$(f$, spot - 2) + MID$(f$, spot): spot = spot - 1
      CASE CHR$(27): formula$(c) = old$: Translate c: EXIT DO
      CASE CHR$(13), CHR$(0) + "H", CHR$(0) + "P": leaving = -1
      CASE " " TO "~"
        IF LEN(f$) < LONGEST THEN
          formula$(c) = LEFT$(f$, spot - 1) + k$ + MID$(f$, spot)
          spot = spot + 1
        END IF
    END SELECT
    IF leaving THEN
      Translate c
      LOCATE 29, 1: PRINT SPACE$(80);
      IF problem$ <> "" THEN    ' Say what's wrong, and put the cursor there
        COLOR 12: LOCATE 29, 2: PRINT LEFT$(problem$, 78);
        spot = badAt
        SOUND 150, 2
      ELSE
        ShowFormula c, 0
        IF k$ = CHR$(13) AND goal = 0 THEN EXIT DO
        IF k$ = CHR$(0) + "H" THEN c = c - 1 ELSE c = c + 1
        IF goal > 0 THEN c = goal
        IF c < 1 THEN c = CURVES
        IF c > CURVES THEN c = 1
        old$ = formula$(c)
        spot = LEN(formula$(c)) + 1
      END IF
    END IF
  LOOP
  caption$ = ""
END SUB

SUB Fail (text$)
  IF problem$ = "" THEN problem$ = text$: badAt = at
END SUB

FUNCTION Jumps (c, x1#, x2#)
  ' Is there a break in the curve between these two? If you halve the distance
  ' again and again, a steep curve gets less high, but a jump doesn't.
  a# = x1#: b# = x2#
  ya# = Value#(c, a#, ok): yb# = Value#(c, b#, ok)
  high# = ABS(yb# - ya#)
  Jumps = 0
  FOR i = 1 TO 12
    m# = (a# + b#) / 2
    ym# = Value#(c, m#, ok)
    IF NOT ok THEN Jumps = -1: EXIT FUNCTION
    IF ABS(ym# - ya#) > ABS(yb# - ym#) THEN b# = m#: yb# = ym# ELSE a# = m#: ya# = ym#
  NEXT
  IF ABS(yb# - ya#) > high# / 4 THEN Jumps = -1
END FUNCTION

SUB Leftover
  ' Something that can't come after a complete part of a formula
  c$ = Ahead$
  IF c$ = ")" THEN
    Fail "There is no bracket for this one to close."
  ELSEIF c$ = "," THEN
    Fail "Write 1.5 with a point, please."
  ELSE
    Fail "I can't read this sign: " + c$
  END IF
END SUB

SUB LoadExample (number1)
  RESTORE Examples
  FOR i = 1 TO number1
    READ formula$(1), formula$(2), formula$(3), wide, caption$
  NEXT
  FOR c = 1 TO CURVES: Translate c: NEXT
  midX# = 0: midY# = 0
  unit# = wide / 640
  tracing = 0
END SUB

SUB MoveTrace (by)
  ' Shows the values at one x, with a ring on each curve
  FOR c = CURVES TO 1 STEP -1
    IF patchX(c) >= 0 THEN PUT (patchX(c), patchY(c)), patch(c * 40), PSET: patchX(c) = -1
  NEXT
  trace# = trace# + by * unit#
  px# = 320 + (trace# - midX#) / unit#
  IF px# < 6 THEN px# = 6
  IF px# > 633 THEN px# = 633
  px = CINT(px#)
  trace# = midX# + (px - 320) * unit#
  FOR c = 1 TO CURVES
    a$ = ""
    IF steps(c) > 0 THEN
      y# = Value#(c, trace#, ok)
      IF ok THEN a$ = "= " + Short$(y#) ELSE a$ = "= nothing here"
      py# = (TOP + BOTTOM) / 2 - (y# - midY#) / unit#
      IF ok AND py# > TOP + 5 AND py# < BOTTOM - 5 THEN
        patchX(c) = px - 4: patchY(c) = INT(py#) - 4
        GET (patchX(c), patchY(c))-(patchX(c) + 8, patchY(c) + 8), patch(c * 40)
        CIRCLE (px, INT(py#)), 4, 15
      END IF
    END IF
    COLOR 15: LOCATE 25 + c, 60: PRINT LEFT$(a$ + SPACE$(20), 20);
  NEXT
  COLOR 15: LOCATE 29, 2: PRINT LEFT$("At x = " + Short$(trace#) + SPACE$(40), 40);
END SUB

SUB Powers
  ' a ^ b. What comes first here is worked out first, so -x^2 is -(x^2)
  Atom
  IF problem$ = "" AND Ahead$ = "^" THEN
    at = at + 1
    Signed
    AddStep POWER, 0
  END IF
END SUB

SUB Products
  Signed
  DO WHILE problem$ = ""
    c$ = Ahead$
    IF c$ = "*" OR c$ = "/" THEN
      at = at + 1
      Signed
      IF c$ = "*" THEN AddStep TIMES, 0 ELSE AddStep OVER, 0
    ELSEIF c$ <> "" AND INSTR("(.0123456789abcdefghijklmnopqrstuvwxyz", c$) > 0 THEN
      Powers                    ' 2x means 2*x
      AddStep TIMES, 0
    ELSE
      EXIT DO
    END IF
  LOOP
END SUB

FUNCTION Short$ (v#)
  ' A number with at most six digits that matter
  IF ABS(v#) < 1D-30 THEN Short$ = "0": EXIT FUNCTION
  tens# = 10# ^ (INT(LOG(ABS(v#)) / LOG(10#)) - 5)
  a$ = LTRIM$(STR$(CSNG(INT(v# / tens# + .5) * tens#)))
  IF LEFT$(a$, 1) = "." THEN a$ = "0" + a$
  IF LEFT$(a$, 2) = "-." THEN a$ = "-0" + MID$(a$, 2)
  Short$ = a$
END FUNCTION

SUB ShowFormula (c, spot)
  ' With spot above 0, the cursor is there
  COLOR ink(c): LOCATE 25 + c, 2
  PRINT "y"; LTRIM$(STR$(c)); " = "; LEFT$(formula$(c) + SPACE$(73), 73);
  y = (24 + c) * 16 + 15
  LINE (0, y)-(639, y), 0
  IF spot > 0 THEN LINE ((spot + 5) * 8, y)-STEP(7, 0), 15: LINE ((spot + 5) * 8, y - 1)-STEP(7, 0), 15
END SUB

SUB ShowKeys
  COLOR 7: LOCATE 29, 1: PRINT SPACE$(80);
  LOCATE 30, 1: PRINT SPACE$(79);
  LOCATE 30, 2
  PRINT "Enter formula  Space example  "; CHR$(24); CHR$(25); CHR$(27); CHR$(26);
  IF tracing THEN PRINT " move  T stop"; ELSE PRINT " move  T trace";
  PRINT "  + - zoom  0 reset  Esc end";
END SUB

SUB Signed
  c$ = Ahead$
  IF c$ = "-" THEN
    at = at + 1
    depth = depth + 1
    IF depth > 10 THEN Fail "That's too many signs.": EXIT SUB
    Signed
    depth = depth - 1
    AddStep NEGATE, 0
  ELSE
    IF c$ = "+" THEN at = at + 1
    Powers
  END IF
END SUB

SUB Sum
  Products
  DO WHILE problem$ = ""
    c$ = Ahead$
    IF c$ <> "+" AND c$ <> "-" THEN EXIT DO
    at = at + 1
    Products
    IF c$ = "+" THEN AddStep PLUS, 0 ELSE AddStep MINUS, 0
  LOOP
END SUB

FUNCTION Tap$
  ' The key that does what somebody has tapped. On the graph it shows the values
  ' under the finger as long as that is there.
  Tap$ = "TAP"
  IF PEN(2) > 447 THEN                  ' The words in the last line
    column = PEN(7)
    IF tracing AND column > 48 THEN column = column - 1
    SELECT CASE column
      CASE IS < 16: Tap$ = CHR$(13): tapped = 80
      CASE 16 TO 30: Tap$ = " "
      CASE 42 TO 50: Tap$ = "T"
      CASE 51 TO 54: Tap$ = "+"
      CASE 55 TO 60: Tap$ = "-"
      CASE 61 TO 69: Tap$ = "0"
    END SELECT
  ELSEIF PEN(2) > BOTTOM THEN
    Tap$ = CHR$(PEN(6) + 23)            ' 1, 2 or 3 for the formula in this line
    tapped = PEN(7)
  ELSE
    lastX = -1
    DO
      held = PEN(3)
      IF PEN(4) <> lastX THEN
        lastX = PEN(4)
        trace# = midX# + (lastX - 320) * unit#
        MoveTrace 0
      END IF
    LOOP WHILE held
  END IF
END FUNCTION

SUB Translate (c)
  ' Reads formula c. If that goes wrong, problem$ says why.
  source$ = LCASE$(formula$(c))
  at = 1
  into = c
  depth = 0
  problem$ = ""
  steps(c) = 0
  IF LTRIM$(source$) = "" THEN formula$(c) = "": EXIT SUB
  i = INSTR(source$, "=")       ' "y = 2x" is fine as well
  IF i > 0 THEN
    IF Ahead$ = "y" OR Ahead$ = "f" THEN at = i + 1 ELSE at = i: Fail "I can only draw y = something with x."
  END IF
  IF problem$ = "" THEN Sum
  IF problem$ = "" AND Ahead$ <> "" THEN Leftover
  IF problem$ <> "" THEN steps(c) = 0
END SUB

FUNCTION Value# (c, x#, ok)
  ' Works out formula c at x. ok is 0 if there is no answer, as for 1/0.
  ok = 0
  n = 0
  FOR i = 1 TO steps(c)
    code = codeOf(c, i)
    IF code = THEX THEN
      n = n + 1: pile#(n) = x#
    ELSEIF code = NUMBER THEN
      n = n + 1: pile#(n) = numberOf#(c, i)
    ELSEIF code <= FUNCTIONS THEN
      a# = pile#(n)
      SELECT CASE word$(code)
        CASE "sin": a# = SIN(a#)
        CASE "cos": a# = COS(a#)
        CASE "tan": IF ABS(COS(a#)) < 1D-14 THEN EXIT FUNCTION ELSE a# = TAN(a#)
        CASE "sqrt", "sqr": IF a# < 0 THEN EXIT FUNCTION ELSE a# = SQR(a#)
        CASE "cbrt": a# = SGN(a#) * ABS(a#) ^ (1# / 3)
        CASE "abs": a# = ABS(a#)
        CASE "exp": IF a# > 230 THEN EXIT FUNCTION ELSE IF a# < -230 THEN a# = 0 ELSE a# = EXP(a#)
        CASE "ln": IF a# <= 0 THEN EXIT FUNCTION ELSE a# = LOG(a#)
        CASE "log": IF a# <= 0 THEN EXIT FUNCTION ELSE a# = LOG(a#) / LOG(10#)
        CASE "int": a# = INT(a#)
        CASE "sgn": a# = SGN(a#)
        CASE "atan": a# = ATN(a#)
        CASE "asin", "acos"
          IF ABS(a#) > 1 THEN EXIT FUNCTION
          IF ABS(a#) = 1 THEN a# = a# * PI / 2 ELSE a# = ATN(a# / SQR(1 - a# * a#))
          IF word$(code) = "acos" THEN a# = PI / 2 - a#
        CASE "sinh", "cosh", "tanh"
          IF ABS(a#) > 230 THEN
            IF word$(code) <> "tanh" THEN EXIT FUNCTION
            a# = SGN(a#)
          ELSE
            up# = EXP(a#): down# = 1 / up#
            IF word$(code) = "sinh" THEN a# = (up# - down#) / 2
            IF word$(code) = "cosh" THEN a# = (up# + down#) / 2
            IF word$(code) = "tanh" THEN a# = (up# - down#) / (up# + down#)
          END IF
      END SELECT
      pile#(n) = a#
    ELSEIF code = NEGATE THEN
      pile#(n) = -pile#(n)
    ELSE                        ' The others take two numbers and leave one
      b# = pile#(n): n = n - 1: a# = pile#(n)
      SELECT CASE code
        CASE PLUS: a# = a# + b#
        CASE MINUS: a# = a# - b#
        CASE TIMES: a# = a# * b#
        CASE OVER: IF ABS(b#) < 1D-100 THEN EXIT FUNCTION ELSE a# = a# / b#
        CASE POWER
          IF a# = 0 THEN
            IF b# < 0 THEN EXIT FUNCTION
            IF b# = 0 THEN a# = 1
          ELSEIF b# * LOG(ABS(a#)) > 230 THEN
            EXIT FUNCTION
          ELSEIF b# * LOG(ABS(a#)) < -230 THEN
            a# = 0
          ELSEIF a# > 0 THEN
            a# = a# ^ b#
          ELSEIF b# <> INT(b#) THEN
            EXIT FUNCTION       ' Such as the square root of -1
          ELSE
            IF b# / 2 = INT(b# / 2) THEN a# = ABS(a#) ^ b# ELSE a# = -(ABS(a#) ^ b#)
          END IF
      END SELECT
      pile#(n) = a#
    END IF
    IF ABS(pile#(n)) > 1D+100 THEN EXIT FUNCTION
  NEXT
  Value# = pile#(1)
  ok = -1
END FUNCTION
