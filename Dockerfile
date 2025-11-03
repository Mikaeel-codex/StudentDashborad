# Build and run a .NET 8 ASP.NET Core app

# -------- Base runtime image --------
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
# App will listen on 8080 in the container
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

# -------- Build image --------
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["Pgrsms.csproj", "./"]
RUN dotnet restore "./Pgrsms.csproj"
COPY . .
RUN dotnet build "Pgrsms.csproj" -c Release -o /app/build

# -------- Publish image --------
FROM build AS publish
RUN dotnet publish "Pgrsms.csproj" -c Release -o /app/publish /p:UseAppHost=false

# -------- Final image --------
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
# Directory for DataProtection keys (mounted via volume in compose)
RUN mkdir -p /keys
ENV DATAPROTECTION_KEYS_DIRECTORY=/keys
ENTRYPOINT ["dotnet", "Pgrsms.dll"]
