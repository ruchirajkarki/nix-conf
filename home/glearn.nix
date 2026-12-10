{
  config,
  pkgs,
  lib,
  ...
}: let
  # Metadata for Git aliases in home/git.nix. Every key in
  # config.programs.git.settings.alias is automatically included using its live
  # expansion from Nix so the trainer never drifts from the real config.
  gitAliasMeta = {
    # 1. Status & Diff
    st = {
      category = "Status & Diff";
      summary = "Compact branch & file status";
      when_to_use = "Your everyday status check — shows current branch, ahead/behind counts, and short file flags.";
      example = "git st";
    };
    s = {
      category = "Status & Diff";
      summary = "Minimal short status";
      when_to_use = "Quick file list without branch header.";
      example = "git s";
    };
    d = {
      category = "Status & Diff";
      summary = "Show unstaged working tree diff";
      when_to_use = "Review changes before staging them.";
      example = "git d";
    };
    df = {
      category = "Status & Diff";
      summary = "Show unstaged diff (mnemonic alias)";
      when_to_use = "Same as git d; matches gdf shell shortcut.";
      example = "git df src/";
    };
    ds = {
      category = "Status & Diff";
      summary = "Show staged changes (about to be committed)";
      when_to_use = "Always inspect staged diffs before committing.";
      example = "git ds";
    };
    dc = {
      category = "Status & Diff";
      summary = "Show staged changes (--cached)";
      when_to_use = "Alias for git diff --cached (same as git ds).";
      example = "git dc";
    };
    dt = {
      category = "Status & Diff";
      summary = "Open configured difftool";
      when_to_use = "Launch external diff viewer for complex edits.";
      example = "git dt";
    };
    dstat = {
      category = "Status & Diff";
      summary = "Summary of changed files and line counts";
      when_to_use = "Quickly gauge the footprint of your working tree changes.";
      example = "git dstat";
    };

    # 2. Branch, Switch & Cleanup
    sw = {
      category = "Branch & Switch";
      summary = "Switch branches (modern checkout)";
      when_to_use = "Prefer over checkout for switching branches safely.";
      example = "git sw main";
    };
    swc = {
      category = "Branch & Switch";
      summary = "Create and switch to a new branch";
      when_to_use = "Starting a new feature or bugfix branch.";
      example = "git swc feat/git-aliases";
    };
    co = {
      category = "Branch & Switch";
      summary = "Classic git checkout";
      when_to_use = "Detached HEAD inspection or muscle-memory checkout.";
      example = "git co HEAD~2";
    };
    cob = {
      category = "Branch & Switch";
      summary = "Create and checkout a new branch";
      when_to_use = "Classic alternative to git swc.";
      example = "git cob fix/typo";
    };
    br = {
      category = "Branch & Switch";
      summary = "List or manage local branches";
      when_to_use = "Sorted by most recently committed first via branch.sort.";
      example = "git br";
    };
    bra = {
      category = "Branch & Switch";
      summary = "List all local and remote branches";
      when_to_use = "Check remote branches after git f.";
      example = "git bra";
    };
    brd = {
      category = "Branch & Switch";
      summary = "Safely delete a merged branch (-d)";
      when_to_use = "Clean up finished local branches without risking unmerged work.";
      example = "git brd feat/done";
    };
    brdf = {
      category = "Branch & Switch";
      summary = "Force-delete a branch (-D)";
      when_to_use = "Delete an abandoned or squash-merged branch Git thinks is unmerged.";
      example = "git brD experiment/old";
      caution = "Force-deletes unmerged commits on that branch.";
    };
    default = {
      category = "Branch & Switch";
      summary = "Print repo's auto-detected default branch";
      when_to_use = "Used internally by swdef and rom across main/develop/development/master.";
      example = "git default";
    };
    swdef = {
      category = "Branch & Switch";
      summary = "Switch to the repo's auto-detected default branch";
      when_to_use = "Works uniformly across nix-conf (main), 8848soft (development), and Players Hub (develop).";
      example = "git swdef";
    };
    swm = {
      category = "Branch & Switch";
      summary = "Switch to main";
      when_to_use = "Jump directly to main.";
      example = "git swm";
    };
    swd = {
      category = "Branch & Switch";
      summary = "Switch to dev";
      when_to_use = "Jump directly to dev.";
      example = "git swd";
    };
    swdev = {
      category = "Branch & Switch";
      summary = "Switch to develop";
      when_to_use = "Jump directly to develop (e.g. Players Hub).";
      example = "git swdev";
    };
    swdv = {
      category = "Branch & Switch";
      summary = "Switch to development";
      when_to_use = "Jump directly to development (e.g. 8848soft).";
      example = "git swdv";
    };
    swt = {
      category = "Branch & Switch";
      summary = "Switch to testing";
      when_to_use = "Jump directly to testing.";
      example = "git swt";
    };
    sws = {
      category = "Branch & Switch";
      summary = "Switch to staging";
      when_to_use = "Jump directly to staging.";
      example = "git sws";
    };
    swp = {
      category = "Branch & Switch";
      summary = "Switch to production";
      when_to_use = "Jump directly to production.";
      example = "git swp";
    };
    gone = {
      category = "Branch & Switch";
      summary = "Prune origin and safely delete local branches whose remote is gone";
      when_to_use = "Run after PRs are merged and deleted on GitHub/Azure DevOps.";
      example = "git gone";
    };
    gonef = {
      category = "Branch & Switch";
      summary = "Prune origin and force-delete local ': gone]' branches";
      when_to_use = "When PRs were squash-merged on remote so git branch -d refuses.";
      example = "git gonef";
      caution = "Uses -D on branches whose remote upstream no longer exists.";
    };

    # 3. Stage, Commit, Fixup & Recovery
    a = {
      category = "Commit & Recovery";
      summary = "Stage files";
      when_to_use = "Stage specific files or paths.";
      example = "git a home/git.nix";
    };
    aa = {
      category = "Commit & Recovery";
      summary = "Stage all changes including untracked files";
      when_to_use = "Stage everything in the repo cleanly.";
      example = "git aa";
    };
    ap = {
      category = "Commit & Recovery";
      summary = "Interactive hunk-by-hunk staging";
      when_to_use = "Split unrelated changes in the same file into clean commits.";
      example = "git ap";
    };
    unstage = {
      category = "Commit & Recovery";
      summary = "Remove files from staging without losing edits";
      when_to_use = "You staged a file by mistake and want it back in working tree.";
      example = "git unstage secret.txt";
    };
    discard = {
      category = "Commit & Recovery";
      summary = "Discard unstaged working tree changes to a file";
      when_to_use = "Throw away local edits to tracked files.";
      example = "git discard src/temp.ts";
      caution = "Uncommitted working tree changes to that path are lost.";
    };
    ci = {
      category = "Commit & Recovery";
      summary = "Commit staged changes (opens editor)";
      when_to_use = "Write multi-line commit messages in Neovim.";
      example = "git ci";
    };
    cm = {
      category = "Commit & Recovery";
      summary = "Commit staged changes with inline message";
      when_to_use = "Quick single-line conventional commits.";
      example = "git cm \"feat(home): add git aliases\"";
    };
    cam = {
      category = "Commit & Recovery";
      summary = "Stage modified tracked files and commit with message";
      when_to_use = "Skip git add when only tracked files changed.";
      example = "git cam \"fix: typo\"";
    };
    amend = {
      category = "Commit & Recovery";
      summary = "Fold staged changes into last commit without editing message";
      when_to_use = "Forgot a file or tiny fix right after committing (before pushing).";
      example = "git aa && git amend";
    };
    amendm = {
      category = "Commit & Recovery";
      summary = "Amend last commit with a new message";
      when_to_use = "Fix a typo in your last commit message.";
      example = "git amendm \"fix(home): accurate message\"";
    };
    fixup = {
      category = "Commit & Recovery";
      summary = "Create a fixup! commit targeting an earlier commit";
      when_to_use = "Pairs with rebase.autoSquash = true to auto-fold during git rbi.";
      example = "git fixup abc1234";
    };
    uncommit = {
      category = "Commit & Recovery";
      summary = "Soft-undo the last commit keeping changes staged";
      when_to_use = "Committed too early or on the wrong branch; nothing is lost.";
      example = "git uncommit";
    };
    pick = {
      category = "Commit & Recovery";
      summary = "Cherry-pick a commit onto current branch";
      when_to_use = "Copy a specific fix commit from another branch.";
      example = "git pick abc1234";
    };
    pickc = {
      category = "Commit & Recovery";
      summary = "Continue cherry-pick after resolving conflicts";
      when_to_use = "After resolving conflicts during git pick.";
      example = "git pickc";
    };
    picka = {
      category = "Commit & Recovery";
      summary = "Abort an in-progress cherry-pick";
      when_to_use = "Back out cleanly from a conflicting cherry-pick.";
      example = "git picka";
    };

    # 4. Logs, History & Search
    lg = {
      category = "Logs & Search";
      summary = "Color branch graph log with relative time & author";
      when_to_use = "Best default visual history in terminal.";
      example = "git lg -n 15";
    };
    lga = {
      category = "Logs & Search";
      summary = "Graph log across ALL branches and tags";
      when_to_use = "See how feature branches relate to main/origin.";
      example = "git lga -n 25";
    };
    l = {
      category = "Logs & Search";
      summary = "Compact last 20 commits oneline";
      when_to_use = "Grab a commit SHA fast for fixup/rebase/cherry-pick.";
      example = "git l";
    };
    ls = {
      category = "Logs & Search";
      summary = "Decorated commit list (last 25)";
      when_to_use = "Clean readable log with author and branch tags.";
      example = "git ls";
    };
    ll = {
      category = "Logs & Search";
      summary = "Decorated log with file line-change stats";
      when_to_use = "See which files each recent commit touched.";
      example = "git ll";
    };
    last = {
      category = "Logs & Search";
      summary = "Inspect the most recent commit + file stats";
      when_to_use = "Verify what you just committed or amended.";
      example = "git last";
    };
    who = {
      category = "Logs & Search";
      summary = "Ranked contributor commit counts";
      when_to_use = "See who owns or contributed most to a repo or path.";
      example = "git who -- home/";
    };
    search = {
      category = "Logs & Search";
      summary = "Pickaxe search: find commits that added/removed a string";
      when_to_use = "Track down when a function, config key, or bug was introduced or deleted.";
      example = "git search \"zdiff3\"";
    };

    # 5. Fetch, Pull, Push, Rebase & Sync
    f = {
      category = "Sync & Rebase";
      summary = "Fetch all remotes and prune deleted remote branches";
      when_to_use = "Update remote-tracking refs cleanly without modifying working tree.";
      example = "git f";
    };
    pl = {
      category = "Sync & Rebase";
      summary = "Pull updates (uses pull.rebase = true)";
      when_to_use = "Sync current branch with upstream.";
      example = "git pl";
    };
    plr = {
      category = "Sync & Rebase";
      summary = "Explicit pull --rebase";
      when_to_use = "Ensure linear rebase pull even if overridden locally.";
      example = "git plr";
    };
    p = {
      category = "Sync & Rebase";
      summary = "Push current branch (auto-sets upstream on first push)";
      when_to_use = "Standard push; works on new branches via push.autoSetupRemote.";
      example = "git p";
    };
    pu = {
      category = "Sync & Rebase";
      summary = "Push and explicitly set upstream to origin/HEAD";
      when_to_use = "Explicitly bind remote tracking branch.";
      example = "git pu";
    };
    pf = {
      category = "Sync & Rebase";
      summary = "Safe force push (--force-with-lease --force-if-includes)";
      when_to_use = "ALWAYS use instead of raw --force after rebasing/amending a pushed branch.";
      example = "git pf";
      caution = "Refuses to overwrite remote commits you haven't fetched/seen locally.";
    };
    pfwl = {
      category = "Sync & Rebase";
      summary = "Alias for safe force push (--force-with-lease --force-if-includes)";
      when_to_use = "Same safe force-push as git pf for explicit muscle memory.";
      example = "git pfwl";
    };
    rb = {
      category = "Sync & Rebase";
      summary = "Rebase current branch";
      when_to_use = "Replay commits onto another branch.";
      example = "git rb main";
    };
    rbi = {
      category = "Sync & Rebase";
      summary = "Interactive rebase (auto-applies fixup! via rebase.autoSquash)";
      when_to_use = "Clean up, reorder, squash, or fold fixup commits before opening a PR.";
      example = "git rbi HEAD~4";
    };
    rbc = {
      category = "Sync & Rebase";
      summary = "Continue rebase after resolving conflicts";
      when_to_use = "After staging resolved files during a rebase.";
      example = "git rbc";
    };
    rba = {
      category = "Sync & Rebase";
      summary = "Abort rebase and restore pre-rebase state";
      when_to_use = "Escape hatch if a rebase gets messy.";
      example = "git rba";
    };
    rbs = {
      category = "Sync & Rebase";
      summary = "Skip current conflicting commit during rebase";
      when_to_use = "When a commit's change is already present upstream.";
      example = "git rbs";
    };
    rom = {
      category = "Sync & Rebase";
      summary = "Fetch origin and rebase onto origin's auto-detected default branch";
      when_to_use = "Keep your feature branch fresh on top of origin/main (or develop/development).";
      example = "git rom";
    };
    up = {
      category = "Sync & Rebase";
      summary = "Safe bidirectional sync: pull --rebase --prune && push";
      when_to_use = "Pull latest changes cleanly then push yours (unlike git-extras' destructive git sync).";
      example = "git up";
    };

    # 6. Stash, Worktree & Bisect
    sh = {
      category = "Stash, Worktree & Bisect";
      summary = "Stash uncommitted working changes";
      when_to_use = "Temporarily shelve edits (note: rebase.autoStash already handles rebases automatically).";
      example = "git sh push -m \"experiment\"";
    };
    sha = {
      category = "Stash, Worktree & Bisect";
      summary = "Apply latest stash without removing it";
      when_to_use = "Keep stash entry as backup while testing.";
      example = "git sha";
    };
    shl = {
      category = "Stash, Worktree & Bisect";
      summary = "List all stashed snapshots";
      when_to_use = "Check stash indices before applying/popping.";
      example = "git shl";
    };
    shp = {
      category = "Stash, Worktree & Bisect";
      summary = "Pop latest stash onto working tree";
      when_to_use = "Resume shelved work and remove stash entry.";
      example = "git shp";
    };
    shd = {
      category = "Stash, Worktree & Bisect";
      summary = "Drop a stash entry";
      when_to_use = "Delete an obsolete stash.";
      example = "git shd stash@{0}";
      caution = "Permanently deletes that stash entry.";
    };
    shs = {
      category = "Stash, Worktree & Bisect";
      summary = "Show full diff of the latest stash";
      when_to_use = "Inspect what's inside a stash before popping it.";
      example = "git shs";
    };
    wt = {
      category = "Stash, Worktree & Bisect";
      summary = "Manage multiple linked working trees";
      when_to_use = "Base command for multi-branch parallel checkouts.";
      example = "git wt list";
    };
    wta = {
      category = "Stash, Worktree & Bisect";
      summary = "Add a new worktree";
      when_to_use = "Check out another branch in a separate folder without stashing.";
      example = "git wta ../review pr-123";
    };
    wtl = {
      category = "Stash, Worktree & Bisect";
      summary = "List active worktrees";
      when_to_use = "See all checked-out directories and branches.";
      example = "git wtl";
    };
    wtr = {
      category = "Stash, Worktree & Bisect";
      summary = "Remove a worktree";
      when_to_use = "Clean up a sibling worktree when done.";
      example = "git wtr ../hotfix";
    };
    wtp = {
      category = "Stash, Worktree & Bisect";
      summary = "Prune stale worktree metadata";
      when_to_use = "Clean up if you deleted a worktree directory manually.";
      example = "git wtp";
    };
    wtnew = {
      category = "Stash, Worktree & Bisect";
      summary = "Create sibling worktree ../<branch> (existing or new branch)";
      when_to_use = "Fastest way to spin up a parallel checkout in a sibling directory.";
      example = "git wtnew hotfix/auth";
    };
    bs = {
      category = "Stash, Worktree & Bisect";
      summary = "Binary-search commit history to find when a bug started";
      when_to_use = "Start a bisect session with git bs start.";
      example = "git bs start";
    };
    bsb = {
      category = "Stash, Worktree & Bisect";
      summary = "Mark current commit as bad during bisect";
      when_to_use = "Current commit reproduces the bug.";
      example = "git bsb";
    };
    bsg = {
      category = "Stash, Worktree & Bisect";
      summary = "Mark commit as good during bisect";
      when_to_use = "Known-working commit (e.g. git bsg v1.2.0).";
      example = "git bsg HEAD~10";
    };
    bsr = {
      category = "Stash, Worktree & Bisect";
      summary = "Finish bisect and return to original branch";
      when_to_use = "Always run when bisect finds the culprit commit.";
      example = "git bsr";
    };

    # 7. Interactive fzf + delta Pickers
    fsw = {
      category = "fzf + delta Pickers";
      summary = "Fuzzy-switch branches sorted by latest commit with log preview";
      when_to_use = "Fastest way to jump between branches in big repos.";
      example = "git fsw";
    };
    flog = {
      category = "fzf + delta Pickers";
      summary = "Fuzzy commit browser with live delta diff preview";
      when_to_use = "Search commit messages interactively; Enter opens full delta diff in less.";
      example = "git flog";
    };
    ffix = {
      category = "fzf + delta Pickers";
      summary = "Fuzzy-pick an earlier commit and create a fixup! commit";
      when_to_use = "Stage a fix, run git ffix, pick target commit, later squash with git rbi.";
      example = "git aa && git ffix";
    };
    fsh = {
      category = "fzf + delta Pickers";
      summary = "Fuzzy-pick a stash with delta preview and apply it";
      when_to_use = "When you have multiple stashes and want to inspect before applying.";
      example = "git fsh";
    };

    # 8. Meta & Submodules
    aliases = {
      category = "Meta & Submodules";
      summary = "List all configured Git aliases sorted alphabetically";
      when_to_use = "Quick terminal grep: git aliases | grep rebase.";
      example = "git aliases";
    };
    clean-dry = {
      category = "Meta & Submodules";
      summary = "Dry-run preview of untracked files/dirs that clean would remove";
      when_to_use = "Always preview before deleting untracked files.";
      example = "git clean-dry";
    };
    subup = {
      category = "Meta & Submodules";
      summary = "Init and recursively update all submodules";
      when_to_use = "After cloning or pulling repos with nested submodules.";
      example = "git subup";
    };
    update = {
      category = "Meta & Submodules";
      summary = "Init and recursively update submodules";
      when_to_use = "Alias for git subup.";
      example = "git update";
    };
    foreach = {
      category = "Meta & Submodules";
      summary = "Run a shell command inside every submodule";
      when_to_use = "Batch-check status or branches across submodules.";
      example = "git foreach git st";
    };
  };

  zshMeta = {
    g = {
      summary = "One-letter wrapper for git (use with any git alias: g st, g lg, g fsw)";
      when_to_use = "Fastest universal way to invoke any alias in home/git.nix without typing 'git'.";
      example = "g st";
    };
    gst = {
      summary = "Zsh shortcut for git st (compact status)";
      when_to_use = "Muscle-memory instant status check.";
      example = "gst";
    };
    gs = {
      summary = "Zsh shortcut for git stash";
      when_to_use = "Quickly stash or pass stash subcommands.";
      example = "gs list";
    };
    gsw = {
      summary = "Zsh shortcut for git switch";
      when_to_use = "Switch branches directly from Zsh.";
      example = "gsw main";
    };
    gswc = {
      summary = "Zsh shortcut for git switch -c";
      when_to_use = "Create and switch to a new branch directly from Zsh.";
      example = "gswc feat/search";
    };
    gpl = {
      summary = "Zsh shortcut for git pull";
      when_to_use = "Pull updates quickly.";
      example = "gpl";
    };
    gplr = {
      summary = "Zsh shortcut for git pull --rebase";
      when_to_use = "Pull with rebase explicitly.";
      example = "gplr";
    };
    gps = {
      summary = "Zsh shortcut for git push";
      when_to_use = "Push current branch quickly.";
      example = "gps";
    };
    gpf = {
      summary = "Zsh shortcut for git pf (safe force-with-lease push)";
      when_to_use = "Safe force push after amending/rebasing a feature branch.";
      example = "gpf";
    };
    gcmsg = {
      summary = "Zsh shortcut for git commit -m";
      when_to_use = "Quick inline commit from Zsh.";
      example = "gcmsg \"fix: handle nil\"";
    };
    gdf = {
      summary = "Zsh shortcut for git diff";
      when_to_use = "View unstaged diff via delta.";
      example = "gdf";
    };
    glg = {
      summary = "Zsh shortcut for git lg (graph log)";
      when_to_use = "Instant pretty branch graph.";
      example = "glg -n 10";
    };
  };

  gitAliasItems =
    lib.mapAttrsToList (
      name: expansion: let
        meta = gitAliasMeta.${name} or {};
      in {
        id = "git-alias:${name}";
        command = "git ${name}";
        expansion = toString expansion;
        layer = "git-alias";
        category = meta.category or "Custom";
        summary = meta.summary or "Custom Git alias from home/git.nix";
        when_to_use = meta.when_to_use or "Configured directly in home/git.nix.";
        example = meta.example or "git ${name}";
        caution = meta.caution or "";
      }
    )
    config.programs.git.settings.alias;

  zshItems = lib.filter (x: x != null) (
    lib.mapAttrsToList (
      name: expansion:
        if builtins.hasAttr name zshMeta
        then let
          meta = zshMeta.${name};
        in {
          id = "zsh:${name}";
          command = name;
          expansion = toString expansion;
          layer = "zsh";
          category = "Zsh Shortcuts";
          summary = meta.summary;
          when_to_use = meta.when_to_use;
          example = meta.example;
          caution = "";
        }
        else null
    )
    config.home.shellAliases
  );

  gitExtrasItems = [
    {
      id = "git-extras:summary";
      command = "git summary";
      expansion = "git-extras: repository age, commits, active days, contributors";
      layer = "git-extras";
      category = "git-extras Insights";
      summary = "High-level repository health and contributor summary";
      when_to_use = "First command when onboarding onto an unfamiliar codebase.";
      example = "git summary";
      caution = "";
    }
    {
      id = "git-extras:info";
      command = "git info";
      expansion = "git-extras: remotes, branches, tags, and latest commit info";
      layer = "git-extras";
      category = "git-extras Insights";
      summary = "Show remote URLs, branches, configuration, and last commit";
      when_to_use = "Quickly inspect repo remotes and branch layout.";
      example = "git info";
      caution = "";
    }
    {
      id = "git-extras:effort";
      command = "git effort";
      expansion = "git-extras: commit count and active days per file";
      layer = "git-extras";
      category = "git-extras Insights";
      summary = "Find hotspot files with the highest churn";
      when_to_use = "Spot complex or frequently changed files before refactoring.";
      example = "git effort --above 5";
      caution = "";
    }
    {
      id = "git-extras:standup";
      command = "git standup";
      expansion = "git-extras: recall your recent commits across branches";
      layer = "git-extras";
      category = "git-extras Insights";
      summary = "Show commits you made recently for daily standups";
      when_to_use = "Prep for daily Teams/standup updates.";
      example = "git standup -d 3";
      caution = "";
    }
    {
      id = "git-extras:authors";
      command = "git authors";
      expansion = "git-extras: generate or print repository authors list";
      layer = "git-extras";
      category = "git-extras Insights";
      summary = "List repository contributors cleanly";
      when_to_use = "View contributor list without modifying files using --list.";
      example = "git authors --list";
      caution = "";
    }
    {
      id = "git-extras:wip";
      command = "git wip";
      expansion = "git-extras: git add --all && git commit -m 'WIP'";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Snapshot all current changes into a quick WIP commit";
      when_to_use = "Need to switch branches urgently and come back cleanly with git unwip.";
      example = "git wip";
      caution = "";
    }
    {
      id = "git-extras:unwip";
      command = "git unwip";
      expansion = "git-extras: soft-undo HEAD only if commit message is 'WIP'";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Safely undo a WIP commit back into your working tree";
      when_to_use = "Guards against accidentally undoing real commits (refuses unless HEAD == WIP).";
      example = "git unwip";
      caution = "";
    }
    {
      id = "git-extras:undo";
      command = "git undo";
      expansion = "git-extras: soft-reset the last N commits (default 1)";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Undo recent commit(s) while keeping changes staged/working";
      when_to_use = "Even supports undoing 2 or 3 commits: git undo 2.";
      example = "git undo 1";
      caution = "";
    }
    {
      id = "git-extras:ignore";
      command = "git ignore";
      expansion = "git-extras: append patterns to .gitignore from CLI";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Add ignore patterns to .gitignore without opening an editor";
      when_to_use = "Quickly ignore local temp files or artifacts.";
      example = "git ignore \"*.local\"";
      caution = "";
    }
    {
      id = "git-extras:root";
      command = "git root";
      expansion = "git-extras: git rev-parse --show-toplevel";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Print the root directory path of the current Git repository";
      when_to_use = "Jump to repo root with: cd $(git root).";
      example = "cd $(git root)";
      caution = "";
    }
    {
      id = "git-extras:lock";
      command = "git lock";
      expansion = "git-extras: git update-index --assume-unchanged <file>";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Ignore local edits to a tracked config file without changing .gitignore";
      when_to_use = "Tweak a tracked local config temporarily; pair with git unlock later.";
      example = "git lock config.local.json";
      caution = "";
    }
    {
      id = "git-extras:unlock";
      command = "git unlock";
      expansion = "git-extras: git update-index --no-assume-unchanged <file>";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Resume tracking local changes to a locked file";
      when_to_use = "Reverse git lock.";
      example = "git unlock config.local.json";
      caution = "";
    }
    {
      id = "git-extras:delete-merged-branches";
      command = "git delete-merged-branches";
      expansion = "git-extras: delete local branches already merged into HEAD";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Bulk-delete merged local branches";
      when_to_use = "Housekeeping on main/develop (or use git gone for remote-deleted branches).";
      example = "git delete-merged-branches";
      caution = "";
    }
    {
      id = "git-extras:sync";
      command = "git sync";
      expansion = "git-extras: DESTRUCTIVE fetch + reset --hard + clean -dfx";
      layer = "git-extras";
      category = "git-extras Workflow";
      summary = "Wipe all local changes and match remote branch";
      when_to_use = "Only when you intentionally want to discard ALL local work (use git up for normal rebase+push!).";
      example = "git sync";
      caution = "Prompts for confirmation, then runs reset --hard and clean -dfx! Prefer git up for normal syncing.";
    }
  ];

  gitSettings = config.programs.git.settings;
  gitConfigItems = [
    {
      id = "git-config:rerere.enabled";
      command = "rerere.enabled";
      expansion = "${lib.boolToString gitSettings.rerere.enabled} (autoupdate=${lib.boolToString gitSettings.rerere.autoupdate})";
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Reuse Recorded Resolution — Git remembers how you resolved a conflict";
      when_to_use = "Saves massive time during long-lived rebases where the same conflict recurs.";
      example = "git config rerere.enabled";
      caution = "";
    }
    {
      id = "git-config:merge.conflictStyle";
      command = "merge.conflictStyle";
      expansion = toString gitSettings.merge.conflictStyle;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Shows common ancestor (|||||||) between ours and theirs in conflicts";
      when_to_use = "Makes understanding WHY both sides changed lines vastly easier during merges/rebases.";
      example = "git config merge.conflictStyle";
      caution = "";
    }
    {
      id = "git-config:rebase.autoStash";
      command = "rebase.autoStash";
      expansion = lib.boolToString gitSettings.rebase.autoStash;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Automatically stash dirty working tree before rebase/pull and re-apply after";
      when_to_use = "Lets you run git pl / git rom without manually stashing first.";
      example = "git config rebase.autoStash";
      caution = "";
    }
    {
      id = "git-config:rebase.autoSquash";
      command = "rebase.autoSquash";
      expansion = lib.boolToString gitSettings.rebase.autoSquash;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Automatically reorder and fold fixup! / squash! commits during git rbi";
      when_to_use = "Pairs directly with git fixup and git ffix.";
      example = "git config rebase.autoSquash";
      caution = "";
    }
    {
      id = "git-config:rebase.updateRefs";
      command = "rebase.updateRefs";
      expansion = lib.boolToString gitSettings.rebase.updateRefs;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Automatically update stacked branch pointers when rebasing";
      when_to_use = "Essential when working with stacked PR branches.";
      example = "git config rebase.updateRefs";
      caution = "";
    }
    {
      id = "git-config:diff.algorithm";
      command = "diff.algorithm";
      expansion = "${toString gitSettings.diff.algorithm} (colorMoved=${toString gitSettings.diff.colorMoved})";
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Cleaner, more readable diffs for moved or refactored functions";
      when_to_use = "Reduces noisy interleaved +/- hunks automatically across all git diff commands.";
      example = "git config diff.algorithm";
      caution = "";
    }
    {
      id = "git-config:branch.sort";
      command = "branch.sort";
      expansion = toString gitSettings.branch.sort;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Sort git branch output by most recent commit first";
      when_to_use = "Puts active branches right at the top of git br.";
      example = "git br";
      caution = "";
    }
    {
      id = "git-config:push.autoSetupRemote";
      command = "push.autoSetupRemote";
      expansion = "${lib.boolToString gitSettings.push.autoSetupRemote} (default=${toString gitSettings.push.default})";
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "First git p on a new branch sets upstream automatically without errors";
      when_to_use = "Eliminates 'fatal: The current branch has no upstream branch'.";
      example = "git p";
      caution = "";
    }
    {
      id = "git-config:fetch.prune";
      command = "fetch.prune";
      expansion = "${lib.boolToString gitSettings.fetch.prune} (pruneTags=${lib.boolToString gitSettings.fetch.pruneTags})";
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Automatically prune deleted remote-tracking branches on every fetch/pull";
      when_to_use = "Keeps origin/* refs accurate so git gone works reliably.";
      example = "git f";
      caution = "";
    }
    {
      id = "git-config:help.autocorrect";
      command = "help.autocorrect";
      expansion = toString gitSettings.help.autocorrect;
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Prompts y/N to run the closest Git command/alias when you make a typo";
      when_to_use = "Catches typos safely without silently executing the wrong command.";
      example = "git statu";
      caution = "";
    }
    {
      id = "git-config:delta";
      command = "delta pager";
      expansion = "enabled=${lib.boolToString config.programs.delta.enable}, line-numbers, navigate";
      layer = "git-config";
      category = "Git Config Behavior";
      summary = "Syntax-highlighted pager with side-by-side/line numbers and n/N navigation";
      when_to_use = "Press n / N inside git d or git show to jump between modified files.";
      example = "git d";
      caution = "";
    }
  ];

  catalogJson = pkgs.writeText "glearn-catalog.json" (builtins.toJSON {
    generated_by = "nix-conf home/glearn.nix";
    items = gitAliasItems ++ zshItems ++ gitExtrasItems ++ gitConfigItems;
  });

  glearnPkg = pkgs.buildGoModule {
    pname = "glearn";
    version = "0.1.0";
    src = ../tools/glearn;
    vendorHash = "sha256-JGQ/UHaGj8t8G/stfcTTnGtifw8ZfbxCzByzH5METyo=";
    nativeBuildInputs = [pkgs.makeWrapper];
    nativeCheckInputs = [pkgs.git];

    postInstall = ''
      mkdir -p $out/share/glearn
      cp ${catalogJson} $out/share/glearn/catalog.json
      wrapProgram $out/bin/glearn \
        --set GLEARN_CATALOG "$out/share/glearn/catalog.json"
      ln -s $out/bin/glearn $out/bin/git-learn
    '';
  };
in {
  home.packages = [glearnPkg];

  xdg.configFile."glearn/catalog.json".source = catalogJson;
}
