package yggnode

import "testing"

// TestProbeExitSocksWithoutExit covers the greeting the window sends to keep
// the route alive: without a selected exit it has to report the failure instead
// of pretending the port answered.
func TestProbeExitSocksWithoutExit(t *testing.T) {
	n := NewNode()
	if got := n.ProbeExitSocks(1000); got == "" {
		t.Fatal("a probe without an exit reported success")
	}
}
