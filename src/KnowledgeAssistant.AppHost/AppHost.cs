var builder = DistributedApplication.CreateBuilder(args);

// Registers the API as an orchestrated resource. Aspire 17 adds .NET projects by path
// (the old generic AddProject<Projects.*> source-generator was removed).
builder.AddDotnetProject("api", "../KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj");

builder.Build().Run();
