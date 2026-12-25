' Title: Character Table
' Kind: Tools
' About: All 256 characters, large, with their codes and the 16 colors.
' Keys: Arrows choose a character, and any other key finds its own. Enter: next color. Esc ends.
' Touch: Tap a character, or slide over the table. Tap a color, or the large picture for the next one.
DEFINT A-Z

' Things to try: another size for DOT, or a shape of your own in the DATA.
CONST GRIDX = 40, GRIDY = 46               ' The table's top left corner
CONST STEPX = 24, STEPY = 20               ' From one character to the next
CONST BIGX = 468, BIGY = 52                ' The large picture's corner
CONST DOT = 12                             ' How large its dots are
CONST FRAME = 3, LABEL = 11

DIM SHARED own(255), shape(10, 15)         ' Characters that PRINT can't show
DIM SHARED control$(31), colour$(15)
DIM SHARED lit(7, 15)                      ' The large picture's dots

FOR i = 0 TO 31: READ control$(i): NEXT
FOR i = 0 TO 15: READ colour$(i): NEXT
FOR i = 1 TO 10
  READ c, bits$
  own(c) = i
  FOR y = 0 TO 15: shape(i, y) = VAL("&H" + MID$(bits$, y * 2 + 1, 2)): NEXT
NEXT

SCREEN 12
PEN ON                                     ' A tap or a click arrives as the touch of a light pen
code = 65: colour = 14
DrawTable
ShowColour colour, -1
DO
  Mark code, 14
  ShowCode code, colour
  DO
    k$ = INKEY$
    IF PEN(0) THEN
      IF PEN(2) > 456 THEN
        IF PEN(1) > 350 AND PEN(1) < 500 THEN k$ = CHR$(13)            ' The line of the keys names Enter
      ELSEIF PEN(2) > 392 THEN
        ShowColour colour, 0
        colour = (PEN(1) - 62) \ 32: k$ = CHR$(13)
        IF colour < 0 THEN colour = 0
        IF colour > 15 THEN colour = 15
        colour = (colour + 15) MOD 16      ' Enter goes on to the one that was tapped
      ELSEIF PEN(1) < 440 THEN
        sliding = -1
      ELSEIF PEN(2) < 260 THEN
        k$ = CHR$(13)
      END IF
    END IF
    IF sliding THEN                        ' The box follows the finger
      column = (PEN(4) - GRIDX + 8) \ STEPX: row = (PEN(5) - GRIDY + 2) \ STEPY
      IF column < 0 THEN column = 0
      IF column > 15 THEN column = 15
      IF row < 0 THEN row = 0
      IF row > 15 THEN row = 15
      sliding = PEN(3)
      IF row * 16 + column <> code THEN k$ = "TAP"
    END IF
  LOOP WHILE k$ = ""
  Mark code, 0
  LOCATE 24, 2: PRINT SPACE$(52);
  SELECT CASE k$
  CASE CHR$(0) + "K": code = (code + 255) MOD 256
  CASE CHR$(0) + "M": code = (code + 1) MOD 256
  CASE CHR$(0) + "H": code = (code + 240) MOD 256
  CASE CHR$(0) + "P": code = (code + 16) MOD 256
  CASE CHR$(13)
    ShowColour colour, 0
    colour = (colour + 1) MOD 16
    ShowColour colour, -1
  CASE "TAP": code = row * 16 + column
  CASE CHR$(27): EXIT DO
  CASE ELSE
    IF LEN(k$) = 1 THEN
      code = ASC(k$)
    ELSE                                   ' F1 and its like send two characters
      COLOR 10: LOCATE 24, 6
      PRINT "INKEY$ gives CHR$(0) + CHR$("; LTRIM$(STR$(ASC(RIGHT$(k$, 1)))); ") for that key.";
    END IF
  END SELECT
LOOP
SCREEN 0: WIDTH 80, 25
PRINT "The last one was CHR$("; LTRIM$(STR$(code)); ")"
END

' What the first 32 mean to a printer or a telex, and some to PRINT as well
DATA "NUL: nothing", "SOH: heading starts", "STX: text starts", "ETX: text ends"
DATA "EOT: transmission ends", "ENQ: who is there?", "ACK: understood", "BEL: PRINT beeps"
DATA "BS: Backspace key", "HT: PRINT tabs", "LF: PRINT starts a line", "VT: PRINT goes home"
DATA "FF: PRINT clears", "CR: Enter key", "SO: shift out", "SI: shift in"
DATA "DLE: data link escape", "DC1: device control", "DC2: device control"
DATA "DC3: device control", "DC4: device control", "NAK: not understood", "SYN: idle"
DATA "ETB: block ends", "CAN: cancel", "EM: medium ends", "SUB: a file ends", "ESC: Esc key"
DATA "FS: cursor right", "GS: cursor left", "RS: cursor up", "US: cursor down"

DATA black, blue, green, cyan, red, magenta, brown, white, gray, light blue
DATA light green, light cyan, light red, light magenta, yellow, bright white

' PRINT obeys these ten characters and doesn't show them. So here are their
' shapes: 16 lines from the top, each as two hexadecimal digits for 8 dots.
DATA 7, 0000000000183C3C1800000000000000
DATA 9, 00000000003C664242663C0000000000
DATA 10, FFFFFFFFFFC399BDBD99C3FFFFFFFFFF
DATA 11, 00001E0E1A3278CCCCCCCC7800000000
DATA 12, 00003C666666663C187E181800000000
DATA 13, 00003F333F3030303070F0E000000000
DATA 28, 000000000000C0C0C0FE000000000000
DATA 29, 00000000002466FF6624000000000000
DATA 30, 00000000103838387C7CFEFE00000000
DATA 31, 00000000FEFE7C7C3838100000000000

SUB DrawTable
  COLOR LABEL: LOCATE 1, 2: PRINT "ASCII";
  COLOR 7: LOCATE 1, 24: PRINT "The characters of the PC, code page 437";
  FOR i = 0 TO 15
    Stamp ASC(HEX$(i)), GRIDX + i * STEPX, GRIDY - 20, LABEL
    Stamp ASC(HEX$(i)), GRIDX - 24, GRIDY + i * STEPY, LABEL
  NEXT
  FOR c = 0 TO 255
    Stamp c, GRIDX + (c MOD 16) * STEPX, GRIDY + (c \ 16) * STEPY, 15
  NEXT
  LINE (0, 20)-(639, 20), FRAME
  LINE (0, 456)-(639, 456), FRAME
  LINE (GRIDX - 10, GRIDY - 4)-(GRIDX + 16 * STEPX - 8, GRIDY + 16 * STEPY - 1), FRAME, B
  LINE (BIGX - 4, BIGY - 6)-(BIGX + 8 * DOT + 3, BIGY + 16 * DOT + 5), FRAME, B
  FOR i = 0 TO 15
    x = 64 + i * 32
    LINE (x, 404)-(x + 27, 424), i, BF
    LINE (x, 404)-(x + 27, 424), 8, B
    COLOR 7: LOCATE 28, x \ 8 + 1: PRINT USING "##"; i;
  NEXT
  LOCATE 30, 1: PRINT " ";
  KeyLine "~Arrows~ choose   ~A key~ finds its character   ~Enter~ next color   ~Esc~ end"
END SUB

' The keys at the bottom. A ~ switches the bright colour on and off.
SUB KeyLine (t$)
  FOR i = 1 TO LEN(t$)
    c$ = MID$(t$, i, 1)
    IF c$ = "~" THEN
      bright = NOT bright
    ELSE
      IF bright THEN COLOR 14 ELSE COLOR 7
      PRINT c$;
    END IF
  NEXT
END SUB

' What sort of character it is
FUNCTION KindOf$ (c)
  SELECT CASE c
  CASE 0 TO 31: KindOf$ = control$(c)
  CASE 32: KindOf$ = "Space"
  CASE 48 TO 57: KindOf$ = "Digit"
  CASE 65 TO 90: KindOf$ = "Capital letter"
  CASE 97 TO 122: KindOf$ = "Small letter"
  CASE 33 TO 126: KindOf$ = "Sign"
  CASE 127: KindOf$ = "DEL: delete"
  CASE 128 TO 154, 160 TO 165: KindOf$ = "Accented letter"
  CASE 155 TO 159: KindOf$ = "Money"
  CASE 166 TO 175: KindOf$ = "Sign"
  CASE 176 TO 178, 219 TO 223: KindOf$ = "Block"
  CASE 179 TO 218: KindOf$ = "For drawing frames"
  CASE 224 TO 238: KindOf$ = "Greek letter or sign"
  CASE 255: KindOf$ = "Space without a break"
  CASE ELSE: KindOf$ = "Mathematics"
  END SELECT
END FUNCTION

' A box around a character of the table
SUB Mark (c, colour)
  x = GRIDX + (c MOD 16) * STEPX
  y = GRIDY + (c \ 16) * STEPY
  LINE (x - 5, y - 2)-(x + 12, y + 17), colour, B
END SUB

' The large picture, and all that there is to say about a character
SUB ShowCode (c, colour) STATIC
  x0 = GRIDX + (c MOD 16) * STEPX
  y0 = GRIDY + (c \ 16) * STEPY
  tint = colour
  IF colour = 0 THEN tint = 8              ' Black on black shows nothing
  FOR y = 0 TO 15
    FOR x = 0 TO 7
      tone = 0
      IF POINT(x0 + x, y0 + y) > 0 THEN tone = tint
      IF tone <> lit(x, y) OR NOT begun THEN  ' Only the dots that change
        lit(x, y) = tone
        x1 = BIGX + x * DOT: y1 = BIGY + y * DOT
        LINE (x1, y1)-(x1 + DOT - 2, y1 + DOT - 2), tone, BF
        IF tone = 0 THEN PSET (x1 + DOT \ 2 - 1, y1 + DOT \ 2 - 1), 8
      END IF
    NEXT
  NEXT
  begun = -1
  digits$ = ""
  FOR i = 7 TO 0 STEP -1
    IF c AND 2 ^ i THEN digits$ = digits$ + "1" ELSE digits$ = digits$ + "0"
  NEXT
  COLOR 7
  LOCATE 18, 57: PRINT "Decimal"; TAB(68);
  COLOR 15: PRINT USING "###"; c;
  COLOR 7: LOCATE 19, 57: PRINT "Hex"; TAB(68);
  COLOR 15: PRINT " "; RIGHT$("0" + HEX$(c), 2);
  COLOR 7: LOCATE 20, 57: PRINT "Octal"; TAB(68);
  COLOR 15: PRINT RIGHT$("00" + OCT$(c), 3);
  COLOR 7: LOCATE 21, 57: PRINT "Binary"; TAB(68);
  COLOR 15: PRINT digits$;
  COLOR 10: LOCATE 23, 57: PRINT "CHR$("; LTRIM$(STR$(c)); ")   ";
  COLOR 7: LOCATE 24, 57: PRINT LEFT$(KindOf$(c) + SPACE$(23), 23);
END SUB

' Marks a colour as the one in use, or takes the mark away
SUB ShowColour (colour, chosen)
  x = 64 + colour * 32
  IF chosen THEN c = 15 ELSE c = 0
  LINE (x - 3, 401)-(x + 30, 427), c, B
  LINE (x - 2, 402)-(x + 29, 426), c, B
  IF chosen THEN
    COLOR 7: LOCATE 28, 73: PRINT "       ";
    LOCATE 25, 9: PRINT "COLOR"; colour; CHR$(26); " "; LEFT$(colour$(colour) + SPACE$(16), 16);
  END IF
END SUB

' Draws a character at any place, and not only in the columns of PRINT: it is
' printed in the corner, and its picture is moved from there.
SUB Stamp (c, x, y, colour)
  DIM picture(40)
  IF own(c) > 0 THEN
    FOR j = 0 TO 15
      FOR i = 0 TO 7
        IF shape(own(c), j) AND 2 ^ (7 - i) THEN PSET (x + i, y + j), colour
      NEXT
    NEXT
  ELSE
    COLOR colour
    LOCATE 30, 1: PRINT CHR$(c);
    GET (0, 464)-(7, 479), picture
    PUT (x, y), picture, PSET
  END IF
END SUB
