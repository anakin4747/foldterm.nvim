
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

---

cold start timing tests

warmed up timing tests

but maybe start with just implementing it and only fix it if its actually slow

---

@./scripts/cqfd init > /dev/null
should not match a prompt

---

```
SUCCESS foldterm folds on default bash prompt ("$ ")
SUCCESS foldterm folds on root prompt ("# ")
SUCCESS foldterm folds on docker prompt ("root@b0c1d2e3f4a5:/# ")
SUCCESS foldterm folds on podman prompt ("root@f1e2d3c4b5a6:/workdir# ")
SUCCESS foldterm folds on bash user@host prompt ("user@host:~$ ")
SUCCESS foldterm folds on sh prompt ("sh-5.2$ ")
SUCCESS foldterm folds on busybox sh root prompt ("sh-5.1# ")
SUCCESS foldterm folds on zsh prompt ("host% ")
SUCCESS foldterm folds on zsh root prompt ("host# ")
SUCCESS foldterm folds on zsh-grml prompt ("user@host% ")
SUCCESS foldterm folds on my typical prompt 1 ("main 14:31 $ ")
SUCCESS foldterm folds on my typical prompt 2 ("master 12:21 $ ")
SUCCESS foldterm folds on my typical prompt 3 ("11:39 $ ")
```

Should not match as a prompt because the prompt is in double quotes
