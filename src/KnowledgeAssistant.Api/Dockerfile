# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Restore first (cached layer) using only the files that affect restore.
COPY global.json NuGet.config Directory.Build.props ./
COPY src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj src/KnowledgeAssistant.Api/
COPY src/KnowledgeAssistant.ServiceDefaults/KnowledgeAssistant.ServiceDefaults.csproj src/KnowledgeAssistant.ServiceDefaults/
RUN dotnet restore src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj

# Build and publish.
COPY src/ src/
RUN dotnet publish src/KnowledgeAssistant.Api/KnowledgeAssistant.Api.csproj -c Release -o /app/publish --no-restore

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

# Run as the non-root user baked into the .NET runtime image.
USER $APP_UID

ENTRYPOINT ["dotnet", "KnowledgeAssistant.Api.dll"]
