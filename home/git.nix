{
  lib,
  host,
  ...
}: {
  # `programs.git` generates ~/.config/git/config; remove ~/.gitconfig so Git
  # doesn't ignore XDG config. Machine-specific git settings (e.g. WSL
  # credential helper in home/wsl.nix) must be declared in Nix.
  # https://git-scm.com/docs/git-config#Documentation/git-config.txt---global
  home.activation.removeExistingGitconfig = lib.hm.dag.entryBefore ["checkLinkTargets"] ''
    rm -f ~/.gitconfig
  '';

  programs.git = {
    enable = true;
    lfs.enable = true;

    # Personal GitHub repos only: personal email, plus SSH commit/tag signing on
    # hosts that set `signCommits` (they need ~/.ssh/id_ed25519, registered on
    # GitHub as a signing key). Work repos keep the host identity below.
    includes = map (url: {
      condition = "hasconfig:remote.*.url:${url}";
      contents = lib.recursiveUpdate {user.email = "ruchirajkarki@gmail.com";} (lib.optionalAttrs (host.signCommits or false) {
        user.signingKey = "~/.ssh/id_ed25519.pub";
        gpg.format = "ssh";
        commit.gpgSign = true;
        tag.gpgSign = true;
      });
    }) ["git@github.com:ruchirajkarki/**" "https://github.com/ruchirajkarki/**"];

    settings = {
      user = {
        name = host.gitName;
        email = host.gitEmail;
      };

      init.defaultBranch = "main";
      push = {
        autoSetupRemote = true;
        default = "current";
      };
      pull.rebase = true;
      fetch = {
        prune = true;
        pruneTags = true;
      };
      rebase = {
        autoStash = true;
        autoSquash = true;
        updateRefs = true;
      };
      rerere = {
        enabled = true;
        autoupdate = true;
      };
      branch.sort = "-committerdate";
      tag.sort = "version:refname";
      diff = {
        algorithm = "histogram";
        colorMoved = "default";
      };
      merge.conflictStyle = "zdiff3";
      help.autocorrect = "prompt";

      # Curated git aliases across 8 categories. Avoids names already provided
      # as binaries by git-extras (root, wip, unwip, undo, sync, info, summary,
      # ignore, effort, lock, release, alias, cp, etc.) so nothing is shadowed.
      alias = {
        # 1. Status & Diff
        st = "status -sb";
        s = "status -s";
        d = "diff";
        df = "diff";
        ds = "diff --staged";
        dc = "diff --cached";
        dt = "difftool";
        dstat = "diff --stat";

        # 2. Branch, Switch & Cleanup
        sw = "switch";
        swc = "switch -c";
        co = "checkout";
        cob = "checkout -b";
        br = "branch";
        bra = "branch -a";
        brd = "branch -d";
        brdf = "branch -D";
        default = ''!git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || { git show-ref --verify --quiet refs/heads/main && echo main || { git show-ref --verify --quiet refs/heads/develop && echo develop || { git show-ref --verify --quiet refs/heads/development && echo development || echo master; }; }; }'';
        swdef = ''!git switch "$(git default)"'';
        swm = "switch main";
        swd = "switch dev";
        swdev = "switch develop";
        swdv = "switch development";
        swt = "switch testing";
        sws = "switch staging";
        swp = "switch production";
        gone = "!git fetch --prune && git branch -vv | awk '/: gone]/{print $1}' | while IFS= read -r b; do [ -n \"$b\" ] && git branch -d \"$b\"; done";
        gonef = "!git fetch --prune && git branch -vv | awk '/: gone]/{print $1}' | while IFS= read -r b; do [ -n \"$b\" ] && git branch -D \"$b\"; done";

        # 3. Stage, Commit, Fixup & Recovery
        a = "add";
        aa = "add --all";
        ap = "add --patch";
        unstage = "restore --staged --";
        discard = "restore --";
        ci = "commit";
        cm = "commit --message";
        cam = "commit --all --message";
        amend = "commit --amend --no-edit";
        amendm = "commit --amend --message";
        fixup = "commit --fixup";
        uncommit = "reset --soft HEAD~1";
        pick = "cherry-pick";
        pickc = "cherry-pick --continue";
        picka = "cherry-pick --abort";

        # 4. Logs, History & Search
        lg = "log --graph --pretty=format:'%C(yellow)%h%Creset -%C(auto)%d%Creset %s %C(green)(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        lga = "log --all --graph --pretty=format:'%C(yellow)%h%Creset -%C(auto)%d%Creset %s %C(green)(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        l = "log --oneline -n 20";
        ls = "log --pretty=format:'%C(yellow)%h%C(auto)%d %Creset%s %C(blue)[%cn]' --decorate -n 25";
        ll = "log --pretty=format:'%C(yellow)%h%C(auto)%d %Creset%s %C(blue)[%cn]' --decorate --numstat -n 15";
        last = "log -1 HEAD --stat";
        who = "shortlog -sn --no-merges";
        search = "log -S";

        # 5. Fetch, Pull, Push, Rebase & Sync
        f = "fetch --all --prune";
        pl = "pull";
        plr = "pull --rebase";
        p = "push";
        pu = "push -u origin HEAD";
        pf = "push --force-with-lease --force-if-includes";
        pfwl = "push --force-with-lease --force-if-includes";
        rb = "rebase";
        rbi = "rebase --interactive";
        rbc = "rebase --continue";
        rba = "rebase --abort";
        rbs = "rebase --skip";
        rom = ''!git fetch origin --prune && git rebase "origin/$(git default)"'';
        up = "!git pull --rebase --prune && git push";

        # 6. Stash, Worktree & Bisect
        sh = "stash";
        sha = "stash apply";
        shl = "stash list";
        shp = "stash pop";
        shd = "stash drop";
        shs = "stash show -p";
        wt = "worktree";
        wta = "worktree add";
        wtl = "worktree list";
        wtr = "worktree remove";
        wtp = "worktree prune";
        wtnew = ''!f() { git worktree add "../$1" "$1" 2>/dev/null || git worktree add "../$1" -b "$1"; }; f'';
        bs = "bisect";
        bsb = "bisect bad";
        bsg = "bisect good";
        bsr = "bisect reset";

        # 7. Interactive fzf + delta Pickers
        fsw = ''!b=$(git branch --sort=-committerdate --format='%(refname:short)' | fzf --height=40% --reverse --preview='git log -n 15 --oneline --color=always {}') && [ -n "$b" ] && git switch "$b"'';
        flog = "!git log --oneline --color=always | fzf --ansi --no-sort --reverse --preview='echo {} | cut -d\" \" -f1 | xargs -I% git show --color=always % | delta' --bind='enter:execute(echo {} | cut -d\" \" -f1 | xargs -I% git show --color=always % | delta | less -R)'";
        ffix = ''!sha=$(git log -n 30 --oneline --color=always | fzf --ansi --no-sort --reverse --preview='echo {} | cut -d" " -f1 | xargs -I% git show --stat --color=always %' | cut -d' ' -f1) && [ -n "$sha" ] && git commit --fixup "$sha"'';
        fsh = ''!s=$(git stash list | fzf --reverse --preview='echo {} | cut -d: -f1 | xargs -I% git stash show -p --color=always % | delta' | cut -d: -f1) && [ -n "$s" ] && git stash apply "$s"'';

        # 8. Meta & Submodules
        aliases = "!git config --get-regexp '^alias\\.' | sed 's/^alias\\.//; s/ / = /' | sort";
        clean-dry = "clean -nd";
        subup = "submodule update --init --recursive";
        update = "submodule update --init --recursive";
        foreach = "submodule foreach";
      };
    };
  };

  programs.delta = {
    # command-line utility to get a better-looking diff output for Git
    enable = true;
    enableGitIntegration = true;
    options = {
      "true-color" = "always";
      "line-numbers" = true;
      navigate = true;
      light = false;

      interactive = {
        "keep-plus-minus-markers" = false;
      };

      decorations = {
        "commit-decoration-style" = "blue ol";
        "commit-style" = "raw";
        "file-style" = "omit";
        "hunk-header-decoration-style" = "blue box";
        "hunk-header-file-style" = "red";
        "hunk-header-line-number-style" = "#067a00";
        "hunk-header-style" = "file line-number syntax";
      };
    };
  };
}
