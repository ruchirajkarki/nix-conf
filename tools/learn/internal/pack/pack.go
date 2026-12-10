// Package pack loads learning packs: one topic (git, tmux, ...) per directory,
// each holding a pack.json catalog and an optional labs/ directory.
package pack

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
)

// Layer groups items by the tool or concept that provides them
// (e.g. "git-alias", "zsh", "git-config"). Packs declare their own layers.
type Layer struct {
	ID    string `json:"id"`
	Label string `json:"label"`
}

// Item is a single learnable thing: a command, shortcut, key binding or setting.
type Item struct {
	ID        string   `json:"id"`
	Command   string   `json:"command"`
	Expansion string   `json:"expansion"`
	Layer     string   `json:"layer"`
	Category  string   `json:"category"`
	Summary   string   `json:"summary"`
	WhenToUse string   `json:"when_to_use"`
	Example   string   `json:"example"`
	Caution   string   `json:"caution,omitempty"`
	Answers   []string `json:"accepted_answers,omitempty"`
}

// Pack is one learning topic.
type Pack struct {
	ID          string  `json:"id"`
	Title       string  `json:"title"`
	Description string  `json:"description"`
	GeneratedBy string  `json:"generated_by,omitempty"`
	Track       string  `json:"track,omitempty"` // curriculum this pack belongs to, e.g. "devops"
	Stage       int     `json:"stage,omitempty"` // order within the track (0 = overview)
	Layers      []Layer `json:"layers"`
	Items       []Item  `json:"items"`

	// Dir is the pack directory on disk (not serialized).
	Dir string `json:"-"`
}

// SearchDirs returns the directories that may contain pack subdirectories:
// $LEARN_PACKS_DIR (colon-separated, first wins) then ~/.config/learn/packs.
func SearchDirs() []string {
	var dirs []string
	for _, d := range strings.Split(os.Getenv("LEARN_PACKS_DIR"), ":") {
		if d != "" {
			dirs = append(dirs, d)
		}
	}
	if xdg := os.Getenv("XDG_CONFIG_HOME"); xdg != "" {
		dirs = append(dirs, filepath.Join(xdg, "learn", "packs"))
	} else if home, err := os.UserHomeDir(); err == nil {
		dirs = append(dirs, filepath.Join(home, ".config", "learn", "packs"))
	}
	return dirs
}

// LoadDir loads the pack stored in dir (dir/pack.json).
func LoadDir(dir string) (*Pack, error) {
	data, err := os.ReadFile(filepath.Join(dir, "pack.json"))
	if err != nil {
		return nil, err
	}
	var p Pack
	if err := json.Unmarshal(data, &p); err != nil {
		return nil, fmt.Errorf("parse %s: %w", filepath.Join(dir, "pack.json"), err)
	}
	p.Dir = dir
	if p.ID == "" {
		p.ID = filepath.Base(dir)
	}
	return &p, nil
}

// LoadAll loads every pack found in dirs. Earlier dirs shadow later ones
// with the same pack id, so a draft pack can override an installed one.
func LoadAll(dirs []string) ([]*Pack, error) {
	seen := map[string]bool{}
	var out []*Pack
	for _, d := range dirs {
		entries, err := os.ReadDir(d)
		if err != nil {
			continue
		}
		for _, e := range entries {
			sub := filepath.Join(d, e.Name())
			if st, err := os.Stat(sub); err != nil || !st.IsDir() {
				continue
			}
			p, err := LoadDir(sub)
			if errors.Is(err, os.ErrNotExist) {
				continue
			}
			if err != nil {
				return nil, err
			}
			if seen[p.ID] {
				continue
			}
			seen[p.ID] = true
			out = append(out, p)
		}
	}
	sort.Slice(out, func(i, j int) bool {
		if out[i].Track != out[j].Track {
			return out[i].Track < out[j].Track
		}
		if out[i].Stage != out[j].Stage {
			return out[i].Stage < out[j].Stage
		}
		return out[i].ID < out[j].ID
	})
	return out, nil
}

// Lesson is one markdown file in the pack's lessons/ directory.
type Lesson struct {
	ID    string // file name without .md, e.g. "01-what-is-linux"
	Title string // first "# " heading, or the ID
	Path  string
}

// Lessons returns the pack's lessons sorted by file name.
func (p *Pack) Lessons() []Lesson {
	dir := filepath.Join(p.Dir, "lessons")
	entries, err := os.ReadDir(dir)
	if err != nil {
		return nil
	}
	var out []Lesson
	for _, e := range entries {
		if e.IsDir() || !strings.HasSuffix(e.Name(), ".md") {
			continue
		}
		l := Lesson{ID: strings.TrimSuffix(e.Name(), ".md"), Path: filepath.Join(dir, e.Name())}
		l.Title = l.ID
		if data, err := os.ReadFile(l.Path); err == nil {
			for _, line := range strings.Split(string(data), "\n") {
				if strings.HasPrefix(line, "# ") {
					l.Title = strings.TrimSpace(strings.TrimPrefix(line, "# "))
					break
				}
			}
		}
		out = append(out, l)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].ID < out[j].ID })
	return out
}

// PagerCmd opens the lesson in bat (markdown highlighting) or less.
func (l Lesson) PagerCmd() *exec.Cmd {
	if _, err := exec.LookPath("bat"); err == nil {
		return exec.Command("bat", "--paging=always", "--language=md", "--style=plain", l.Path)
	}
	return exec.Command("less", "-R", l.Path)
}

// FindLesson resolves a 1-based number, an exact id, or an id prefix/substring.
func (p *Pack) FindLesson(ref string) (Lesson, bool) {
	ls := p.Lessons()
	var n int
	if _, err := fmt.Sscanf(ref, "%d", &n); err == nil && fmt.Sprint(n) == ref && n >= 1 && n <= len(ls) {
		return ls[n-1], true
	}
	for _, l := range ls {
		if l.ID == ref {
			return l, true
		}
	}
	for _, l := range ls {
		if strings.Contains(l.ID, ref) {
			return l, true
		}
	}
	return Lesson{}, false
}

// Find returns the pack with the given id.
func Find(packs []*Pack, id string) *Pack {
	for _, p := range packs {
		if p.ID == id {
			return p
		}
	}
	return nil
}

// LayerIDs returns "all" followed by the pack's layer ids, in declared order.
func (p *Pack) LayerIDs() []string {
	out := []string{"all"}
	for _, l := range p.Layers {
		out = append(out, l.ID)
	}
	return out
}

// LayerLabel returns the human-readable label for a layer id.
func (p *Pack) LayerLabel(id string) string {
	for _, l := range p.Layers {
		if l.ID == id {
			return l.Label
		}
	}
	return id
}

// LabsDir returns the pack's labs directory.
func (p *Pack) LabsDir() string {
	return filepath.Join(p.Dir, "labs")
}

// Categories returns ordered unique categories (optionally within one layer).
func (p *Pack) Categories(layer string) []string {
	seen := map[string]bool{}
	var out []string
	for _, it := range p.Items {
		if layer != "" && layer != "all" && it.Layer != layer {
			continue
		}
		if !seen[it.Category] {
			seen[it.Category] = true
			out = append(out, it.Category)
		}
	}
	return out
}

// Filter returns items matching optional layer, category, and free-text query.
func (p *Pack) Filter(layer, category, query string) []Item {
	q := strings.ToLower(strings.TrimSpace(query))
	var out []Item
	for _, it := range p.Items {
		if layer != "" && layer != "all" && it.Layer != layer {
			continue
		}
		if category != "" && category != "All" && it.Category != category {
			continue
		}
		if q != "" {
			hay := strings.ToLower(strings.Join([]string{
				it.Command, it.Expansion, it.Category, it.Summary, it.WhenToUse, it.Example,
			}, " "))
			if !strings.Contains(hay, q) {
				continue
			}
		}
		out = append(out, it)
	}
	return out
}

// AcceptedAnswers returns the normalized answers accepted in a recall drill:
// the command itself plus any accepted_answers the pack lists.
func (it Item) AcceptedAnswers() []string {
	set := map[string]bool{}
	for _, a := range append([]string{it.Command}, it.Answers...) {
		if n := NormalizeAnswer(a); n != "" {
			set[n] = true
		}
	}
	out := make([]string, 0, len(set))
	for k := range set {
		out = append(out, k)
	}
	sort.Strings(out)
	return out
}

// NormalizeAnswer collapses whitespace for drill answer comparison.
func NormalizeAnswer(s string) string {
	return strings.Join(strings.Fields(s), " ")
}

// Validate reports structural problems in the pack catalog (not labs).
func (p *Pack) Validate() []string {
	var probs []string
	if p.Title == "" {
		probs = append(probs, "pack.title is empty")
	}
	if base := filepath.Base(p.Dir); p.Dir != "" && base != p.ID {
		probs = append(probs, fmt.Sprintf("pack.id %q does not match directory name %q", p.ID, base))
	}
	if len(p.Layers) == 0 {
		probs = append(probs, "pack.layers is empty")
	}
	if len(p.Items) < 4 {
		probs = append(probs, fmt.Sprintf("pack has %d items; multiple-choice drills need at least 4", len(p.Items)))
	}
	layers := map[string]bool{}
	for _, l := range p.Layers {
		if l.ID == "" || l.Label == "" {
			probs = append(probs, fmt.Sprintf("layer %+v needs id and label", l))
		}
		if l.ID == "all" {
			probs = append(probs, `layer id "all" is reserved`)
		}
		layers[l.ID] = true
	}
	ids := map[string]bool{}
	for i, it := range p.Items {
		where := fmt.Sprintf("item[%d] %q", i, it.ID)
		if it.ID == "" {
			probs = append(probs, where+": id is empty")
		} else if ids[it.ID] {
			probs = append(probs, where+": duplicate id")
		}
		ids[it.ID] = true
		if !layers[it.Layer] {
			probs = append(probs, fmt.Sprintf("%s: layer %q is not declared in pack.layers", where, it.Layer))
		}
		for field, v := range map[string]string{
			"command": it.Command, "summary": it.Summary, "category": it.Category, "when_to_use": it.WhenToUse,
		} {
			if strings.TrimSpace(v) == "" {
				probs = append(probs, fmt.Sprintf("%s: %s is empty", where, field))
			}
		}
	}
	sort.Strings(probs)
	return probs
}
