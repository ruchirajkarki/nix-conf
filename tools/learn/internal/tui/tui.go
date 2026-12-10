package tui

import (
	"fmt"
	"math/rand"
	"sort"
	"strings"
	"time"

	"github.com/charmbracelet/bubbles/textinput"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"

	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/lab"
	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/pack"
	"github.com/ruchirajkarki/nix-conf/tools/learn/internal/progress"
)

type tabID int

const (
	tabBrowse tabID = iota
	tabDrill
	tabLab
	tabStats
	tabLessons
)

const numTabs = 5

type drillMode int

const (
	drillDue drillMode = iota
	drillWeak
	drillAll
)

type drillStyle int

const (
	styleRecall drillStyle = iota
	styleChoice
)

// Options configures initial TUI startup state (from CLI subcommands).
type Options struct {
	InitialTab   string // browse, drill, lab, stats, lessons
	InitialQuery string
	DrillFilter  string // due, weak, all
	LabID        string
}

type labFinishedMsg struct {
	err error
}

type lessonClosedMsg struct{}

type model struct {
	cat         *pack.Pack
	prog        *progress.Store
	progPath    string
	labs        []lab.Challenge
	activeLab   *lab.Instance
	labMsg      string
	labPassed   bool
	labCursor   int
	caps        *lab.Caps
	lessons     []pack.Lesson
	lessonCur   int
	width       int
	height      int
	tab         tabID
	statusToast string

	// Browse state
	layerIdx     int
	catIdx       int
	searchInput  textinput.Model
	searching    bool
	browseItems  []pack.Item
	browseCursor int
	browseOffset int

	// Drill state
	drillFilter    drillMode
	drillKind      drillStyle
	drillQueue     []pack.Item
	drillIdx       int
	drillInput     textinput.Model
	drillRevealed  bool
	drillHintLevel int
	drillCorrect   bool
	drillChoices   []pack.Item
	drillChoiceIdx int
	drillSessionN  int
	drillSessionOk int

	// Stats state
	syncMsg string
}

var (
	colPrimary = lipgloss.Color("81")  // Cyan
	colAccent  = lipgloss.Color("212") // Pink
	colGreen   = lipgloss.Color("78")
	colYellow  = lipgloss.Color("221")
	colRed     = lipgloss.Color("203")
	colMuted   = lipgloss.Color("242")
	colBorder  = lipgloss.Color("238")

	titleStyle  = lipgloss.NewStyle().Bold(true).Foreground(colPrimary)
	tabActive   = lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("16")).Background(colPrimary).Padding(0, 1)
	tabInactive = lipgloss.NewStyle().Foreground(colMuted).Padding(0, 1)
	panelStyle  = lipgloss.NewStyle().Border(lipgloss.RoundedBorder()).BorderForeground(colBorder).Padding(0, 1)
	selectedRow = lipgloss.NewStyle().Bold(true).Foreground(colPrimary)
	mutedStyle  = lipgloss.NewStyle().Foreground(colMuted)
	codeStyle   = lipgloss.NewStyle().Foreground(colYellow).Bold(true)
	goodStyle   = lipgloss.NewStyle().Foreground(colGreen).Bold(true)
	badStyle    = lipgloss.NewStyle().Foreground(colRed).Bold(true)
	warnStyle   = lipgloss.NewStyle().Foreground(colYellow)
	badgeStyle  = lipgloss.NewStyle().Foreground(lipgloss.Color("16")).Background(colAccent).Padding(0, 1).Bold(true)
	footerStyle = lipgloss.NewStyle().Foreground(colMuted)
)

// Run launches the interactive Bubble Tea TUI.
func Run(p *pack.Pack, labs []lab.Challenge, prog *progress.Store, progPath string, opts Options) error {
	m := newModel(p, labs, prog, progPath, opts)
	program := tea.NewProgram(m, tea.WithAltScreen())
	finalModel, err := program.Run()
	if fm, ok := finalModel.(model); ok && fm.activeLab != nil {
		fm.activeLab.Cleanup()
	}
	return err
}

func newModel(cat *pack.Pack, labs []lab.Challenge, prog *progress.Store, progPath string, opts Options) model {
	si := textinput.New()
	si.Placeholder = "Search command, expansion, or description..."
	si.CharLimit = 80
	si.Width = 40
	if opts.InitialQuery != "" {
		si.SetValue(opts.InitialQuery)
	}

	di := textinput.New()
	di.Placeholder = "Type the command..."
	di.CharLimit = 100
	di.Width = 46

	m := model{
		cat:         cat,
		prog:        prog,
		progPath:    progPath,
		labs:        labs,
		caps:        lab.NewCaps(),
		lessons:     cat.Lessons(),
		width:       100,
		height:      30,
		searchInput: si,
		drillInput:  di,
	}

	switch opts.InitialTab {
	case "drill":
		m.tab = tabDrill
	case "lab":
		m.tab = tabLab
	case "stats":
		m.tab = tabStats
	case "lessons":
		m.tab = tabLessons
	default:
		m.tab = tabBrowse
	}

	switch opts.DrillFilter {
	case "weak":
		m.drillFilter = drillWeak
	case "all":
		m.drillFilter = drillAll
	default:
		m.drillFilter = drillDue
	}

	if opts.LabID != "" {
		for i, c := range m.labs {
			if c.ID == opts.LabID {
				m.labCursor = i
				break
			}
		}
	}

	m.refreshBrowse()
	m.rebuildDrillQueue()
	return m
}

func (m model) Init() tea.Cmd {
	return textinput.Blink
}

func (m *model) currentLayer() string {
	layers := m.cat.LayerIDs()
	if m.layerIdx < 0 || m.layerIdx >= len(layers) {
		return "all"
	}
	return layers[m.layerIdx]
}

func (m *model) availableCategories() []string {
	cats := append([]string{"All"}, m.cat.Categories(m.currentLayer())...)
	return cats
}

func (m *model) currentCategory() string {
	cats := m.availableCategories()
	if m.catIdx < 0 || m.catIdx >= len(cats) {
		return "All"
	}
	return cats[m.catIdx]
}

func (m *model) refreshBrowse() {
	m.browseItems = m.cat.Filter(m.currentLayer(), m.currentCategory(), m.searchInput.Value())
	if m.browseCursor >= len(m.browseItems) {
		m.browseCursor = max(0, len(m.browseItems)-1)
	}
	m.ensureBrowseVisible()
}

func (m *model) ensureBrowseVisible() {
	listH := max(5, m.height-14)
	if m.browseCursor < m.browseOffset {
		m.browseOffset = m.browseCursor
	}
	if m.browseCursor >= m.browseOffset+listH {
		m.browseOffset = m.browseCursor - listH + 1
	}
}

func (m *model) rebuildDrillQueue() {
	today := time.Now()
	var pool []pack.Item
	switch m.drillFilter {
	case drillDue:
		for _, it := range m.cat.Items {
			if m.prog.IsDue(it.ID, today) {
				pool = append(pool, it)
			}
		}
		// Prioritize learning/unseen, shuffle gently within tiers.
		sort.SliceStable(pool, func(i, j int) bool {
			mi := m.prog.MasteryOf(pool[i].ID)
			mj := m.prog.MasteryOf(pool[j].ID)
			if mi != mj {
				return mi == progress.MasteryLearning
			}
			return pool[i].ID < pool[j].ID
		})
	case drillWeak:
		pool = append(pool, m.cat.Items...)
		sort.SliceStable(pool, func(i, j int) bool {
			ai := m.prog.Accuracy(pool[i].ID)
			aj := m.prog.Accuracy(pool[j].ID)
			if ai == -1 {
				ai = 50
			}
			if aj == -1 {
				aj = 50
			}
			return ai < aj
		})
		if len(pool) > 15 {
			pool = pool[:15]
		}
	case drillAll:
		pool = append(pool, m.cat.Items...)
		r := rand.New(rand.NewSource(time.Now().UnixNano()))
		r.Shuffle(len(pool), func(i, j int) { pool[i], pool[j] = pool[j], pool[i] })
	}

	m.drillQueue = pool
	m.drillIdx = 0
	m.prepareDrillQuestion()
}

func (m *model) prepareDrillQuestion() {
	m.drillRevealed = false
	m.drillHintLevel = 0
	m.drillCorrect = false
	m.drillInput.SetValue("")
	m.drillChoiceIdx = 0
	if m.tab == tabDrill && m.drillKind == styleRecall {
		m.drillInput.Focus()
	} else {
		m.drillInput.Blur()
	}

	if len(m.drillQueue) == 0 || m.drillIdx >= len(m.drillQueue) {
		m.drillChoices = nil
		return
	}
	cur := m.drillQueue[m.drillIdx]
	var distractors []pack.Item
	for _, it := range m.cat.Items {
		if it.ID != cur.ID && it.Summary != cur.Summary {
			distractors = append(distractors, it)
		}
	}
	r := rand.New(rand.NewSource(time.Now().UnixNano()))
	r.Shuffle(len(distractors), func(i, j int) { distractors[i], distractors[j] = distractors[j], distractors[i] })
	choices := []pack.Item{cur}
	for i := 0; i < 3 && i < len(distractors); i++ {
		choices = append(choices, distractors[i])
	}
	r.Shuffle(len(choices), func(i, j int) { choices[i], choices[j] = choices[j], choices[i] })
	m.drillChoices = choices
}

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		m.width = msg.Width
		m.height = msg.Height
		m.ensureBrowseVisible()
		return m, nil

	case lessonClosedMsg:
		return m, nil

	case labFinishedMsg:
		if msg.err != nil {
			m.labMsg = fmt.Sprintf("Shell error: %v", msg.err)
			m.labPassed = false
		} else if m.activeLab != nil {
			ok, detail := m.activeLab.Verify()
			m.labPassed = ok
			m.labMsg = detail
			if ok {
				m.prog.MarkLabCompleted(m.activeLab.Challenge.ID)
				_ = m.prog.Save()
			}
		}
		return m, nil

	case tea.KeyMsg:
		// Global quit unless typing in an input box.
		if msg.String() == "ctrl+c" {
			return m, tea.Quit
		}

		if m.tab == tabBrowse && m.searching {
			switch msg.String() {
			case "esc", "enter":
				m.searching = false
				m.searchInput.Blur()
				return m, nil
			default:
				var cmd tea.Cmd
				m.searchInput, cmd = m.searchInput.Update(msg)
				m.refreshBrowse()
				return m, cmd
			}
		}

		if m.tab == tabDrill && m.drillKind == styleRecall && !m.drillRevealed && len(m.drillQueue) > 0 && m.drillIdx < len(m.drillQueue) {
			switch msg.String() {
			case "esc":
				m.drillInput.Blur()
				m.tab = tabBrowse
				return m, nil
			case "tab":
				m.switchTab((m.tab + 1) % numTabs)
				return m, nil
			case "enter":
				m.submitRecall()
				return m, nil
			case "ctrl+h":
				m.drillHintLevel++
				return m, nil
			default:
				var cmd tea.Cmd
				m.drillInput, cmd = m.drillInput.Update(msg)
				return m, cmd
			}
		}

		switch msg.String() {
		case "q":
			return m, tea.Quit
		case "1":
			if m.tab == tabDrill && m.drillRevealed {
				m.gradeDrill(0)
				return m, nil
			}
			if m.tab == tabDrill && m.drillKind == styleChoice && !m.drillRevealed && len(m.drillChoices) >= 1 {
				m.drillChoiceIdx = 0
				m.submitChoice()
				return m, nil
			}
			m.switchTab(tabBrowse)
			return m, nil
		case "2":
			if m.tab == tabDrill && m.drillRevealed {
				m.gradeDrill(3)
				return m, nil
			}
			if m.tab == tabDrill && m.drillKind == styleChoice && !m.drillRevealed && len(m.drillChoices) >= 2 {
				m.drillChoiceIdx = 1
				m.submitChoice()
				return m, nil
			}
			m.switchTab(tabDrill)
			return m, nil
		case "3":
			if m.tab == tabDrill && m.drillRevealed {
				m.gradeDrill(4)
				return m, nil
			}
			if m.tab == tabDrill && m.drillKind == styleChoice && !m.drillRevealed && len(m.drillChoices) >= 3 {
				m.drillChoiceIdx = 2
				m.submitChoice()
				return m, nil
			}
			m.switchTab(tabLab)
			return m, nil
		case "4":
			if m.tab == tabDrill && m.drillRevealed {
				m.gradeDrill(5)
				return m, nil
			}
			if m.tab == tabDrill && m.drillKind == styleChoice && !m.drillRevealed && len(m.drillChoices) >= 4 {
				m.drillChoiceIdx = 3
				m.submitChoice()
				return m, nil
			}
			m.switchTab(tabStats)
			return m, nil
		case "5":
			m.switchTab(tabLessons)
			return m, nil
		case "tab":
			m.switchTab((m.tab + 1) % numTabs)
			return m, nil
		case "shift+tab":
			m.switchTab((m.tab + numTabs - 1) % numTabs)
			return m, nil
		}

		switch m.tab {
		case tabBrowse:
			return m.updateBrowse(msg)
		case tabDrill:
			return m.updateDrill(msg)
		case tabLab:
			return m.updateLab(msg)
		case tabStats:
			return m.updateStats(msg)
		case tabLessons:
			return m.updateLessons(msg)
		}
	}
	return m, nil
}

func (m *model) switchTab(t tabID) {
	m.tab = t
	m.statusToast = ""
	if t == tabDrill {
		if m.drillKind == styleRecall && !m.drillRevealed && len(m.drillQueue) > 0 {
			m.drillInput.Focus()
		} else {
			m.drillInput.Blur()
		}
	} else {
		m.drillInput.Blur()
	}
}

func (m model) updateBrowse(msg tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch msg.String() {
	case "/":
		m.searching = true
		m.searchInput.Focus()
	case "j", "down":
		if m.browseCursor < len(m.browseItems)-1 {
			m.browseCursor++
			m.ensureBrowseVisible()
		}
	case "k", "up":
		if m.browseCursor > 0 {
			m.browseCursor--
			m.ensureBrowseVisible()
		}
	case "l":
		layers := m.cat.LayerIDs()
		m.layerIdx = (m.layerIdx + 1) % len(layers)
		m.catIdx = 0
		m.browseCursor = 0
		m.refreshBrowse()
	case "c":
		cats := m.availableCategories()
		m.catIdx = (m.catIdx + 1) % len(cats)
		m.browseCursor = 0
		m.refreshBrowse()
	case "x":
		m.searchInput.SetValue("")
		m.layerIdx = 0
		m.catIdx = 0
		m.browseCursor = 0
		m.refreshBrowse()
	case "m":
		if len(m.browseItems) > 0 {
			it := m.browseItems[m.browseCursor]
			m.prog.MarkMastered(it.ID)
			_ = m.prog.Save()
		}
	case "d":
		if len(m.browseItems) > 0 {
			m.drillQueue = append([]pack.Item{}, m.browseItems...)
			m.drillIdx = 0
			m.switchTab(tabDrill)
			m.prepareDrillQuestion()
		}
	}
	return m, nil
}

func (m *model) submitRecall() {
	if len(m.drillQueue) == 0 || m.drillIdx >= len(m.drillQueue) {
		return
	}
	cur := m.drillQueue[m.drillIdx]
	got := pack.NormalizeAnswer(m.drillInput.Value())
	ok := false
	for _, ans := range cur.AcceptedAnswers() {
		if got == ans {
			ok = true
			break
		}
	}
	m.drillCorrect = ok
	m.drillRevealed = true
	m.drillSessionN++
	if ok {
		m.drillSessionOk++
	}
	m.drillInput.Blur()
}

func (m *model) submitChoice() {
	if len(m.drillQueue) == 0 || m.drillIdx >= len(m.drillQueue) || len(m.drillChoices) == 0 {
		return
	}
	cur := m.drillQueue[m.drillIdx]
	picked := m.drillChoices[m.drillChoiceIdx]
	m.drillCorrect = picked.ID == cur.ID
	m.drillRevealed = true
	m.drillSessionN++
	if m.drillCorrect {
		m.drillSessionOk++
	}
}

func (m *model) gradeDrill(q int) {
	if len(m.drillQueue) == 0 || m.drillIdx >= len(m.drillQueue) {
		return
	}
	cur := m.drillQueue[m.drillIdx]
	m.prog.RecordReview(cur.ID, q)
	_ = m.prog.Save()
	if q == 0 {
		// Re-queue missed card near the end of this session.
		m.drillQueue = append(m.drillQueue, cur)
	}
	m.drillIdx++
	m.prepareDrillQuestion()
}

func (m model) updateDrill(msg tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch msg.String() {
	case "f":
		m.drillFilter = (m.drillFilter + 1) % 3
		m.rebuildDrillQueue()
	case "t":
		if m.drillKind == styleRecall {
			m.drillKind = styleChoice
		} else {
			m.drillKind = styleRecall
		}
		m.prepareDrillQuestion()
	case "h":
		if !m.drillRevealed {
			m.drillHintLevel++
		}
	case "r":
		m.rebuildDrillQueue()
	case "j", "down":
		if m.drillKind == styleChoice && !m.drillRevealed && m.drillChoiceIdx < len(m.drillChoices)-1 {
			m.drillChoiceIdx++
		}
	case "k", "up":
		if m.drillKind == styleChoice && !m.drillRevealed && m.drillChoiceIdx > 0 {
			m.drillChoiceIdx--
		}
	case "enter":
		if m.drillRevealed {
			if m.drillCorrect {
				m.gradeDrill(4)
			} else {
				m.gradeDrill(0)
			}
			return m, nil
		}
		if m.drillKind == styleChoice && len(m.drillChoices) > 0 {
			m.submitChoice()
		}
	}
	return m, nil
}

func (m model) updateLab(msg tea.KeyMsg) (tea.Model, tea.Cmd) {
	if len(m.labs) == 0 {
		return m, nil
	}
	switch msg.String() {
	case "j", "down":
		if m.labCursor < len(m.labs)-1 {
			m.labCursor++
			m.switchActiveLabCleanup()
		}
	case "k", "up":
		if m.labCursor > 0 {
			m.labCursor--
			m.switchActiveLabCleanup()
		}
	case "enter", "s":
		c := m.labs[m.labCursor]
		if missing := m.caps.Missing(c.Requires); len(missing) > 0 {
			m.labMsg = "This lab needs " + strings.Join(missing, ", ") + " on this machine. " + capHint(missing)
			m.labPassed = false
			return m, nil
		}
		if m.activeLab == nil || m.activeLab.Challenge.ID != c.ID {
			m.switchActiveLabCleanup()
			inst, err := lab.Start(c)
			if err != nil {
				m.labMsg = fmt.Sprintf("Failed to create sandbox: %v", err)
				m.labPassed = false
				return m, nil
			}
			m.activeLab = inst
		}
		return m, tea.ExecProcess(m.activeLab.ShellCommand(), func(err error) tea.Msg {
			return labFinishedMsg{err: err}
		})
	case "v":
		if m.activeLab == nil {
			m.labMsg = "Start the sandbox first with Enter."
			m.labPassed = false
		} else {
			ok, detail := m.activeLab.Verify()
			m.labPassed = ok
			m.labMsg = detail
			if ok {
				m.prog.MarkLabCompleted(m.activeLab.Challenge.ID)
				_ = m.prog.Save()
			}
		}
	case "r":
		m.switchActiveLabCleanup()
		c := m.labs[m.labCursor]
		inst, err := lab.Start(c)
		if err != nil {
			m.labMsg = fmt.Sprintf("Failed to reset sandbox: %v", err)
			m.labPassed = false
		} else {
			m.activeLab = inst
			m.labPassed = false
			m.labMsg = fmt.Sprintf("Fresh sandbox ready at %s — press Enter to launch shell.", inst.WorkDir)
		}
	}
	return m, nil
}

func (m model) updateLessons(msg tea.KeyMsg) (tea.Model, tea.Cmd) {
	if len(m.lessons) == 0 {
		return m, nil
	}
	switch msg.String() {
	case "j", "down":
		if m.lessonCur < len(m.lessons)-1 {
			m.lessonCur++
		}
	case "k", "up":
		if m.lessonCur > 0 {
			m.lessonCur--
		}
	case "enter", "o":
		l := m.lessons[m.lessonCur]
		m.prog.MarkLessonRead(l.ID)
		_ = m.prog.Save()
		return m, tea.ExecProcess(l.PagerCmd(), func(error) tea.Msg { return lessonClosedMsg{} })
	}
	return m, nil
}

func (m model) viewLessons() string {
	boxW := min(96, max(54, m.width-4))
	if len(m.lessons) == 0 {
		return panelStyle.Width(boxW).Render(mutedStyle.Render("This pack has no lessons yet.")) + "\n" + footerStyle.Render("Tab switch • q quit")
	}
	var b strings.Builder
	b.WriteString(titleStyle.Render("Lessons") + mutedStyle.Render("  read in order; each ends with what to drill and which lab to try") + "\n\n")
	for i, l := range m.lessons {
		mark := mutedStyle.Render("○")
		if _, ok := m.prog.LessonsRead[l.ID]; ok {
			mark = goodStyle.Render("✓")
		}
		line := fmt.Sprintf("%s %2d  %s", mark, i+1, truncate(l.Title, boxW-12))
		if i == m.lessonCur {
			b.WriteString(selectedRow.Render("> "+line) + "\n")
		} else {
			b.WriteString("  " + line + "\n")
		}
	}
	foot := footerStyle.Render("↑/↓ select • Enter read (q closes the pager) • Tab switch • q quit")
	return panelStyle.Width(boxW).Render(b.String()) + "\n" + foot
}

func capHint(missing []string) string {
	hints := map[string]string{
		"docker":  "Start Docker (macOS: colima start).",
		"k8s":     "Start a cluster: kind create cluster --name learn.",
		"floci":   "Check $FLOCI_ENDPOINT (floci runs on ktm).",
		"network": "Connect to the internet.",
	}
	var out []string
	for _, m := range missing {
		if h, ok := hints[m]; ok {
			out = append(out, h)
		}
	}
	return strings.Join(out, " ")
}

func (m *model) switchActiveLabCleanup() {
	if m.activeLab != nil {
		m.activeLab.Cleanup()
		m.activeLab = nil
	}
	m.labMsg = ""
	m.labPassed = false
}

func (m model) updateStats(msg tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch msg.String() {
	case "s":
		vp, merged, err := m.prog.SyncWithVault()
		if err != nil {
			m.syncMsg = badStyle.Render(fmt.Sprintf("Sync failed: %v", err))
		} else {
			m.syncMsg = goodStyle.Render(fmt.Sprintf("Synced with %s (%d entries updated)", vp, merged))
		}
	}
	return m, nil
}

func (m model) View() string {
	header := m.renderHeader()
	var body string
	switch m.tab {
	case tabLessons:
		body = m.viewLessons()
	case tabBrowse:
		body = m.viewBrowse()
	case tabDrill:
		body = m.viewDrill()
	case tabLab:
		body = m.viewLab()
	case tabStats:
		body = m.viewStats()
	}
	return header + "\n" + body
}

func (m model) renderHeader() string {
	total := len(m.cat.Items)
	mastered := 0
	due := 0
	today := time.Now()
	for _, it := range m.cat.Items {
		if m.prog.MasteryOf(it.ID) == progress.MasteryMastered {
			mastered++
		}
		if m.prog.IsDue(it.ID, today) {
			due++
		}
	}
	pct := 0
	if total > 0 {
		pct = mastered * 100 / total
	}
	bar := renderBar(pct, 16)

	top := fmt.Sprintf("%s   %s %d/%d (%d%%)   Due: %d   Labs: %d/%d   Streak: %dd",
		titleStyle.Render("learn • "+m.cat.Title),
		bar, mastered, total, pct,
		due,
		len(m.prog.LabsCompleted), len(m.labs),
		m.prog.StreakDays,
	)

	tabs := []struct {
		id    tabID
		label string
	}{
		{tabBrowse, "1 Browse & Search"},
		{tabDrill, "2 Drill (SM-2)"},
		{tabLab, "3 Sandbox Lab"},
		{tabStats, "4 Stats & Sync"},
		{tabLessons, "5 Lessons"},
	}
	var tabBar []string
	for _, t := range tabs {
		if t.id == m.tab {
			tabBar = append(tabBar, tabActive.Render(t.label))
		} else {
			tabBar = append(tabBar, tabInactive.Render(t.label))
		}
	}
	return top + "\n" + strings.Join(tabBar, " ")
}

func (m model) viewBrowse() string {
	filterBar := fmt.Sprintf("Layer [l]: %s   Category [c]: %s   Search [/]: %s   Matches: %d",
		codeStyle.Render(m.currentLayer()),
		codeStyle.Render(m.currentCategory()),
		m.searchInput.View(),
		len(m.browseItems),
	)

	leftW := max(30, m.width*42/100)
	rightW := max(34, m.width-leftW-6)
	paneH := max(10, m.height-9)
	listH := max(5, paneH-2)

	var rows []string
	end := min(len(m.browseItems), m.browseOffset+listH)
	for i := m.browseOffset; i < end; i++ {
		it := m.browseItems[i]
		dot := m.masteryDot(it.ID)
		line := fmt.Sprintf("%s %-15s %s", dot, truncate(it.Command, 15), truncate(it.Summary, leftW-22))
		if i == m.browseCursor {
			rows = append(rows, selectedRow.Render("> "+line))
		} else {
			rows = append(rows, "  "+line)
		}
	}
	if len(rows) == 0 {
		rows = append(rows, mutedStyle.Render("No matches. Press [x] to clear filters."))
	}
	leftPane := panelStyle.Width(leftW).Height(paneH).Render(strings.Join(rows, "\n"))

	var detail string
	if len(m.browseItems) > 0 && m.browseCursor < len(m.browseItems) {
		it := m.browseItems[m.browseCursor]
		acc := m.prog.Accuracy(it.ID)
		accStr := "unseen"
		if acc >= 0 {
			accStr = fmt.Sprintf("%d%%", acc)
		}
		var b strings.Builder
		b.WriteString(titleStyle.Render(it.Command) + "  " + badgeStyle.Render(m.cat.LayerLabel(it.Layer)) + "\n")
		b.WriteString(mutedStyle.Render("Category: ") + it.Category + "   " + mutedStyle.Render("Mastery: ") + string(m.prog.MasteryOf(it.ID)) + " (" + accStr + ")\n\n")
		b.WriteString(mutedStyle.Render("Expands / Sets:") + "\n")
		b.WriteString(codeStyle.Render(wrapText(it.Expansion, rightW-4)) + "\n\n")
		b.WriteString(mutedStyle.Render("What it does:") + "\n" + wrapText(it.Summary, rightW-4) + "\n\n")
		b.WriteString(mutedStyle.Render("When to use:") + "\n" + wrapText(it.WhenToUse, rightW-4) + "\n\n")
		b.WriteString(mutedStyle.Render("Example:") + "\n" + goodStyle.Render(wrapText(it.Example, rightW-4)) + "\n")
		if it.Caution != "" {
			b.WriteString("\n" + warnStyle.Render("Caution: "+wrapText(it.Caution, rightW-4)) + "\n")
		}
		detail = b.String()
	} else {
		detail = mutedStyle.Render("Select an item to inspect.")
	}
	rightPane := panelStyle.Width(rightW).Height(paneH).Render(detail)

	foot := footerStyle.Render("↑/↓/j/k navigate • / search • l layer • c category • x reset • m toggle mastered • d drill filtered • Tab switch • q quit")
	return filterBar + "\n" + lipgloss.JoinHorizontal(lipgloss.Top, leftPane, rightPane) + "\n" + foot
}

func (m model) viewDrill() string {
	filterLabel := map[drillMode]string{drillDue: "Due Today", drillWeak: "Weakest First", drillAll: "All Shuffled"}[m.drillFilter]
	styleLabel := map[drillStyle]string{styleRecall: "Goal → Type Command", styleChoice: "Command → Pick Meaning"}[m.drillKind]
	bar := fmt.Sprintf("Queue [f]: %s   Mode [t]: %s   Remaining: %d   Session: %d/%d",
		codeStyle.Render(filterLabel),
		codeStyle.Render(styleLabel),
		max(0, len(m.drillQueue)-m.drillIdx),
		m.drillSessionOk,
		m.drillSessionN,
	)

	boxW := min(96, max(50, m.width-4))
	if len(m.drillQueue) == 0 || m.drillIdx >= len(m.drillQueue) {
		msg := goodStyle.Render("All caught up for this queue!") + "\n\nPress [f] to switch queue (Due / Weakest / All) or [r] to reshuffle."
		return bar + "\n\n" + panelStyle.Width(boxW).Render(msg)
	}

	cur := m.drillQueue[m.drillIdx]
	var b strings.Builder
	b.WriteString(badgeStyle.Render(m.cat.LayerLabel(cur.Layer)) + "  " + mutedStyle.Render(cur.Category) + "\n\n")

	if m.drillKind == styleRecall {
		b.WriteString(titleStyle.Render("Goal:") + " " + wrapText(cur.Summary, boxW-10) + "\n")
		b.WriteString(mutedStyle.Render("Context: ") + wrapText(cur.WhenToUse, boxW-10) + "\n\n")
		if m.drillHintLevel > 0 && !m.drillRevealed {
			hint := fmt.Sprintf("Starts with %q (expands to: %s)", firstChars(cur.Command, 5), truncate(cur.Expansion, 45))
			b.WriteString(warnStyle.Render("Hint: "+hint) + "\n\n")
		}
		if !m.drillRevealed {
			b.WriteString("Your command: " + m.drillInput.View() + "\n\n")
			b.WriteString(mutedStyle.Render("Press Enter to check • Ctrl+H for hint"))
		}
	} else {
		b.WriteString(titleStyle.Render("What does this do?") + "  " + codeStyle.Render(cur.Command) + "\n\n")
		for i, ch := range m.drillChoices {
			prefix := "  "
			if i == m.drillChoiceIdx && !m.drillRevealed {
				prefix = selectedRow.Render("> ")
			}
			line := fmt.Sprintf("[%d] %s", i+1, ch.Summary)
			if m.drillRevealed {
				if ch.ID == cur.ID {
					line = goodStyle.Render(line)
				} else if i == m.drillChoiceIdx {
					line = badStyle.Render(line)
				}
			}
			b.WriteString(prefix + line + "\n")
		}
	}

	if m.drillRevealed {
		b.WriteString("\n")
		if m.drillCorrect {
			b.WriteString(goodStyle.Render("✓ Correct!") + "\n")
		} else {
			b.WriteString(badStyle.Render("✗ Not quite.") + "\n")
		}
		b.WriteString("Command:   " + codeStyle.Render(cur.Command) + "\n")
		b.WriteString("Expands:   " + cur.Expansion + "\n")
		b.WriteString("Example:   " + goodStyle.Render(cur.Example) + "\n\n")
		b.WriteString(mutedStyle.Render("Grade SM-2:  [1] Again   [2] Hard   [3] Good   [4] Easy   (Enter = auto)"))
	}

	foot := footerStyle.Render("f queue • t toggle recall/choice • r reload • Tab switch • q quit")
	return bar + "\n\n" + panelStyle.Width(boxW).Render(b.String()) + "\n" + foot
}

func (m model) viewLab() string {
	if len(m.labs) == 0 {
		return panelStyle.Render(mutedStyle.Render("This pack has no hands-on labs yet.")) + "\n" + footerStyle.Render("Tab switch • q quit")
	}
	leftW := max(32, m.width*42/100)
	rightW := max(36, m.width-leftW-6)
	paneH := max(12, m.height-8)

	var rows []string
	for i, c := range m.labs {
		done := "○"
		if _, ok := m.prog.LabsCompleted[c.ID]; ok {
			done = goodStyle.Render("✓")
		}
		line := fmt.Sprintf("%s %-28s [%s]", done, truncate(c.Title, 28), c.Difficulty)
		if i == m.labCursor {
			rows = append(rows, selectedRow.Render("> "+line))
		} else {
			rows = append(rows, "  "+line)
		}
	}
	leftPane := panelStyle.Width(leftW).Height(paneH).Render(strings.Join(rows, "\n"))

	c := m.labs[m.labCursor]
	var b strings.Builder
	b.WriteString(titleStyle.Render(c.Title) + "  " + badgeStyle.Render(c.Difficulty) + "\n")
	if ts, ok := m.prog.LabsCompleted[c.ID]; ok {
		b.WriteString(goodStyle.Render("Completed on "+ts[:10]) + "\n")
	}
	b.WriteString(mutedStyle.Render("Category: ") + c.Category + "\n")
	if len(c.Requires) > 0 {
		var parts []string
		for _, r := range c.Requires {
			if m.caps.Has(r) {
				parts = append(parts, goodStyle.Render(r+" ✓"))
			} else {
				parts = append(parts, badStyle.Render(r+" ✗"))
			}
		}
		b.WriteString(mutedStyle.Render("Needs: ") + strings.Join(parts, "  ") + "\n")
	}
	b.WriteString("\n" + mutedStyle.Render("Goal:") + "\n" + wrapText(c.Goal, rightW-4) + "\n\n")
	b.WriteString(mutedStyle.Render("Hints:") + "\n")
	for _, h := range c.Hints {
		b.WriteString("  • " + warnStyle.Render(h) + "\n")
	}
	b.WriteString("\n")
	if m.activeLab != nil && m.activeLab.Challenge.ID == c.ID {
		b.WriteString(mutedStyle.Render("Sandbox path: ") + m.activeLab.WorkDir + "\n")
	}
	if m.labMsg != "" {
		if m.labPassed {
			b.WriteString("\n" + goodStyle.Render("PASS: "+wrapText(m.labMsg, rightW-4)))
		} else {
			b.WriteString("\n" + badStyle.Render("CHECK: "+wrapText(m.labMsg, rightW-4)))
		}
	}
	rightPane := panelStyle.Width(rightW).Height(paneH).Render(b.String())

	foot := footerStyle.Render("↑/↓ select lab • Enter launch /tmp shell • v verify • r reset sandbox • Tab switch • q quit")
	return lipgloss.JoinHorizontal(lipgloss.Top, leftPane, rightPane) + "\n" + foot
}

func (m model) viewStats() string {
	boxW := min(96, max(54, m.width-4))
	var b strings.Builder
	b.WriteString(titleStyle.Render("Learning Progress & Sync") + "\n\n")

	for _, l := range m.cat.Layers {
		items := m.cat.Filter(l.ID, "All", "")
		mast, learn := 0, 0
		for _, it := range items {
			switch m.prog.MasteryOf(it.ID) {
			case progress.MasteryMastered:
				mast++
			case progress.MasteryLearning:
				learn++
			}
		}
		pct := 0
		if len(items) > 0 {
			pct = mast * 100 / len(items)
		}
		b.WriteString(fmt.Sprintf("%-14s %s %2d/%-2d mastered  (%2d learning)\n",
			l.Label, renderBar(pct, 16), mast, len(items), learn))
	}

	b.WriteString(fmt.Sprintf("\nTotal drills: %d   Labs solved: %d/%d   Streak: %d days\n",
		m.prog.TotalDrills, len(m.prog.LabsCompleted), len(m.labs), m.prog.StreakDays))
	b.WriteString(mutedStyle.Render("Pack:           ") + m.cat.Dir + "\n")
	b.WriteString(mutedStyle.Render("State file:     ") + m.progPath + "\n")
	vp, err := progress.VaultSyncPath(m.cat.ID)
	if err == nil {
		b.WriteString(mutedStyle.Render("Vault sync:     ") + vp + "\n")
	} else {
		b.WriteString(mutedStyle.Render("Vault sync:     ") + warnStyle.Render(err.Error()) + "\n")
	}
	if m.syncMsg != "" {
		b.WriteString("\n" + m.syncMsg + "\n")
	}
	foot := footerStyle.Render("s sync progress with Obsidian vault • Tab switch • q quit")
	return panelStyle.Width(boxW).Render(b.String()) + "\n" + foot
}

func (m model) masteryDot(id string) string {
	switch m.prog.MasteryOf(id) {
	case progress.MasteryMastered:
		return goodStyle.Render("●")
	case progress.MasteryLearning:
		return warnStyle.Render("◐")
	default:
		return mutedStyle.Render("○")
	}
}

func renderBar(pct, width int) string {
	if pct < 0 {
		pct = 0
	}
	if pct > 100 {
		pct = 100
	}
	filled := pct * width / 100
	return goodStyle.Render(strings.Repeat("█", filled)) + mutedStyle.Render(strings.Repeat("░", width-filled))
}

func truncate(s string, maxLen int) string {
	if maxLen <= 3 || len(s) <= maxLen {
		return s
	}
	return s[:maxLen-1] + "…"
}

func firstChars(s string, n int) string {
	if len(s) <= n {
		return s
	}
	return s[:n] + "…"
}

func wrapText(s string, width int) string {
	if width <= 10 || len(s) <= width {
		return s
	}
	words := strings.Fields(s)
	var lines []string
	var cur strings.Builder
	for _, w := range words {
		if cur.Len()+len(w)+1 > width {
			lines = append(lines, cur.String())
			cur.Reset()
		}
		if cur.Len() > 0 {
			cur.WriteByte(' ')
		}
		cur.WriteString(w)
	}
	if cur.Len() > 0 {
		lines = append(lines, cur.String())
	}
	return strings.Join(lines, "\n")
}
