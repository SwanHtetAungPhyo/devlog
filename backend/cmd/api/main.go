package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"devlog/internal/db"
	"devlog/internal/manager"
)

func main() {
	mgr, err := manager.New()
	if err != nil {
		log.Fatalf("failed to create manager: %v", err)
	}

	logger := mgr.Logger()
	database := mgr.Postgres()

	if err := db.Up(database); err != nil {
		log.Fatalf("failed to run migrations: %v", err)
	}

	logger.Info("migrations completed")

	srv := &http.Server{
		Addr:         mgr.Config().Address(),
		Handler:      mgr.Api(),
		ReadTimeout:  5 * time.Second,
		WriteTimeout: 10 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	mgr.Defer(func(ctx context.Context) error {
		logger.Info("shutting down server")
		return srv.Shutdown(ctx)
	})

	go func() {
		logger.Info("starting server", "addr", mgr.Config().Address())
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("server error: %v", err)
		}
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	logger.Info("shutdown signal received")

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := mgr.Close(ctx); err != nil {
		log.Fatalf("shutdown error: %v", err)
	}

	logger.Info("shutdown complete")
}
