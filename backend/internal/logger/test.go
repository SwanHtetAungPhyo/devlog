package logger

import "testing"

type testLogger struct {
	t *testing.T
}

var _ Service = (*testLogger)(nil)

func NewTest(t *testing.T) Service {
	return &testLogger{t: t}
}

func (l *testLogger) Info(msg string, args ...any)  { l.t.Log(append([]any{msg}, args...)...) }
func (l *testLogger) Warn(msg string, args ...any)  { l.t.Log(append([]any{msg}, args...)...) }
func (l *testLogger) Error(msg string, args ...any) { l.t.Log(append([]any{msg}, args...)...) }
func (l *testLogger) Debug(msg string, args ...any) { l.t.Log(append([]any{msg}, args...)...) }
func (l *testLogger) With(...any) Service           { return l }
