package manager

import (
	"log"
	"sync"
)

var (
	cache map[string]any
	mu    sync.RWMutex
)

func init() {
	cache = make(map[string]any)
}

func mount[T any](name string, fn func() (T, error)) T {
	mu.RLock()
	if c, ok := cache[name]; ok {
		mu.RUnlock()
		return c.(T)
	}
	mu.RUnlock()

	created, err := fn()
	if err != nil {
		log.Fatalf("failed to mount %q: %s", name, err)
	}

	mu.Lock()
	if c, ok := cache[name]; ok {
		mu.Unlock()
		return c.(T)
	}
	cache[name] = created
	mu.Unlock()
	return created
}

func Reset() {
	mu.Lock()
	defer mu.Unlock()
	cache = make(map[string]any)
}
