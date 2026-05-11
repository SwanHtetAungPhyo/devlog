package db

import (
	"database/sql"
	"embed"

	"github.com/pressly/goose/v3"
)

//go:embed migrations/*.sql
var embeddedPostgresMigrations embed.FS

func Up(db *sql.DB) error {
	goose.SetBaseFS(embeddedPostgresMigrations)
	if err := goose.SetDialect("postgres"); err != nil {
		return err
	}
	return goose.Up(db, "migrations")
}

func Reset(db *sql.DB) error {
	goose.SetBaseFS(embeddedPostgresMigrations)
	if err := goose.SetDialect("postgres"); err != nil {
		return err
	}
	return goose.Reset(db, "migrations")
}

func Down(db *sql.DB) error {
	goose.SetBaseFS(embeddedPostgresMigrations)
	if err := goose.SetDialect("postgres"); err != nil {
		return err
	}
	return goose.Down(db, "migrations")
}

func Status(db *sql.DB) error {
	goose.SetBaseFS(embeddedPostgresMigrations)
	if err := goose.SetDialect("postgres"); err != nil {
		return err
	}
	return goose.Status(db, "migrations")
}
