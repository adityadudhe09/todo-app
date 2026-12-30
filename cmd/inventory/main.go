package main

import (
	"fmt"
	"github.com/adityadudhe09/cloud-resource-inventory/internal/models"
)

func main() {
	resource := models.CloudResource{
		ID:     models.ResourceID("aks-001"),
		Name:   "aks-production",
		Region: models.EastUS,
	}

	fmt.Println("Cloud Resource Inventory")
	fmt.Println("------------------------")

	fmt.Println("Resource ID:", resource.ID)
	fmt.Println("Resource Name:", resource.Name)
	fmt.Println("Resource Region:", resource.Region)
}
