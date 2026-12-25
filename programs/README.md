# The programs

Every game, tool and toy on [1990called.com](https://1990called.com) is a file in this folder. You don't have to know anything about the
engine to change one or to add your own: it's all QBasic.

## Change one

1. Open it on the site and choose **Code**.
2. Change it, press F5, and play.
3. Happy with it? Save it (File, Save as a file) and send it here as a pull request. Or just use **Share** to send your version to a friend.

## Add your own

Your program stays in your own repository, under your name, and the site lists it under **Community**, in the program browser too.

1. Put these four lines at the top of your program. They are its entry on the site:

   ```basic
   ' Title: Snail Race
   ' Kind: Arcade
   ' About: Three snails, one finish line. Pick the one you trust.
   ' Keys: 1, 2 or 3 picks a snail. Esc leaves.
   ```

   A fifth line is optional, and says what a finger can do and which buttons a phone needs under the picture:

   ```basic
   ' Touch: Tap a snail to pick it. Buttons: space
   ```

2. Put it in a public repository on GitHub, GitLab or Codeberg.
3. Open the file there and get its address at this exact version. On GitHub, press Y and copy the address.
4. Add an entry to [community.json](community.json) and send it as a pull request:

   ```json
   {
     "url": "https://github.com/ann/games/blob/0123456789abcdef0123456789abcdef01234567/SNAIL.BAS",
     "by": "Ann Example",
     "link": "https://ann.example"
   }
   ```

   `by` is the name you want to be known by, and `link` is where it leads. You can leave `link` out.

Somebody plays every program before it is listed. That is why the address has to name one version: what people get is what was looked at.
**Changed it?** Send the new address. **Want it gone?** Send a pull request that removes the entry, or just delete the file.

The four lines, and the file:

- **Kind** is one of Daily, Arcade, Board and cards, Puzzles, Adventures, Graphics, Music, Fun, Science, Learning or Tools.
- **Title** has at most 30 letters, **About** is one plain sentence of at most 70, and **Keys** has at most 110.
- The file's name has at most 20 letters and digits before `.BAS`, and no other program here has it.
- The file is plain ASCII, up to 200 KB. Write other characters as `CHR$(n)`.

What makes a program fit in here:

- It starts with something to look at, shows its keys, and Esc always leads out.
- A game can be won and lost, and offers another round. Somebody new gets somewhere within a minute.
- Arrow keys, Space, Enter and Esc are enough wherever that makes sense, as those are the buttons on a phone.
- Better still, one can tap things. Taps and clicks reach a program as the touch of a light pen: say `PEN ON` once, and then `PEN(0)` is -1
  after a tap, at `PEN(1)`, `PEN(2)`. `PEN(3)` tells whether the finger is still down, and `PEN(4)`, `PEN(5)` where.
- If one types words, put `keyboard` among the buttons. When the fifth line begins like `Tap the ball to type your question`, a tap on the picture
  opens the phone's keyboard, too.
- It remembers the best score, if it has one. What a program writes with `OPEN` stays in the player's browser, on a disk of its own. `LoadBest` and
  `SaveBest` in [CAVE.BAS](CAVE.BAS) show how.
- It keeps time with `TIMER`, not by counting: `t# = TIMER` at the start of a round, and `DO: LOOP WHILE TIMER < t# + .05` at its end.
- It invites changes: constants at the top, each with a remark that says what happens. The site shows the first of them on the program's page.

## It has to be yours

Only send what you wrote yourself. With your entry you agree that the site shows your program, its picture and your name, and that
people can play it, change it and share their versions. The license of your code is up to you. Changes to the programs in this folder go
under the [MIT license](../LICENSE). Please:

- **Don't copy a famous game's look.** Its idea is free for all, but its board, pieces, characters, levels and name aren't. "Falling pieces"
  is fine; the same well with the same seven pieces isn't. If a picture of your game makes people say another game's name, change it.
- **Don't send listings from books, magazines or other sites, or programs that came with QBasic**, even with changes.
- **Use only music and texts that are old enough to be free**, or your own.

## Before you send it

Open it in the player at [1990called.com](https://1990called.com): paste it, or use File, Open from the web. Play it to both endings, press all the
wrong keys, and answer every question with nothing and with nonsense. Try it on a phone, too.

Before we list it, we play it ourselves, and a test plays it eight times with random keys and taps.
