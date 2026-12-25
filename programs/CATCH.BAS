' Title: Star Catcher
' Kind: Arcade
' About: Catch the falling stars before they land.
' Keys: Left and Right move the basket. Esc ends the game.
' Touch: Put a finger down, and the basket follows it.
DEFINT A-Z
CONST STARS = 4
DIM x(STARS), y(STARS), c(STARS)

RANDOMIZE TIMER
SCREEN 7, , 1, 0            ' Draw on page 1 and show page 0
PEN ON                      ' A finger or the mouse works like a light pen
FOR i = 1 TO STARS
  NewStar x(i), y(i), c(i)
  y(i) = -i * 45
NEXT
px = 160
lives = 5

DO
  t# = TIMER
  k$ = INKEY$
  IF k$ = CHR$(0) + "K" THEN dx = -4
  IF k$ = CHR$(0) + "M" THEN dx = 4
  IF PEN(0) OR PEN(3) THEN px = PEN(4): dx = 0
  px = px + dx
  IF px < 16 THEN px = 16: dx = 0
  IF px > 303 THEN px = 303: dx = 0

  CLS
  FOR i = 1 TO STARS
    y(i) = y(i) + 1 + score \ 10
    IF y(i) > 184 THEN
      IF ABS(x(i) - px) < 22 THEN
        score = score + 1
        SOUND 400 + score * 20, 1
      ELSE
        lives = lives - 1
        SOUND 110, 4
      END IF
      NewStar x(i), y(i), c(i)
    END IF
    LINE (x(i) - 4, y(i))-(x(i) + 4, y(i)), c(i)
    LINE (x(i), y(i) - 4)-(x(i), y(i) + 4), c(i)
    LINE (x(i) - 2, y(i) - 2)-(x(i) + 2, y(i) + 2), 15
    LINE (x(i) + 2, y(i) - 2)-(x(i) - 2, y(i) + 2), 15
  NEXT
  LINE (px - 16, 188)-(px + 16, 194), 6, BF
  LINE (px - 16, 188)-(px + 16, 188), 14
  COLOR 15
  LOCATE 1, 1: PRINT "Score"; score
  LOCATE 1, 32: PRINT "Lives"; lives
  PCOPY 1, 0                ' Show what is drawn, all at once

  DO: LOOP WHILE TIMER < t# + .025
LOOP UNTIL lives = 0 OR k$ = CHR$(27)

SCREEN 7, , 0, 0
LOCATE 12, 10: PRINT "You caught"; score; "stars."

SUB NewStar (x, y, c)
  x = INT(RND * 290) + 15
  y = 0
  c = INT(RND * 6) + 9
END SUB
