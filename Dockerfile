FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY DolapApi/DolapApi.csproj DolapApi/
RUN dotnet restore DolapApi/DolapApi.csproj
COPY DolapApi/ DolapApi/
RUN dotnet publish DolapApi/DolapApi.csproj -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
ENTRYPOINT ["dotnet", "DolapApi.dll"]
