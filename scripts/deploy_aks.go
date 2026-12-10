// deploy_aks installs cert-manager into the pre-created todo-app namespace.
// Traefik and the Todo app are deployed together from the local Helm chart.
// The intended AKS cluster must be the current kubectl context, and Helm 3.17
// or newer is required to adopt resources previously applied from manifests.
package main

import (
	"bytes"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

const deploymentNamespace = "todo-app"

func main() {
	if err := run(); err != nil {
		fmt.Fprintf(os.Stderr, "ERROR: %v\n", err)
		os.Exit(1)
	}
}

func run() error {
	if _, err := runOutput("kubectl", "get", "namespace", deploymentNamespace); err != nil {
		return fmt.Errorf("namespace %q must exist before running this script: %w", deploymentNamespace, err)
	}

	repoRoot, err := findRepoRoot()
	if err != nil {
		return err
	}
	certManagerValues := filepath.Join(repoRoot, "deploy", "cert-manager-values.yaml")

	helmHelp, err := runOutput("helm", "upgrade", "--help")
	if err != nil {
		return errors.New("unable to inspect Helm upgrade options")
	}
	if !strings.Contains(helmHelp, "--take-ownership") {
		return errors.New("helm 3.17 or newer is required to adopt the existing Kubernetes resources")
	}

	steps := [][]string{
		{"repo", "add", "jetstack", "https://charts.jetstack.io", "--force-update"},
		{"repo", "update", "jetstack"},
		{"upgrade", "--install", "cert-manager", "jetstack/cert-manager", "--namespace", deploymentNamespace, "--version", "v1.21.3", "--values", certManagerValues, "--take-ownership", "--wait", "--timeout", "10m"},
	}
	for _, args := range steps {
		if err := runCommand("helm", args...); err != nil {
			return err
		}
	}

	fmt.Println("cert-manager is ready in namespace todo-app. Deploy Traefik and the Todo app together with the local Helm chart.")
	return nil
}

func findRepoRoot() (string, error) {
	startDirectories := []string{}
	if cwd, err := os.Getwd(); err == nil {
		startDirectories = append(startDirectories, cwd)
	}
	if executable, err := os.Executable(); err == nil {
		startDirectories = append(startDirectories, filepath.Dir(executable))
	}

	for _, start := range startDirectories {
		current := start
		for {
			if isRepoRoot(current) {
				return current, nil
			}
			parent := filepath.Dir(current)
			if parent == current {
				break
			}
			current = parent
		}
	}
	return "", errors.New("unable to locate repository root; run this script from the repository")
}

func isRepoRoot(path string) bool {
	_, chartErr := os.Stat(filepath.Join(path, "deploy", "charts", "todo-app"))
	_, valuesErr := os.Stat(filepath.Join(path, "deploy", "cert-manager-values.yaml"))
	return chartErr == nil && valuesErr == nil
}

func runCommand(name string, args ...string) error {
	fmt.Printf("+ %s %s\n", name, strings.Join(args, " "))
	command := exec.Command(name, args...)
	command.Stdout = os.Stdout
	command.Stderr = os.Stderr
	if err := command.Run(); err != nil {
		var exitError *exec.ExitError
		if errors.As(err, &exitError) {
			return fmt.Errorf("%s failed with exit code %d", name, exitError.ExitCode())
		}
		return fmt.Errorf("unable to run %s: %w", name, err)
	}
	return nil
}

func runOutput(name string, args ...string) (string, error) {
	command := exec.Command(name, args...)
	var output bytes.Buffer
	command.Stdout = &output
	command.Stderr = &output
	if err := command.Run(); err != nil {
		var exitError *exec.ExitError
		if errors.As(err, &exitError) {
			return "", fmt.Errorf("%s failed with exit code %d: %s", name, exitError.ExitCode(), strings.TrimSpace(output.String()))
		}
		return "", fmt.Errorf("unable to run %s: %w", name, err)
	}
	return output.String(), nil
}
