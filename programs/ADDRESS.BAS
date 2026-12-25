' Title: Address Book
' Kind: Tools
' About: Names, addresses and birthdays, kept in a file and quickly found.
' Keys: Up and Down browse. Enter: change. A: add. D: delete. S: search as you type. Esc ends.
' Touch: Tap a name, or a line of its card to change it. A tap on the list keeps the card. Buttons: keyboard
DEFINT A-Z

' Things to try: other names or lengths for the seven parts. If you change a
' length, begin with a new file, as the old one has records of the old size.
CONST FILE$ = "ADDRESS.DAT"
CONST MAXPEOPLE = 500
CONST TOPROW = 5, ROWS = 17                ' Where the list is
CONST PARTS = 7
CONST DESK = 0, FRAME = 3, BAR = 3, MARKED = 1

TYPE Person
  used AS INTEGER                          ' 1, or 0 for a record that is free
  full AS STRING * 30
  street AS STRING * 34
  city AS STRING * 34
  phone AS STRING * 20
  email AS STRING * 34
  birthday AS STRING * 14
  notes AS STRING * 34
END TYPE

DIM SHARED index(MAXPEOPLE), sortName$(MAXPEOPLE)    ' Record and name, sorted
DIM SHARED people, records                 ' In the list, and in the file
DIM SHARED label$(PARTS), size(PARTS)
DIM SHARED chosen, first, sought$
DIM SHARED tapped                          ' The line of the card that was tapped
DIM p AS Person

FOR i = 1 TO PARTS: READ label$(i), size(i): NEXT
SCREEN 0: WIDTH 80, 25
PEN ON                                     ' A tap or a click arrives as the touch of a light pen
OpenBook
IF records = 0 THEN FirstPeople
DrawDesk
MakeList
chosen = 1: first = 1
DO
  ShowList
  ShowCard p, 0
  tapped = 0
  DO
    k$ = INKEY$
    IF PEN(0) THEN k$ = TapKey$
  LOOP WHILE k$ = ""
  SELECT CASE UCASE$(k$)
  CASE CHR$(0) + "H": chosen = chosen - 1
  CASE CHR$(0) + "P": chosen = chosen + 1
  CASE CHR$(0) + "I": chosen = chosen - ROWS
  CASE CHR$(0) + "Q": chosen = chosen + ROWS
  CASE CHR$(0) + "G": chosen = 1
  CASE CHR$(0) + "O": chosen = people
  CASE CHR$(13), "C"
    IF people > 0 THEN
      GET #1, index(chosen), p
      IF Change(p) THEN KeepPerson index(chosen), p
    END IF
  CASE "A"
    r = FreeRecord
    IF r > MAXPEOPLE THEN
      Say "The book is full."
    ELSE
      Blank p
      IF Change(p) THEN sought$ = "": KeepPerson r, p
    END IF
  CASE "D", CHR$(0) + "S"
    IF people > 0 THEN
      GET #1, index(chosen), p
      IF Sure("Delete " + RTRIM$(p.full) + "?") THEN
        p.used = 0
        KeepPerson index(chosen), p
      END IF
    END IF
  CASE "S", "/", "F": Search
  CASE CHR$(27)
    IF sought$ = "" THEN EXIT DO
    sought$ = "": MakeList                 ' First back to the whole list
  END SELECT
  IF chosen > people THEN chosen = people
  IF chosen < 1 THEN chosen = 1
LOOP
CLOSE
COLOR 7, 0: CLS
PRINT "The book is closed."
END

DATA Name, 30, Street, 34, Town, 34, Phone, 20, E-mail, 34, Birthday, 14, Notes, 34

' The people of a new book. All of them are invented.
People:
DATA Ida Larsen, 4 Harbor Street, Bergen, 555-0104, ida@example.com, March 2, Plays the cello
DATA Carlos Vega, 18 Orange Grove, Valencia, 555-0118, carlos@example.com, June 30, Has the spare key
DATA Mei Tanaka, 7 Maple Lane, Portland, 555-0107, mei@example.com, October 11, Allergic to nuts
DATA Otto Brandt, 52 Mill Road, Lubeck, 555-0152, otto@example.com, December 24, Hates telephones
DATA Priya Nair, 9 Lake View, Kochi, 555-0109, priya@example.com, May 5, Chess on Thursdays
DATA Sam Fletcher, 31 Station Road, York, 555-0131, sam@example.com, August 17, The dog is called Biscuit
DATA END

SUB Blank (p AS Person)
  p.used = 1
  FOR i = 1 TO PARTS: SetPart p, i, "": NEXT
END SUB

SUB Box (top, lft, bottom, rght, t$)
  COLOR FRAME, DESK
  LOCATE top, lft: PRINT CHR$(218); STRING$(rght - lft - 1, 196); CHR$(191);
  FOR row = top + 1 TO bottom - 1
    LOCATE row, lft: PRINT CHR$(179);
    LOCATE row, rght: PRINT CHR$(179);
  NEXT
  LOCATE bottom, lft: PRINT CHR$(192); STRING$(rght - lft - 1, 196); CHR$(217);
  LOCATE top, lft + 2: PRINT " "; t$; " ";
END SUB

' The line of the card that is nearest to a row of the screen
FUNCTION CardLine (row)
  i = (row - 5) \ 2
  IF i < 1 THEN i = 1
  IF i > PARTS THEN i = PARTS
  CardLine = i
END FUNCTION

' Lets the user fill in a card. True if it is to be kept.
FUNCTION Change (p AS Person)
  KeyBar "~" + CHR$(24) + " " + CHR$(25) + "~ line   ~Enter~ next line, and at the end it is kept   ~Esc~ forget it"
  Change = 0
  i = 1: IF tapped THEN i = tapped
  DO
    ShowCard p, i
    t$ = Part$(p, i)
    LOCATE 5 + i * 2, 42 + LEN(t$), 1
    DO
      k$ = INKEY$
      IF PEN(0) THEN
        n = PEN(6)
        IF n > 23 THEN
          k$ = KeyTapped$
        ELSEIF PEN(7) < 28 THEN
          i = PARTS: k$ = CHR$(13)         ' On the list: the card is finished
        ELSE
          i = CardLine(n): k$ = CHR$(0)
        END IF
      END IF
    LOOP WHILE k$ = ""
    LOCATE , , 0
    SELECT CASE k$
    CASE CHR$(0) + "H": IF i > 1 THEN i = i - 1
    CASE CHR$(0) + "P": IF i < PARTS THEN i = i + 1
    CASE CHR$(13)
      i = i + 1
      IF i > PARTS THEN
        IF Part$(p, 1) <> "" THEN Change = -1: EXIT DO
        i = 1
        Say "A card needs a name."
      END IF
    CASE CHR$(8)
      IF t$ <> "" THEN SetPart p, i, LEFT$(t$, LEN(t$) - 1)
    CASE CHR$(27)
      EXIT DO
    CASE " " TO CHR$(255)
      ' A space at the end would be lost, as the parts are filled up with spaces.
      ' CHR$(255) looks the same and stays until the next letter.
      IF k$ = " " THEN k$ = CHR$(255)
      IF LEN(k$) = 1 AND LEN(t$) < size(i) THEN
        IF RIGHT$(t$, 1) = CHR$(255) THEN MID$(t$, LEN(t$), 1) = " "
        SetPart p, i, t$ + k$
      END IF
    END SELECT
  LOOP
  FOR i = 1 TO PARTS
    t$ = Part$(p, i)
    DO WHILE RIGHT$(t$, 1) = CHR$(255): t$ = RTRIM$(LEFT$(t$, LEN(t$) - 1)): LOOP
    SetPart p, i, LTRIM$(t$)
  NEXT
  IF Part$(p, 1) = "" THEN Change = 0
  MainKeys
END FUNCTION

SUB DrawDesk
  COLOR 7, DESK: CLS
  COLOR 0, BAR
  LOCATE 1, 1: PRINT SPACE$(80);
  LOCATE 1, 3: PRINT "ADDRESS BOOK";
  MainKeys
END SUB

SUB FirstPeople
  DIM p AS Person
  RESTORE People
  READ t$
  DO UNTIL t$ = "END"
    Blank p
    p.full = t$
    FOR i = 2 TO PARTS: READ t$: SetPart p, i, t$: NEXT
    records = records + 1
    PUT #1, records, p
    READ t$
  LOOP
  OpenBook
END SUB

' The first record that nobody uses, or a new one at the end
FUNCTION FreeRecord
  DIM p AS Person
  FOR r = 1 TO records
    GET #1, r, p
    IF p.used <> 1 THEN EXIT FOR
  NEXT
  FreeRecord = r
END FUNCTION

' Writes a card into the file, and puts the cursor on it
SUB KeepPerson (r, p AS Person)
  PUT #1, r, p
  record = r                               ' R may be a part of the list
  OpenBook                                 ' Closing the file makes it safe
  MakeList
  FOR i = 1 TO people
    IF index(i) = record THEN chosen = i
  NEXT
  SOUND 900, .5
END SUB

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyBar (t$)
  COLOR 0, BAR: LOCATE 25, 1: PRINT SPACE$(80);
  LOCATE 25, 2
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 15 ELSE COLOR 0
      PRINT c$;
    END IF
  NEXT
END SUB

' The key that the bottom line names where it was tapped, or to the left of that. Its names are the bright words.
FUNCTION KeyTapped$
  c = PEN(7) + 1
  DO
    c = c - 1
    IF c < 2 THEN EXIT FUNCTION
  LOOP UNTIL (SCREEN(25, c, 1) AND 15) > 13 AND SCREEN(25, c) <> 32
  DO WHILE SCREEN(25, c - 1) <> 32: c = c - 1: LOOP
  DO WHILE SCREEN(25, c) <> 32: t$ = t$ + CHR$(SCREEN(25, c)): c = c + 1: LOOP
  SELECT CASE t$
  CASE CHR$(24): KeyTapped$ = CHR$(0) + "H"
  CASE CHR$(25): KeyTapped$ = CHR$(0) + "P"
  CASE "Enter": KeyTapped$ = CHR$(13)
  CASE ELSE: IF LEN(t$) = 1 THEN KeyTapped$ = t$
  END SELECT
END FUNCTION

SUB MainKeys
  KeyBar "~" + CHR$(24) + " " + CHR$(25) + "~ browse   ~Enter~ change   ~A~ add   ~D~ delete   ~S~ search   ~Esc~ end"
END SUB

' Reads all names that fit what is sought, and sorts them
SUB MakeList
  DIM p AS Person
  people = 0
  want$ = UCASE$(sought$)
  FOR r = 1 TO records
    GET #1, r, p
    IF p.used = 1 THEN
      fits = (want$ = "")
      FOR i = 1 TO PARTS
        IF NOT fits THEN fits = (INSTR(UCASE$(Part$(p, i)), want$) > 0)
      NEXT
      IF fits THEN
        t$ = RTRIM$(p.full)
        i = people + 1
        DO WHILE i > 1
          IF UCASE$(sortName$(i - 1)) <= UCASE$(t$) THEN EXIT DO
          sortName$(i) = sortName$(i - 1): index(i) = index(i - 1)
          i = i - 1
        LOOP
        sortName$(i) = t$: index(i) = r
        people = people + 1
      END IF
    END IF
  NEXT
END SUB

SUB OpenBook
  DIM p AS Person
  CLOSE #1
  OPEN FILE$ FOR RANDOM AS #1 LEN = LEN(p)
  records = LOF(1) \ LEN(p)
  IF records > MAXPEOPLE THEN records = MAXPEOPLE
END SUB

' A part of a card by its number
FUNCTION Part$ (p AS Person, n)
  SELECT CASE n
  CASE 1: Part$ = RTRIM$(p.full)
  CASE 2: Part$ = RTRIM$(p.street)
  CASE 3: Part$ = RTRIM$(p.city)
  CASE 4: Part$ = RTRIM$(p.phone)
  CASE 5: Part$ = RTRIM$(p.email)
  CASE 6: Part$ = RTRIM$(p.birthday)
  CASE 7: Part$ = RTRIM$(p.notes)
  END SELECT
END FUNCTION

SUB Say (t$)
  COLOR 12, DESK
  LOCATE 23, 4: PRINT t$; "  Press any key.";
  SOUND 200, 2: early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ <> "" OR PEN(0)
  LOCATE 23, 1: PRINT SPACE$(80);
END SUB

' The list gets shorter with every letter that is typed
SUB Search
  DIM p AS Person
  sought$ = ""
  KeyBar "Type a part of any line...   ~Enter~ use this list   ~Esc~ everybody"
  DO
    MakeList
    chosen = 1: first = 1
    ShowList
    ShowCard p, 0
    COLOR 14, DESK: LOCATE 3, 4: PRINT "Search: "; sought$; "  ";
    LOCATE 3, 12 + LEN(sought$), 1
    DO
      k$ = INKEY$
      IF PEN(0) THEN k$ = TapKey$
    LOOP WHILE k$ = ""
    LOCATE , , 0
    IF k$ = CHR$(27) THEN sought$ = "": MakeList: EXIT DO
    IF k$ = CHR$(8) AND sought$ <> "" THEN sought$ = LEFT$(sought$, LEN(sought$) - 1)
    IF LEN(k$) = 1 AND k$ >= " " AND LEN(sought$) < 20 THEN sought$ = sought$ + k$
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(0) + "P" OR k$ = CHR$(0)   ' The last one is a tap on a name
  MainKeys
END SUB

SUB SetPart (p AS Person, n, t$)
  SELECT CASE n
  CASE 1: p.full = t$
  CASE 2: p.street = t$
  CASE 3: p.city = t$
  CASE 4: p.phone = t$
  CASE 5: p.email = t$
  CASE 6: p.birthday = t$
  CASE 7: p.notes = t$
  END SELECT
END SUB

' The card on the right: the chosen one, or P while line EDITED is changed
SUB ShowCard (p AS Person, edited)
  Box 4, 29, 22, 79, "Card"
  IF edited = 0 THEN
    Blank p
    IF people > 0 THEN GET #1, index(chosen), p
  END IF
  FOR i = 1 TO PARTS
    row = 5 + i * 2
    IF i = edited THEN COLOR 14, DESK ELSE COLOR FRAME, DESK
    LOCATE row, 31: PRINT label$(i);
    IF edited > 0 THEN COLOR 15, MARKED ELSE COLOR 15, DESK
    LOCATE row, 42: PRINT LEFT$(Part$(p, i) + SPACE$(36), size(i) + 1);
    COLOR 15, DESK: PRINT SPACE$(35 - size(i));
  NEXT
END SUB

SUB ShowList
  IF chosen < first THEN first = chosen
  IF chosen > first + ROWS - 1 THEN first = chosen - ROWS + 1
  IF sought$ = "" THEN t$ = "Everybody" ELSE t$ = "Found"
  Box 4, 2, 22, 27, t$ + STR$(people)
  FOR i = first TO first + ROWS - 1
    IF i = chosen AND people > 0 THEN COLOR 15, MARKED ELSE COLOR 7, DESK
    t$ = ""
    IF i <= people THEN t$ = sortName$(i)
    LOCATE TOPROW + i - first, 3: PRINT " "; LEFT$(t$ + SPACE$(22), 22); " ";
  NEXT
  COLOR 7, DESK
  IF people = 0 THEN LOCATE 8, 5: PRINT "Nobody here";
  LOCATE 3, 1: PRINT SPACE$(80);
  IF sought$ <> "" THEN COLOR 14: LOCATE 3, 4: PRINT "Search: "; sought$; : COLOR 7: PRINT "   Esc shows everybody";
END SUB

FUNCTION Sure (question$)
  COLOR 12, DESK
  LOCATE 23, 4: PRINT question$; "  ";
  COLOR 15: PRINT "Y"; : COLOR 7: PRINT ": yes   ";
  COLOR 15: PRINT "N"; : COLOR 7: PRINT ": no";
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      k$ = "N"                             ' A tap means yes only on the word itself
      i = PEN(7) - LEN(question$) - 6
      IF i > -2 AND i < 7 AND PEN(6) > 21 AND PEN(6) < 25 THEN k$ = "Y"
    END IF
  LOOP WHILE k$ = ""
  LOCATE 23, 1: PRINT SPACE$(80);
  Sure = (UCASE$(k$) = "Y")
END FUNCTION

' What a tap does, as a key: CHR$(0) alone if it has chosen a name, or nothing
FUNCTION TapKey$
  row = PEN(6)
  IF row > 23 THEN
    TapKey$ = KeyTapped$
  ELSEIF row < 4 THEN
    IF sought$ <> "" THEN TapKey$ = CHR$(27)                 ' It says that Esc shows everybody
  ELSEIF PEN(7) > 27 THEN
    tapped = CardLine(row): TapKey$ = CHR$(13)
  ELSEIF row < TOPROW THEN
    TapKey$ = CHR$(0) + "I"                ' Above and below the list it turns pages
  ELSEIF row >= TOPROW + ROWS THEN
    TapKey$ = CHR$(0) + "Q"
  ELSEIF first + row - TOPROW <= people THEN
    chosen = first + row - TOPROW: TapKey$ = CHR$(0)
  END IF
END FUNCTION
