package main

import (
	"fmt"
	"log"

	"github.com/adityadudhe09/cloud-resource-inventory/internal/inventory"
)

func main() {
	resource := inventory.Resource{
		ID:       "vm-001",
		Name:     "production-vm",
		Provider: "Azure",
		Type:     "VirtualMachine",
		Region:   "eastus",
	}

	if err := resource.Validate(); err != nil {
		log.Fatalf("resource validation failed: %v", err)
	}

	fmt.Println("Cloud Resource Inventory Application")
	fmt.Println("------------------------------------")
	fmt.Printf("ID: %s\n", resource.ID)
	fmt.Printf("Name: %s\n", resource.Name)
	fmt.Printf("Provider: %s\n", resource.Provider)
	fmt.Printf("Type: %s\n", resource.Type)
	fmt.Printf("Region: %s\n", resource.Region)
	fmt.Println("Validation: SUCCESS")
}
