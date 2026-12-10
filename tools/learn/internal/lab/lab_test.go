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
	if err != nil || len(labs) != 1 {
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
	if r := Check(good[0]); len(r.Problems) != 0 {
		t.Fatalf("demo lab should pass check: %v", r.Problems)
	}
	bad, _ := LoadAll(filepath.Join(fixtures, "broken", "labs"))
	r := Check(bad[0])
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
