package manager

import (
	"context"
	"database/sql"
	"net/http"

	"devlog/internal/api"
	"devlog/internal/auth"
	authstore "devlog/internal/auth/store"
	"devlog/internal/db"
	"devlog/internal/projects"
)

func (m *Manager) Postgres() *sql.DB {
	return mount("postgres", func() (*sql.DB, error) {
		conn, err := db.OpenPostgres(db.PostgresConfig{
			Host:     m.config.PostgresHost,
			User:     m.config.PostgresUser,
			Password: m.config.PostgresPassword,
			DBName:   m.config.PostgresDBName,
		})
		if err != nil {
			return nil, err
		}

		m.Defer(func(ctx context.Context) error {
			return conn.Close()
		})

		return conn, nil
	})
}

func (m *Manager) Projects() *projects.Service {
	return mount("projects", func() (*projects.Service, error) {
		return projects.NewService(m.Logger(), m.Postgres()), nil
	})
}

func (m *Manager) Auth() auth.Contract {
	return mount("auth", func() (auth.Contract, error) {
		queries := authstore.New(m.Postgres())
		return auth.NewService(m.Logger(), queries, auth.Config{
			GithubClientID:     m.config.GithubClientID,
			GithubClientSecret: m.config.GithubClientSecret,
			GithubAppSlug:      m.config.GithubAppSlug,
			JWTSecret:          []byte(m.config.JWTSecret),
			CallbackURL:        m.config.CallbackURL,
		}), nil
	})
}

func (m *Manager) Api() http.Handler {
	return mount("api", func() (http.Handler, error) {
		return api.New(m.Logger(), m.Projects(), m.Auth(), []byte(m.config.GithubWebhookSecret)), nil
	})
}
