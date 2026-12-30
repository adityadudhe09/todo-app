package models

import "testing"

func TestValidateValidResource(t *testing.T) {
	resource := CloudResource{
		ID:     "aks-001",
		Name:   "aks-production",
		Region: EastUS,
	}

	err := resource.Validate()

	if err != nil {
		t.Fatalf("expected valid resource, got error: %v", err)
	}
}

func TestValidEmptyID(t *testing.T) {
	resource := CloudResource{
		Name:   "aks-production",
		Region: EastUS,
	}

	err := resource.Validate()

	if err == nil {
		t.Fatalf("expected error for an empty resource ID")
	}
}

func TestValidEmptyRegion(t *testing.T) {
	resource := CloudResource{
		ID:   "aks-001",
		Name: "aks-production",
	}

	err := resource.Validate()

	if err == nil {
		t.Fatalf("expected error for an empty region")
	}
}

func TestValidEmptyName(t *testing.T) {
	resource := CloudResource{
		ID:     "aks-001",
		Region: CentralUS,
	}

	err := resource.Validate()

	if err == nil {
		t.Fatalf("expected error for empty resource name")
	}
}
