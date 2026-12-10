package lab

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

// Challenge defines a hands-on disposable /tmp Git sandbox exercise.
type Challenge struct {
	ID          string
	Title       string
	Difficulty  string
	Category    string
	Goal        string
	Hints       []string
	Setup       func(baseDir string) (repoDir string, err error)
	Verify      func(baseDir, repoDir string) (ok bool, detail string)
}

// Instance holds an active temporary sandbox on disk.
type Instance struct {
	Challenge Challenge
	BaseDir   string
	RepoDir   string
}

// Cleanup removes the temporary sandbox directory.
func (in *Instance) Cleanup() {
	if in != nil && in.BaseDir != "" {
		_ = os.RemoveAll(in.BaseDir)
	}
}

// Start creates and initializes a fresh temporary sandbox for the challenge.
func Start(c Challenge) (*Instance, error) {
	base, err := os.MkdirTemp("", "glearn-lab-"+c.ID+"-*")
	if err != nil {
		return nil, err
	}
	repoDir, err := c.Setup(base)
	if err != nil {
		_ = os.RemoveAll(base)
		return nil, fmt.Errorf("setup %s: %w", c.ID, err)
	}
	return &Instance{
		Challenge: c,
		BaseDir:   base,
		RepoDir:   repoDir,
	}, nil
}

// ShellCommand builds an interactive shell command inside the sandbox repo.
func (in *Instance) ShellCommand() *exec.Cmd {
	sh := os.Getenv("SHELL")
	if sh == "" {
		sh = "/bin/sh"
	}
	banner := fmt.Sprintf(
		"\n\033[1;36m=== glearn Lab: %s [%s] ===\033[0m\n\033[2mRepo:\033[0m %s\n\033[1mGoal:\033[0m %s\n\033[33mHints:\033[0m %s\n\033[32mRun your git commands here, then type 'exit' to verify.\033[0m\n",
		in.Challenge.Title,
		in.Challenge.Difficulty,
		in.RepoDir,
		in.Challenge.Goal,
		strings.Join(in.Challenge.Hints, " | "),
	)
	cmd := exec.Command("/bin/sh", "-c", `printf '%s\n' "$GLEARN_BANNER"; exec "$GLEARN_SHELL" -i`)
	cmd.Dir = in.RepoDir
	cmd.Env = append(os.Environ(),
		"GLEARN_BANNER="+banner,
		"GLEARN_SHELL="+sh,
	)
	return cmd
}

// Verify checks whether the challenge's goal state has been achieved.
func (in *Instance) Verify() (bool, string) {
	return in.Challenge.Verify(in.BaseDir, in.RepoDir)
}

func runGit(dir string, args ...string) (string, error) {
	cmd := exec.Command("git", args...)
	cmd.Dir = dir
	out, err := cmd.CombinedOutput()
	return strings.TrimSpace(string(out)), err
}

func initRepo(dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	for _, args := range [][]string{
		{"init", "-b", "main"},
		{"config", "user.name", "Sandbox Learner"},
		{"config", "user.email", "learner@example.com"},
		{"config", "rerere.enabled", "true"},
		{"config", "merge.conflictStyle", "zdiff3"},
	} {
		if out, err := runGit(dir, args...); err != nil {
			return fmt.Errorf("git %v: %s (%w)", args, out, err)
		}
	}
	return nil
}

func writeFile(dir, name, content string) error {
	p := filepath.Join(dir, name)
	if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
		return err
	}
	return os.WriteFile(p, []byte(content), 0o644)
}

func commitFile(dir, name, content, msg string) (string, error) {
	if err := writeFile(dir, name, content); err != nil {
		return "", err
	}
	if out, err := runGit(dir, "add", name); err != nil {
		return "", fmt.Errorf("add: %s (%w)", out, err)
	}
	if out, err := runGit(dir, "commit", "-m", msg); err != nil {
		return "", fmt.Errorf("commit: %s (%w)", out, err)
	}
	return runGit(dir, "rev-parse", "--short", "HEAD")
}

// All returns the curated hands-on sandbox challenges.
func All() []Challenge {
	return []Challenge{
		{
			ID:         "wip-save",
			Title:      "Save Dirty Work as WIP",
			Difficulty: "Beginner",
			Category:   "git-extras & Recovery",
			Goal:       "You have a modified file (app.txt) and an untracked file (draft.txt). Save everything into a quick WIP commit in one command without typing a commit message.",
			Hints:      []string{"git wip (from git-extras)", "Check with: git st && git last"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "app.txt", "v1\n", "chore: init"); err != nil {
					return "", err
				}
				if err := writeFile(repo, "app.txt", "v1\nhalf-written code\n"); err != nil {
					return "", err
				}
				if err := writeFile(repo, "draft.txt", "todo notes\n"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				subj, err := runGit(repo, "log", "-1", "--pretty=%s")
				if err != nil {
					return false, "could not read HEAD commit"
				}
				st, _ := runGit(repo, "status", "--porcelain")
				if strings.TrimSpace(subj) == "WIP" && st == "" {
					return true, "Clean working tree and HEAD commit is 'WIP'!"
				}
				return false, fmt.Sprintf("Expected HEAD subject 'WIP' and clean tree; got subject=%q, status=%q", subj, st)
			},
		},
		{
			ID:         "unwip-restore",
			Title:      "Safely Restore a WIP Commit",
			Difficulty: "Beginner",
			Category:   "git-extras & Recovery",
			Goal:       "HEAD is currently a 'WIP' commit. Undo that WIP commit safely while keeping all changes in your working tree/index.",
			Hints:      []string{"git unwip (only undoes if HEAD is WIP!)", "Or git uncommit"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "app.txt", "v1\n", "chore: init"); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "draft.txt", "work in progress\n", "WIP"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				subj, _ := runGit(repo, "log", "-1", "--pretty=%s")
				if _, err := os.Stat(filepath.Join(repo, "draft.txt")); err != nil {
					return false, "draft.txt disappeared from working tree — use soft reset / git unwip!"
				}
				if strings.TrimSpace(subj) == "chore: init" {
					return true, "HEAD restored to 'chore: init' with draft.txt intact!"
				}
				return false, fmt.Sprintf("Expected HEAD to be 'chore: init', got %q", subj)
			},
		},
		{
			ID:         "uncommit-soft",
			Title:      "Soft-Undo the Last Commit",
			Difficulty: "Beginner",
			Category:   "Commit & Amend",
			Goal:       "You committed 'oops: premature commit' with feature.txt. Undo the commit while keeping feature.txt staged ready for a better commit.",
			Hints:      []string{"git uncommit (alias for reset --soft HEAD~1)", "Or git undo (from git-extras)"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# demo\n", "chore: init"); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "feature.txt", "new feature\n", "oops: premature commit"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				subj, _ := runGit(repo, "log", "-1", "--pretty=%s")
				cached, _ := runGit(repo, "diff", "--cached", "--name-only")
				if strings.TrimSpace(subj) == "chore: init" && strings.Contains(cached, "feature.txt") {
					return true, "Commit undone and feature.txt remains staged!"
				}
				return false, fmt.Sprintf("Expected HEAD='chore: init' and feature.txt staged; got HEAD=%q staged=%q", subj, cached)
			},
		},
		{
			ID:         "amend-no-edit",
			Title:      "Fold Forgotten File Into Last Commit",
			Difficulty: "Beginner",
			Category:   "Commit & Amend",
			Goal:       "You forgot to include login.test.ts in 'feat: add login' (it is already staged). Fold it into the existing commit without changing the commit message.",
			Hints:      []string{"git amend (commit --amend --no-edit)"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# demo\n", "chore: init"); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "login.ts", "export const login = () => true\n", "feat: add login"); err != nil {
					return "", err
				}
				if err := writeFile(repo, "login.test.ts", "test('login', () => {})\n"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "add", "login.test.ts"); err != nil {
					return "", fmt.Errorf("stage test: %s (%w)", out, err)
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				cnt, _ := runGit(repo, "rev-list", "--count", "HEAD")
				subj, _ := runGit(repo, "log", "-1", "--pretty=%s")
				files, _ := runGit(repo, "show", "--name-only", "--pretty=format:", "HEAD")
				if strings.TrimSpace(cnt) == "2" && strings.TrimSpace(subj) == "feat: add login" && strings.Contains(files, "login.test.ts") {
					return true, "login.test.ts folded cleanly into 'feat: add login' (still 2 commits)!"
				}
				return false, fmt.Sprintf("Expected 2 commits with login.test.ts in 'feat: add login'; got count=%s, subj=%q", cnt, subj)
			},
		},
		{
			ID:         "fixup-target",
			Title:      "Create a Fixup Commit with fzf",
			Difficulty: "Intermediate",
			Category:   "fzf & Rebase",
			Goal:       "A fix for api.go is staged. Target the earlier 'feat: api' commit (not 'docs: readme') with a fixup! commit so rebase --autosquash can fold it automatically.",
			Hints:      []string{"git ffix (interactive fzf picker!)", "Or: git l then git fixup <sha>"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# api\n", "chore: init"); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "api.go", "package api\nfunc Ok() bool { return false }\n", "feat: api"); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# api docs\n", "docs: readme"); err != nil {
					return "", err
				}
				if err := writeFile(repo, "api.go", "package api\nfunc Ok() bool { return true }\n"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "add", "api.go"); err != nil {
					return "", fmt.Errorf("stage: %s (%w)", out, err)
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				subj, _ := runGit(repo, "log", "-1", "--pretty=%s")
				if strings.TrimSpace(subj) == "fixup! feat: api" {
					return true, "Created 'fixup! feat: api' targeting the exact commit!"
				}
				return false, fmt.Sprintf("Expected HEAD subject 'fixup! feat: api', got %q", subj)
			},
		},
		{
			ID:         "gone-cleanup",
			Title:      "Prune Gone Tracking Branches",
			Difficulty: "Intermediate",
			Category:   "Branch & Cleanup",
			Goal:       "The remote branch for 'merged-old' was deleted on origin, leaving its local tracking branch marked ': gone]'. Clean up gone local branches without deleting 'active-feat'.",
			Hints:      []string{"git gone (fetch --prune + safe delete gone branches)", "Inspect first with: git br -vv"},
			Setup: func(base string) (string, error) {
				origin := filepath.Join(base, "origin.git")
				repo := filepath.Join(base, "repo")
				if err := os.MkdirAll(origin, 0o755); err != nil {
					return "", err
				}
				if out, err := runGit(origin, "init", "--bare", "-b", "main"); err != nil {
					return "", fmt.Errorf("bare init: %s (%w)", out, err)
				}
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# repo\n", "chore: init"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "remote", "add", "origin", origin); err != nil {
					return "", fmt.Errorf("remote add: %s (%w)", out, err)
				}
				if out, err := runGit(repo, "push", "-u", "origin", "main"); err != nil {
					return "", fmt.Errorf("push main: %s (%w)", out, err)
				}
				// Create merged-old, push, merge to main (fast-forward/no-op since same commit), then delete on origin.
				for _, args := range [][]string{
					{"checkout", "-b", "merged-old"},
					{"push", "-u", "origin", "merged-old"},
					{"checkout", "-b", "active-feat"},
					{"push", "-u", "origin", "active-feat"},
					{"checkout", "main"},
					{"push", "origin", "--delete", "merged-old"},
				} {
					if out, err := runGit(repo, args...); err != nil {
						return "", fmt.Errorf("git %v: %s (%w)", args, out, err)
					}
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				branches, _ := runGit(repo, "branch", "--format=%(refname:short)")
				hasOld := false
				hasActive := false
				for _, line := range strings.Split(branches, "\n") {
					switch strings.TrimSpace(line) {
					case "merged-old":
						hasOld = true
					case "active-feat":
						hasActive = true
					}
				}
				if !hasOld && hasActive {
					return true, "'merged-old' pruned cleanly while 'active-feat' stayed intact!"
				}
				return false, fmt.Sprintf("Expected merged-old deleted and active-feat kept; branches=%q", branches)
			},
		},
		{
			ID:         "worktree-new",
			Title:      "Spin Up a Sibling Worktree",
			Difficulty: "Intermediate",
			Category:   "Worktrees",
			Goal:       "Without disturbing your current main checkout, create a sibling worktree named 'hotfix' in ../hotfix on branch 'hotfix'.",
			Hints:      []string{"git wtnew hotfix", "Check afterwards with: git wtl"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# app\n", "chore: init"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(base, repo string) (bool, string) {
				wtList, _ := runGit(repo, "worktree", "list")
				hotfixDir := filepath.Join(base, "hotfix")
				if _, err := os.Stat(hotfixDir); err == nil && strings.Contains(wtList, "hotfix") {
					return true, "Sibling worktree ../hotfix created on branch hotfix!"
				}
				return false, fmt.Sprintf("Expected ../hotfix worktree; worktree list:\n%s", wtList)
			},
		},
		{
			ID:         "rom-rebase",
			Title:      "Rebase Feature onto Auto-Detected Default",
			Difficulty: "Intermediate",
			Category:   "Sync & Rebase",
			Goal:       "origin/main moved ahead while you worked on feat/ui. Fetch origin and rebase feat/ui onto origin's default branch automatically.",
			Hints:      []string{"git rom (uses git default -> origin/main)", "Verify with: git lg"},
			Setup: func(base string) (string, error) {
				origin := filepath.Join(base, "origin.git")
				repo := filepath.Join(base, "repo")
				upstream := filepath.Join(base, "upstream")
				if err := os.MkdirAll(origin, 0o755); err != nil {
					return "", err
				}
				if out, err := runGit(origin, "init", "--bare", "-b", "main"); err != nil {
					return "", fmt.Errorf("bare init: %s (%w)", out, err)
				}
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "base.txt", "base\n", "chore: init"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "remote", "add", "origin", origin); err != nil {
					return "", fmt.Errorf("remote: %s (%w)", out, err)
				}
				if out, err := runGit(repo, "push", "-u", "origin", "main"); err != nil {
					return "", fmt.Errorf("push: %s (%w)", out, err)
				}
				// Simulate teammate pushing to origin/main from a second clone.
				if out, err := runGit(base, "clone", origin, upstream); err != nil {
					return "", fmt.Errorf("clone upstream: %s (%w)", out, err)
				}
				_, _ = runGit(upstream, "config", "user.name", "Teammate")
				_, _ = runGit(upstream, "config", "user.email", "team@example.com")
				if _, err := commitFile(upstream, "teammate.txt", "upstream change\n", "feat: upstream commit"); err != nil {
					return "", err
				}
				if out, err := runGit(upstream, "push", "origin", "main"); err != nil {
					return "", fmt.Errorf("push upstream: %s (%w)", out, err)
				}
				// Now create feat/ui locally and set origin/HEAD.
				_, _ = runGit(repo, "remote", "set-head", "origin", "main")
				if out, err := runGit(repo, "switch", "-c", "feat/ui"); err != nil {
					return "", fmt.Errorf("switch: %s (%w)", out, err)
				}
				if _, err := commitFile(repo, "ui.txt", "ui button\n", "feat: ui button"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				_, err := runGit(repo, "merge-base", "--is-ancestor", "origin/main", "HEAD")
				_, errFile := os.Stat(filepath.Join(repo, "teammate.txt"))
				subj, _ := runGit(repo, "log", "-1", "--pretty=%s")
				if err == nil && errFile == nil && strings.TrimSpace(subj) == "feat: ui button" {
					return true, "feat/ui fetched origin/main (teammate.txt) and rebased cleanly!"
				}
				return false, fmt.Sprintf("Expected feat/ui rebased onto fetched origin/main (with teammate.txt); got subj=%q", subj)
			},
		},
		{
			ID:         "ignore-pattern",
			Title:      "Ignore Local Files with git-extras",
			Difficulty: "Beginner",
			Category:   "git-extras & Recovery",
			Goal:       "An untracked file 'secrets.local' is cluttering git st. Add it to .gitignore using git-extras without opening an editor.",
			Hints:      []string{"git ignore secrets.local"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "README.md", "# app\n", "chore: init"); err != nil {
					return "", err
				}
				if err := writeFile(repo, "secrets.local", "API_KEY=demo\n"); err != nil {
					return "", err
				}
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				data, err := os.ReadFile(filepath.Join(repo, ".gitignore"))
				if err != nil {
					return false, ".gitignore does not exist yet"
				}
				st, _ := runGit(repo, "status", "--porcelain")
				if strings.Contains(string(data), "secrets.local") && !strings.Contains(st, "?? secrets.local") {
					return true, "secrets.local added to .gitignore and ignored cleanly!"
				}
				return false, fmt.Sprintf("Expected secrets.local in .gitignore; status:\n%s", st)
			},
		},
		{
			ID:         "zdiff3-rerere",
			Title:      "Resolve a zdiff3 Conflict (with rerere)",
			Difficulty: "Advanced",
			Category:   "Git Config & Conflicts",
			Goal:       "A merge conflict is active on config.json showing <<<<<<<, ||||||| (common ancestor via zdiff3!), =======, >>>>>>>. Resolve config.json (valid text without markers), stage it, and complete the merge commit.",
			Hints:      []string{"Inspect config.json, keep port=9090 and env=prod, then: git aa && git ci --no-edit"},
			Setup: func(base string) (string, error) {
				repo := filepath.Join(base, "repo")
				if err := initRepo(repo); err != nil {
					return "", err
				}
				if _, err := commitFile(repo, "config.json", "{\n  \"port\": 3000,\n  \"env\": \"dev\"\n}\n", "chore: init config"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "switch", "-c", "feat/prod"); err != nil {
					return "", fmt.Errorf("switch: %s (%w)", out, err)
				}
				if _, err := commitFile(repo, "config.json", "{\n  \"port\": 8080,\n  \"env\": \"prod\"\n}\n", "feat: prod env"); err != nil {
					return "", err
				}
				if out, err := runGit(repo, "switch", "main"); err != nil {
					return "", fmt.Errorf("switch main: %s (%w)", out, err)
				}
				if _, err := commitFile(repo, "config.json", "{\n  \"port\": 9090,\n  \"env\": \"dev\"\n}\n", "chore: bump port"); err != nil {
					return "", err
				}
				// Trigger expected conflict.
				_, _ = runGit(repo, "merge", "feat/prod")
				return repo, nil
			},
			Verify: func(_, repo string) (bool, string) {
				unmerged, _ := runGit(repo, "ls-files", "-u")
				if unmerged != "" {
					return false, "config.json still has unresolved conflict state"
				}
				if _, err := os.Stat(filepath.Join(repo, ".git", "MERGE_HEAD")); err == nil {
					return false, "Merge still in progress — run git ci --no-edit after staging!"
				}
				raw, _ := os.ReadFile(filepath.Join(repo, "config.json"))
				txt := string(raw)
				if strings.Contains(txt, "<<<<<<<") || strings.Contains(txt, ">>>>>>>") || strings.Contains(txt, "|||||||") {
					return false, "Conflict markers still present in config.json"
				}
				return true, "zdiff3 conflict resolved, recorded by rerere, and committed!"
			},
		},
	}
}
