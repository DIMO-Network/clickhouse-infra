package container

import (
	"testing"

	"github.com/DIMO-Network/clickhouse-infra/pkg/connect/config"
)

// Callers start the container with and without a password; both must come up
// and accept the configured credentials over the secure native port.
func TestCreateClickHouseContainer(t *testing.T) {
	t.Parallel()

	for name, settings := range map[string]config.Settings{
		"no password":   {},
		"with password": {Password: "s3cret-for-test"},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			ctx := t.Context()

			c, err := CreateClickHouseContainer(ctx, settings)
			if err != nil {
				t.Fatalf("CreateClickHouseContainer: %v", err)
			}
			t.Cleanup(func() { c.Terminate(ctx) })

			conn, err := c.GetClickHouseAsConn()
			if err != nil {
				t.Fatalf("GetClickHouseAsConn: %v", err)
			}
			if err := conn.Ping(ctx); err != nil {
				t.Fatalf("ping: %v", err)
			}
		})
	}
}
