package db

import (
	"database/sql"
	"fmt"
	"net/url"
)

// PostgresConfig holds PostgreSQL connection parameters
type PostgresConfig struct {
	Host     string
	Port     int
	User     string
	Password string
	DBName   string
	SSLMode  string
}

// OpenPostgres opens a PostgreSQL database connection using individual parameters.
// It constructs a DSN from the provided configuration and opens the connection.
func OpenPostgres(config PostgresConfig) (*sql.DB, error) {
	dsn := buildPostgresDSN(config)
	return OpenDSN("postgres", dsn)
}

func buildPostgresDSN(config PostgresConfig) string {
	host := config.Host
	if host == "" {
		host = "localhost"
	}

	port := config.Port
	if port == 0 {
		port = 5432
	}

	sslMode := config.SSLMode
	if sslMode == "" {
		sslMode = "disable"
	}

	userInfo := url.UserPassword(config.User, config.Password)

	dsn := fmt.Sprintf("postgres://%s@%s:%d/%s?sslmode=%s",
		userInfo.String(),
		host,
		port,
		url.PathEscape(config.DBName),
		url.QueryEscape(sslMode),
	)

	return dsn
}
