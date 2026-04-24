package main

import (
	"context"
	"flag"
	"os"

	"devlog.com/internal/config"
	"devlog.com/internal/handler"
	"devlog.com/internal/logger"
	"devlog.com/internal/repository"
	"devlog.com/internal/server"
	"github.com/joho/godotenv"
	"github.com/rs/zerolog"
	"github.com/rs/zerolog/log"
)

func main() {
	envFile := flag.String("env", "", "path to .env file (local development only)")
	flag.Parse()

	if *envFile != "" {
		if err := godotenv.Load(*envFile); err != nil {
			log.Fatal().Err(err).Str("file", *envFile).Msg("failed to load env file")
			os.Exit(1)
		}
	}

	cfg := config.NewAppConfig()

	l := logger.New(cfg.Env)
	zerolog.DefaultContextLogger = &l
	log.Logger = l

	ctx := context.Background()

	pool, err := repository.NewPool(ctx, cfg.DatabaseURL)
	if err != nil {
		log.Fatal().Err(err).Msg("failed to connect to database")
		os.Exit(1)
	}
	defer pool.Close()

	store := repository.NewStore(pool)
	_ = store

	h := &handler.HealthHandler{}

	srv := server.NewServer(cfg, h)
	srv.Start()
}
