package lab

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const fixtures = "../../testdata/packs"

func TestDemoLabLifecycle(t *testing.T) {
	labs, err := LoadAll(filepath.Join(fixtures, "demo", "labs"))
	if err != nil || len(labs) != 2 || labs[0].ID != "make-file" {
		t.Fatalf("load: %v (%d labs)", err, len(labs))
	}
	in, err := Start(labs[0])
	if err != nil {
		t.Fatal(err)
	}
	defer in.Cleanup()
	if filepath.Base(in.WorkDir) != "work" {
		t.Fatalf("workdir = %s", in.WorkDir)
	}
	if ok, msg := in.Verify(); ok || !strings.Contains(msg, "missing") {
		t.Fatalf("expected unsolved with feedback, got ok=%v msg=%q", ok, msg)
	}
	if err := os.WriteFile(filepath.Join(in.WorkDir, "notes.txt"), nil, 0o644); err != nil {
		t.Fatal(err)
	}
	if ok, msg := in.Verify(); !ok {
		t.Fatalf("expected solved: %s", msg)
	}
	base := in.BaseDir
	in.Cleanup()
	if _, err := os.Stat(base); !os.IsNotExist(err) {
		t.Fatalf("sandbox not removed")
	}
}

func TestCheck(t *testing.T) {
	good, _ := LoadAll(filepath.Join(fixtures, "demo", "labs"))
	if r := Check(good[0], NewCaps()); len(r.Problems) != 0 {
		t.Fatalf("demo lab should pass check: %v", r.Problems)
	}
	bad, _ := LoadAll(filepath.Join(fixtures, "broken", "labs"))
	r := Check(bad[0], NewCaps())
	if len(r.Problems) == 0 || !strings.Contains(strings.Join(r.Problems, " "), "missing solve.sh") {
		t.Fatalf("expected missing solve.sh, got %v", r.Problems)
	}
}

func TestMissingLabsDir(t *testing.T) {
	labs, err := LoadAll(filepath.Join(t.TempDir(), "nope"))
	if err != nil || labs != nil {
		t.Fatalf("missing labs dir should be empty, got %v %v", labs, err)
	}
}

func TestRequiresSkippedOffline(t *testing.T) {
	t.Setenv("LEARN_OFFLINE", "1")
	labs, _ := LoadAll(filepath.Join(fixtures, "demo", "labs"))
	var live Challenge
	for _, c := range labs {
		if c.ID == "needs-docker" {
			live = c
		}
	}
	r := Check(live, NewCaps())
	if len(r.Problems) != 0 || strings.Join(r.Skipped, ",") != "docker" {
		t.Fatalf("expected skip for docker, got problems=%v skipped=%v", r.Problems, r.Skipped)
	}
}

func TestUnknownRequirement(t *testing.T) {
	c := Challenge{ID: "x", Title: "x", Goal: "x", Requires: []string{"mainframe"}, Dir: filepath.Join(t.TempDir(), "x")}
	if probs := strings.Join(c.Validate(), " "); !strings.Contains(probs, `unknown requirement "mainframe"`) {
		t.Fatalf("expected unknown requirement problem, got %s", probs)
	}
}

func TestCleanupAndPrefix(t *testing.T) {
	marker := filepath.Join(t.TempDir(), "marker")
	t.Setenv("LEARN_TEST_MARKER", marker)
	labs, _ := LoadAll(filepath.Join(fixtures, "demo", "labs"))
	in, err := Start(labs[0])
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(in.Prefix, "learn-make-file-") || len(in.Prefix) != len("learn-make-file-")+6 {
		t.Fatalf("prefix = %q", in.Prefix)
	}
	in.Cleanup()
	got, err := os.ReadFile(marker)
	if err != nil || strings.TrimSpace(string(got)) != in.Prefix {
		t.Fatalf("cleanup.sh did not run with LAB_PREFIX: %q %v", got, err)
	}
}
