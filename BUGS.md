
What is looks like:

```terminal output
master 13:22 $ printf "    hey\n    hey\n    hey\n    hey\n    hey\n    hey\n"
+-- 6 lines: hey••••••••••••••••••••••••••••••••••••••••••••••••••••••••••••••
master 13:22 $
~
~
~
~
~
```

So it has 5 extra lines that shouldn't be there at the end populated with a `~`
because of the 6 folded lines above.

Once that fold gets to the top of the screen then line by line the `~` lines go
away

---

folds are always set based on indent due to my config but that breaks TUI UIs
like lazygit or opencode

Solved by opening folds in the plugin on BufEnter for pattern = "term://"

---

Resizing a terminal window results in data loss

These steps show how to reproduce it:
```vim
:cd ~/src/neovim
:terminal
:call chansend(b:terminal_job_id, "ls -1\<CR>")
:vertical split enew
:sleep 100m
:wincmd |
:sleep 100m
:wincmd =
```

It causes the `ls -1` output to be destroyed:
```
l                          |1
m                          |~
C                          |~
B                          |~
R                          |~
c                          |~
b                          |~
0                          |~
0                          |~
0                          |~
A                          |~
I                          |~
M                          |~
C                          |~
c                          |~
c                          |~
r                          |~
master 14:15 $             |~
```

---

maybe it shouldn't be BufEnter maybe just not fold on TUIs naturally

---


```sh,unfolded
$ cd src






~
~
~
~
~
~
~
```

```sh,folded
$ cd src
+-- 6 lines: ·······································
~
~
~
~
~
~
~
```
