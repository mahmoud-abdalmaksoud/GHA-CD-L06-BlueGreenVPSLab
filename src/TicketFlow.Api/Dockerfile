FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY src/TicketFlow.Api/TicketFlow.Api.csproj src/TicketFlow.Api/
RUN dotnet restore src/TicketFlow.Api/TicketFlow.Api.csproj
COPY src/TicketFlow.Api/ src/TicketFlow.Api/
RUN dotnet publish src/TicketFlow.Api/TicketFlow.Api.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/publish ./
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER $APP_UID
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -fsS http://localhost:8080/health/live || exit 1
# Exec form ensures PID 1 receives SIGTERM directly for graceful shutdown
ENTRYPOINT ["dotnet", "TicketFlow.Api.dll"]
