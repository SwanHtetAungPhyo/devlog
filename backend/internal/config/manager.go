package config

import (
	"github.com/caarlos0/env/v11"
)

type Manager struct {
	APIHost string `env:"API_HOST"`
	APIPort string `env:"API_PORT"`
	AppEnv  string `env:"APP_ENV"`

	LogLevel string `env:"LOG_LEVEL"`

	PostgresHost     string `env:"POSTGRES_HOST"`
	PostgresUser     string `env:"POSTGRES_USER"`
	PostgresPassword string `env:"POSTGRES_PASSWORD"`
	PostgresDBName   string `env:"POSTGRES_DB"`

	GithubClientID      string `env:"GITHUB_CLIENT_ID"`
	GithubClientSecret  string `env:"GITHUB_CLIENT_SECRET"`
	GithubWebhookSecret string `env:"GITHUB_WEBHOOK_SECRET"`
	GithubAppSlug       string `env:"GITHUB_APP_SLUG"`
	JWTSecret           string `env:"JWT_SECRET"`
	CallbackURL         string `env:"CALLBACK_URL"`
}

func New() (*Manager, error) {
	cfg := new(Manager)
	if err := env.Parse(cfg); err != nil {
		return nil, err
	}

	return cfg, nil
}

func (c *Manager) Address() string {
	return c.APIHost + ":" + c.APIPort
}

func (c *Manager) IsDevelopment() bool {
	return c.AppEnv == "development"
}

func (c *Manager) IsProduction() bool {
	return c.AppEnv == "production"
}
