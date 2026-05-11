package e2e

import (
	"bytes"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"

	"devlog/internal/api/e2e/seeder"
	"devlog/internal/db"
	"devlog/internal/manager"

	"github.com/stretchr/testify/require"
)

var (
	handlers http.Handler
	seed     *seeder.Service
)

func TestMain(m *testing.M) {
	mgr, err := manager.New()
	if err != nil {
		panic(err)
	}

	postgres := mgr.Postgres()
	handlers = mgr.Api()
	seed = seeder.New(postgres)

	if err := db.Up(postgres); err != nil {
		panic(err)
	}

	code := m.Run()

	if err := db.Reset(postgres); err != nil {
		panic(err)
	}

	os.Exit(code)
}

func request(t *testing.T, method, path string, body any) *http.Response {
	t.Helper()

	var reqBody io.Reader
	if body != nil {
		data, err := json.Marshal(body)
		require.NoError(t, err)
		reqBody = bytes.NewBuffer(data)
	}

	req := httptest.NewRequest(method, path, reqBody)
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}

	rec := httptest.NewRecorder()
	handlers.ServeHTTP(rec, req)

	resp := rec.Result()
	t.Cleanup(func() { _ = resp.Body.Close() })
	return resp
}

func readBody[T any](t *testing.T, resp *http.Response) T {
	t.Helper()
	b, err := io.ReadAll(resp.Body)
	require.NoError(t, err)

	var v T
	err = json.Unmarshal(b, &v)
	require.NoError(t, err)
	return v
}
