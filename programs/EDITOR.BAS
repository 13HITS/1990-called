' Title: Text Editor
' Kind: Tools
' About: Write letters, notes and lists, and keep them as files.
' Keys: Type, and move with the arrows. F2 saves, F3 opens, F4 finds. Esc: menu with all of it. Esc again: end.
' Touch: Tap where you want to write, slide to see more, or tap a word in the last line, such as Save. Buttons: keyboard
DEFINT A-Z

' Things to try: other colours, or a longer line before the words wrap.
CONST INK = 15, PAPER = 1, BAR = 7, KEYBAR = 3
CONST TOPROW = 2, ROWS = 22                ' Where the text is on the screen
CONST MAXLINES = 3000                      ' The longest text, in lines
CONST MAXWIDE = 250                        ' The longest line, in characters
CONST WRAPAT = 76                          ' Where a line ends by itself
CONST MAXCUT = 500                         ' Lines that can be cut at once

DIM SHARED text$(MAXLINES + 1), lines      ' The text
DIM SHARED cx, cy                          ' The cursor: column and line
DIM SHARED topLine, leftCol                ' What the screen shows first
DIM SHARED file$, changed                  ' Its name, and if it needs saving
DIM SHARED cut$(MAXCUT), cuts              ' What was cut, for pasting
DIM SHARED sought$, foundLen               ' What to find, and how much to mark
DIM SHARED message$, wrap, overtype
DIM SHARED problem                         ' The number of the last error

ON ERROR GOTO Trouble
SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A finger or the mouse, as a light pen
wrap = -1
READ t$
DO UNTIL t$ = "END"
  lines = lines + 1: text$(lines) = t$
  READ t$
LOOP
cx = 1: cy = 1: topLine = 1: leftCol = 1
message$ = "Welcome! Esc shows what the editor can do."
DrawBars
ShowText

DO
  Follow
  ShowStatus
  message$ = ""
  COLOR INK, PAPER
  LOCATE TOPROW + cy - topLine, cx - leftCol + 1, 1
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = Tap$
  LOOP WHILE k$ = ""
  LOCATE , , 0
  IF foundLen > 0 THEN foundLen = 0: ShowLine cy

  todo$ = ""
  SELECT CASE k$
  CASE CHR$(0) + "H": IF cy > 1 THEN cy = cy - 1
  CASE CHR$(0) + "P": IF cy < lines THEN cy = cy + 1
  CASE CHR$(0) + "K"                       ' Left
    IF cx > 1 THEN
      cx = cx - 1
    ELSEIF cy > 1 THEN
      cy = cy - 1: cx = LEN(text$(cy)) + 1
    END IF
  CASE CHR$(0) + "M"                       ' Right
    IF cx <= LEN(text$(cy)) THEN
      cx = cx + 1
    ELSEIF cy < lines THEN
      cy = cy + 1: cx = 1
    END IF
  CASE CHR$(0) + "G": cx = 1               ' Home
  CASE CHR$(0) + "O": cx = LEN(text$(cy)) + 1   ' End
  CASE CHR$(0) + "I": cy = cy - ROWS + 1   ' Page up
  CASE CHR$(0) + "Q": cy = cy + ROWS - 1   ' Page down
  CASE CHR$(0) + "R": overtype = NOT overtype   ' Insert
  CASE CHR$(0) + "S": RubOut 0             ' Delete
  CASE CHR$(8): RubOut -1                  ' Backspace
  CASE CHR$(13): BreakLine
  CASE CHR$(9): FOR i = 1 TO 2: TypeKey " ": NEXT
  CASE CHR$(27), CHR$(0) + "D": todo$ = Menu$   ' Esc and F10
  CASE CHR$(0) + ";": todo$ = "Help"       ' F1
  CASE CHR$(0) + "<": todo$ = "Save"       ' F2
  CASE CHR$(0) + "=": todo$ = "Open"       ' F3
  CASE CHR$(0) + ">": todo$ = "Find"       ' F4
  CASE CHR$(0) + "A": todo$ = "Find next"  ' F7
  CASE CHR$(0) + "B": todo$ = "Cut the line"    ' F8
  CASE CHR$(0) + "C": todo$ = "Paste"      ' F9
  CASE ELSE
    IF LEN(k$) = 1 AND k$ >= " " THEN TypeKey k$
  END SELECT
  IF cy < 1 THEN cy = 1
  IF cy > lines THEN cy = lines
  IF cx > LEN(text$(cy)) + 1 THEN cx = LEN(text$(cy)) + 1

  ' Lines that are cut one after the other belong together
  IF todo$ = "Cut the line" THEN
    IF NOT cutting THEN cuts = 0
    cutting = -1
    CutLine
  ELSEIF todo$ <> "" OR LEN(k$) = 1 THEN
    cutting = 0
  END IF

  SELECT CASE todo$
  CASE "Save": SaveText file$
  CASE "Save as another file": SaveText ""
  CASE "Open": IF MayGo THEN OpenText
  CASE "New": IF MayGo THEN NewText
  CASE "Find"
    t$ = Ask$("Find:", sought$)
    IF t$ <> "" THEN sought$ = t$: FindNext
  CASE "Find next": FindNext
  CASE "Go to line"
    n = VAL(LEFT$(Ask$("Go to line:", ""), 4))
    IF n > 0 THEN
      IF n > lines THEN n = lines
      cy = n: cx = 1
    END IF
  CASE "Paste": PasteLines
  CASE "Wrap long lines": wrap = NOT wrap
    IF wrap THEN message$ = "Long lines wrap now." ELSE message$ = "Lines go on to the right now."
  CASE "Help": ShowHelp
  CASE "End": IF MayGo THEN finished = -1
  END SELECT
LOOP UNTIL finished
COLOR 7, 0: CLS
PRINT "Goodbye."
END

Trouble:
  problem = ERR
  RESUME NEXT

DATA "Welcome to the editor!"
DATA ""
DATA "This is a text like any other. Put the cursor anywhere and type."
DATA "Enter breaks a line, and Backspace at the beginning joins two."
DATA ""
DATA "  F2  saves the text as a file. The file stays on this computer's disk,"
DATA "      so that you can open it with F3 the next time."
DATA "  F4  finds a word, and F7 finds it again."
DATA "  F8  cuts a line. Press it a few times to cut a few lines."
DATA "  F9  pastes them where the cursor is. That's how lines are moved."
DATA ""
DATA "Is there no F2 on your keyboard? Esc opens a menu with all of this."
DATA "To begin with an empty page, choose New there."
DATA END

' Asks for a line of text at the bottom. Empty after Esc.
FUNCTION Ask$ (prompt$, start$)
  t$ = start$: fresh = -1
  DO
    COLOR 15, 4: LOCATE 24, 1: PRINT SPACE$(80);
    LOCATE 24, 2: PRINT prompt$; " ";
    IF fresh AND t$ <> "" THEN COLOR 0, 7
    PRINT t$;
    COLOR 15, 4: LOCATE 24, 3 + LEN(prompt$) + LEN(t$), 1
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        n$ = ""
        IF LEFT$(prompt$, 4) = "Open" AND problem = 0 THEN n$ = NameAt$(PEN(6), PEN(7))
        IF n$ <> "" THEN t$ = n$: k$ = CHR$(13)
      END IF
    LOOP WHILE k$ = ""
    LOCATE , , 0
    SELECT CASE k$
    CASE CHR$(27): t$ = "": EXIT DO
    CASE CHR$(13): EXIT DO
    CASE CHR$(8)
      IF fresh THEN t$ = ""
      IF t$ <> "" THEN t$ = LEFT$(t$, LEN(t$) - 1)
    CASE " " TO CHR$(255)
      IF fresh THEN t$ = ""                ' Typing replaces the suggestion
      IF LEN(k$) = 1 AND LEN(t$) < 40 THEN t$ = t$ + k$
    END SELECT
    fresh = 0
  LOOP
  Ask$ = LTRIM$(RTRIM$(t$))
END FUNCTION

' Asks a question that has a few answers, such as "YN". Esc gives CHR$(27).
FUNCTION AskKey$ (question$, answers$)
  COLOR 15, 4: LOCATE 24, 1: PRINT SPACE$(80);
  LOCATE 24, 2: PRINT question$;
  DO
    DO
      k$ = INKEY$
      IF PEN(0) AND PEN(6) > 22 THEN       ' A tap on one of the answers
        FOR i = 1 TO PEN(7)
          IF MID$(question$, i, 2) = "Y:" THEN k$ = "Y"
          IF MID$(question$, i, 2) = "N:" THEN k$ = "N"
          IF MID$(question$, i, 4) = "Esc:" THEN k$ = CHR$(27)
        NEXT
      END IF
    LOOP WHILE k$ = ""
    k$ = UCASE$(k$)
  LOOP UNTIL k$ = CHR$(27) OR INSTR(answers$, k$) > 0
  AskKey$ = k$
END FUNCTION

SUB Box (top, lft, bottom, rght)
  COLOR 0, 7
  LOCATE top, lft: PRINT CHR$(218); STRING$(rght - lft - 1, 196); CHR$(191);
  FOR row = top + 1 TO bottom - 1
    LOCATE row, lft: PRINT CHR$(179); SPACE$(rght - lft - 1); CHR$(179);
  NEXT
  LOCATE bottom, lft: PRINT CHR$(192); STRING$(rght - lft - 1, 196); CHR$(217);
END SUB

' Enter: what is right of the cursor becomes a line of its own
SUB BreakLine
  IF lines >= MAXLINES THEN message$ = "The text is full.": BEEP: EXIT SUB
  t$ = text$(cy)
  spaces = 0
  ' As far in as the line above
  DO WHILE MID$(t$, spaces + 1, 1) = " " AND spaces < cx - 1: spaces = spaces + 1: LOOP
  OpenGap cy + 1, 1
  text$(cy) = LEFT$(t$, cx - 1)
  text$(cy + 1) = SPACE$(spaces) + MID$(t$, cx)
  cy = cy + 1: cx = spaces + 1
  changed = -1
  ShowText
END SUB

SUB CutLine
  IF cuts = MAXCUT THEN message$ = "That's as much as can be cut at once.": BEEP: EXIT SUB
  cuts = cuts + 1
  cut$(cuts) = text$(cy)
  RemoveLine cy
  IF cy > lines THEN cy = lines
  cx = 1: changed = -1
  message$ = "Cut" + STR$(cuts) + " line" + LEFT$("s", -(cuts > 1)) + ". F9 or Paste in the menu puts them back."
  ShowText
END SUB

SUB DrawBars
  COLOR 0, BAR: LOCATE 1, 1: PRINT SPACE$(80);
  COLOR 0, KEYBAR: LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  t$ = "~F1~ Help  ~F2~ Save  ~F3~ Open  ~F4~ Find  ~F7~ Next  ~F8~ Cut  ~F9~ Paste  ~Esc~ Menu"
  FOR i = 1 TO LEN(t$)                     ' A ~ switches the bright colour
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 15 ELSE COLOR 0
      PRINT c$;
    END IF
  NEXT
END SUB

' Looks for SOUGHT$ behind the cursor, and from the top after the end
SUB FindNext
  IF sought$ = "" THEN message$ = "First say what to find, with F4.": EXIT SUB
  want$ = UCASE$(sought$)
  n = cy: from = cx + 1
  FOR i = 0 TO lines
    at = 0
    IF from <= LEN(text$(n)) THEN at = INSTR(from, UCASE$(text$(n)), want$)
    IF at > 0 THEN
      cy = n: cx = at
      foundLen = LEN(sought$)
      Follow
      ShowLine cy
      message$ = "Found in line" + STR$(n) + ". F7 finds the next one."
      EXIT SUB
    END IF
    n = n + 1: from = 1
    IF n > lines THEN n = 1
  NEXT
  message$ = "There is no " + CHR$(34) + sought$ + CHR$(34) + " in this text."
  SOUND 200, 2
END SUB

' Whether a line goes on in the next one, as it was wrapped: it ends with a
' space then, and the next word has no room in it.
FUNCTION Flows (n)
  Flows = 0
  IF n < lines AND RIGHT$(text$(n), 1) = " " THEN
    size = INSTR(text$(n + 1) + " ", " ") - 1
    Flows = size > 0 AND LEN(text$(n)) + size > WRAPAT
  END IF
END FUNCTION

' Scrolls so that the cursor can be seen
SUB Follow
  oldTop = topLine: oldLeft = leftCol
  IF cy < topLine THEN topLine = cy
  IF cy > topLine + ROWS - 1 THEN topLine = cy - ROWS + 1
  IF cx < leftCol THEN leftCol = cx - 20
  IF cx > leftCol + 79 THEN leftCol = cx - 60
  IF leftCol < 1 THEN leftCol = 1
  IF topLine <> oldTop OR leftCol <> oldLeft THEN ShowText
END SUB

' Asks before a text is lost. True if it may go.
FUNCTION MayGo
  MayGo = -1
  IF NOT changed THEN EXIT FUNCTION
  SELECT CASE AskKey$("Save the text first?  Y: yes   N: no   Esc: go on writing", "YN")
  CASE "Y": SaveText file$: MayGo = NOT changed
  CASE CHR$(27): MayGo = 0
  END SELECT
END FUNCTION

' The menu behind Esc. Gives the words that were chosen, or nothing.
FUNCTION Menu$
  DIM item$(13)
  RESTORE MenuItems
  FOR i = 1 TO 13: READ item$(i): NEXT
  Box 4, 26, 18, 54
  chosen = 1
  DO
    FOR i = 1 TO 13
      IF i = chosen THEN COLOR 15, 4 ELSE COLOR 0, 7
      LOCATE 4 + i, 27: PRINT LEFT$("  " + item$(i) + SPACE$(27), 27);
    NEXT
    LOCATE 17, 49: PRINT "Esc";
    k$ = ""
    IF NOT sliding THEN
      DO: k$ = INKEY$: sliding = PEN(0): LOOP WHILE k$ = "" AND NOT sliding
    END IF
    IF sliding THEN                        ' The finger slides along the list, and
      sliding = PEN(3)                     ' chooses when it leaves the screen
      chosen = 1                           ' Beside the menu: go on writing
      IF PEN(8) > 3 AND PEN(8) < 19 AND PEN(9) > 24 AND PEN(9) < 56 THEN chosen = PEN(8) - 4
      IF chosen < 1 THEN chosen = 1
      IF chosen > 13 THEN chosen = 13
      IF NOT sliding THEN k$ = CHR$(13)
    END IF
    SELECT CASE k$
    CASE CHR$(0) + "H": chosen = chosen - 1
    CASE CHR$(0) + "P": chosen = chosen + 1
    CASE CHR$(13): Menu$ = item$(chosen): EXIT DO
    CASE CHR$(27): Menu$ = "End": EXIT DO
    END SELECT
    IF chosen < 1 THEN chosen = 13
    IF chosen > 13 THEN chosen = 1
  LOOP
  ShowText
END FUNCTION

MenuItems:
DATA Go on writing, Save, Save as another file, Open, New, Find, Find next, Go to line
DATA Cut the line, Paste, Wrap long lines, Help, End

' The name of a file in the list on the screen, where somebody has tapped
FUNCTION NameAt$ (row, col)
  FOR i = 1 TO 3                           ' In this row, or in one beside it
    r = row + VAL(MID$(" 0-1 1", i * 2 - 1, 2))
    IF r > 4 AND r < TOPROW + ROWS THEN
      c = col
      DO WHILE c > 1 AND SCREEN(r, c) = 32: c = c - 1: LOOP
      DO WHILE c > 1 AND SCREEN(r, c - 1) <> 32: c = c - 1: LOOP
      n$ = ""
      DO WHILE c < 81
        IF SCREEN(r, c) = 32 THEN EXIT DO
        n$ = n$ + CHR$(SCREEN(r, c)): c = c + 1
      LOOP
      IF n$ <> "" THEN NameAt$ = n$: EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

SUB NewText
  FOR i = 1 TO lines: text$(i) = "": NEXT
  lines = 1: cx = 1: cy = 1: topLine = 1: leftCol = 1
  file$ = "": changed = 0
  ShowText
END SUB

' Makes room for COUNT new lines at the line AT
SUB OpenGap (at, count)
  FOR i = lines TO at STEP -1
    text$(i + count) = text$(i)
  NEXT
  lines = lines + count
END SUB

SUB OpenText
  COLOR INK, PAPER
  VIEW PRINT TOPROW TO TOPROW + ROWS - 1
  CLS 2
  PRINT : PRINT "  These files are on the disk:": PRINT
  problem = 0
  FILES
  IF problem > 0 THEN PRINT "  None yet."
  VIEW PRINT
  t$ = UCASE$(Ask$("Open which file?", ""))
  IF t$ = "" THEN ShowText: EXIT SUB
  problem = 0
  OPEN t$ FOR INPUT AS #1
  IF problem = 53 AND INSTR(t$, ".") = 0 THEN
    t$ = t$ + ".TXT": problem = 0
    OPEN t$ FOR INPUT AS #1
  END IF
  IF problem > 0 THEN
    ShowText
    message$ = "There is no file with the name " + t$
    SOUND 200, 2
    EXIT SUB
  END IF

  NewText
  lines = 0: strange = 0
  DO UNTIL EOF(1) OR lines = MAXLINES OR problem > 0
    LINE INPUT #1, a$
    IF problem = 0 THEN
      lines = lines + 1
      FOR i = 1 TO LEN(a$)                 ' Tabs become spaces
        c = ASC(MID$(a$, i, 1))
        IF c < 32 THEN
          IF c <> 9 THEN strange = -1
          MID$(a$, i, 1) = " "
        END IF
      NEXT
      text$(lines) = a$
    END IF
  LOOP
  full = NOT EOF(1)
  CLOSE #1
  IF lines = 0 THEN lines = 1
  file$ = t$
  message$ = "Opened " + t$ + "," + STR$(lines) + " lines."
  ' Saving a part of a file, or one that isn't text, would spoil it
  IF full THEN file$ = "": message$ = "Only the first" + STR$(lines) + " lines fit. Save them with another name."
  IF strange THEN file$ = "": message$ = t$ + " isn't only text. Save it with another name."
  ShowText
END SUB

SUB PasteLines
  IF cuts = 0 THEN message$ = "Nothing was cut yet. F8 cuts a line.": EXIT SUB
  IF lines + cuts > MAXLINES THEN message$ = "The text is full.": BEEP: EXIT SUB
  OpenGap cy, cuts
  FOR i = 1 TO cuts: text$(cy + i - 1) = cut$(i): NEXT
  cy = cy + cuts: cx = 1
  IF cy > lines THEN cy = lines
  changed = -1
  ShowText
END SUB

SUB RemoveLine (at)
  FOR i = at TO lines - 1: text$(i) = text$(i + 1): NEXT
  text$(lines) = ""
  IF lines > 1 THEN lines = lines - 1
END SUB

' Deletes the character before the cursor (BACK) or under it. Between two lines
' that joins them.
SUB RubOut (back)
  IF back THEN
    IF cx > 1 THEN
      cx = cx - 1
    ELSEIF cy > 1 THEN
      cy = cy - 1: cx = LEN(text$(cy)) + 1
    ELSE
      EXIT SUB
    END IF
  END IF
  t$ = text$(cy)
  IF cx <= LEN(t$) THEN
    text$(cy) = LEFT$(t$, cx - 1) + MID$(t$, cx + 1)
    changed = -1
    ShowLine cy
  ELSEIF cy < lines THEN
    IF LEN(t$) + LEN(text$(cy + 1)) > MAXWIDE THEN message$ = "These two are too long for one line.": EXIT SUB
    text$(cy) = t$ + text$(cy + 1)
    RemoveLine cy + 1
    changed = -1
    ShowText
  END IF
END SUB

' Saves the text. With an empty name it asks for one.
SUB SaveText (n$)
  t$ = n$
  IF t$ = "" THEN
    t$ = UCASE$(Ask$("Save with which name?", file$))
    IF t$ = "" THEN EXIT SUB
    IF INSTR(t$, ".") = 0 THEN t$ = t$ + ".TXT"
    problem = 0
    OPEN t$ FOR INPUT AS #1
    exists = (problem = 0)
    CLOSE #1
    IF exists AND t$ <> file$ THEN
      IF AskKey$("There is a " + t$ + " already. Write over it?  Y: yes   N: no", "YN") <> "Y" THEN EXIT SUB
    END IF
  END IF
  problem = 0
  OPEN t$ FOR OUTPUT AS #1
  IF problem = 0 THEN
    FOR i = 1 TO lines: PRINT #1, text$(i): NEXT
    CLOSE #1
  END IF
  IF problem > 0 THEN
    message$ = "I can't save it as " + t$ + ". Try another name."
    SOUND 200, 2
    EXIT SUB
  END IF
  file$ = t$: changed = 0
  message$ = "Saved" + STR$(lines) + " lines as " + t$
  SOUND 1200, .5
END SUB

SUB ShowHelp
  Box 4, 14, 20, 66
  RESTORE HelpText
  FOR row = 5 TO 19
    READ a$, b$
    COLOR 4, 7: LOCATE row, 17: PRINT a$;
    COLOR 0, 7: LOCATE row, 31: PRINT b$;
  NEXT
  DO: LOOP WHILE INKEY$ = "" AND NOT PEN(0)
  ShowText
END SUB

HelpText:
DATA "Arrows", "move the cursor"
DATA "Home, End", "to the ends of the line"
DATA "PgUp, PgDn", "a page up or down"
DATA "Enter", "breaks a line"
DATA "Backspace", "takes the last character back"
DATA "Delete", "takes the next one"
DATA "Insert", "types over the text, or not"
DATA "", ""
DATA "F2, F3", "save and open a file"
DATA "F4, F7", "find a word, find it again"
DATA "F8", "cuts a line, or more in a row"
DATA "F9", "pastes them at the cursor"
DATA "Esc", "the menu, and there it ends"
DATA "", ""
DATA "", "Any key goes on"

SUB ShowLine (n)
  row = TOPROW + n - topLine
  IF row < TOPROW OR row > TOPROW + ROWS - 1 THEN EXIT SUB
  COLOR INK, PAPER
  LOCATE row, 1: PRINT LEFT$(MID$(text$(n), leftCol) + SPACE$(80), 80);
  IF n = cy AND foundLen > 0 THEN
    COLOR 0, 7
    LOCATE row, cx - leftCol + 1: PRINT LEFT$(MID$(text$(n), cx, foundLen), 81 - cx + leftCol);
  END IF
END SUB

SUB ShowStatus
  COLOR 0, BAR
  t$ = file$
  IF t$ = "" THEN t$ = "A new text"
  IF changed THEN t$ = t$ + " *"
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "EDITOR";
  LOCATE 1, 41 - LEN(t$) \ 2: PRINT t$;
  t$ = LTRIM$(STR$(cy)) + " of" + STR$(lines)
  LOCATE 1, 79 - LEN(t$): PRINT t$;
  LOCATE 24, 1: PRINT SPACE$(80);
  LOCATE 24, 2: PRINT LEFT$(message$, 62);
  t$ = "Column" + STR$(cx)
  IF overtype THEN t$ = "OVER  " + t$
  LOCATE 24, 79 - LEN(t$): PRINT t$;
END SUB

SUB ShowText
  FOR n = topLine TO topLine + ROWS - 1
    IF n <= lines THEN
      ShowLine n
    ELSE
      COLOR INK, PAPER: LOCATE TOPROW + n - topLine, 1: PRINT SPACE$(80);
    END IF
  NEXT
END SUB

' The key that does what somebody has tapped. In the text the cursor goes there,
' and a finger that slides moves the text.
FUNCTION Tap$
  Tap$ = "TAP"
  LOCATE , , 0
  IF foundLen > 0 THEN foundLen = 0: ShowLine cy
  IF PEN(2) > 375 THEN                     ' The keys at the bottom
    SELECT CASE PEN(7)
    CASE IS < 10: Tap$ = CHR$(0) + ";"
    CASE IS < 19: Tap$ = CHR$(0) + "<"
    CASE IS < 28: Tap$ = CHR$(0) + "="
    CASE IS < 37: Tap$ = CHR$(0) + ">"
    CASE IS < 46: Tap$ = CHR$(0) + "A"
    CASE IS < 54: Tap$ = CHR$(0) + "B"
    CASE IS < 64: Tap$ = CHR$(0) + "C"
    CASE ELSE: Tap$ = CHR$(27)
    END SELECT
    EXIT FUNCTION
  END IF
  top = topLine
  DO
    held = PEN(3)
    n = top + PEN(6) - PEN(8)
    IF n > lines - ROWS + 1 THEN n = lines - ROWS + 1
    IF n < 1 THEN n = 1
    IF PEN(8) <> PEN(6) THEN slid = -1
    IF slid AND n <> topLine THEN topLine = n: ShowText
  LOOP WHILE held
  IF NOT slid OR lines <= ROWS THEN cy = topLine + PEN(8) - TOPROW: cx = leftCol + PEN(9) - 1
  IF cy < topLine THEN cy = topLine
  IF cy > topLine + ROWS - 1 THEN cy = topLine + ROWS - 1
END FUNCTION

' A character at the cursor. A line that gets too long wraps between two words.
SUB TypeKey (c$)
  t$ = text$(cy)
  IF LEN(t$) >= MAXWIDE THEN message$ = "This line is full. Press Enter.": BEEP: EXIT SUB
  flowing = Flows(cy)
  IF overtype AND cx <= LEN(t$) THEN
    MID$(t$, cx, 1) = c$
  ELSE
    t$ = LEFT$(t$, cx - 1) + c$ + MID$(t$, cx)
  END IF
  IF flowing AND RIGHT$(t$, 1) <> " " THEN t$ = t$ + " "
  text$(cy) = t$
  cx = cx + 1
  changed = -1
  IF wrap AND c$ <> " " AND LEN(RTRIM$(t$)) > WRAPAT THEN WrapFrom (cy)
  ShowLine cy
END SUB

' Moves the words that are too many into the next line, and so on. A line that
' was wrapped keeps the space at its end, which shows that the next one belongs
' to it. Otherwise the words get a line of their own.
SUB WrapFrom (first)
  n = first
  DO WHILE LEN(RTRIM$(text$(n))) > WRAPAT AND lines < MAXLINES
    t$ = text$(n)
    at = WRAPAT + 1
    DO WHILE at > 1 AND MID$(t$, at, 1) <> " ": at = at - 1: LOOP
    IF at = 1 OR LTRIM$(LEFT$(t$, at)) = "" THEN  ' One word fills the line
      at = INSTR(WRAPAT + 1, t$, " ")
      IF at = 0 OR at = LEN(t$) THEN EXIT DO
    END IF
    IF RIGHT$(t$, 1) <> " " OR n = lines THEN OpenGap n + 1, 1: text$(n + 1) = ""
    text$(n) = LEFT$(t$, at)
    text$(n + 1) = MID$(t$, at + 1) + text$(n + 1)
    IF n = cy AND cx > at THEN cy = n + 1: cx = cx - at
    n = n + 1
  LOOP
  IF n > first THEN ShowText
END SUB
