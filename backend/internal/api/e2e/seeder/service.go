package seeder

import (
	"context"
	"database/sql"
	"testing"

	"devlog/internal/api/e2e/seeder/store"

	"github.com/google/uuid"
	"github.com/stretchr/testify/require"
)

type Service struct {
	*store.Queries
	db        *sql.DB
	rollbacks []func() error
}

func New(db *sql.DB) *Service {
	return &Service{
		Queries:   store.New(db),
		db:        db,
		rollbacks: make([]func() error, 0),
	}
}

func (s *Service) Rollback(t *testing.T) {
	t.Helper()

	rollbacks := s.rollbacks
	s.rollbacks = make([]func() error, 0)

	for i := len(rollbacks) - 1; i >= 0; i-- {
		err := rollbacks[i]()
		require.NoError(t, err, "rollback failed - test cleanup incomplete")
	}
}

func (s *Service) CreateProject(t *testing.T, name string) store.Project {
	t.Helper()
	ctx := context.TODO()

	project, err := s.Queries.CreateProject(ctx, name)
	require.NoError(t, err)

	s.rollbacks = append(s.rollbacks, func() error {
		return s.DeleteProjectByID(ctx, project.ID)
	})

	return project
}

func (s *Service) DeleteProject(t *testing.T, id string) {
	t.Helper()
	parsed, err := uuid.Parse(id)
	require.NoError(t, err)
	require.NoError(t, s.DeleteProjectByID(context.TODO(), parsed))
}
