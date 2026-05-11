package e2e

import (
	"fmt"
	"net/http"
	"testing"

	openapi "devlog/internal/api/gen/go"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestProjectCreate(t *testing.T) {
	resp := request(t, http.MethodPost, "/v1/projects", openapi.CreateProjectRequest{
		Name: "My Project",
	})
	require.Equal(t, http.StatusCreated, resp.StatusCode)

	out := readBody[openapi.Project](t, resp)
	assert.Equal(t, "My Project", out.Name)
	assert.NotEmpty(t, out.Id)

	t.Cleanup(func() { seed.DeleteProject(t, out.Id) })
}

func TestProjectList(t *testing.T) {
	seed.CreateProject(t, "Project A")
	seed.CreateProject(t, "Project B")
	defer seed.Rollback(t)

	resp := request(t, http.MethodGet, "/v1/projects", nil)
	require.Equal(t, http.StatusOK, resp.StatusCode)

	out := readBody[[]openapi.Project](t, resp)
	assert.GreaterOrEqual(t, len(out), 2)
}

func TestProjectGet(t *testing.T) {
	project := seed.CreateProject(t, "Get Me")
	defer seed.Rollback(t)

	resp := request(t, http.MethodGet, fmt.Sprintf("/v1/projects/%s", project.ID), nil)
	require.Equal(t, http.StatusOK, resp.StatusCode)

	out := readBody[openapi.Project](t, resp)
	assert.Equal(t, "Get Me", out.Name)
	assert.Equal(t, project.ID.String(), out.Id)
}

func TestProjectGet_NotFound(t *testing.T) {
	resp := request(t, http.MethodGet, "/v1/projects/00000000-0000-0000-0000-000000000000", nil)
	assert.Equal(t, http.StatusNotFound, resp.StatusCode)
}

func TestProjectUpdate(t *testing.T) {
	project := seed.CreateProject(t, "Old Name")
	defer seed.Rollback(t)

	resp := request(t, http.MethodPut, fmt.Sprintf("/v1/projects/%s", project.ID), openapi.UpdateProjectRequest{
		Name: "New Name",
	})
	require.Equal(t, http.StatusOK, resp.StatusCode)

	out := readBody[openapi.Project](t, resp)
	assert.Equal(t, "New Name", out.Name)
}

func TestProjectDelete(t *testing.T) {
	project := seed.CreateProject(t, "Delete Me")

	resp := request(t, http.MethodDelete, fmt.Sprintf("/v1/projects/%s", project.ID), nil)
	assert.Equal(t, http.StatusNoContent, resp.StatusCode)

	getResp := request(t, http.MethodGet, fmt.Sprintf("/v1/projects/%s", project.ID), nil)
	assert.Equal(t, http.StatusNotFound, getResp.StatusCode)
}
