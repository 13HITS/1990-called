' Title: To-Do List
' Kind: Tools
' About: Your tasks, sorted by importance and kept in a file.
' Keys: Up, Down. Space: done. Left, Right: importance. Enter: new. E: edit. D: delete. C: clear done. Esc ends.
' Touch: Tap a task when it is done, or its ! to change that. Hold it to choose it for the words in the last line.
DEFINT A-Z

' Things to try: other colours for the priorities, or a fourth one.
CONST FILE$ = "TODO.TXT"
CONST MAXTASKS = 200, WIDEST = 56          ' How many tasks, and how long
CONST TOPROW = 6, ROWS = 16                ' Where the list is
CONST BAR = 4, MARKED = 1                  ' Colours of the bars and the cursor

DIM SHARED what$(MAXTASKS), weight(MAXTASKS), done(MAXTASKS), added$(MAXTASKS)
DIM SHARED tasks, chosen, first            ' First is the task at the top
DIM SHARED weightName$(3), tint(3)
DIM SHARED problem

weightName$(1) = "!  ": tint(1) = 11       ' Not important
weightName$(2) = "!! ": tint(2) = 14
weightName$(3) = "!!!": tint(3) = 12       ' Very important

ON ERROR GOTO Trouble
SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click, as a light pen
LoadTasks
chosen = 1: first = 1
SortTasks
DrawDesk
DO
  ShowTasks
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = Tap$
  LOOP WHILE k$ = ""
  changed = -1: stay = 0
  SELECT CASE UCASE$(k$)
  CASE CHR$(0) + "H": chosen = chosen - 1: changed = 0
  CASE CHR$(0) + "P": chosen = chosen + 1: changed = 0
  CASE CHR$(0) + "I": chosen = chosen - ROWS: changed = 0
  CASE CHR$(0) + "Q": chosen = chosen + ROWS: changed = 0
  CASE CHR$(0) + "G": chosen = 1: changed = 0
  CASE CHR$(0) + "O": chosen = tasks: changed = 0
  CASE CHR$(0) + "M"                       ' Right: more important
    IF tasks > 0 THEN IF weight(chosen) < 3 THEN weight(chosen) = weight(chosen) + 1
  CASE CHR$(0) + "K"                       ' Left: less important
    IF tasks > 0 THEN IF weight(chosen) > 1 THEN weight(chosen) = weight(chosen) - 1
  CASE "TAP!"                              ' One more ! or, after three, just one
    IF tasks > 0 THEN weight(chosen) = weight(chosen) MOD 3 + 1
  CASE " "
    IF tasks > 0 THEN
      done(chosen) = 1 - done(chosen)
      IF done(chosen) THEN PLAY "MB T255 O4 L16 C E G": stay = chosen ELSE SOUND 300, 1
    END IF
  CASE CHR$(13), "A", "N"
    IF tasks = MAXTASKS THEN
      Say "The list is full. First do some of it!"
    ELSE
      t$ = Ask$("New task:", "")
      IF t$ <> "" THEN AddTask t$, 2: chosen = tasks
    END IF
  CASE "E"
    IF tasks > 0 THEN
      t$ = Ask$("Change:", RTRIM$(what$(chosen)))
      IF t$ <> "" THEN what$(chosen) = t$
    END IF
  CASE "D", CHR$(0) + "S"
    IF tasks > 0 THEN
      IF Sure("Delete this task?") THEN RemoveTask chosen
    END IF
  CASE "C"
    n = CountDone
    IF n > 0 THEN
      IF Sure("Delete the" + STR$(n) + " that are done?") THEN
        FOR i = tasks TO 1 STEP -1
          IF done(i) THEN RemoveTask i
        NEXT
      END IF
    END IF
  CASE CHR$(27): EXIT DO
  CASE ELSE: changed = 0
  END SELECT
  IF changed THEN SortTasks: SaveTasks
  IF stay > 0 THEN chosen = stay           ' On to what isn't done yet
  IF chosen > tasks THEN chosen = tasks
  IF chosen < 1 THEN chosen = 1
LOOP
COLOR 7, 0: CLS
n = tasks - CountDone
IF n = 0 THEN PRINT "Everything is done!" ELSE PRINT "Still to do:"; n
END

Trouble:
  problem = ERR
  RESUME NEXT

' What the list has when there is no file yet
DATA "Press Space when this task is done", 3
DATA "Press Enter and add a task of your own", 3
DATA "Make this one more important with the right arrow", 1
DATA "Water the plants", 2
DATA "Change the colors in this program", 1
DATA END, 0

SUB AddTask (t$, w)
  tasks = tasks + 1
  what$(tasks) = t$
  weight(tasks) = w
  done(tasks) = 0
  added$(tasks) = DATE$
END SUB

' Asks for a line of text at the bottom. Empty after Esc. It waits with INPUT$,
' as phones show their keyboard for that.
FUNCTION Ask$ (prompt$, start$)
  t$ = start$
  DO
    COLOR 15, 0: LOCATE 23, 1: PRINT SPACE$(80);
    COLOR 14: LOCATE 23, 4: PRINT prompt$; " ";
    COLOR 15: PRINT t$;
    LOCATE 23, 5 + LEN(prompt$) + LEN(t$), 1
    k$ = INPUT$(1)
    LOCATE , , 0
    IF k$ = CHR$(27) THEN t$ = "": EXIT DO
    IF k$ = CHR$(8) AND t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
    IF k$ = CHR$(34) THEN k$ = "'"         ' WRITE # puts texts in quotes itself
    IF LEN(k$) = 1 AND k$ >= " " AND LEN(t$) < WIDEST THEN t$ = t$ + k$
  LOOP UNTIL k$ = CHR$(13)
  tapped = PEN(0)                          ' That was only for the keyboard
  COLOR 7, 0: LOCATE 23, 1: PRINT SPACE$(80);
  Ask$ = LTRIM$(RTRIM$(t$))
END FUNCTION

FUNCTION CountDone
  FOR i = 1 TO tasks: n = n + done(i): NEXT
  CountDone = n
END FUNCTION

SUB DrawDesk
  COLOR 7, 0: CLS
  COLOR 15, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "TO DO";
  LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  t$ = "~" + CHR$(24) + " " + CHR$(25) + "~ ~Space~ done  ~" + CHR$(27) + " " + CHR$(26) + "~ importance  ~Enter~ new  ~E~ edit  ~D~ delete  ~C~ clear  ~Esc~ end"
  FOR i = 1 TO LEN(t$)                     ' A ~ switches the bright colour
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 14 ELSE COLOR 7
      PRINT c$;
    END IF
  NEXT
  COLOR 8, 0
  LOCATE TOPROW - 1, 2: PRINT CHR$(218); STRING$(76, 196); CHR$(191);
  FOR row = TOPROW TO TOPROW + ROWS - 1
    LOCATE row, 2: PRINT CHR$(179);
    LOCATE row, 79: PRINT CHR$(179);
  NEXT
  LOCATE row, 2: PRINT CHR$(192); STRING$(76, 196); CHR$(217);
END SUB

SUB LoadTasks
  problem = 0
  OPEN FILE$ FOR INPUT AS #1
  IF problem = 0 THEN
    DO UNTIL EOF(1) OR tasks = MAXTASKS OR problem > 0
      INPUT #1, d, w, a$, t$
      IF problem = 0 AND t$ <> "" THEN
        IF w < 1 OR w > 3 THEN w = 2
        AddTask LEFT$(t$, WIDEST), w
        done(tasks) = -(d <> 0)
        added$(tasks) = LEFT$(a$, 10)
      END IF
    LOOP
    CLOSE #1
  ELSE                                     ' The first time: some examples
    READ t$, w
    DO UNTIL t$ = "END"
      AddTask t$, w
      READ t$, w
    LOOP
  END IF
END SUB

SUB RemoveTask (n)
  FOR i = n TO tasks - 1
    what$(i) = what$(i + 1): weight(i) = weight(i + 1)
    done(i) = done(i + 1): added$(i) = added$(i + 1)
  NEXT
  tasks = tasks - 1
END SUB

' Saved after every change, so that nothing gets lost
SUB SaveTasks
  problem = 0
  OPEN FILE$ FOR OUTPUT AS #1
  FOR i = 1 TO tasks
    WRITE #1, done(i), weight(i), added$(i), what$(i)
  NEXT
  CLOSE #1
  IF problem > 0 THEN Say "The list can't be saved. Is the disk full?"
END SUB

SUB Say (t$)
  COLOR 12, 0
  LOCATE 23, 1: PRINT SPACE$(80);
  LOCATE 23, 4: PRINT t$; "  Press any key."
  DO: LOOP WHILE INKEY$ = "" AND NOT PEN(0)
  LOCATE 23, 1: PRINT SPACE$(80);
END SUB

SUB ShowTasks
  IF chosen < first THEN first = chosen
  IF chosen > first + ROWS - 1 THEN first = chosen - ROWS + 1
  FOR i = first TO first + ROWS - 1
    row = TOPROW + i - first
    back = 0
    IF i = chosen AND i <= tasks THEN back = MARKED
    COLOR 7, back
    LOCATE row, 3: PRINT SPACE$(76);
    IF i <= tasks THEN
      w = weight(i)
      LOCATE row, 5
      IF done(i) THEN
        COLOR 10: PRINT "["; CHR$(251); "]  ";
        COLOR 8: PRINT weightName$(w); "  "; what$(i);
      ELSE
        COLOR 7: PRINT "[ ]  ";
        COLOR tint(w): PRINT weightName$(w); "  ";
        COLOR 15: PRINT what$(i);
      END IF
      COLOR 8: LOCATE row, 73: PRINT LEFT$(added$(i), 5);
    END IF
  NEXT
  IF tasks = 0 THEN COLOR 7, 0: LOCATE TOPROW + 5, 23: PRINT "Nothing to do. Enter adds a task.";

  ' How far it has got
  n = CountDone
  COLOR 7, 0
  LOCATE 3, 1: PRINT SPACE$(80);
  LOCATE 3, 4: PRINT LTRIM$(STR$(n)); " of"; tasks; "done";
  IF tasks > 0 THEN filled = (n * 50 + tasks - 1) \ tasks
  COLOR 10: LOCATE 3, 27: PRINT STRING$(filled, 219);
  COLOR 8: PRINT STRING$(50 - filled, 176);
  COLOR 7
  LOCATE TOPROW - 1, 74
  IF first > 1 THEN PRINT " "; CHR$(24); " ";  ELSE COLOR 8: PRINT STRING$(3, 196);
  LOCATE TOPROW + ROWS, 74
  COLOR 7
  IF first + ROWS - 1 < tasks THEN PRINT " "; CHR$(25); " ";  ELSE COLOR 8: PRINT STRING$(3, 196);
END SUB

' What is important comes first, and what is done last. The cursor stays with
' its task. Equal tasks keep their order.
SUB SortTasks
  FOR i = 2 TO tasks
    j = i
    DO WHILE j > 1
      IF done(j - 1) * 10 - weight(j - 1) <= done(j) * 10 - weight(j) THEN EXIT DO
      SWAP what$(j), what$(j - 1): SWAP weight(j), weight(j - 1)
      SWAP done(j), done(j - 1): SWAP added$(j), added$(j - 1)
      IF chosen = j THEN
        chosen = j - 1
      ELSEIF chosen = j - 1 THEN
        chosen = j
      END IF
      j = j - 1
    LOOP
  NEXT
END SUB

FUNCTION Sure (question$)
  COLOR 12, 0
  LOCATE 23, 1: PRINT SPACE$(80);
  LOCATE 23, 4: PRINT question$; "  ";
  COLOR 15: PRINT "Y"; : COLOR 7: PRINT ": yes   ";
  COLOR 15: PRINT "N"; : COLOR 7: PRINT ": no";
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      k$ = "N"
      col = PEN(7) - LEN(question$)
      IF PEN(6) > 21 AND col > 3 AND col < 14 THEN k$ = "Y"
    END IF
  LOOP WHILE k$ = ""
  LOCATE 23, 1: PRINT SPACE$(80);
  Sure = (UCASE$(k$) = "Y")
END FUNCTION

' The key that does what somebody has tapped. The cursor goes to the task.
FUNCTION Tap$
  Tap$ = "TAP"
  col = PEN(7)
  SELECT CASE PEN(6) - TOPROW
  CASE IS < 0: Tap$ = CHR$(0) + "I"        ' Above and below the list: a page on
  CASE ROWS: Tap$ = CHR$(0) + "Q"
  CASE IS > ROWS                           ' The words at the bottom
    SELECT CASE col
    CASE 5 TO 16: Tap$ = " "
    CASE 17 TO 32: Tap$ = "TAP!"
    CASE 33 TO 43: Tap$ = CHR$(13)
    CASE 44 TO 51: Tap$ = "E"
    CASE 52 TO 61: Tap$ = "D"
    CASE 62 TO 70: Tap$ = "C"
    END SELECT
  CASE ELSE
    i = first + PEN(6) - TOPROW
    IF i > tasks THEN
      Tap$ = CHR$(13)                      ' Room for a new one
    ELSE
      chosen = i: ShowTasks
      t# = TIMER                           ' A finger that stays only chooses it
      DO: LOOP WHILE PEN(3) AND ABS(TIMER - t#) < .5
      IF NOT PEN(3) THEN Tap$ = " "
      IF col > 8 AND col < 14 THEN Tap$ = "TAP!"
    END IF
  END SELECT
END FUNCTION
