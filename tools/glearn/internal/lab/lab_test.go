package lab

import (
	"os"
	"os/exec"
	"path/filepath"
	"testing"
)

func TestLabsSetupAndVerify(t *testing.T) {
	challenges := All()
	if len(challenges) < 8 {
		t.Fatalf("expected at least 8 labs, got %d", len(challenges))
	}

	for _, c := range challenges {
		t.Run(c.ID, func(t *testing.T) {
			inst, err := Start(c)
			if err != nil {
				t.Fatalf("Start(%s): %v", c.ID, err)
			}
			defer inst.Cleanup()

			// Initially, every lab should verify as NOT yet solved.
			if ok, _ := inst.Verify(); ok {
				t.Fatalf("lab %s unexpectedly passed before user actions", c.ID)
			}
		})
	}
}

func TestLabSolutionsPass(t *testing.T) {
	byID := map[string]Challenge{}
	for _, c := range All() {
		byID[c.ID] = c
	}

	run := func(t *testing.T, dir string, args ...string) {
		t.Helper()
		cmd := exec.Command("git", args...)
		cmd.Dir = dir
		if out, err := cmd.CombinedOutput(); err != nil {
			t.Fatalf("git %v: %s (%v)", args, string(out), err)
		}
	}

	t.Run("uncommit-soft", func(t *testing.T) {
		inst, err := Start(byID["uncommit-soft"])
		if err != nil {
			t.Fatal(err)
		}
		defer inst.Cleanup()
		run(t, inst.RepoDir, "reset", "--soft", "HEAD~1")
		if ok, msg := inst.Verify(); !ok {
			t.Fatalf("verify failed: %s", msg)
		}
	})

	t.Run("amend-no-edit", func(t *testing.T) {
		inst, err := Start(byID["amend-no-edit"])
		if err != nil {
			t.Fatal(err)
		}
		defer inst.Cleanup()
		run(t, inst.RepoDir, "commit", "--amend", "--no-edit")
		if ok, msg := inst.Verify(); !ok {
			t.Fatalf("verify failed: %s", msg)
		}
	})

	t.Run("zdiff3-rerere", func(t *testing.T) {
		inst, err := Start(byID["zdiff3-rerere"])
		if err != nil {
			t.Fatal(err)
		}
		defer inst.Cleanup()
		if err := os.WriteFile(filepath.Join(inst.RepoDir, "config.json"), []byte("{\n  \"port\": 9090,\n  \"env\": \"prod\"\n}\n"), 0o644); err != nil {
			t.Fatal(err)
		}
		run(t, inst.RepoDir, "add", "config.json")
		run(t, inst.RepoDir, "commit", "--no-edit")
		if ok, msg := inst.Verify(); !ok {
			t.Fatalf("verify failed: %s", msg)
		}
	})

	t.Run("rom-rebase", func(t *testing.T) {
		inst, err := Start(byID["rom-rebase"])
		if err != nil {
			t.Fatal(err)
		}
		defer inst.Cleanup()
		run(t, inst.RepoDir, "fetch", "origin", "--prune")
		run(t, inst.RepoDir, "rebase", "origin/main")
		if ok, msg := inst.Verify(); !ok {
			t.Fatalf("verify failed: %s", msg)
		}
	})
}
