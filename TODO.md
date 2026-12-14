
folding on PS1 in vim terminals like this for moving around your terminal

```
(nix) 2 master 13:45 $ bash -x configure
+--100 lines: sfdjhk-------------------
(nix) master 13:45 $ ./configure --help
+--100 lines: sfdjhk-------------------
(nix) master 13:45 $ ./co
```

It closes at your PS1 but also at the defaults of common shells so it will need
to support this


---

foldterm folds on default PS1 prompt
foldterm folds on root PS1 prompt
foldterm folds on default docker prompt
foldterm folds on default ... prompt
foldterm folds in bash
foldterm folds in sh
foldterm folds in zsh
foldterm folds in ...

---

`set statuscolumn=%{foldlevel(v:lnum)}\ `
