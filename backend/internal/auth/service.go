package auth

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"devlog/internal/auth/store"
	"devlog/internal/logger"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/go-github/v85/github"
	"github.com/google/uuid"
	"golang.org/x/oauth2"
	oauth2github "golang.org/x/oauth2/github"
)

type (
	Service struct {
		log     logger.Service
		queries *store.Queries
		cfg     Config
		oauth2  *oauth2.Config
	}

	Contract interface {
		LoginURL() string
		ExchangeCode(ctx context.Context, code string, installationID int64) (AuthResult, error)
		ValidateToken(raw string) (uuid.UUID, error)
		GetMe(ctx context.Context, userID uuid.UUID) (store.User, error)
	}
)

func NewService(log logger.Service, queries *store.Queries, cfg Config) *Service {
	return &Service{
		log:     log,
		queries: queries,
		cfg:     cfg,
		oauth2: &oauth2.Config{
			ClientID:     cfg.GithubClientID,
			ClientSecret: cfg.GithubClientSecret,
			Scopes: []string{"user:email",
				"read:user"},
			Endpoint:    oauth2github.Endpoint,
			RedirectURL: cfg.CallbackURL,
		},
	}
}

var _ Contract = (*Service)(nil)

func (s Service) LoginURL() string {
	return fmt.Sprintf("https://github.com/apps/%s/installations/new", s.cfg.GithubAppSlug)
}

func (s Service) ExchangeCode(ctx context.Context, code string, installationID int64) (AuthResult, error) {
	token, err := s.oauth2.Exchange(ctx, code)
	if err != nil {
		s.log.Error("error in exchange processing")
		return AuthResult{}, fmt.Errorf("oauthexchange: %w", err)
	}
	httpClient := s.oauth2.Client(ctx, token)
	ghClient := github.NewClient(httpClient)
	ghUser, _, err := ghClient.Users.Get(ctx,
		"")
	if err != nil {
		return AuthResult{}, fmt.Errorf("fetch github user: %w", err)
	}
	user, err := s.queries.UpsertUser(ctx,
		store.UpsertUserParams{
			UserName: sql.NullString{String: ghUser.GetLogin(), Valid: ghUser.GetLogin() !=
				""},
			Email: ghUser.GetEmail(),
		})
	if err != nil {
		return AuthResult{}, fmt.Errorf("upsert user: %w", err)
	}
	account, err := s.queries.UpsertUserAccount(ctx,
		store.UpsertUserAccountParams{
			OwnerID:    user.ID,
			AvatarUrl:  sql.NullString{String: ghUser.GetAvatarURL(), Valid: true},
			OauthToken: token.AccessToken,
			OauthRefreshToken: sql.NullString{
				String: token.RefreshToken,
				Valid:  token.RefreshToken != "",
			},
			TokenExpireAt: sql.NullTime{
				Time:  token.Expiry,
				Valid: !token.Expiry.IsZero(),
			},
			InstallationID: sql.NullInt64{
				Int64: installationID,
				Valid: installationID != 0,
			},
		})
	if err != nil {
		return AuthResult{}, fmt.Errorf("upsert user_account: %w", err)
	}
	signed, err := s.generateJWT(user.ID)
	if err != nil {
		return AuthResult{}, err
	}

	return AuthResult{
		AccessToken:    signed,
		User:           user,
		AvatarURL:      account.AvatarUrl.String,
		InstallationID: account.InstallationID.Int64,
	}, nil
}

func (s Service) generateJWT(userID uuid.UUID) (string, error) {
	claims := jwt.RegisteredClaims{
		Subject: userID.String(),
		ExpiresAt: jwt.NewNumericDate(time.Now().Add(7 * 24 *
			time.Hour)),
		IssuedAt: jwt.NewNumericDate(time.Now()),
	}
	token :=
		jwt.NewWithClaims(jwt.SigningMethodHS256,
			claims)
	return token.SignedString(s.cfg.JWTSecret)
}
func (s Service) ValidateToken(raw string) (uuid.UUID, error) {
	token, err := jwt.Parse(raw, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method: %v", t.Header["alg"])
		}
		return s.cfg.JWTSecret, nil
	})
	if err != nil || !token.Valid {
		return uuid.Nil, fmt.Errorf("invaild token")
	}
	sub, err := token.Claims.GetSubject()
	if err != nil {
		return uuid.Nil, err
	}
	return uuid.Parse(sub)
}

func (s Service) GetMe(ctx context.Context, userID uuid.UUID) (store.User, error) {
	return s.queries.GetMe(ctx, userID)
}
