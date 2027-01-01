# Day 3 · Slices and maps
### Concepts
Variables and types, Weekly concepts: Go modules, packages, data modeling, error wrapping, testing, Failure cases and verification.

### Build
Define cloud resource ID and region types in Cloud Resource Inventory.

### DevOps practice
Run gofmt, go vet and go test in GitLab CI; commit the module and README.; For Slices and maps: add a repeatable verification step for this day’s deliverable to the project CI or deployment checklist; capture its output and document failure and rollback steps where applicable..

### Verification
Demonstrate the feature, run relevant tests, capture evidence and update the project README.

## Today's learning objectives


| Category | Topics |
| :--- | :--- |
| **Go concepts** | Slices, maps, nested maps |
| **Data modeling** | Structs, resource grouping |
| **Error handling** | Error wrapping and validation |
| **Testing** | Unit tests and failure cases |
| **DevOps** | GitLab CI, `gofmt`, `go vet`, `go test` |
| **Documentation** | README and verification evidence |
| **Deliverable** | Inventory grouped by subscription and region |

---

#### Today's project architecture

Our Cloud Resource Inventory should organize cloud resources by subscription and region.

```mermaid
flowchart TD
    Root[Cloud Resource Inventory] --> SubA[Subscription A]
    Root --> SubB[Subscription B]

    subgraph SubA [Subscription A]
        EastUS_A[East US]
        WestUS_A[West US]

        EastUS_A --> VM01[VM-01]
        EastUS_A --> AKS01[AKS-01]
        WestUS_A --> Storage01[Storage-01]
    end

    subgraph SubB [Subscription B]
        EastUS_B[East US]
        CentralIndia_B[Central India]

        EastUS_B --> VM02[VM-02]
        EastUS_B --> KV01[KV-01]
        CentralIndia_B --> AKS02[AKS-02]
    end
```
The goal is to efficiently retrieve resources belonging to a particular subscription and region.

For example:
```
Subscription: sub-001
Region: eastus

Resources:
- vm-01
- aks-01
```

We'll implement this using slices and nested maps.

---
