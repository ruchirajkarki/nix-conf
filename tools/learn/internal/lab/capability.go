package lab

import (
	"context"
	"net/http"
	"os"
	"os/exec"
	"sort"
	"strings"
	"sync"
	"time"
)

// Capabilities a lab can require. Each is probed on the current machine.
// LEARN_OFFLINE=1 (set by the Nix build) makes every probe fail, so the build
// runs only labs that need nothing beyond their pack's labInputs.
var probes = map[string]func() bool{
	// A reachable Docker daemon.
	"docker": func() bool { return run(10*time.Second, "docker", "info") },
	// A reachable Kubernetes cluster in the current kubectl context.
	"k8s": func() bool { return run(10*time.Second, "kubectl", "get", "--raw", "/readyz") },
	// The floci AWS emulator at $FLOCI_ENDPOINT (default http://127.0.0.1:4566).
	"floci": func() bool { return httpOK(FlociEndpoint() + "/_floci/health") },
	// Outbound internet (package registries, GitHub).
	"network": func() bool { return httpOK("https://github.com") },
}

// FlociEndpoint returns $FLOCI_ENDPOINT or the local default.
func FlociEndpoint() string {
	if e := strings.TrimRight(os.Getenv("FLOCI_ENDPOINT"), "/"); e != "" {
		return e
	}
	return "http://127.0.0.1:4566"
}

// KnownCapability reports whether name is a capability labs may require.
func KnownCapability(name string) bool { _, ok := probes[name]; return ok }

// CapabilityNames lists the known capabilities.
func CapabilityNames() []string {
	out := make([]string, 0, len(probes))
	for k := range probes {
		out = append(out, k)
	}
	sort.Strings(out)
	return out
}

// Caps caches probe results for one process.
type Caps struct {
	mu   sync.Mutex
	seen map[string]bool
}

// NewCaps returns an empty probe cache.
func NewCaps() *Caps { return &Caps{seen: map[string]bool{}} }

// Has probes (once) whether capability name is available.
func (c *Caps) Has(name string) bool {
	if os.Getenv("LEARN_OFFLINE") == "1" {
		return false
	}
	c.mu.Lock()
	defer c.mu.Unlock()
	if v, ok := c.seen[name]; ok {
		return v
	}
	p, ok := probes[name]
	v := ok && p()
	c.seen[name] = v
	return v
}

// Missing returns the requirements that are unavailable here.
func (c *Caps) Missing(reqs []string) []string {
	var out []string
	for _, r := range reqs {
		if !c.Has(r) {
			out = append(out, r)
		}
	}
	return out
}

func run(timeout time.Duration, name string, args ...string) bool {
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()
	return exec.CommandContext(ctx, name, args...).Run() == nil
}

func httpOK(url string) bool {
	cl := http.Client{Timeout: 5 * time.Second}
	resp, err := cl.Get(url)
	if err != nil {
		return false
	}
	resp.Body.Close()
	return resp.StatusCode < 400
}
