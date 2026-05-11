package auth

import "devlog/internal/auth/store"

type AuthResult struct {
	AccessToken    string
	User           store.User
	AvatarURL      string
	InstallationID int64
}
type Config struct {
	GithubClientID     string
	GithubClientSecret string
	GithubAppSlug      string
	JWTSecret          []byte
	CallbackURL        string
}
