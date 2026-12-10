package progress

import (
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"os"
	"path/filepath"
	"time"
)

// Mastery describes learning progress for a command.
type Mastery string

const (
	MasteryNew      Mastery = "new"
	MasteryLearning Mastery = "learning"
	MasteryMastered Mastery = "mastered"
)

// ItemProgress stores SM-2 state for one catalog item.
type ItemProgress struct {
	Reps         int     `json:"reps"`
	IntervalDays int     `json:"interval_days"`
	Ease         float64 `json:"ease"`
	DueDate      string  `json:"due_date"` // YYYY-MM-DD
	Attempts     int     `json:"attempts"`
	Correct      int     `json:"correct"`
	LastSeen     string  `json:"last_seen"` // RFC3339
}

// Store holds all user learning state.
type Store struct {
	pack string

	Version          int                     `json:"version"`
	Items            map[string]ItemProgress `json:"items"`
	LabsCompleted    map[string]string       `json:"labs_completed"`         // lab_id -> RFC3339
	LessonsRead      map[string]string       `json:"lessons_read,omitempty"` // lesson_id -> RFC3339
	StreakDays       int                     `json:"streak_days"`
	LastPracticeDate string                  `json:"last_practice_date"` // YYYY-MM-DD
	TotalDrills      int                     `json:"total_drills"`
	UpdatedAt        string                  `json:"updated_at"`
}

func stateDir() (string, error) {
	if xdg := os.Getenv("XDG_STATE_HOME"); xdg != "" {
		return xdg, nil
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(home, ".local", "state"), nil
}

// StatePath returns ~/.local/state/learn/<pack>.json (respecting XDG_STATE_HOME).
func StatePath(packID string) (string, error) {
	d, err := stateDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(d, "learn", packID+".json"), nil
}

// legacyStatePath is where glearn kept Git progress before packs existed.
func legacyStatePath() string {
	d, err := stateDir()
	if err != nil {
		return ""
	}
	return filepath.Join(d, "glearn", "progress.json")
}

func vaultRoot() (string, error) {
	v := os.Getenv("OBSIDIAN_VAULT_PATH")
	if v == "" {
		return "", errors.New("OBSIDIAN_VAULT_PATH is not set")
	}
	if _, err := os.Stat(v); err != nil {
		return "", fmt.Errorf("vault path %s unavailable: %w", v, err)
	}
	return v, nil
}

// VaultSyncPath returns $OBSIDIAN_VAULT_PATH/.learn/<pack>.json.
func VaultSyncPath(packID string) (string, error) {
	v, err := vaultRoot()
	if err != nil {
		return "", err
	}
	return filepath.Join(v, ".learn", packID+".json"), nil
}

// NewStore creates an initialized empty progress store. Use Load to get one
// bound to a pack (needed for Save and SyncWithVault).
func NewStore() *Store {
	return &Store{
		Version:       1,
		Items:         map[string]ItemProgress{},
		LabsCompleted: map[string]string{},
		LessonsRead:   map[string]string{},
	}
}

// NewStoreFor creates an empty store bound to a pack.
func NewStoreFor(packID string) *Store {
	s := NewStore()
	s.pack = packID
	return s
}

// Load reads a pack's progress from XDG state (a fresh store if absent).
// Git progress saved by the old glearn binary is picked up automatically.
func Load(packID string) (*Store, string, error) {
	fresh := NewStore()
	fresh.pack = packID
	p, err := StatePath(packID)
	if err != nil {
		return fresh, "", err
	}
	s, err := loadFile(p)
	if errors.Is(err, os.ErrNotExist) && packID == "git" {
		s, err = loadFile(legacyStatePath())
	}
	if errors.Is(err, os.ErrNotExist) {
		return fresh, p, nil
	}
	if err != nil {
		return fresh, p, err
	}
	s.pack = packID
	return s, p, nil
}

func loadFile(path string) (*Store, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	s := NewStore()
	if err := json.Unmarshal(data, s); err != nil {
		return nil, fmt.Errorf("parse %s: %w", path, err)
	}
	if s.Items == nil {
		s.Items = map[string]ItemProgress{}
	}
	if s.LabsCompleted == nil {
		s.LabsCompleted = map[string]string{}
	}
	if s.LessonsRead == nil {
		s.LessonsRead = map[string]string{}
	}
	return s, nil
}

// Save writes progress atomically to XDG state.
func (s *Store) Save() error {
	if s.pack == "" {
		return errors.New("progress store has no pack id")
	}
	p, err := StatePath(s.pack)
	if err != nil {
		return err
	}
	return s.saveTo(p)
}

func (s *Store) saveTo(path string) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	s.UpdatedAt = time.Now().UTC().Format(time.RFC3339)
	data, err := json.MarshalIndent(s, "", "  ")
	if err != nil {
		return err
	}
	tmp := path + ".tmp"
	if err := os.WriteFile(tmp, append(data, '\n'), 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, path)
}

// MasteryOf returns New, Learning, or Mastered for an item.
func (s *Store) MasteryOf(id string) Mastery {
	ip, ok := s.Items[id]
	if !ok || ip.Attempts == 0 {
		return MasteryNew
	}
	if ip.Reps >= 2 && ip.IntervalDays >= 6 {
		return MasteryMastered
	}
	return MasteryLearning
}

// IsDue reports whether the item is new or due today/earlier.
func (s *Store) IsDue(id string, today time.Time) bool {
	ip, ok := s.Items[id]
	if !ok || ip.DueDate == "" {
		return true
	}
	due, err := time.Parse("2006-01-02", ip.DueDate)
	if err != nil {
		return true
	}
	tDate := time.Date(today.Year(), today.Month(), today.Day(), 0, 0, 0, 0, time.UTC)
	return !due.After(tDate)
}

// Accuracy returns 0..100 accuracy percentage (or -1 if unseen).
func (s *Store) Accuracy(id string) int {
	ip, ok := s.Items[id]
	if !ok || ip.Attempts == 0 {
		return -1
	}
	return int(math.Round(float64(ip.Correct) * 100.0 / float64(ip.Attempts)))
}

// RecordReview applies SM-2 scheduling for quality q in {0=Again, 3=Hard, 4=Good, 5=Easy}.
func (s *Store) RecordReview(id string, q int) {
	now := time.Now()
	todayStr := now.Format("2006-01-02")

	ip, ok := s.Items[id]
	if !ok {
		ip = ItemProgress{Ease: 2.5}
	}
	if ip.Ease == 0 {
		ip.Ease = 2.5
	}

	ip.Attempts++
	if q >= 3 {
		ip.Correct++
	}

	if q < 3 {
		ip.Reps = 0
		ip.IntervalDays = 1
	} else {
		switch ip.Reps {
		case 0:
			ip.IntervalDays = 1
		case 1:
			ip.IntervalDays = 6
		default:
			ip.IntervalDays = int(math.Round(float64(ip.IntervalDays) * ip.Ease))
			if ip.IntervalDays < 1 {
				ip.IntervalDays = 1
			}
		}
		if q == 5 {
			ip.IntervalDays = int(math.Ceil(float64(ip.IntervalDays) * 1.3))
		}
		ip.Reps++
	}

	// Standard SM-2 ease update.
	delta := 0.1 - float64(5-q)*(0.08+float64(5-q)*0.02)
	ip.Ease = math.Max(1.3, ip.Ease+delta)
	if q < 3 {
		ip.DueDate = todayStr // Keep due today for immediate re-practice if missed.
	} else {
		ip.DueDate = now.AddDate(0, 0, ip.IntervalDays).Format("2006-01-02")
	}
	ip.LastSeen = now.UTC().Format(time.RFC3339)

	s.Items[id] = ip
	s.TotalDrills++
	s.bumpStreak(now)
}

// MarkMastered manually marks an item as mastered (or resets if already mastered).
func (s *Store) MarkMastered(id string) {
	now := time.Now()
	if s.MasteryOf(id) == MasteryMastered {
		delete(s.Items, id)
		return
	}
	ip := s.Items[id]
	if ip.Ease == 0 {
		ip.Ease = 2.5
	}
	if ip.Attempts == 0 {
		ip.Attempts = 1
		ip.Correct = 1
	}
	ip.Reps = 3
	ip.IntervalDays = 14
	ip.DueDate = now.AddDate(0, 0, 14).Format("2006-01-02")
	ip.LastSeen = now.UTC().Format(time.RFC3339)
	s.Items[id] = ip
}

// MarkLessonRead records that a lesson was opened.
func (s *Store) MarkLessonRead(id string) {
	now := time.Now()
	if _, ok := s.LessonsRead[id]; !ok {
		s.LessonsRead[id] = now.UTC().Format(time.RFC3339)
	}
	s.bumpStreak(now)
}

// MarkLabCompleted records a solved sandbox lab.
func (s *Store) MarkLabCompleted(labID string) {
	now := time.Now()
	s.LabsCompleted[labID] = now.UTC().Format(time.RFC3339)
	s.bumpStreak(now)
}

func (s *Store) bumpStreak(now time.Time) {
	today := now.Format("2006-01-02")
	yesterday := now.AddDate(0, 0, -1).Format("2006-01-02")
	switch s.LastPracticeDate {
	case today:
		if s.StreakDays == 0 {
			s.StreakDays = 1
		}
	case yesterday:
		s.StreakDays++
	default:
		s.StreakDays = 1
	}
	s.LastPracticeDate = today
}

// SyncWithVault merges local progress with $OBSIDIAN_VAULT_PATH/.learn/<pack>.json.
func (s *Store) SyncWithVault() (string, int, error) {
	vp, err := VaultSyncPath(s.pack)
	if err != nil {
		return "", 0, err
	}

	remote, err := loadFile(vp)
	if errors.Is(err, os.ErrNotExist) && s.pack == "git" {
		if v, verr := vaultRoot(); verr == nil {
			remote, err = loadFile(filepath.Join(v, ".glearn-progress.json"))
		}
	}
	if err != nil && !errors.Is(err, os.ErrNotExist) {
		return vp, 0, err
	}

	mergedCount := 0
	if remote != nil {
		for id, rip := range remote.Items {
			lip, ok := s.Items[id]
			if !ok {
				s.Items[id] = rip
				mergedCount++
				continue
			}
			// Keep whichever record has more recent activity or higher attempts/reps.
			if rip.LastSeen > lip.LastSeen || (rip.LastSeen == lip.LastSeen && rip.Attempts > lip.Attempts) {
				merged := rip
				if lip.Attempts > merged.Attempts {
					merged.Attempts = lip.Attempts
				}
				if lip.Correct > merged.Correct {
					merged.Correct = lip.Correct
				}
				s.Items[id] = merged
				mergedCount++
			}
		}
		for lid, ts := range remote.LessonsRead {
			if prev, ok := s.LessonsRead[lid]; !ok || ts < prev {
				s.LessonsRead[lid] = ts
				mergedCount++
			}
		}
		for lid, ts := range remote.LabsCompleted {
			if prev, ok := s.LabsCompleted[lid]; !ok || ts < prev {
				s.LabsCompleted[lid] = ts
				mergedCount++
			}
		}
		if remote.StreakDays > s.StreakDays && remote.LastPracticeDate >= s.LastPracticeDate {
			s.StreakDays = remote.StreakDays
			s.LastPracticeDate = remote.LastPracticeDate
		}
		if remote.TotalDrills > s.TotalDrills {
			s.TotalDrills = remote.TotalDrills
		}
	}

	if err := s.Save(); err != nil {
		return vp, mergedCount, err
	}
	if err := s.saveTo(vp); err != nil {
		return vp, mergedCount, err
	}
	return vp, mergedCount, nil
}
