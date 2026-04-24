package auth

import (
	"context"

	"devlog.com/internal/api"
	"devlog.com/internal/repository"
)

type Handler struct {
	store *repository.Store
}

func NewHandler(store *repository.Store) *Handler {
	return &Handler{store: store}
}

func (h *Handler) GithubOAuthExchange(_ context.Context, _ api.GithubOAuthExchangeRequestObject) (api.GithubOAuthExchangeResponseObject, error) {
	return api.GithubOAuthExchange400JSONResponse{
		BadRequestJSONResponse: api.BadRequestJSONResponse{
			Code:    "not_implemented",
			Message: "not implemented",
		},
	}, nil
}

func (h *Handler) RefreshToken(_ context.Context, _ api.RefreshTokenRequestObject) (api.RefreshTokenResponseObject, error) {
	return api.RefreshToken401JSONResponse{
		UnauthorizedJSONResponse: api.UnauthorizedJSONResponse{
			Code:    "not_implemented",
			Message: "not implemented",
		},
	}, nil
}

func (h *Handler) Logout(_ context.Context, _ api.LogoutRequestObject) (api.LogoutResponseObject, error) {
	return api.Logout204Response{}, nil
}
