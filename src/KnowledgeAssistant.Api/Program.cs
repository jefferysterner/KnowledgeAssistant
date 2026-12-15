var builder = WebApplication.CreateBuilder(args);

// Aspire service defaults: OpenTelemetry, default health checks, HTTP resilience, service discovery.
builder.AddServiceDefaults();

var app = builder.Build();

// Liveness/readiness probe, exposed unconditionally so container platforms can probe it later.
app.MapHealthChecks("/health");

app.MapGet("/", () => "KnowledgeAssistant API");

app.MapGet("/version", () => new
{
    service = "KnowledgeAssistant.Api",
    version = typeof(Program).Assembly.GetName().Version?.ToString() ?? "unknown",
    environment = app.Environment.EnvironmentName,
});

app.Run();

// Exposed so integration tests can construct WebApplicationFactory<Program>.
public partial class Program;
