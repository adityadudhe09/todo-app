package inventory

import (
	"errors"
	"testing"
)

func TestGetResource(t *testing.T) {
	tests := []struct {
		name     string
		resource Resource
		wantErr  bool
	}{
		{
			name: "valid Resource",
			resource: Resource{
				ID:       "vm-001",
				Name:     "production-vm",
				Provider: "Azure",
				Type:     "VirtualMachine",
				Region:   "eastus",
			},
			wantErr: false,
		},
		{
			name: "missing name",
			resource: Resource{
				ID:       "vm-001",
				Provider: "Azure",
				Type:     "VirtualMachine",
				Region:   "eastus",
			},
			wantErr: true,
		},
		{
			name: "whitespace name",
			resource: Resource{
				ID:       "vm-001",
				Name:     "   ",
				Provider: "Azure",
				Type:     "VirtualMachine",
				Region:   "eastus",
			},
			wantErr: true,
		},
		{
			name: "missing id",
			resource: Resource{
				Name:     "production-vm",
				Provider: "Azure",
				Type:     "VirtualMachine",
				Region:   "eastus",
			},
			wantErr: true,
		},
		{
			name: "missing provider",
			resource: Resource{
				ID:     "vm-001",
				Name:   "production-vm",
				Type:   "VirtualMachine",
				Region: "eastus",
			},
			wantErr: true,
		},
		{
			name: "missing type",
			resource: Resource{
				ID:       "vm-001",
				Name:     "production-vm",
				Provider: "Azure",
				Region:   "eastus",
			},
		},
		{
			name: "missing region",
			resource: Resource{
				ID:       "vm-001",
				Name:     "production-vm",
				Provider: "Azure",
				Type:     "VirtualMachine",
			},
			wantErr: true,
		},
		{
			name:     "empty resource",
			resource: Resource{},
			wantErr:  true,
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := tt.resource.Validate()

			if tt.wantErr && err == nil {
				t.Fatal("expected error, got nil")
			}

			if err != nil &&
				!errors.Is(err, ErrRequiredField) {
				t.Errorf("unexpected error type: %v", err)
			}
		})
	}
}
