package catalog

import "testing"

func TestAcceptedAnswers(t *testing.T) {
	it := Item{
		ID:      "git-alias:st",
		Command: "git st",
	}
	ans := it.AcceptedAnswers()
	want := map[string]bool{"git st": true, "g st": true, "st": true}
	for _, a := range ans {
		delete(want, a)
	}
	if len(want) != 0 {
		t.Fatalf("missing accepted answers: %v (got %v)", want, ans)
	}
}

func TestFilter(t *testing.T) {
	c := &Catalog{
		Items: []Item{
			{ID: "1", Command: "git st", Expansion: "status -sb", Layer: LayerGitAlias, Category: "Status & Diff", Summary: "Compact status"},
			{ID: "2", Command: "git fsw", Expansion: "fzf switch", Layer: LayerGitAlias, Category: "fzf + delta Pickers", Summary: "Fuzzy switch"},
			{ID: "3", Command: "gst", Expansion: "git st", Layer: LayerZsh, Category: "Zsh Shortcuts", Summary: "Zsh status"},
		},
	}
	if got := len(c.Filter("zsh", "All", "")); got != 1 {
		t.Fatalf("expected 1 zsh item, got %d", got)
	}
	if got := len(c.Filter("all", "All", "fuzzy")); got != 1 {
		t.Fatalf("expected 1 fuzzy item, got %d", got)
	}
}
