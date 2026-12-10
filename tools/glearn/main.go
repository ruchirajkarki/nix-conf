package main

import (
	"fmt"
	"os"
	"strings"

	"github.com/charmbracelet/lipgloss"

	"github.com/ruchirajkarki/nix-conf/tools/glearn/internal/catalog"
	"github.com/ruchirajkarki/nix-conf/tools/glearn/internal/lab"
	"github.com/ruchirajkarki/nix-conf/tools/glearn/internal/progress"
	"github.com/ruchirajkarki/nix-conf/tools/glearn/internal/tui"
)

var (
	headStyle = lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("81"))
	cmdStyle  = lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("221"))
	dimStyle  = lipgloss.NewStyle().Foreground(lipgloss.Color("242"))
	okStyle   = lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("78"))
	errStyle  = lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("203"))
)

func main() {
	if err := run(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, errStyle.Render("glearn: "+err.Error()))
		os.Exit(1)
	}
}

func run(args []string) error {
	cat, catSrc, err := catalog.Load()
	if err != nil {
		return err
	}
	prog, progPath, err := progress.Load()
	if err != nil {
		return err
	}

	if len(args) == 0 {
		return tui.Run(cat, catSrc, prog, progPath, tui.Options{})
	}

	switch args[0] {
	case "-h", "--help", "help":
		printHelp()
		return nil

	case "list":
		layer, category := "all", "All"
		for i := 1; i < len(args); i++ {
			switch args[i] {
			case "--layer", "-l":
				if i+1 < len(args) {
					layer = args[i+1]
					i++
				}
			case "--cat", "-c":
				if i+1 < len(args) {
					category = args[i+1]
					i++
				}
			}
		}
		printItems(cat.Filter(layer, category, ""), prog)
		return nil

	case "search":
		q := strings.Join(args[1:], " ")
		if q == "" {
			return fmt.Errorf("usage: glearn search <query>")
		}
		printItems(cat.Filter("all", "All", q), prog)
		return nil

	case "drill":
		mode := "due"
		for i := 1; i < len(args); i++ {
			if (args[i] == "--mode" || args[i] == "-m") && i+1 < len(args) {
				mode = args[i+1]
				i++
			}
		}
		return tui.Run(cat, catSrc, prog, progPath, tui.Options{
			InitialTab:  "drill",
			DrillFilter: mode,
		})

	case "lab":
		if len(args) > 1 && args[1] == "--list" {
			for _, c := range lab.All() {
				mark := "○"
				if _, ok := prog.LabsCompleted[c.ID]; ok {
					mark = okStyle.Render("✓")
				}
				fmt.Printf("%s %-16s %-34s [%s]\n", mark, cmdStyle.Render(c.ID), c.Title, dimStyle.Render(c.Difficulty))
			}
			return nil
		}
		labID := ""
		if len(args) > 1 {
			labID = args[1]
		}
		return tui.Run(cat, catSrc, prog, progPath, tui.Options{
			InitialTab: "lab",
			LabID:      labID,
		})

	case "stats":
		printStats(cat, catSrc, prog, progPath)
		return nil

	case "sync":
		vp, merged, err := prog.SyncWithVault()
		if err != nil {
			return err
		}
		fmt.Println(okStyle.Render(fmt.Sprintf("Synced progress with %s (%d entries updated)", vp, merged)))
		return nil

	default:
		return fmt.Errorf("unknown subcommand %q (run 'glearn --help')", args[0])
	}
}

func printItems(items []catalog.Item, prog *progress.Store) {
	if len(items) == 0 {
		fmt.Println(dimStyle.Render("No matching commands."))
		return
	}
	for _, it := range items {
		m := prog.MasteryOf(it.ID)
		dot := dimStyle.Render("○")
		switch m {
		case progress.MasteryMastered:
			dot = okStyle.Render("●")
		case progress.MasteryLearning:
			dot = cmdStyle.Render("◐")
		}
		fmt.Printf("%s %-18s %-12s %s\n", dot, cmdStyle.Render(it.Command), dimStyle.Render("["+string(it.Layer)+"]"), it.Summary)
		fmt.Printf("  %s\n", dimStyle.Render("-> "+it.Expansion))
	}
}

func printStats(cat *catalog.Catalog, catSrc string, prog *progress.Store, progPath string) {
	fmt.Println(headStyle.Render("glearn • Git Mastery Stats"))
	for _, l := range []catalog.Layer{catalog.LayerGitAlias, catalog.LayerZsh, catalog.LayerGitExtras, catalog.LayerGitConfig} {
		items := cat.Filter(string(l), "All", "")
		mast := 0
		for _, it := range items {
			if prog.MasteryOf(it.ID) == progress.MasteryMastered {
				mast++
			}
		}
		fmt.Printf("  %-14s %2d/%-2d mastered\n", catalog.LayerLabel(l), mast, len(items))
	}
	fmt.Printf("  Labs solved:   %d/%d\n", len(prog.LabsCompleted), len(lab.All()))
	fmt.Printf("  Streak:        %d days (%d drills)\n", prog.StreakDays, prog.TotalDrills)
	fmt.Printf("  Catalog:       %s\n", dimStyle.Render(catSrc))
	fmt.Printf("  State file:    %s\n", dimStyle.Render(progPath))
}

func printHelp() {
	fmt.Println(headStyle.Render("glearn (git learn) — Interactive Git Alias & Workflow Trainer"))
	fmt.Println(`
Usage:
  glearn                       Launch full interactive Bubble Tea TUI
  glearn list [--layer L]      List commands (layers: git-alias, zsh, git-extras, git-config)
  glearn search <query>        Search aliases, expansions, and tips
  glearn drill [--mode M]      Start SM-2 spaced-repetition drill (due | weak | all)
  glearn lab [id | --list]     Open disposable /tmp sandbox labs
  glearn stats                 Show mastery counts and streak
  glearn sync                  Merge progress with $OBSIDIAN_VAULT_PATH/.glearn-progress.json`)
}
