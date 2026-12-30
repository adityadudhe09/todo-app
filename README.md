# Day 2 · Variables and types
### Concepts
Variables and types, Weekly concepts: Go modules, packages, data modeling, error wrapping, testing, Failure cases and verification.

### Build
Define cloud resource ID and region types in Cloud Resource Inventory.

### DevOps practice
Run gofmt, go vet and go test in GitLab CI; commit the module and README.; For Variables and types: add a repeatable verification step for this day’s deliverable to the project CI or deployment checklist; capture its output and document failure and rollback steps where applicable..

### Verification
Demonstrate the feature, run relevant tests, capture evidence and update the project README.

## Today's learning objectives
By the end of Day 2, you should be able to:
- Declare variables using different approaches in Go.
- Understand primitive and custom data types.
- Understand zero values and type safety.
- Model cloud resource IDs and regions.
- Understand Go packages and modules.
- Write and execute unit tests.
- Implement automated verification in GitHub Actions.
- Document failure scenarios and rollback procedures.

---

# Notes

* Variable declaration

Method 1: Explicit declaration
```
var resourceName string = "aks-cluster"
```

Method 2: Type inference
```
var resourceName = "aks-cluster"
```
Go automatically identifies the type as string.

Method 3: Short variable declaration
```
resourceName := "aks-cluster"
```
This is commonly used inside functions.

Method 4: Declaration without initialization
```
var resourceName string
```

- Multiple variable declarations

```
var (
    resourceName = "aks-cluster"
    region       = "eastus"
    resourceCount = 3
)
```
            OR

```
name, region := "aks-cluster", "eastus"
```

Remember:
- := declares and initializes a variable.
- = assigns a new value to an existing variable.
- Go is statically typed.
- A variable cannot change its declared type.

---

* Data types in Go

1. Primitive data types

| Data type | Example | Use case |
| :--- | :--- | :--- |
| `string` | `"eastus"` | Cloud region |
| `int` | `3` | Resource count |
| `int64` | `100000` | Large integer |
| `float64` | `99.95` | Cost or metrics |
| `bool` | `true` | Resource status |
| `byte` | `65` | Raw byte data |
| `rune` | `'A'` | Unicode code point |

Example:
```
package main

import "fmt"

func main() {
    var resourceName string = "aks-cluster"
    var nodeCount int = 2
    var monthlyCost float64 = 150.50
    var isActive bool = true

    fmt.Println(resourceName)
    fmt.Println(nodeCount)
    fmt.Println(monthlyCost)
    fmt.Println(isActive)
}
```

2. Type inference
Go can automatically determine the type based on the assigned value.
```
region := "eastus"
count := 2
cost := 125.50
enabled := true
```

| Variable | Inferred type |
| :--- | :--- |
| `region` | `string` |
| `count` | `int` |
| `cost` | `float64` |
| `enabled` | `bool` |

3. Zero values
When a variable is declared without an explicit value, Go assigns a default value.

| Type | Zero value |
| :--- | :--- |
| `string` | `""` |
| `int` | `0` |
| `float64` | `0` |
| `bool` | `false` |
| `slice` | `nil` |
| `map` | `nil` |
| `pointer` | `nil` |

Example:
```
var region string
var count int
var enabled bool

fmt.Printf("Region: %q\n", region)
fmt.Println("Count:", count)
fmt.Println("Enabled:", enabled)
```
Expected output:
```
Region: ""
Count: 0
Enabled: false
```

4. Constants
Constants represent values that cannot be reassigned.
```
const DefaultRegion = "eastus"
const ProviderAzure = "azure"
```
For cloud inventory, constants are useful for known provider names and default configuration values.

---

* Intermediate concept — Custom types

Instead of using string everywhere, we can create domain-specific types.

```
type ResourceID string
type Region string
```
Why?

Consider the following:
```
var resourceID string
var region string
```
Both are ordinary strings. Accidentally mixing them is easy.

With custom types:
```
var resourceID ResourceID
var region Region
```
Go can catch certain incorrect assignments at compile time. This is called type safety.

* Type alias vs defined type
```
type ResourceID string
```

Creates a distinct defined type.
```
type ResourceID = string
```
Creates an alias for string.

For our inventory project, we'll use defined types because they provide stronger domain modeling.

---

#### Today's project — Cloud Resource Inventory

Project architecture: Today, we'll introduce a dedicated package for modeling cloud resources.

```mermaid
flowchart TD
    subgraph Module["📦 Cloud Resource Inventory (Go Module)"]
        direction TB
        
        subgraph Models["📁 models/ (Package)"]
            Domain["<b>Cloud Resource Domain Model</b>"]
            ID["<code>ResourceID</code><br/><i>Unique identifier</i>"]
            Region["<code>Region</code><br/><i>Cloud location</i>"]
            
            Domain --> ID
            Domain --> Region
        end

        subgraph Tests["🧪 Unit Tests (*_test.go)"]
            Valid["Validation Cases"]
            Failure["Failure & Edge Cases"]
        end

        Models -.->|"verified by"| Tests
    end

    subgraph CI["⚙️ GitHub Actions CI Pipeline"]
        direction LR
        Fmt["<code>gofmt</code><br/>Format check"] --> Vet["<code>go vet</code><br/>Static analysis"] --> Test["<code>go test</code><br/>Run unit tests"]
    end

    Tests ==>|"triggers on push / PR"| CI

    %% Styling
    classDef module fill:#f8fafc,stroke:#94a3b8,stroke-width:2px;
    classDef box fill:#eff6ff,stroke:#3b82f6,stroke-width:1.5px,color:#1e3a8a;
    classDef test fill:#f0fdf4,stroke:#22c55e,stroke-width:1.5px,color:#14532d;
    classDef ci fill:#fefce8,stroke:#eab308,stroke-width:1.5px,color:#713f12;

    class Module module;
    class Domain,ID,Region box;
    class Valid,Failure test;
    class Fmt,Vet,Test ci;
```

