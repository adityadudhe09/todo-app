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

### Today's Notes

* Concept 1 — Slices 

A slice is a dynamically sized collection of elements of the same type.

Unlike an array, a slice can grow as we append elements.

Basic syntax
```
resources := []string{
    "vm-01",
    "aks-01",
    "storage-01",
}
```

Adding a resource

```
resources = append(resources, "keyvault-01")
```

```mermaid
flowchart LR
    subgraph Before [Before append]
        direction TB
        B0["Index 0: vm-01"]
        B1["Index 1: aks-01"]
        B2["Index 2: storage-01"]
    end

    Before -- "append(slice, keyvault-01)" --> After

    subgraph After [After append]
        direction TB
        A0["Index 0: vm-01"]
        A1["Index 1: aks-01"]
        A2["Index 2: storage-01"]
        A3["Index 3: keyvault-01"]
    end
```

Iterating over a slice
```
for index, resource := range resources {
    fmt.Println(index, resource)
}
```
Output:
```
0 vm-01
1 aks-01
2 storage-01
3 keyvault-01
```

Important slice operations
| Operation | Syntax |
| :--- | :--- |
| **Create** | `[]string{}` |
| **Append** | `append(slice, value)` |
| **Length** | `len(slice)` |
| **Capacity** | `cap(slice)` |
| **Access** | `slice[0]` |
| **Iterate** | `for _, v := range slice` |
| **Remove first** | `slice[1:]` (if nonempty) |

Length vs capacity

```mermaid
flowchart LR
    subgraph Slice ["Slice (Length = 3, Capacity = 5)"]
        direction LR
        subgraph Used ["Length = 3 (Active Elements)"]
            direction LR
            I0["Index 0: vm-01"]
            I1["Index 1: aks-01"]
            I2["Index 2: kv-01"]
        end

        subgraph Free ["Remaining Capacity (2 Slots)"]
            direction LR
            I3["Index 3: Empty"]
            I4["Index 4: Empty"]
        end
    end

    style I3 stroke-dasharray: 5 5
    style I4 stroke-dasharray: 5 5

```

- Length: Number of elements currently accessible.
- Capacity: Number of elements the slice can accommodate before needing a new backing array.

Note: Remember that append() may allocate a new backing array. Always use its returned slice.

--- 

* Concept 2 — Maps

A map stores data as key-value pairs.

For our inventory, we can use a subscription ID as a key and a slice of resources as its value.

```
inventory := make(map[string][]string)

inventory["sub-001"] = []string{
    "vm-01",
    "aks-01",
}

inventory["sub-002"] = []string{
    "storage-01",
}
```

How the map works

```mermaid
flowchart LR
    subgraph Map ["map[string][]string"]
        direction TB
        K1["Key: sub-001"]
        K2["Key: sub-002"]
    end

    subgraph Values ["Value — Slice ([]string)"]
        direction TB
        V1["[vm-01, aks-01]"]
        V2["[storage-01]"]
    end

    K1 --> V1
    K2 --> V2
```

Reading a map
```
resources := inventory["sub-001"]

fmt.Println(resources)
```
Checking whether a key exists
```
resources, exists := inventory["sub-001"]

if !exists {
    fmt.Println("Subscription not found")
    return
}

fmt.Println(resources)
```
This is called the comma ok idiom.

Deleting a key

```
delete(inventory, "sub-002")
```

Iterating over a map
```
for subscription, resources := range inventory {
    fmt.Println(subscription, resources)
}
```

Important: Go does not guarantee map iteration order. Our tests should not depend on it.

---

Concept 3 — Nested maps
This is the main concept we need for today's project.

We want three levels:
```
Subscription
    └── Region
          └── Resources
```
The Go data type will be:
```
map[string]map[string][]Resource
```
Let's break it down.

```mermaid
flowchart LR
    Outer["<b>map[string]</b><br/>Subscription<br/><i>Outer map key</i>"] --> Inner["<b>map[string]</b><br/>Region<br/><i>Inner map key</i>"] --> Slice["<b>[]Resource</b><br/>Resource slice<br/><i>Collection of resource structs</i>"]
```

Example access:
```
inventory["sub-001"]["eastus"]
```

Example insertion:
```
inventory["sub-001"]["eastus"] = append(
    inventory["sub-001"]["eastus"],
    resource,
)
```

However, we must initialize the inner map before assigning values to it. Otherwise, we can encounter a panic.

---