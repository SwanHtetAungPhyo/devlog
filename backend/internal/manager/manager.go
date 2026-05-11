package manager

import (
	"context"
	"fmt"

	"devlog/internal/config"
	"devlog/internal/logger"
)

type deferFn func(ctx context.Context) error

type Manager struct {
	log    logger.Service
	config *config.Manager

	// defers used to defer cleanup function
	defers []deferFn
}

type Option func(m *Manager)

func New(opts ...Option) (*Manager, error) {
	c, err := config.New()
	if err != nil {
		return nil, fmt.Errorf("unable to parse config: %w", err)
	}

	m := new(Manager)
	m.defers = make([]deferFn, 0)
	m.config = c
	m.log = logger.New(c.AppEnv, c.LogLevel)

	for _, opt := range opts {
		opt(m)
	}

	return m, nil
}

func (m *Manager) Defer(f deferFn) {
	m.defers = append(m.defers, f)
}

func (m *Manager) Close(ctx context.Context) error {
	for _, f := range m.defers {
		if err := f(ctx); err != nil {
			return err
		}
	}

	return nil
}

func (m *Manager) Logger() logger.Service {
	return m.log
}

func (m *Manager) Config() *config.Manager {
	return m.config
}
