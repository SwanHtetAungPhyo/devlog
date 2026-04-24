package health

import (
	"context"

	"devlog.com/internal/api"
)

type Handler struct{}

func (h *Handler) GetHealth(_ context.Context, _ api.GetHealthRequestObject) (api.GetHealthResponseObject, error) {
	return api.GetHealth200JSONResponse{
		Status:  api.Healthy,
		Version: "1.0.0",
	}, nil
}
