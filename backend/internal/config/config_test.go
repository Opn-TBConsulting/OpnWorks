package config

import "testing"

// The live connection limit is a setting now (Admin → Rate limits); the old variable must not stop a server starting.
func TestTheOldLiveConnectionVariableIsIgnored(t *testing.T) {
	t.Setenv("OW_ROLES", "worker")
	t.Setenv("OW_DATABASE_URL", "postgres://x")
	t.Setenv("OW_MAX_LIVE_CONNS", "many")
	if _, err := Load(); err != nil {
		t.Fatal(err)
	}
}
