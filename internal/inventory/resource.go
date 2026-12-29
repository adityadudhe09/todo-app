package inventory

import (
	"errors"
	"fmt"
	"strings"
)

var ErrRequiredField = errors.New("required field is missing")

type Resource struct {
	ID       string
	Name     string
	Provider string
	Type     string
	Region   string
}

func (r Resource) Validate() error {
	fields := []struct {
		name  string
		value string
	}{
		{"id", r.ID},
		{"name", r.Name},
		{"provider", r.Provider},
		{"type", r.Type},
		{"region", r.Region},
	}

	for _, field := range fields {
		if strings.TrimSpace(field.value) == "" {
			return fmt.Errorf("%w: %s", ErrRequiredField, field.name)
		}
	}
	return nil
}
