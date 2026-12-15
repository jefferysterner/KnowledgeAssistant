# KnowledgeAssistant

A reference implementation of an **agentic .NET system on Azure**, built to be deployed to Azure Container Apps with cost that drops to near zero when idle. The application itself is an AI **knowledge assistant**: it answers questions over a document corpus using retrieval-augmented generation (RAG) and can take actions through tools.

This repository is also a showcase of **Claude Code** practices (skills, hooks, MCP, automated review) and of running the **same system through two independent CI/CD pipelines** (Azure DevOps and GitHub).

## Stack

| Concern | Technology |
|---|---|
| Platform | .NET 10, C# |
| Local orchestration | .NET Aspire |
| API | ASP.NET Core |
| Front end | Angular SPA *(later phase)* |
| Async messaging | Azure Service Bus queues *(later phase)* |
| Workers | Azure Functions *(later phase)* |
| Data + vectors | MongoDB *(later phase)* |
| Secrets | Azure Key Vault *(later phase)* |
| AI | Agent with RAG + tool calling over MCP *(final phase)* |
| Hosting | Azure Container Apps (scale-to-zero) |
| IaC | Bicep *(later phase)* |
| CI/CD | Azure DevOps **and** GitHub Actions (independent, equivalent) |

## Repository layout

```
src/        application projects (API, Aspire AppHost, shared service defaults)
tests/      test projects
infra/      infrastructure as code (added in a later phase)
pipelines/  CI/CD pipeline definitions (added in a later phase)
docs/       architecture and design notes
```

## Prerequisites

- .NET SDK 10.0.4xx (pinned in `global.json`)
- A container runtime (Docker Desktop or Podman) — **only needed once containerized dependencies are added**

## Running locally

The Aspire AppHost launches every service together with a dashboard:

```powershell
dotnet run --project src/KnowledgeAssistant.AppHost
```

The dashboard URL is printed in the console. From it you can open the API and view logs, traces, and metrics.

## Build and test

```powershell
dotnet build
dotnet test
```

## Development phases

The system is built up one piece at a time, proving the deployment loop early and adding the AI agent last. See [docs/](docs/) for the full plan.
