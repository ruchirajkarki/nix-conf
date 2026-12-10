// Command learn is a terminal trainer for command-line knowledge, organised
// into packs (git, tmux, ...). Each pack is a pack.json catalog plus optional
// shell-script labs; see internal/pack and internal/lab for the formats.
package main

import (
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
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
			if len(args) > 1 {
				packs, err := pack.LoadAll(pack.SearchDirs())
				if err == nil {
					if p := pack.Find(packs, args[1]); p != nil {
						labs, _ := lab.LoadAll(p.LabsDir())
						printPackHelp(p, labs)
						return nil
					}
				}
			}
			packs, _ := pack.LoadAll(pack.SearchDirs())
			printHelp(packs)
			return nil
		case "check":
			strict, dirs := parseCheckArgs(args[1:])
			if len(dirs) == 0 {
				return fmt.Errorf("usage: learn check [--strict] <pack-dir>...")
			}
			return checkDirs(dirs, strict)
		case "game", "games":
			return runGame(args[1:])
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
	case "-h", "--help", "help":
		printPackHelp(p, labs)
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
			caps := lab.NewCaps()
			for _, c := range labs {
				mark := "○"
				if _, ok := prog.LabsCompleted[c.ID]; ok {
					mark = okStyle.Render("✓")
				}
				req := ""
				if len(c.Requires) > 0 {
					req = " needs " + strings.Join(c.Requires, ",")
					if missing := caps.Missing(c.Requires); len(missing) > 0 {
						req = errStyle.Render(req + " (missing: " + strings.Join(missing, ",") + ")")
					} else {
						req = dimStyle.Render(req)
					}
				}
				fmt.Printf("%s %-22s %-40s [%s]%s\n", mark, cmdStyle.Render(c.ID), c.Title, dimStyle.Render(c.Difficulty), req)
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
		strict, _ := parseCheckArgs(args[1:])
		return checkDirs([]string{p.Dir}, strict)

	case "read", "lessons":
		ls := p.Lessons()
		if len(ls) == 0 {
			fmt.Println(dimStyle.Render("This pack has no lessons."))
			return nil
		}
		if len(args) < 2 {
			for i, l := range ls {
				mark := "○"
				if _, ok := prog.LessonsRead[l.ID]; ok {
					mark = okStyle.Render("✓")
				}
				fmt.Printf("%s %2d  %s\n", mark, i+1, l.Title)
			}
			fmt.Println(dimStyle.Render("\nRead one with: learn " + p.ID + " read <number>"))
			return nil
		}
		l, ok := p.FindLesson(args[1])
		if !ok {
			return fmt.Errorf("no lesson %q in %s", args[1], p.ID)
		}
		prog.MarkLessonRead(l.ID)
		_ = prog.Save()
		cmd := l.PagerCmd()
		cmd.Stdin, cmd.Stdout, cmd.Stderr = os.Stdin, os.Stdout, os.Stderr
		return cmd.Run()

	default:
		return fmt.Errorf("unknown subcommand %q (run 'learn %s help')", args[0], p.ID)
	}
}

func parseCheckArgs(args []string) (strict bool, dirs []string) {
	for _, a := range args {
		if a == "--strict" {
			strict = true
		} else {
			dirs = append(dirs, a)
		}
	}
	return strict, dirs
}

func printPacks(packs []*pack.Pack) error {
	if len(packs) == 0 {
		return fmt.Errorf("no packs found in %s", strings.Join(pack.SearchDirs(), ", "))
	}
	fmt.Println(headStyle.Render("learn • packs"))
	today := time.Now()
	track := "\x00"
	for _, p := range packs {
		if p.Track != track {
			track = p.Track
			if track != "" {
				fmt.Println("\n" + headStyle.Render("track: "+track) + dimStyle.Render("  (stages in order)"))
			}
		}
		stage := "  "
		if p.Track != "" {
			stage = fmt.Sprintf("%2d", p.Stage)
		}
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
		lessons := len(p.Lessons())
		fmt.Printf("  %s %-16s %-36s %3d/%-3d mastered %3d due  labs %d/%d  lessons %d/%d\n",
			dimStyle.Render(stage), cmdStyle.Render(p.ID), p.Title, mastered, len(p.Items), due,
			len(prog.LabsCompleted), len(labs), len(prog.LessonsRead), lessons)
	}
	ws := gamesWorkspace()
	if entries, err := os.ReadDir(ws); err == nil {
		var games []struct{ id, title, domain string }
		for _, e := range entries {
			if !e.IsDir() {
				continue
			}
			data, err := os.ReadFile(filepath.Join(ws, e.Name(), "ga.json"))
			if err != nil {
				continue
			}
			var meta struct {
				Title  string `json:"title"`
				Domain string `json:"domain"`
			}
			_ = json.Unmarshal(data, &meta)
			if meta.Title == "" {
				meta.Title = e.Name()
			}
			games = append(games, struct{ id, title, domain string }{e.Name(), meta.Title, meta.Domain})
		}
		if len(games) > 0 {
			fmt.Println("\n" + headStyle.Render("games: devops") + dimStyle.Render("  (HKUDS/Game-Anything browser games — run 'learn game <id>')"))
			for _, g := range games {
				dom := ""
				if g.domain != "" {
					dom = dimStyle.Render(" [" + g.domain + "]")
				}
				fmt.Printf("     %-16s %s%s\n", cmdStyle.Render(g.id), g.title, dom)
			}
		}
	}
	fmt.Println()
	fmt.Println(dimStyle.Render("Run 'learn <pack>' for TUI, 'learn game <id>' for browser games, or 'learn help'."))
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
	fmt.Printf("  Lessons read:  %d/%d\n", len(prog.LessonsRead), len(p.Lessons()))
	fmt.Printf("  Streak:        %d days (%d drills)\n", prog.StreakDays, prog.TotalDrills)
	fmt.Printf("  Pack:          %s\n", dimStyle.Render(p.Dir))
	fmt.Printf("  State file:    %s\n", dimStyle.Render(progPath))
}

// checkDirs validates each pack directory and exercises every lab whose
// requirements are available here. With strict, a skipped lab is a failure.
func checkDirs(dirs []string, strict bool) error {
	failed := 0
	caps := lab.NewCaps()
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
			r := lab.Check(c, caps)
			status := okStyle.Render("ok  ")
			if len(r.Skipped) > 0 && len(r.Problems) == 0 {
				status = cmdStyle.Render("skip")
				if strict {
					probs = append(probs, "lab "+c.ID+": not run, missing "+strings.Join(r.Skipped, ","))
				}
				fmt.Printf("  %s lab %s %s\n", status, c.ID, dimStyle.Render("(needs "+strings.Join(r.Skipped, ",")+")"))
				continue
			}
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
		fmt.Println(okStyle.Render(fmt.Sprintf("✓ pack %s: %d items, %d labs, %d lessons", p.ID, len(p.Items), len(labs), len(p.Lessons()))))
	}
	if failed > 0 {
		return fmt.Errorf("%d pack(s) failed checks", failed)
	}
	return nil
}

func printHelp(packs []*pack.Pack) {
	fmt.Println(headStyle.Render("learn — terminal trainer for commands, shortcuts, lessons and labs"))
	fmt.Println()
	fmt.Println(cmdStyle.Render("Global commands"))
	fmt.Println(`  learn                              List installed packs with progress
  learn packs                        Same as 'learn'
  learn help [pack]                  Show this help, or help tailored to one pack
  learn game [id | list | verify | doctor]
                                     Play or verify HKUDS/Game-Anything browser games
  learn check [--strict] <dir>...    Validate draft pack directories not yet installed`)
	fmt.Println()
	fmt.Println(cmdStyle.Render("Pack commands") + dimStyle.Render("  (also: learn <pack> help | glearn <subcmd> | git learn <subcmd>)"))
	fmt.Println(`  learn <pack>                       Open the interactive TUI for a pack
  learn <pack> read [n]              List lessons, or open lesson n in pager (alias: lessons)
  learn <pack> drill [--mode M]      Spaced-repetition drill (due | weak | all)
  learn <pack> lab [id | --list]     Hands-on sandbox labs in a temp dir
  learn <pack> list [--layer L] [--cat C]
                                     Print cheatsheet items (filter by layer or category)
  learn <pack> search <query>        Search commands, expansions and tips
  learn <pack> stats                 Mastery counts, labs solved, lessons read, streak
  learn <pack> sync                  Merge progress with $OBSIDIAN_VAULT_PATH/.learn/<pack>.json
  learn <pack> check [--strict]      Validate pack & run all labs (--strict requires live caps)
  learn <pack> help                  Show layers and example commands for <pack>`)
	fmt.Println()
	fmt.Println(cmdStyle.Render("Inside the TUI"))
	fmt.Println(`  1-5 / Tab    Switch tabs (Browse, Drill, Lab, Stats, Lessons)
  j/k or ↑/↓   Navigate lists        /        Live search filter
  l / c / x    Cycle layer/cat/reset m        Toggle mastered
  d            Drill filtered items  Enter    Open lesson or launch lab shell
  v / r        Verify / reset lab    s        Sync progress with Obsidian vault
  q / Ctrl+C   Quit`)
	if len(packs) > 0 {
		var ids []string
		for _, p := range packs {
			ids = append(ids, p.ID)
		}
		fmt.Println()
		fmt.Println(cmdStyle.Render("Installed packs"))
		fmt.Println("  " + strings.Join(ids, ", "))
	}
	fmt.Println()
	fmt.Println(dimStyle.Render("Shortcuts: glearn / git learn = learn git"))
	fmt.Println(dimStyle.Render("Env: $LEARN_PACKS_DIR • $LEARN_GAMES_DIR (default ~/develop/devops-games) • $FLOCI_ENDPOINT"))
}

func gamesWorkspace() string {
	if d := os.Getenv("LEARN_GAMES_DIR"); d != "" {
		return d
	}
	home, _ := os.UserHomeDir()
	return filepath.Join(home, "develop", "devops-games")
}

func runGame(args []string) error {
	ws := gamesWorkspace()
	if len(args) > 0 && (args[0] == "-h" || args[0] == "--help" || args[0] == "help") {
		printGameHelp(ws)
		return nil
	}
	if _, err := os.Stat(filepath.Join(ws, "node_modules", ".bin", "ga")); err != nil {
		return fmt.Errorf("Game-Anything workspace not found at %s\nBootstrap with:\n  git clone --depth 1 https://github.com/HKUDS/Game-Anything.git /tmp/ga && bash /tmp/ga/scripts/install.sh %q && rm -rf /tmp/ga", ws, ws)
	}
	if len(args) == 0 || args[0] == "list" || args[0] == "--list" {
		return listGames(ws)
	}
	var gaArgs []string
	switch args[0] {
	case "verify", "doctor", "serve", "init", "trust", "pack":
		gaArgs = args
	default:
		gaArgs = append([]string{"serve"}, args...)
	}
	cmd := exec.Command("npx", append([]string{"--no-install", "ga"}, gaArgs...)...)
	cmd.Dir = ws
	cmd.Stdin, cmd.Stdout, cmd.Stderr = os.Stdin, os.Stdout, os.Stderr
	return cmd.Run()
}

func listGames(ws string) error {
	fmt.Println(headStyle.Render("learn • games") + dimStyle.Render("  ("+ws+")"))
	entries, err := os.ReadDir(ws)
	if err != nil {
		return err
	}
	found := 0
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		metaPath := filepath.Join(ws, e.Name(), "ga.json")
		data, err := os.ReadFile(metaPath)
		if err != nil {
			continue
		}
		var meta struct {
			ID     string `json:"id"`
			Title  string `json:"title"`
			Domain string `json:"domain"`
		}
		_ = json.Unmarshal(data, &meta)
		if meta.Title == "" {
			meta.Title = e.Name()
		}
		found++
		dom := ""
		if meta.Domain != "" {
			dom = dimStyle.Render(" [" + meta.Domain + "]")
		}
		fmt.Printf("  %-18s %s%s\n", cmdStyle.Render(e.Name()), meta.Title, dom)
	}
	if found == 0 {
		fmt.Println(dimStyle.Render("  (no games found yet)"))
	}
	fmt.Println()
	fmt.Println(dimStyle.Render("Run 'learn game <id>' to play in your browser, or 'learn game help'."))
	return nil
}

func printGameHelp(ws string) {
	fmt.Println(headStyle.Render("learn game — HKUDS/Game-Anything browser games"))
	fmt.Printf("\nWorkspace: %s\n\n", dimStyle.Render(ws))
	fmt.Println(cmdStyle.Render("Commands"))
	fmt.Println(`  learn game                         List installed browser games
  learn game <id>                    Serve and play <id> in your browser (e.g. learn game edge-ops)
  learn game verify <id> [--details] Run ga verify checks on <id>
  learn game doctor                  Check Game-Anything runtime, browser & agent hosts
  learn game trust <id>              Trust edited policy files before running mastery checks`)
}

func printPackHelp(p *pack.Pack, labs []lab.Challenge) {
	hdr := "learn " + p.ID + " — " + p.Title
	if p.Track != "" {
		hdr += fmt.Sprintf("  (%s stage %d)", p.Track, p.Stage)
	}
	fmt.Println(headStyle.Render(hdr))
	if p.Description != "" {
		fmt.Println(p.Description)
	}
	var layerIDs []string
	for _, l := range p.Layers {
		layerIDs = append(layerIDs, l.ID+" ("+l.Label+")")
	}
	fmt.Printf("\n%s  %d items • %d labs • %d lessons\n", cmdStyle.Render("Contents:"), len(p.Items), len(labs), len(p.Lessons()))
	if len(layerIDs) > 0 {
		fmt.Printf("%s    %s\n", cmdStyle.Render("Layers:"), strings.Join(layerIDs, ", "))
	}
	fmt.Println()
	fmt.Println(cmdStyle.Render("Commands"))
	fmt.Printf("  learn %-16s             Open interactive TUI\n", p.ID)
	if len(p.Lessons()) > 0 {
		fmt.Printf("  learn %-16s read [n]    List or read the %d lessons\n", p.ID, len(p.Lessons()))
	}
	fmt.Printf("  learn %-16s drill       Spaced-repetition drill (--mode due|weak|all)\n", p.ID)
	if len(labs) > 0 {
		fmt.Printf("  learn %-16s lab --list  List the %d hands-on labs (or 'lab <id>' to start)\n", p.ID, len(labs))
	}
	fmt.Printf("  learn %-16s list        Cheatsheet (--layer <id> --cat <name>)\n", p.ID)
	fmt.Printf("  learn %-16s search <q>  Search this pack\n", p.ID)
	fmt.Printf("  learn %-16s stats       Progress & streak for this pack\n", p.ID)
	fmt.Printf("  learn %-16s sync        Sync progress via $OBSIDIAN_VAULT_PATH\n", p.ID)
	fmt.Printf("  learn %-16s check       Run pack & lab self-checks (--strict for live labs)\n", p.ID)
}
