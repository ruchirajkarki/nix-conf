package progress

import (
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestSM2AndMastery(t *testing.T) {
	s := NewStore()
	if s.MasteryOf("git-alias:st") != MasteryNew {
		t.Fatalf("expected new")
	}
	s.RecordReview("git-alias:st", 4)
	if s.MasteryOf("git-alias:st") != MasteryLearning {
		t.Fatalf("expected learning after 1 review")
	}
	s.RecordReview("git-alias:st", 4)
	if s.MasteryOf("git-alias:st") != MasteryMastered {
		t.Fatalf("expected mastered after 2 good reviews (interval >= 6)")
	}
	if s.IsDue("git-alias:st", time.Now()) {
		t.Fatalf("expected not due immediately after 6-day interval")
	}
}

func TestPerPackStateFiles(t *testing.T) {
	t.Setenv("XDG_STATE_HOME", t.TempDir())
	a := NewStoreFor("git")
	a.RecordReview("git-alias:st", 4)
	if err := a.Save(); err != nil {
		t.Fatal(err)
	}
	b, _, err := Load("tmux")
	if err != nil {
		t.Fatal(err)
	}
	if len(b.Items) != 0 {
		t.Fatalf("tmux pack should not see git progress")
	}
	g, path, err := Load("git")
	if err != nil {
		t.Fatal(err)
	}
	if _, ok := g.Items["git-alias:st"]; !ok || filepath.Base(path) != "git.json" {
		t.Fatalf("expected git progress in git.json, got %s", path)
	}
}

func TestLegacyGlearnMigration(t *testing.T) {
	xdg := t.TempDir()
	t.Setenv("XDG_STATE_HOME", xdg)
	legacy := filepath.Join(xdg, "glearn", "progress.json")
	if err := os.MkdirAll(filepath.Dir(legacy), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(legacy, []byte(`{"version":1,"items":{"git-alias:lg":{"reps":1,"attempts":1}},"streak_days":3}`), 0o644); err != nil {
		t.Fatal(err)
	}
	s, _, err := Load("git")
	if err != nil {
		t.Fatal(err)
	}
	if _, ok := s.Items["git-alias:lg"]; !ok || s.StreakDays != 3 {
		t.Fatalf("legacy glearn progress was not migrated: %+v", s)
	}
	if err := s.Save(); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(xdg, "learn", "git.json")); err != nil {
		t.Fatalf("expected save to new path: %v", err)
	}
}

func TestSyncWithVault(t *testing.T) {
	tmp := t.TempDir()
	vault := filepath.Join(tmp, "vault")
	if err := os.MkdirAll(vault, 0o755); err != nil {
		t.Fatal(err)
	}
	t.Setenv("XDG_STATE_HOME", filepath.Join(tmp, "xdg"))
	t.Setenv("OBSIDIAN_VAULT_PATH", vault)

	s1 := NewStoreFor("git")
	s1.RecordReview("git-alias:st", 4)
	if _, _, err := s1.SyncWithVault(); err != nil {
		t.Fatalf("sync 1: %v", err)
	}

	// Second machine: different item + lab solved.
	s2 := NewStoreFor("git")
	s2.RecordReview("git-alias:lg", 5)
	s2.MarkLabCompleted("wip-save")
	vp, _, err := s2.SyncWithVault()
	if err != nil {
		t.Fatalf("sync 2: %v", err)
	}
	if filepath.Base(vp) != "git.json" || filepath.Base(filepath.Dir(vp)) != ".learn" {
		t.Fatalf("unexpected vault path %s", vp)
	}
	if _, ok := s2.Items["git-alias:st"]; !ok {
		t.Fatalf("expected s2 to receive git-alias:st from vault")
	}
	reloaded, _, err := Load("git")
	if err != nil {
		t.Fatal(err)
	}
	if _, ok := reloaded.LabsCompleted["wip-save"]; !ok {
		t.Fatalf("expected reloaded state to contain lab wip-save")
	}
}
