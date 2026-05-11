package api

import (
	"context"
	"net/http"

	openapi "devlog/internal/api/gen/go"
)

// GithubLogin satisfies DefaultAPIServicer but is never reached — the raw
// chi redirect handler in handler() intercepts /v1/auth/github first.
func (s *Service) GithubLogin(_ context.Context) (openapi.ImplResponse, error) {
	return openapi.Response(http.StatusFound, nil), nil
}

func (s *Service) GithubCallback(ctx context.Context, code string, installationID int64, _ string) (openapi.ImplResponse, error) {
	result, err := s.auth.ExchangeCode(ctx, code, installationID)
	if err != nil {
		return s.internalServerError(err)
	}
	return s.ok(openapi.AuthResponse{
		AccessToken: result.AccessToken,
		User: openapi.User{
			Id:             result.User.ID.String(),
			UserName:       result.User.UserName.String,
			Email:          result.User.Email,
			AvatarUrl:      result.AvatarURL,
			InstallationId: result.InstallationID,
			CreatedAt:      result.User.CreatedAt,
		},
	})
}

func (s *Service) GetMe(ctx context.Context) (openapi.ImplResponse, error) {
	userID, ok := userIDFromContext(ctx)
	if !ok {
		return s.unauthorized()
	}
	user, err := s.auth.GetMe(ctx, userID)
	if err != nil {
		return s.internalServerError(err)
	}
	return s.ok(openapi.User{
		Id:        user.ID.String(),
		UserName:  user.UserName.String,
		Email:     user.Email,
		CreatedAt: user.CreatedAt,
	})
}
