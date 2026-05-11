package api

import (
	"context"
	"database/sql"
	"errors"

	openapi "devlog/internal/api/gen/go"
	"devlog/internal/projects/store"

	"github.com/google/uuid"
)

func (s *Service) ListProjects(ctx context.Context) (openapi.ImplResponse, error) {
	list, err := s.projects.List(ctx)
	if err != nil {
		return s.internalServerError(err)
	}

	result := make([]openapi.Project, 0, len(list))
	for _, p := range list {
		result = append(result, toOpenAPIProject(p))
	}

	return s.ok(result)
}

func (s *Service) CreateProject(ctx context.Context, req openapi.CreateProjectRequest) (openapi.ImplResponse, error) {
	project, err := s.projects.Create(ctx, req.Name)
	if err != nil {
		return s.internalServerError(err)
	}

	return s.created(toOpenAPIProject(project))
}

func (s *Service) GetProject(ctx context.Context, id string) (openapi.ImplResponse, error) {
	projectID, err := uuid.Parse(id)
	if err != nil {
		return s.badRequest()
	}

	project, err := s.projects.Get(ctx, projectID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return s.notFound()
		}
		return s.internalServerError(err)
	}

	return s.ok(toOpenAPIProject(project))
}

func (s *Service) UpdateProject(ctx context.Context, id string, req openapi.UpdateProjectRequest) (openapi.ImplResponse, error) {
	projectID, err := uuid.Parse(id)
	if err != nil {
		return s.badRequest()
	}

	project, err := s.projects.Update(ctx, projectID, req.Name)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return s.notFound()
		}
		return s.internalServerError(err)
	}

	return s.ok(toOpenAPIProject(project))
}

func (s *Service) DeleteProject(ctx context.Context, id string) (openapi.ImplResponse, error) {
	projectID, err := uuid.Parse(id)
	if err != nil {
		return s.badRequest()
	}

	if err := s.projects.Delete(ctx, projectID); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return s.notFound()
		}
		return s.internalServerError(err)
	}

	return s.noContent()
}

func toOpenAPIProject(p store.Project) openapi.Project {
	return openapi.Project{
		Id:        p.ID.String(),
		Name:      p.Name,
		CreatedAt: p.CreatedAt,
		UpdatedAt: p.UpdatedAt,
	}
}
