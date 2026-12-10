// Command learn is a terminal trainer for command-line knowledge, organised
// into packs (git, tmux, ...). Each pack is a pack.json catalog plus optional
// shell-script labs; see internal/pack and internal/lab for the formats.
package main

import (
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/charmbracelet/lipgloss"

	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/lab"
	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/pack"
	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/progress"
	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/tui"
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
		fmt.Fprintln(os.Stderr, errStyle.Render("learn: "+err.Error()))
		os.Exit(1)
	}
}

func run(args []string) error {
	if len(args) > 0 {
		switch args[0] {
		case "-h", "--help", "help":
			printHelp()
			return nil
		case "check":
			if len(args) < 2 {
				return fmt.Errorf("usage: learn check <pack-dir>...")
			}
			return checkDirs(args[1:])
		}
	}

	packs, err := pack.LoadAll(pack.SearchDirs())
	if err != nil {
		return err
	}
	if len(args) == 0 || args[0] == "packs" {
		return printPacks(packs)
	}

	p := pack.Find(packs, args[0])
	if p == nil {
		return fmt.Errorf("no pack named %q (run 'learn packs' to list them)", args[0])
	}
	labs, err := lab.LoadAll(p.LabsDir())
	if err != nil {
		return err
	}
	prog, progPath, err := progress.Load(p.ID)
	if err != nil {
		return err
	}
	return runPack(p, labs, prog, progPath, args[1:])
}

func runPack(p *pack.Pack, labs []lab.Challenge, prog *progress.Store, progPath string, args []string) error {
	if len(args) == 0 {
		return tui.Run(p, labs, prog, progPath, tui.Options{})
	}
	switch args[0] {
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
		printItems(p.Filter(layer, category, ""), prog)
		return nil

	case "search":
		q := strings.Join(args[1:], " ")
		if q == "" {
			return fmt.Errorf("usage: learn %s search <query>", p.ID)
		}
		printItems(p.Filter("all", "All", q), prog)
		return nil

	case "drill":
		mode := "due"
		for i := 1; i < len(args); i++ {
			if (args[i] == "--mode" || args[i] == "-m") && i+1 < len(args) {
				mode = args[i+1]
				i++
			}
		}
		return tui.Run(p, labs, prog, progPath, tui.Options{InitialTab: "drill", DrillFilter: mode})

	case "lab":
		if len(args) > 1 && args[1] == "--list" {
			if len(labs) == 0 {
				fmt.Println(dimStyle.Render("This pack has no labs."))
			}
			for _, c := range labs {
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
		return tui.Run(p, labs, prog, progPath, tui.Options{InitialTab: "lab", LabID: labID})

	case "stats":
		printStats(p, labs, prog, progPath)
		return nil

	case "sync":
		vp, merged, err := prog.SyncWithVault()
		if err != nil {
			return err
		}
		fmt.Println(okStyle.Render(fmt.Sprintf("Synced %s progress with %s (%d entries updated)", p.ID, vp, merged)))
		return nil

	case "check":
		return checkDirs([]string{p.Dir})

	default:
		return fmt.Errorf("unknown subcommand %q (run 'learn --help')", args[0])
	}
}

func printPacks(packs []*pack.Pack) error {
	if len(packs) == 0 {
		return fmt.Errorf("no packs found in %s", strings.Join(pack.SearchDirs(), ", "))
	}
	fmt.Println(headStyle.Render("learn • packs"))
	today := time.Now()
	for _, p := range packs {
		prog, _, err := progress.Load(p.ID)
		if err != nil {
			return err
		}
		labs, _ := lab.LoadAll(p.LabsDir())
		mastered, due := 0, 0
		for _, it := range p.Items {
			if prog.MasteryOf(it.ID) == progress.MasteryMastered {
				mastered++
			}
			if prog.IsDue(it.ID, today) {
				due++
			}
		}
		fmt.Printf("  %-10s %-34s %3d/%-3d mastered  %3d due  labs %d/%d\n",
			cmdStyle.Render(p.ID), p.Title, mastered, len(p.Items), due, len(prog.LabsCompleted), len(labs))
		if p.Description != "" {
			fmt.Printf("  %-10s %s\n", "", dimStyle.Render(p.Description))
		}
	}
	fmt.Println()
	fmt.Println(dimStyle.Render("Run 'learn <pack>' to open one, or 'learn --help'."))
	return nil
}

func printItems(items []pack.Item, prog *progress.Store) {
	if len(items) == 0 {
		fmt.Println(dimStyle.Render("No matching items."))
		return
	}
	for _, it := range items {
		dot := dimStyle.Render("○")
		switch prog.MasteryOf(it.ID) {
		case progress.MasteryMastered:
			dot = okStyle.Render("●")
		case progress.MasteryLearning:
			dot = cmdStyle.Render("◐")
		}
		fmt.Printf("%s %-18s %-12s %s\n", dot, cmdStyle.Render(it.Command), dimStyle.Render("["+it.Layer+"]"), it.Summary)
		if it.Expansion != "" {
			fmt.Printf("  %s\n", dimStyle.Render("-> "+it.Expansion))
		}
	}
}

func printStats(p *pack.Pack, labs []lab.Challenge, prog *progress.Store, progPath string) {
	fmt.Println(headStyle.Render("learn • " + p.Title))
	for _, l := range p.Layers {
		items := p.Filter(l.ID, "All", "")
		mast := 0
		for _, it := range items {
			if prog.MasteryOf(it.ID) == progress.MasteryMastered {
				mast++
			}
		}
		fmt.Printf("  %-14s %2d/%-2d mastered\n", l.Label, mast, len(items))
	}
	fmt.Printf("  Labs solved:   %d/%d\n", len(prog.LabsCompleted), len(labs))
	fmt.Printf("  Streak:        %d days (%d drills)\n", prog.StreakDays, prog.TotalDrills)
	fmt.Printf("  Pack:          %s\n", dimStyle.Render(p.Dir))
	fmt.Printf("  State file:    %s\n", dimStyle.Render(progPath))
}

// checkDirs validates each pack directory and exercises every lab.
func checkDirs(dirs []string) error {
	failed := 0
	for _, d := range dirs {
		p, err := pack.LoadDir(d)
		if err != nil {
			return err
		}
		probs := p.Validate()
		labs, err := lab.LoadAll(p.LabsDir())
		if err != nil {
			probs = append(probs, err.Error())
		}
		ids := map[string]bool{}
		for _, c := range labs {
			if ids[c.ID] {
				probs = append(probs, "duplicate lab id "+c.ID)
			}
			ids[c.ID] = true
			r := lab.Check(c)
			status := okStyle.Render("ok  ")
			if len(r.Problems) > 0 {
				status = errStyle.Render("FAIL")
				for _, pr := range r.Problems {
					probs = append(probs, "lab "+c.ID+": "+pr)
				}
			}
			fmt.Printf("  %s lab %s\n", status, c.ID)
		}
		if len(probs) > 0 {
			failed++
			fmt.Println(errStyle.Render(fmt.Sprintf("✗ pack %s: %d problem(s)", p.ID, len(probs))))
			for _, pr := range probs {
				fmt.Println("    - " + pr)
			}
			continue
		}
		fmt.Println(okStyle.Render(fmt.Sprintf("✓ pack %s: %d items, %d labs", p.ID, len(p.Items), len(labs))))
	}
	if failed > 0 {
		return fmt.Errorf("%d pack(s) failed checks", failed)
	}
	return nil
}

func printHelp() {
	fmt.Println(headStyle.Render("learn — terminal trainer for commands, shortcuts and settings"))
	fmt.Println(`
Usage:
  learn                          List installed packs with progress
  learn <pack>                   Open the interactive TUI for a pack
  learn <pack> list [--layer L]  Cheatsheet for the pack (optionally one layer)
  learn <pack> search <query>    Search commands, expansions and tips
  learn <pack> drill [--mode M]  Spaced-repetition drill (due | weak | all)
  learn <pack> lab [id|--list]   Hands-on sandbox labs in a temp dir
  learn <pack> stats             Mastery counts and streak
  learn <pack> sync              Merge progress with $OBSIDIAN_VAULT_PATH/.learn/<pack>.json
  learn <pack> check             Validate the pack and run every lab end to end
  learn check <dir>...           Same, for pack directories not yet installed

Shortcuts: glearn / git learn = learn git
Packs are read from $LEARN_PACKS_DIR (colon-separated) and ~/.config/learn/packs.`)
}
