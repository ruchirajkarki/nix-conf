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

func TestSyncWithVault(t *testing.T) {
	tmp := t.TempDir()
	xdg := filepath.Join(tmp, "xdg")
	vault := filepath.Join(tmp, "vault")
	if err := os.MkdirAll(vault, 0o755); err != nil {
		t.Fatal(err)
	}
	t.Setenv("XDG_STATE_HOME", xdg)
	t.Setenv("OBSIDIAN_VAULT_PATH", vault)

	s1 := NewStore()
	s1.RecordReview("git-alias:st", 4)
	if _, _, err := s1.SyncWithVault(); err != nil {
		t.Fatalf("sync 1: %v", err)
	}

	// Simulate second machine with a different item + lab solved.
	s2 := NewStore()
	s2.RecordReview("git-alias:lg", 5)
	s2.MarkLabCompleted("wip-save")
	if _, _, err := s2.SyncWithVault(); err != nil {
		t.Fatalf("sync 2: %v", err)
	}
	if _, ok := s2.Items["git-alias:st"]; !ok {
		t.Fatalf("expected s2 to receive git-alias:st from vault")
	}

	// Sync back to s1.
	reloaded, _, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if _, ok := reloaded.LabsCompleted["wip-save"]; !ok {
		t.Fatalf("expected reloaded state to contain lab wip-save")
	}
}
