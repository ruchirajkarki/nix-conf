// Package lab runs hands-on sandbox challenges defined as shell scripts.
//
// Each lab is a directory labs/<id>/ containing:
//
//	lab.json   metadata (title, difficulty, category, goal, hints, order, workdir)
//	setup.sh   builds the starting state; runs with cwd = $LAB_ROOT
//	verify.sh  exit 0 when the goal is reached; runs with cwd = the workdir;
//	           its output is shown to the learner as feedback
//	solve.sh   reference solution; used only by `learn <pack> check`
//	cleanup.sh optional; runs (cwd = $LAB_ROOT) before the sandbox is deleted,
//	           to remove anything outside it (containers, namespaces, buckets)
//
// Every script gets LAB_ROOT (the temp sandbox), LAB_WORKDIR (where the
// learner's shell opens), LAB_LIB (the pack's labs/ dir, for shared helpers
// such as labs/_lib.sh), LAB_ID, and LAB_PREFIX: a unique lowercase name
// ("learn-<id>-<hex>") for anything the lab creates outside the sandbox.
//
// A lab that needs something the Nix build sandbox lacks lists it in
// lab.json "requires" (see capability.go); checks skip it where unavailable.
package lab

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
)

// Challenge is one lab's metadata plus the directory holding its scripts.
type Challenge struct {
	ID         string   `json:"id"`
	Title      string   `json:"title"`
	Difficulty string   `json:"difficulty"`
	Category   string   `json:"category"`
	Goal       string   `json:"goal"`
	Hints      []string `json:"hints"`
	Order      int      `json:"order"`
	Workdir    string   `json:"workdir"` // relative to LAB_ROOT; default "."
	Requires   []string `json:"requires,omitempty"`

	Dir string `json:"-"`
	Lib string `json:"-"`
}

// Instance is an active temporary sandbox on disk.
type Instance struct {
	Challenge Challenge
	BaseDir   string
	WorkDir   string
	Prefix    string
}

// LoadAll reads every labs/<id>/lab.json under labsDir, sorted by order then id.
// A missing labs dir means the pack has no labs.
func LoadAll(labsDir string) ([]Challenge, error) {
	if abs, err := filepath.Abs(labsDir); err == nil {
		labsDir = abs
	}
	entries, err := os.ReadDir(labsDir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var out []Challenge
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		dir := filepath.Join(labsDir, e.Name())
		data, err := os.ReadFile(filepath.Join(dir, "lab.json"))
		if err != nil {
			return nil, fmt.Errorf("lab %s: %w", e.Name(), err)
		}
		var c Challenge
		if err := json.Unmarshal(data, &c); err != nil {
			return nil, fmt.Errorf("parse %s/lab.json: %w", e.Name(), err)
		}
		if c.ID == "" {
			c.ID = e.Name()
		}
		if c.Workdir == "" {
			c.Workdir = "."
		}
		c.Dir = dir
		c.Lib = labsDir
		out = append(out, c)
	}
	sort.SliceStable(out, func(i, j int) bool {
		if out[i].Order != out[j].Order {
			return out[i].Order < out[j].Order
		}
		return out[i].ID < out[j].ID
	})
	return out, nil
}

// Validate reports structural problems with a lab definition.
func (c Challenge) Validate() []string {
	var probs []string
	if base := filepath.Base(c.Dir); base != c.ID {
		probs = append(probs, fmt.Sprintf("lab id %q does not match directory %q", c.ID, base))
	}
	if c.Title == "" || c.Goal == "" {
		probs = append(probs, fmt.Sprintf("lab %s: title and goal are required", c.ID))
	}
	for _, req := range c.Requires {
		if !KnownCapability(req) {
			probs = append(probs, fmt.Sprintf("lab %s: unknown requirement %q (known: %s)", c.ID, req, strings.Join(CapabilityNames(), ", ")))
		}
	}
	for _, s := range []string{"setup.sh", "verify.sh", "solve.sh"} {
		if _, err := os.Stat(filepath.Join(c.Dir, s)); err != nil {
			probs = append(probs, fmt.Sprintf("lab %s: missing %s", c.ID, s))
		}
	}
	return probs
}

// Start creates a fresh temporary sandbox and runs setup.sh in it.
func Start(c Challenge) (*Instance, error) {
	base, err := os.MkdirTemp("", "learn-lab-"+c.ID+"-*")
	if err != nil {
		return nil, err
	}
	// Resolve symlinks (macOS /var -> /private/var) so paths match what
	// scripts see from `pwd -P` and git.
	if r, err := filepath.EvalSymlinks(base); err == nil {
		base = r
	}
	in := &Instance{Challenge: c, BaseDir: base, WorkDir: filepath.Join(base, c.Workdir), Prefix: newPrefix(c.ID)}
	if out, err := in.run("setup.sh", base); err != nil {
		in.Cleanup()
		return nil, fmt.Errorf("setup %s: %v\n%s", c.ID, err, out)
	}
	if st, err := os.Stat(in.WorkDir); err != nil || !st.IsDir() {
		in.Cleanup()
		return nil, fmt.Errorf("setup %s did not create workdir %s", c.ID, c.Workdir)
	}
	return in, nil
}

// Cleanup runs cleanup.sh (if the lab has one) and removes the sandbox.
func (in *Instance) Cleanup() {
	if in == nil || in.BaseDir == "" {
		return
	}
	if _, err := os.Stat(filepath.Join(in.Challenge.Dir, "cleanup.sh")); err == nil {
		_, _ = in.run("cleanup.sh", in.BaseDir)
	}
	_ = os.RemoveAll(in.BaseDir)
}

func newPrefix(id string) string {
	b := make([]byte, 3)
	_, _ = rand.Read(b)
	p := "learn-" + strings.ToLower(id)
	if len(p) > 48 {
		p = p[:48]
	}
	return strings.TrimRight(p, "-") + "-" + hex.EncodeToString(b)
}

// Verify runs verify.sh; exit 0 means solved. Output is the feedback text.
func (in *Instance) Verify() (bool, string) {
	out, err := in.run("verify.sh", in.WorkDir)
	msg := strings.TrimSpace(out)
	if err != nil {
		if msg == "" {
			msg = "Not solved yet."
		}
		return false, msg
	}
	if msg == "" {
		msg = "Solved!"
	}
	return true, msg
}

// Solve runs the reference solution (used by pack checks).
func (in *Instance) Solve() (string, error) {
	return in.run("solve.sh", in.WorkDir)
}

func (in *Instance) env() []string {
	var baseEnv []string
	usesFloci := false
	for _, r := range in.Challenge.Requires {
		if r == "floci" {
			usesFloci = true
			break
		}
	}
	for _, kv := range os.Environ() {
		if usesFloci && strings.HasPrefix(kv, "AWS_PROFILE=") {
			// awscli2 treats AWS_PROFILE="" as a literal empty profile name,
			// so unset it instead of setting it to empty.
			continue
		}
		baseEnv = append(baseEnv, kv)
	}
	env := append(baseEnv,
		"LAB_ROOT="+in.BaseDir,
		"LAB_WORKDIR="+in.WorkDir,
		"LAB_LIB="+in.Challenge.Lib,
		"LAB_ID="+in.Challenge.ID,
		"LAB_PREFIX="+in.Prefix,
	)
	if usesFloci {
		// Point the AWS CLI/SDKs (and tofu's aws provider) at floci, so the
		// learner types plain `aws ...` and can never touch a real account.
		env = append(env,
			"AWS_ENDPOINT_URL="+FlociEndpoint(),
			"AWS_ACCESS_KEY_ID=test",
			"AWS_SECRET_ACCESS_KEY=test",
			"AWS_DEFAULT_REGION=us-east-1",
			"AWS_REGION=us-east-1",
			"AWS_PAGER=",
		)
	}
	return env
}

func (in *Instance) run(script, cwd string) (string, error) {
	cmd := exec.Command("bash", filepath.Join(in.Challenge.Dir, script))
	cmd.Dir = cwd
	cmd.Env = in.env()
	out, err := cmd.CombinedOutput()
	return string(out), err
}

// ShellCommand opens the learner's interactive shell inside the sandbox.
func (in *Instance) ShellCommand() *exec.Cmd {
	sh := os.Getenv("SHELL")
	if sh == "" {
		sh = "/bin/sh"
	}
	banner := fmt.Sprintf(
		"\n\033[1;36m=== learn lab: %s [%s] ===\033[0m\n\033[2mSandbox:\033[0m %s\n\033[1mGoal:\033[0m %s\n\033[33mHints:\033[0m %s\n\033[32mDo the task here, then type 'exit' to verify.\033[0m\n",
		in.Challenge.Title, in.Challenge.Difficulty, in.WorkDir, in.Challenge.Goal,
		strings.Join(in.Challenge.Hints, " | "),
	)
	cmd := exec.Command("/bin/sh", "-c", `printf '%s\n' "$LEARN_BANNER"; exec "$LEARN_SHELL" -i`)
	cmd.Dir = in.WorkDir
	cmd.Env = append(in.env(), "LEARN_BANNER="+banner, "LEARN_SHELL="+sh)
	return cmd
}

// CheckResult is the outcome of exercising one lab end to end.
type CheckResult struct {
	ID       string
	Problems []string
	Skipped  []string // requirements missing on this machine; lab not run
}

// Check exercises a lab: setup must succeed, verify must fail before the
// learner acts, solve must succeed, and verify must then pass. A lab whose
// requirements are unavailable here is validated but not run.
func Check(c Challenge, caps *Caps) CheckResult {
	r := CheckResult{ID: c.ID, Problems: c.Validate()}
	if len(r.Problems) > 0 {
		return r
	}
	if missing := caps.Missing(c.Requires); len(missing) > 0 {
		r.Skipped = missing
		return r
	}
	in, err := Start(c)
	if err != nil {
		r.Problems = append(r.Problems, err.Error())
		return r
	}
	defer in.Cleanup()
	if ok, msg := in.Verify(); ok {
		r.Problems = append(r.Problems, "verify.sh passes before the learner does anything: "+msg)
	}
	if out, err := in.Solve(); err != nil {
		r.Problems = append(r.Problems, fmt.Sprintf("solve.sh failed: %v\n%s", err, out))
		return r
	}
	if ok, msg := in.Verify(); !ok {
		r.Problems = append(r.Problems, "verify.sh fails after solve.sh: "+msg)
	}
	return r
}
