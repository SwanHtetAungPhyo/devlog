package config

import "github.com/caarlos0/env/v11"

type AppConfig struct {
	Port            string `env:"APP_PORT,required"`
	Env             string `env:"APP_ENV" envDefault:"development"`
	TokenEncryptKey string `env:"TOKEN_ENCRYPT_KEY,required"`
	DatabaseURL     string `env:"DB_URL,required"`
}

func NewAppConfig() *AppConfig {
	cfg := &AppConfig{}
	err := env.Parse(cfg)
	if err != nil {
		return nil
	}
	return cfg
}
