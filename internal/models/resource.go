package models

import "fmt"

type ResourceID string

type Region string

const (
	EastUS    Region = "eastus"
	WestUS    Region = "westus"
	CentralUS Region = "centralus"
)

type CloudResource struct {
	ID     ResourceID
	Name   string
	Region Region
}

func (r CloudResource) Validate() error {
	if r.ID == "" {
		return fmt.Errorf("resource ID cannot be empty")
	}

	if r.Name == "" {
		return fmt.Errorf("resource name cannot be empty")
	}

	if r.Region == "" {
		return fmt.Errorf("resource region cannot be empty")
	}

	return nil
}
