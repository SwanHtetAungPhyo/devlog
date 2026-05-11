package api

import (
	"net/http"

	"github.com/google/go-github/v85/github"
)

func webhookHandler(secret []byte) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		payload, err := github.ValidatePayload(r, secret)
		if err != nil {
			http.Error(w, `{"error":"invalid signature"}`, http.StatusUnauthorized)
			return
		}

		event, err := github.ParseWebHook(github.WebHookType(r), payload)
		if err != nil {
			http.Error(w, `{"error":"invalid payload"}`, http.StatusBadRequest)
			return
		}

		switch event.(type) {
		case *github.InstallationEvent:
			// installation_id is stored during OAuth callback; this handles
			// out-of-band installs and uninstalls.
		case *github.PushEvent:
			// push events trigger repository sync (not yet implemented).
		}

		w.WriteHeader(http.StatusNoContent)
	}
}
