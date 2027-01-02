# KubePilot

![KubePilot](images/image.png)

KubePilot – Kubernetes Operations & Reliability Platform

Our objective is to build a production-oriented application that DevOps engineers can use to monitor Kubernetes clusters, investigate failures, analyze workloads, and generate diagnostic reports.

---

### Technology stack

| Area | Technology |
| :--- | :--- |
| **Programming** | Go |
| **Kubernetes integration** | Kubernetes client-go |
| **CLI** | Cobra |
| **Configuration** | Viper |
| **Logging** | Go slog |
| **HTTP API** | Go net/http |
| **API testing** | Postman |
| **Metrics** | Prometheus |
| **Dashboard** | Grafana |
| **Containerization** | Docker |
| **Orchestration** | Kubernetes / AKS |
| **Packaging** | Helm |
| **Version control** | GitHub |
| **CI/CD** | GitHub Actions |
| **CI execution** | Self-hosted runner |
| **Artifact storage** | Nexspence |
| **Infrastructure** | Terraform |
| **Testing** | Go testing |

---

### Application architecture

![alt text](images/image-1.png)

---

### Development roadmap

| Phase | What we'll build | Go concepts |
| :--- | :--- | :--- |
| **0** | Development environment and project setup | Go workspace, modules, Git |
| **1** | Initial CLI application | Variables, functions, structs |
| **2** | Configuration management | Packages, interfaces, JSON |
| **3** | Kubernetes connection | External packages, errors |
| **4** | Cluster health monitoring | Slices, maps, data modeling |
| **5** | Diagnostic engine | Interfaces, error wrapping |
| **6** | Concurrent monitoring | Goroutines, channels, mutex |
| **7** | HTTP API | HTTP handlers, middleware, JSON |
| **8** | API testing | Unit tests, integration tests, Postman |
| **9** | Prometheus metrics | Instrumentation, observability |
| **10** | Production readiness | Context, timeouts, retries, logging |
| **11** | Containerization | Docker, multi-stage builds |
| **12** | Kubernetes deployment | Kubernetes manifests, Helm |
| **13** | CI/CD | GitHub Actions, self-hosted runner |
| **14** | Artifact management | Nexspence, checksums, versioning |
| **15** | Infrastructure automation | Terraform, AKS |
| **16** | Advanced features | Alerting, incident analysis, AI integration |

---

### Our DevOps engineering workflow

This is particularly important because I don't want CI/CD to become something we add at the very end.

We'll integrate DevOps practices throughout development.

```mermaid
flowchart LR
    A[GitHub Repository<br/>Source code & version control] --> B[GitHub Actions<br/>Self-hosted runner<br/>Formatting → Static analysis → Tests]
    B --> C[Build<br/>Compile Go binary & calculate SHA256]
    C --> D[Nexspence<br/>Publish versioned build artifact]
    D --> E[Deployment<br/>Download & verify artifact before deploy]
```

| Stage | Component | Responsibility |
| :--- | :--- | :--- |
| **Source** | GitHub Repository | Source code and version control |
| **CI Checks** | GitHub Actions (Self-hosted runner) | Formatting, static analysis, and tests |
| **Build** | Go Toolchain | Compile Go binary and calculate SHA256 checksum |
| **Artifact Registry** | Nexspence | Publish versioned build artifact |
| **Deployment** | Target Environment | Download and verify the same artifact before deployment |


---

### Our initial project directory structure

```
kubepilot/
│
├── cmd/
│   └── kubepilot/
│       └── main.go
│
├── internal/
│   ├── config/
│   ├── cluster/
│   ├── collector/
│   ├── diagnostics/
│   ├── monitoring/
│   ├── reporting/
│   └── api/
│
├── pkg/
│
├── configs/
│
├── deployments/
│   ├── docker/
│   └── helm/
│
├── docs/
│   ├── architecture/
│   └── decisions/
│
├── scripts/
│
├── .github/
│   └── workflows/
│
├── tests/
│
├── go.mod
├── go.sum
├── Makefile
├── README.md
└── .gitignore
```

- cmd/: Application entry points.
- internal/: Application-specific implementation.
- pkg/: Potentially reusable public Go packages.
- configs/: Configuration examples and defaults.
- deployments/: Docker and Helm deployment resources.
- docs/: Architecture and technical documentation.
- .github/workflows/: GitHub Actions pipelines.
- tests/: Higher-level integration tests.

---