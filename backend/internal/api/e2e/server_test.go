package e2e

import (
	"net/http"
	"testing"

	openapi "devlog/internal/api/gen/go"

	"github.com/stretchr/testify/assert"
)

func TestStatus(t *testing.T) {
	resp := request(t, http.MethodGet, "/v1/status", nil)
	assert.Equal(t, http.StatusOK, resp.StatusCode)
	out := readBody[openapi.StatusResponse](t, resp)
	assert.Equal(t, "ok", out.Status)
}
