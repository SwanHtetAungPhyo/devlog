package api

import (
	"context"
	"net/http"

	openapi "devlog/internal/api/gen/go"
	authservice "devlog/internal/auth"
	"devlog/internal/logger"
	"devlog/internal/projects"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/cors"
)

var _ openapi.DefaultAPIServicer = (*Service)(nil)

type Service struct {
	log      logger.Service
	projects *projects.Service
	auth     authservice.Contract
}

type middleware func(http.Handler) http.Handler

func New(log logger.Service, projectsSvc *projects.Service, authSvc authservice.Contract, webhookSecret []byte, middlewares ...middleware) http.Handler {
	svc := &Service{
		log:      log,
		projects: projectsSvc,
		auth:     authSvc,
	}

	controller := openapi.NewDefaultAPIController(svc)
	return handler(controller, authSvc, webhookSecret, middlewares...)
}

func handler(router openapi.Router, authSvc authservice.Contract, webhookSecret []byte, middlewares ...middleware) http.Handler {
	r := chi.NewRouter()
	r.Use(cors.AllowAll().Handler)

	for _, m := range middlewares {
		r.Use(m)
	}

	// GitHub OAuth redirect — must be a raw handler to issue HTTP 302.
	r.Get("/v1/auth/github", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, authSvc.LoginURL(), http.StatusFound)
	})

	// GitHub App webhook.
	r.Post("/v1/webhooks/github", webhookHandler(webhookSecret))

	// All other generated routes, with JWT guard applied per-route where required.
	jwtMW := jwtMiddleware(authSvc)
	for name, route := range router.Routes() {
		if name == "GithubLogin" {
			continue // handled above as a redirect
		}
		var h http.Handler = route.HandlerFunc
		if name == "GetMe" {
			h = jwtMW(h)
		}
		r.Method(route.Method, route.Pattern, h)
	}

	return r
}

func (s *Service) GetStatus(ctx context.Context) (openapi.ImplResponse, error) {
	return s.ok(openapi.StatusResponse{Status: "ok"})
}
