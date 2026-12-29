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

---------------------------------------------------------------------------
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