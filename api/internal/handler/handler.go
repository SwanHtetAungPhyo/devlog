package handler

import (
	"devlog.com/internal/handler/auth"
	"devlog.com/internal/handler/health"
	"devlog.com/internal/repository"
)

type (
	healthHandler = health.Handler
	authHandler   = auth.Handler
)

type Handler struct {
	*healthHandler
	*authHandler
}

func NewHandler(store *repository.Store) *Handler {
	return &Handler{
		healthHandler: &health.Handler{},
		authHandler:   auth.NewHandler(store),
	}
}
