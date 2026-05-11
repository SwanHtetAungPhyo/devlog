package logger

import (
	"os"
	"time"

	"github.com/rs/zerolog"
)

type Service interface {
	Info(msg string, args ...any)
	Warn(msg string, args ...any)
	Error(msg string, args ...any)
	Debug(msg string, args ...any)
	With(args ...any) Service
}

type logger struct {
	zerolog.Logger
}

func New(env, level string) Service {
	zerolog.TimeFieldFormat = time.RFC3339

	logLevel := zerolog.InfoLevel
	switch level {
	case "debug":
		logLevel = zerolog.DebugLevel
	case "warn":
		logLevel = zerolog.WarnLevel
	case "error":
		logLevel = zerolog.ErrorLevel
	}

	var zl zerolog.Logger
	if env != "production" {
		zl = zerolog.New(zerolog.ConsoleWriter{Out: os.Stdout, TimeFormat: time.RFC3339}).Level(logLevel).With().Timestamp().Caller().Logger()
	} else {
		zl = zerolog.New(os.Stderr).Level(logLevel).With().Timestamp().Logger()
	}

	return &logger{Logger: zl}
}

func (l *logger) Info(msg string, args ...any)  { l.Logger.Info().Fields(args).Msg(msg) }
func (l *logger) Warn(msg string, args ...any)  { l.Logger.Warn().Fields(args).Msg(msg) }
func (l *logger) Error(msg string, args ...any) { l.Logger.Error().Fields(args).Msg(msg) }
func (l *logger) Debug(msg string, args ...any) { l.Logger.Debug().Fields(args).Msg(msg) }

func (l *logger) With(args ...any) Service {
	return &logger{Logger: l.Logger.With().Fields(args).Logger()}
}
