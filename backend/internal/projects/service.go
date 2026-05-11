package projects

import (
	"context"
	"database/sql"

	"devlog/internal/logger"
	"devlog/internal/projects/store"

	"github.com/google/uuid"
)

type Service struct {
	log     logger.Service
	queries *store.Queries
}

func NewService(log logger.Service, db *sql.DB) *Service {
	return &Service{
		log:     log,
		queries: store.New(db),
	}
}

func (s *Service) Create(ctx context.Context, name string) (store.Project, error) {
	return s.queries.CreateProject(ctx, name)
}

func (s *Service) Get(ctx context.Context, id uuid.UUID) (store.Project, error) {
	return s.queries.GetProject(ctx, id)
}

func (s *Service) List(ctx context.Context) ([]store.Project, error) {
	return s.queries.ListProjects(ctx)
}

func (s *Service) Update(ctx context.Context, id uuid.UUID, name string) (store.Project, error) {
	return s.queries.UpdateProject(ctx, store.UpdateProjectParams{
		ID:   id,
		Name: name,
	})
}

func (s *Service) Delete(ctx context.Context, id uuid.UUID) error {
	return s.queries.DeleteProject(ctx, id)
}
