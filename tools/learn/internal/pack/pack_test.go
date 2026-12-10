package pack

import (
	"path/filepath"
	"strings"
	"testing"
)

const fixtures = "../../testdata/packs"

func TestLoadAllAndFind(t *testing.T) {
	packs, err := LoadAll([]string{fixtures})
	if err != nil {
		t.Fatal(err)
	}
	p := Find(packs, "demo")
	if p == nil || p.Title != "Demo Pack" || len(p.Items) != 4 {
		t.Fatalf("demo pack not loaded correctly: %+v", p)
	}
	if got := p.LayerIDs(); strings.Join(got, ",") != "all,cmd,key" {
		t.Fatalf("layer ids = %v", got)
	}
	if p.LayerLabel("key") != "Key" {
		t.Fatalf("layer label lookup failed")
	}
}

func TestEarlierDirShadowsLater(t *testing.T) {
	dir := t.TempDir()
	packs, err := LoadAll([]string{dir, fixtures, fixtures})
	if err != nil {
		t.Fatal(err)
	}
	n := 0
	for _, p := range packs {
		if p.ID == "demo" {
			n++
		}
	}
	if n != 1 {
		t.Fatalf("expected demo once, got %d", n)
	}
}

func TestFilterAndAnswers(t *testing.T) {
	p, err := LoadDir(filepath.Join(fixtures, "demo"))
	if err != nil {
		t.Fatal(err)
	}
	if got := len(p.Filter("key", "All", "")); got != 1 {
		t.Fatalf("expected 1 key item, got %d", got)
	}
	if got := len(p.Filter("all", "All", "placeholder")); got != 1 {
		t.Fatalf("expected search to hit when_to_use, got %d", got)
	}
	ans := strings.Join(p.Items[1].AcceptedAnswers(), "|")
	if ans != "mkdir|mkdir -p" {
		t.Fatalf("accepted answers = %s", ans)
	}
}

func TestValidate(t *testing.T) {
	good, _ := LoadDir(filepath.Join(fixtures, "demo"))
	if probs := good.Validate(); len(probs) != 0 {
		t.Fatalf("demo should be valid: %v", probs)
	}
	bad, _ := LoadDir(filepath.Join(fixtures, "broken"))
	probs := strings.Join(bad.Validate(), "\n")
	for _, want := range []string{"duplicate id", `layer "nope"`, "when_to_use is empty", "at least 4"} {
		if !strings.Contains(probs, want) {
			t.Errorf("expected problem containing %q in:\n%s", want, probs)
		}
	}
}

func TestLessonsAndTrack(t *testing.T) {
	p, err := LoadDir(filepath.Join(fixtures, "demo"))
	if err != nil {
		t.Fatal(err)
	}
	if p.Track != "demo" || p.Stage != 1 {
		t.Fatalf("track/stage = %q/%d", p.Track, p.Stage)
	}
	ls := p.Lessons()
	if len(ls) != 2 || ls[0].Title != "What is a file" {
		t.Fatalf("lessons = %+v", ls)
	}
	for ref, want := range map[string]string{"2": "02-dirs", "01-files": "01-files", "dirs": "02-dirs"} {
		if l, ok := p.FindLesson(ref); !ok || l.ID != want {
			t.Errorf("FindLesson(%q) = %v %v, want %s", ref, l.ID, ok, want)
		}
	}
	if _, ok := p.FindLesson("9"); ok {
		t.Errorf("FindLesson(9) should miss")
	}
}
