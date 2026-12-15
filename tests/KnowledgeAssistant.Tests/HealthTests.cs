using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;

namespace KnowledgeAssistant.Tests;

// Spins up the API in-memory via WebApplicationFactory and exercises its endpoints.
// No container runtime or network is required.
public class HealthTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory = factory;

    [Fact]
    public async Task Health_endpoint_returns_ok()
    {
        var client = _factory.CreateClient();

        var response = await client.GetAsync("/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Version_endpoint_reports_service_name()
    {
        var client = _factory.CreateClient();

        var body = await client.GetStringAsync("/version");

        Assert.Contains("KnowledgeAssistant.Api", body);
    }
}
