' Title: Calculator
' Kind: Tools
' About: Works out whole expressions and keeps them on a paper roll.
' Keys: Type an expression and press Enter. Up brings old ones back. F2 M+, F3 M-, F4 MC. Esc ends.
' Touch: Tap a result to use it again, or a function to type it. The keys below can be tapped, too. Buttons: keyboard
DEFINT A-Z

' Things to try: other colours, a longer roll, or a function of your own in
' FUNCTION Named# at the end of the program.
CONST PAPER = 7, INK = 0, ANSWER = 1       ' The colours of the paper roll
CONST DESK = 1, LINES = 11, BAR = 3        ' The colours around it
CONST MAXROLL = 200                        ' How many results the roll keeps
CONST ROLLTOP = 4, ROLLROWS = 16, ROLLWIDE = 48
CONST MAXTYPED = 70                        ' The longest expression
CONST PI = 3.141592653589793#

DIM SHARED asked$(MAXROLL), found$(MAXROLL), rolls   ' The roll
DIM SHARED value#(26), known(26)           ' The memories, one for each letter
DIM SHARED ans#, degrees                   ' The last result; degrees or radians
DIM SHARED draw!                           ' Where the numbers of rnd come from
DIM SHARED src$, at, nest                  ' What is worked out, and how far
DIM SHARED bad$, wasPercent                ' What is wrong with it, if anything

ON ERROR GOTO MathError
degrees = -1: draw! = TIMER
SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click arrives as the touch of a light pen
DrawDesk

' Two examples, so that the roll doesn't start empty
Enter "sqrt(3^2 + 4^2)"
Enter "80 + 20%"

typed$ = "": cur = 1: old = rolls + 1
message$ = "Type something like  2 * (3 + 4)  and press Enter."
DO
  ShowTyped typed$, message$
  message$ = ""
  LOCATE 22, 5 + cur, 1
  DO
    IF ahead$ <> "" THEN                   ' What a tap has put here comes as if it were typed
      k$ = LEFT$(ahead$, 1): ahead$ = MID$(ahead$, 2)
    ELSE
      k$ = INKEY$
      IF PEN(0) THEN TapKey k$, ahead$, typed$, old, cur
    END IF
  LOOP WHILE k$ = ""
  LOCATE , , 0

  SELECT CASE k$
  CASE CHR$(13)
    IF LTRIM$(typed$) <> "" THEN
      Enter typed$
      IF bad$ = "" THEN
        typed$ = "": cur = 1: old = rolls + 1
        SOUND 1400, .4
      ELSE
        message$ = bad$
        IF at > 0 AND at <= LEN(typed$) + 1 THEN cur = at
        SOUND 180, 2
      END IF
    END IF
  CASE CHR$(27)
    IF typed$ = "" THEN EXIT DO
    typed$ = "": cur = 1: old = rolls + 1
  CASE CHR$(8)
    IF cur > 1 THEN
      typed$ = LEFT$(typed$, cur - 2) + MID$(typed$, cur)
      cur = cur - 1
    END IF
  CASE CHR$(0) + "S"                       ' Delete
    typed$ = LEFT$(typed$, cur - 1) + MID$(typed$, cur + 1)
  CASE CHR$(0) + "K"                       ' Left
    IF cur > 1 THEN cur = cur - 1
  CASE CHR$(0) + "M"                       ' Right
    IF cur <= LEN(typed$) THEN cur = cur + 1
  CASE CHR$(0) + "G"                       ' Home
    cur = 1
  CASE CHR$(0) + "O"                       ' End
    cur = LEN(typed$) + 1
  CASE CHR$(0) + "H"                       ' Up: an earlier expression
    IF old > 1 THEN old = old - 1: typed$ = asked$(old): cur = LEN(typed$) + 1
  CASE CHR$(0) + "P"                       ' Down: a later one
    IF old < rolls THEN
      old = old + 1: typed$ = asked$(old)
    ELSE
      old = rolls + 1: typed$ = ""
    END IF
    cur = LEN(typed$) + 1
  CASE CHR$(0) + "<"                       ' F2
    Remember 1: message$ = "Added " + Show$(ans#) + " to M."
  CASE CHR$(0) + "="                       ' F3
    Remember -1: message$ = "Took " + Show$(ans#) + " off M."
  CASE CHR$(0) + ">"                       ' F4
    value#(13) = 0: known(13) = 0: DrawPanel
    message$ = "M is empty."
  CASE CHR$(0) + "A"                       ' F7
    degrees = NOT degrees: DrawPanel
  CASE " " TO "~"
    IF LEN(typed$) < MAXTYPED THEN
      ' An operator on an empty line goes on with the last result
      IF typed$ = "" AND INSTR("+*/^", k$) > 0 THEN typed$ = "ans ": cur = 5
      typed$ = LEFT$(typed$, cur - 1) + k$ + MID$(typed$, cur)
      cur = cur + 1
    ELSE
      BEEP
    END IF
  END SELECT
LOOP

COLOR 7, 0: CLS
PRINT "The last result was "; Show$(ans#)
END

MathError:
  bad$ = "That number is too large for me."
  RESUME NEXT

' A frame of thin lines
SUB Box (top, lft, bottom, rght)
  LOCATE top, lft
  PRINT CHR$(218); STRING$(rght - lft - 1, 196); CHR$(191);
  FOR row = top + 1 TO bottom - 1
    LOCATE row, lft: PRINT CHR$(179);
    LOCATE row, rght: PRINT CHR$(179);
  NEXT
  LOCATE bottom, lft
  PRINT CHR$(192); STRING$(rght - lft - 1, 196); CHR$(217);
END SUB

SUB DrawDesk
  COLOR 7, DESK: CLS
  COLOR 0, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "CALC";
  LOCATE 1, 28: PRINT "Whole expressions at once";
  COLOR LINES, DESK
  Box 3, 1, 20, 52
  LOCATE 3, 4: PRINT " Paper roll ";
  Box 3, 54, 20, 80
  LOCATE 3, 57: PRINT " Memory ";
  Box 21, 1, 23, 80
  KeyLine "~Enter~ work it out  ~Up~ earlier ones  ~F2~ M+  ~F3~ M-  ~F4~ MC  ~F7~ deg/rad  ~Esc~ end"
  DrawRoll
  DrawPanel
END SUB

' The memories that are in use, and what the calculator knows
SUB DrawPanel
  FOR row = 4 TO 19
    COLOR 7, DESK: LOCATE row, 55: PRINT SPACE$(25);
  NEXT
  row = 4
  ShowMemory row, "ans", ans#
  FOR i = 1 TO 26
    IF known(i) AND row <= 8 THEN ShowMemory row, CHR$(96 + i), value#(i)
  NEXT
  IF row = 5 THEN
    COLOR 7, DESK
    LOCATE 6, 56: PRINT "Type  r = 5  to keep a";
    LOCATE 7, 56: PRINT "number in a letter.";
  END IF
  COLOR LINES, DESK
  LOCATE 9, 54: PRINT CHR$(195); STRING$(25, 196); CHR$(180);
  LOCATE 9, 57: PRINT " It knows ";
  COLOR 15
  LOCATE 10, 56: PRINT "+ - * / ^ ( )";
  LOCATE 11, 56: PRINT "\ mod";
  LOCATE 12, 56: PRINT "5!  20%  20% of 60";
  LOCATE 13, 56: PRINT "sqrt abs int round";
  LOCATE 14, 56: PRINT "sin cos tan";
  LOCATE 15, 56: PRINT "asin acos atan";
  LOCATE 16, 56: PRINT "ln log exp";
  LOCATE 17, 56: PRINT "pi e ans rnd";
  COLOR 7
  LOCATE 11, 62: PRINT "whole division";
  LOCATE 19, 56: PRINT "Angles in ";
  COLOR 14
  IF degrees THEN PRINT "degrees";  ELSE PRINT "radians";
END SUB

' The newest results, as many as the paper has room for
SUB DrawRoll
  COLOR INK, PAPER
  first = rolls - ROLLROWS \ 2 + 1
  row = ROLLTOP
  FOR i = first TO rolls
    LOCATE row, 2: PRINT SPACE$(ROLLWIDE + 2);
    LOCATE row + 1, 2: PRINT SPACE$(ROLLWIDE + 2);
    IF i > 0 THEN
      t$ = asked$(i)
      IF LEN(t$) > ROLLWIDE THEN t$ = LEFT$(t$, ROLLWIDE - 3) + "..."
      COLOR INK: LOCATE row, 3: PRINT t$;
      t$ = "= " + found$(i)
      COLOR ANSWER: LOCATE row + 1, 3 + ROLLWIDE - LEN(t$): PRINT t$;
    END IF
    row = row + 2
  NEXT
END SUB

' Works out a line for good: its result goes on the roll
SUB Enter (t$)
  word$ = LCASE$(LTRIM$(RTRIM$(t$)))
  bad$ = "": at = 0
  SELECT CASE word$
  CASE "deg": degrees = -1: DrawPanel: EXIT SUB
  CASE "rad": degrees = 0: DrawPanel: EXIT SUB
  CASE "clear": rolls = 0: DrawRoll: EXIT SUB
  END SELECT
  WorkOut t$, r#, letter
  IF bad$ <> "" THEN EXIT SUB
  ans# = r#: draw! = draw! + 1
  IF letter > 0 THEN value#(letter) = r#: known(letter) = -1
  IF rolls = MAXROLL THEN                  ' Full: the oldest goes
    FOR i = 1 TO MAXROLL - 1
      asked$(i) = asked$(i + 1): found$(i) = found$(i + 1)
    NEXT
    rolls = rolls - 1
  END IF
  rolls = rolls + 1
  asked$(rolls) = LTRIM$(RTRIM$(t$)): found$(rolls) = Show$(r#)
  DrawRoll
  DrawPanel
END SUB

' Works out what is at the place AT, as long as its operators bind at least as
' tightly as LEVEL: 1 is + and -, 2 is * and /, 3 is a minus sign and 4 is ^.
FUNCTION Expr# (level)
  a# = Primary#
  DO WHILE bad$ = ""
    SkipSpaces
    size = 1
    op$ = MID$(src$, at, 1)
    SELECT CASE op$
    CASE "+", "-": rank = 1
    CASE "*", "/", "\": rank = 2
    CASE "^": rank = 4
    CASE "a" TO "z", "("
      rank = 2: size = 0: op$ = "*"        ' 2 pi and 3(4+5) need no sign
      IF MID$(src$, at, 3) = "mod" THEN op$ = "mod": size = 3
      IF MID$(src$, at, 3) = "of " THEN size = 2
    CASE ELSE: rank = 0
    END SELECT
    IF rank = 0 OR rank < level THEN EXIT DO
    at = at + size
    IF op$ = "^" THEN b# = Expr#(rank) ELSE b# = Expr#(rank + 1)
    IF bad$ <> "" THEN EXIT DO
    SELECT CASE op$
    CASE "+", "-"
      IF wasPercent THEN b# = a# * b#      ' 80 + 20% means 20% of the 80
      IF op$ = "+" THEN a# = a# + b# ELSE a# = a# - b#
    CASE "*": a# = a# * b#
    CASE "^": a# = Raise#(a#, b#)
    CASE ELSE
      IF b# = 0 THEN
        bad$ = "Nobody can divide by zero."
      ELSEIF op$ = "/" THEN
        a# = a# / b#
      ELSEIF op$ = "\" THEN
        a# = FIX(a# / b#)
      ELSE
        a# = a# - b# * INT(a# / b#)
      END IF
    END SELECT
    wasPercent = 0
  LOOP
  Expr# = a#
END FUNCTION

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyLine (t$)
  COLOR 0, BAR: LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  bright = 0
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
      IF bright THEN COLOR 15 ELSE COLOR 0
    ELSE
      PRINT c$;
    END IF
  NEXT
END SUB

' What a name stands for: a number, a memory, or a function with its argument
FUNCTION Named# (word$)
  Named# = 0
  turn# = 1
  IF degrees THEN turn# = PI / 180
  SELECT CASE word$
  CASE "pi": Named# = PI: EXIT FUNCTION
  CASE "e": Named# = EXP(1#): EXIT FUNCTION
  CASE "ans": Named# = ans#: EXIT FUNCTION
  CASE "rnd": Named# = RND: EXIT FUNCTION
  CASE "a" TO "z"
    IF LEN(word$) = 1 THEN
      i = ASC(word$) - 96
      IF known(i) = 0 THEN bad$ = "There is nothing in " + word$ + " yet. Type " + word$ + " = 5, say."
      Named# = value#(i)
      EXIT FUNCTION
    END IF
  END SELECT
  IF INSTR(" sqrt sqr abs int round sin cos tan asin acos atan ln log exp ", " " + word$ + " ") = 0 THEN
    at = at - LEN(word$)
    bad$ = "I don't know the word " + word$ + "."
    EXIT FUNCTION
  END IF

  SkipSpaces
  IF MID$(src$, at, 1) = "(" THEN x# = Simple# ELSE x# = Expr#(3)
  IF bad$ <> "" THEN EXIT FUNCTION
  SELECT CASE word$
  CASE "sqrt", "sqr"
    IF x# < 0 THEN bad$ = "A number below zero has no square root." ELSE r# = SQR(x#)
  CASE "abs": r# = ABS(x#)
  CASE "int": r# = INT(x#)
  CASE "round": r# = INT(x# + .5#)
  CASE "sin": r# = Neat#(SIN(x# * turn#))
  CASE "cos": r# = Neat#(COS(x# * turn#))
  CASE "tan"
    IF Neat#(COS(x# * turn#)) = 0 THEN bad$ = "The tangent has no end there." ELSE r# = Neat#(TAN(x# * turn#))
  CASE "asin", "acos"
    IF ABS(x#) > 1 THEN
      bad$ = "Only numbers from -1 to 1 have that angle."
    ELSEIF ABS(x#) = 1 THEN
      r# = x# * PI / 2
    ELSE
      r# = ATN(x# / SQR(1 - x# * x#))
    END IF
    IF word$ = "acos" THEN r# = PI / 2 - r#
    r# = r# / turn#
  CASE "atan": r# = ATN(x#) / turn#
  CASE "ln", "log"
    IF x# <= 0 THEN
      bad$ = "Only numbers above zero have a logarithm."
    ELSE
      r# = LOG(x#)
      IF word$ = "log" THEN r# = r# / LOG(10#)
    END IF
  CASE "exp": r# = EXP(x#)
  END SELECT
  Named# = r#
END FUNCTION

' SIN(PI) comes out as a tiny number and not as zero. This helps.
FUNCTION Neat# (x#)
  IF ABS(x#) < 1D-14 THEN Neat# = 0 ELSE Neat# = x#
END FUNCTION

' A number, name or bracket, with the signs that go before and after it
FUNCTION Primary#
  SkipSpaces
  wasPercent = 0
  c$ = MID$(src$, at, 1)
  IF c$ = "-" OR c$ = "+" THEN
    at = at + 1
    x# = Expr#(3)
    IF c$ = "-" THEN x# = -x#
    Primary# = x#
    EXIT FUNCTION
  END IF
  x# = Simple#
  DO WHILE bad$ = ""
    SkipSpaces
    c$ = MID$(src$, at, 1)
    IF c$ = "%" THEN
      x# = x# / 100: wasPercent = -1
    ELSEIF c$ = "!" THEN
      IF x# < 0 OR x# > 170 OR x# <> INT(x#) THEN
        bad$ = "! needs a whole number from 0 to 170."
      ELSE
        n = x#: x# = 1
        FOR i = 2 TO n: x# = x# * i: NEXT
      END IF
      wasPercent = 0
    ELSE
      EXIT DO
    END IF
    at = at + 1
  LOOP
  Primary# = x#
END FUNCTION

' A power, with the cases that have no answer
FUNCTION Raise# (a#, b#)
  Raise# = 0
  IF a# = 0 AND b# < 0 THEN
    bad$ = "Nobody can divide by zero."
  ELSEIF a# < 0 AND b# <> INT(b#) THEN
    bad$ = "A number below zero has no such power."
  ELSE
    Raise# = a# ^ b#
  END IF
END FUNCTION

' M+ and M-: adds the last result to the memory M, or takes it off
SUB Remember (sign)
  value#(13) = value#(13) + sign * ans#
  known(13) = -1
  DrawPanel
END SUB

' A number as people write it: 0.5 and not .5, and no more digits than are right
FUNCTION Show$ (x#)
  y# = x#
  IF y# <> 0 THEN
    e = INT(LOG(ABS(y#)) / LOG(10#))
    IF e >= -7 AND e <= 13 THEN
      scale# = 10# ^ (13 - e)
      y# = SGN(y#) * INT(ABS(y#) * scale# + .5#) / scale#
    END IF
  END IF
  t$ = LTRIM$(STR$(y#))
  IF LEFT$(t$, 1) = "." THEN t$ = "0" + t$
  IF LEFT$(t$, 2) = "-." THEN t$ = "-0" + MID$(t$, 2)
  i = INSTR(t$, "D")
  IF i > 0 THEN MID$(t$, i, 1) = "E"
  Show$ = t$
END FUNCTION

SUB ShowMemory (row, label$, x#)
  COLOR 14, DESK: LOCATE row, 56: PRINT label$;
  t$ = Show$(x#)
  COLOR 15: LOCATE row, 79 - LEN(t$): PRINT t$;
  row = row + 1
END SUB

' Whether a bright letter stands at a place of the screen
FUNCTION Shines (row, col)
  Shines = (SCREEN(row, col) <> 32 AND (SCREEN(row, col, 1) AND 15) > 13)
END FUNCTION

' The line that is being typed, and what it comes to so far
SUB ShowTyped (t$, message$)
  COLOR LINES, DESK
  LOCATE 21, 1: PRINT CHR$(218); STRING$(78, 196); CHR$(191);
  COLOR 15, 0
  LOCATE 22, 2: PRINT SPACE$(78);
  COLOR 14: LOCATE 22, 3: PRINT CHR$(16);
  COLOR 15: LOCATE 22, 6: PRINT t$;
  COLOR 7, DESK: LOCATE 24, 1: PRINT SPACE$(80);
  IF message$ <> "" THEN
    COLOR 14: LOCATE 24, 6: PRINT message$;
  ELSEIF LTRIM$(t$) <> "" THEN
    WorkOut t$, r#, letter
    IF bad$ = "" THEN COLOR 10: LOCATE 24, 6: PRINT "= "; Show$(r#);
  END IF
  COLOR 15, 0
END SUB

' A number, a name, or something in brackets
FUNCTION Simple#
  Simple# = 0
  SkipSpaces
  c$ = MID$(src$, at, 1)
  SELECT CASE c$
  CASE ""
    bad$ = "Something is missing at the end."
  CASE "("
    nest = nest + 1
    IF nest > 20 THEN bad$ = "That's too many brackets inside each other.": EXIT FUNCTION
    at = at + 1
    Simple# = Expr#(1)
    wasPercent = 0
    nest = nest - 1
    SkipSpaces
    IF bad$ = "" THEN
      IF MID$(src$, at, 1) = ")" THEN
        at = at + 1
      ELSEIF at <= LEN(src$) THEN          ' At the end it may be left out
        bad$ = "I expected + - * / or ) here."
      END IF
    END IF
  CASE "0" TO "9", "."
    first = at
    DO WHILE INSTR("0123456789.", MID$(src$, at, 1)) > 0 AND at <= LEN(src$)
      IF MID$(src$, at, 1) = "." THEN dots = dots + 1
      at = at + 1
    LOOP
    IF MID$(src$, at, 1) = "e" THEN        ' 2e6 is two million
      n = at + 1
      IF INSTR("+-", MID$(src$, n, 1)) > 0 AND n < LEN(src$) THEN n = n + 1
      IF MID$(src$, n, 1) >= "0" AND MID$(src$, n, 1) <= "9" THEN
        at = n
        DO WHILE MID$(src$, at, 1) >= "0" AND MID$(src$, at, 1) <= "9": at = at + 1: LOOP
        IF at - n > 4 OR VAL(MID$(src$, n, at - n)) > 300 THEN bad$ = "That number is too large for me."
      END IF
    END IF
    t$ = MID$(src$, first, at - first)
    IF dots > 1 OR t$ = "." THEN bad$ = "That number has a point too many."
    IF bad$ = "" THEN Simple# = VAL(t$)
  CASE "a" TO "z"
    first = at
    DO WHILE MID$(src$, at, 1) >= "a" AND MID$(src$, at, 1) <= "z": at = at + 1: LOOP
    Simple# = Named#(MID$(src$, first, at - first))
  CASE ")"
    bad$ = "There is nothing before this bracket."
  CASE ELSE
    bad$ = "A number should come here, not " + c$
  END SELECT
END FUNCTION

SUB SkipSpaces
  DO WHILE MID$(src$, at, 1) = " ": at = at + 1: LOOP
END SUB

' What a tap does: K$ becomes a key, or AHEAD$ something that is to be typed
SUB TapKey (k$, ahead$, typed$, old, cur)
  row = PEN(6): col = PEN(7)
  IF row >= 24 THEN                        ' A key at the bottom
    w$ = WordAt$(25, col, 2)
    SELECT CASE w$
    CASE "Enter": k$ = CHR$(13)
    CASE "Up": k$ = CHR$(0) + "H"
    CASE "F2", "F3", "F4", "F7": k$ = CHR$(0) + CHR$(58 + VAL(MID$(w$, 2)))
    END SELECT
  ELSEIF row > 20 THEN                     ' The line that is typed: the cursor goes there
    cur = col - 5
    IF cur < 1 THEN cur = 1
    IF cur > LEN(typed$) + 1 THEN cur = LEN(typed$) + 1
    k$ = CHR$(0)
  ELSEIF col < 53 THEN                     ' The roll: an old line comes back, or its result goes into the new one
    n = rolls - ROLLROWS \ 2 + 1 + (row - ROLLTOP) \ 2
    IF row < ROLLTOP OR n < 1 OR n > rolls THEN EXIT SUB
    back = (typed$ = "")
    IF old <= rolls THEN back = back OR (typed$ = asked$(old))
    IF back THEN old = n + 1: k$ = CHR$(0) + "H" ELSE ahead$ = found$(n)
  ELSEIF row > 17 THEN
    k$ = CHR$(0) + "A"                     ' The angles
  ELSEIF row < 9 THEN
    ahead$ = WordAt$(row, 58, 56)          ' A memory
  ELSE
    ahead$ = WordAt$(row, col, 56)
    IF row > 12 AND row < 17 AND ahead$ <> "" THEN ahead$ = ahead$ + "("
  END IF
END SUB

' The bright word at a place of the screen, or the next one to the left as far as column LFT
FUNCTION WordAt$ (row, col, lft)
  c = col
  DO UNTIL Shines(row, c)
    c = c - 1
    IF c < lft THEN EXIT FUNCTION
  LOOP
  DO WHILE Shines(row, c - 1): c = c - 1: LOOP
  DO WHILE Shines(row, c): w$ = w$ + CHR$(SCREEN(row, c)): c = c + 1: LOOP
  WordAt$ = w$
END FUNCTION

' Works out a line. LETTER is the memory that it goes to, as in r = 5, or 0.
' If something is wrong, BAD$ says what, and AT is where.
SUB WorkOut (t$, r#, letter)
  src$ = LCASE$(t$): at = 1: nest = 0: bad$ = "": letter = 0
  x! = RND(-draw!)                         ' So that rnd is the same below the line and on the roll
  SkipSpaces
  c$ = MID$(src$, at, 1)
  IF c$ >= "a" AND c$ <= "z" AND LEFT$(LTRIM$(MID$(src$, at + 1)), 1) = "=" THEN
    IF c$ = "e" THEN bad$ = "e is a number already. Take another letter.": EXIT SUB
    letter = ASC(c$) - 96
    at = INSTR(src$, "=") + 1
  END IF
  r# = Expr#(1)
  SkipSpaces
  IF bad$ = "" AND at <= LEN(src$) THEN
    IF MID$(src$, at, 1) = ")" THEN
      bad$ = "This bracket was never opened."
    ELSE
      bad$ = "I expected + - * / or the end here."
    END IF
  END IF
END SUB
