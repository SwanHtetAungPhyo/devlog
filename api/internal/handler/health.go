package handler

import (
	"context"

	"devlog.com/internal/api"
)

type HealthHandler struct{}

func (h *HealthHandler) GetHealth(_ context.Context, _ api.GetHealthRequestObject) (api.GetHealthResponseObject, error) {
	return api.GetHealth200JSONResponse{
		Status:  api.Healthy,
		Version: "1.0.0",
	}, nil
}
