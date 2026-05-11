package api

import (
	"net/http"

	openapi "devlog/internal/api/gen/go"
)

func (s *Service) ok(data any) (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusOK, data), nil
}

func (s *Service) created(data any) (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusCreated, data), nil
}

func (s *Service) noContent() (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusNoContent, nil), nil
}

func (s *Service) notFound() (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusNotFound, nil), nil
}

func (s *Service) badRequest() (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusBadRequest, nil), nil
}

func (s *Service) unauthorized() (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusUnauthorized, nil), nil
}

func (s *Service) internalServerError(err error) (openapi.ImplResponse, error) {
	s.log.Error("internal server error", "error", err)
	return openapi.Response(http.StatusInternalServerError, nil), nil
}
