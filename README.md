# Day 1 · Modules and setup
### Concepts
Modules and setup, Weekly concepts: Go modules, packages, data modeling, error wrapping, testing, Failure cases and verification.

### Build
What are we building?

A Go application that will eventually discover, collect, store, and display cloud infrastructure resources across environments.

Examples:
- Azure Virtual Machines
- Azure Kubernetes Service
- Storage Accounts
- AWS EC2 instances
- Kubernetes clusters
- Cloud databases

#### Today's milestone 
Establish the Go project foundation and create its first CLI entrypoint.

![Cloud Resource Inventory](images/image.png)

### DevOps practice
Run gofmt, go vet and go test in GitLab CI; commit the module and README.; For Modules and setup: add a repeatable verification step for this day’s deliverable to the project CI or deployment checklist; capture its output and document failure and rollback steps where applicable..

### Verification
Demonstrate the feature, run relevant tests, capture evidence and update the project README.

---

# Notes

* What is Go Modules?

A Go module is a collection of Go packages managed together.

The go.mod file defines the module's identity and dependencies.

Example:
```
module github.com/yourusername/cloud-resource-inventory

go 1.24
```
The module path identifies your project and becomes the prefix for internal package imports.

| Command | Purpose |
| :--- | :--- |
| `go mod init` | Initialize a module |
| `go mod tidy` | Add/remove dependencies as needed |
| `go mod download` | Download dependencies |
| `go list -m all` | List module dependencies |
| `go mod graph` | Display dependency relationships |
| `go mod verify` | Verify downloaded module content |

---
* What are Go packages?

A package is a way to organize related Go code.

A package is a way to organize related Go code.

For example:
- main – application entrypoint.
- inventory – resource inventory functionality.
- config – configuration management.
- azure – Azure integration.
- kubernetes – Kubernetes integration.

Go uses package declarations to organize code.
```
package inventory
```
All Go files within the same directory generally belong to the same package.

A useful distinction:
- Module: The overall project.
- Package: A logical unit of code.
- File: A source-code file belonging to a package.
---

* What is data modeling?

Before collecting cloud resources, we need to define what a cloud resource looks like in our application.

Consider an Azure VM:
```
Name: production-vm
Provider: Azure
Resource Type: Virtual Machine
Region: East US
Resource ID: /subscriptions/.../virtualMachines/production-vm
```
We need a Go structure representing this information.

```
type Resource struct {
    ID       string
    Name     string
    Provider string
    Type     string
    Region   string
}
```
This is called a struct.

Why is this important?

Because later, we may collect resources from Azure, AWS and Kubernetes. We need a consistent internal representation regardless of the original provider.

---
* Error handling and error wrapping
Go doesn't traditionally use exceptions like Java or Python.

Instead, functions commonly return errors explicitly.

```
func ValidateResource(name string) error {
    if name == "" {
        return errors.New("resource name is required")
    }
    return nil
}
```
Now consider a real enterprise scenario.

Your inventory service calls an Azure API, and the API returns an error.

You want to preserve the original error while adding context.
```
return fmt.Errorf("failed to collect Azure resources: %w", err)
```
The %w wraps the original error.

You can later inspect it using errors.Is() or errors.As().

---
* Understanding the architecture

| Directory | Responsibility |
| :--- | :--- |
| `cmd/` | Application entrypoint |
| `internal/` | Business logic |
| `scripts/` | Automation and verification |
| `.github/workflows/` | CI/CD pipelines |
| `go.mod` | Module and dependency management |
| `README.md` | Project documentation |

## Architecture & CI/CD Workflow

```mermaid
flowchart TD
    %% Local & GitHub Setup
    A[Local Development<br/>Application & Git] -->|git push| B[(GitHub Repository)]
    B -->|Triggers| C[GitHub Actions Workflow]
    C -->|Dispatches to| D[Self-Hosted Runner]

    %% CI Pipeline Steps
    subgraph Pipeline [Verification & Build Steps]
        direction TB
        E[1. Checkout Source Code] --> F[2. Verify Go Version]
        F --> G[3. Check gofmt]
        G --> H[4. Run go vet]
        H --> I[5. Run go test]
        I --> J[6. Build Application]
        J --> K[7. Upload Verification Evidence]
    end

    D --> E

    %% Outcome Routing
    K --> L{All Checks Succeeded?}
    L -->|Yes| M([Pipeline Passed])
    L -->|No| N([Pipeline Failed])

    %% Styling
    style M fill:#2ea44f,stroke:#1b1f23,color:#ffffff
    style N fill:#cb2431,stroke:#1b1f23,color:#ffffff
    style D fill:#0366d6,stroke:#1b1f23,color:#ffffff
```

---

