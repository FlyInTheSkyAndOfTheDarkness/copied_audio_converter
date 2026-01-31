FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["Carubbi.AudioConverter.Api/Carubbi.AudioConverter.Api.csproj", "Carubbi.AudioConverter.Api/"]
RUN dotnet restore "Carubbi.AudioConverter.Api/Carubbi.AudioConverter.Api.csproj"
COPY . .
WORKDIR "/src/Carubbi.AudioConverter.Api"
RUN dotnet build "Carubbi.AudioConverter.Api.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "Carubbi.AudioConverter.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
COPY --from=publish /app/publish .

# Install dependencies for audio conversion
RUN apt-get update && apt-get install -y \
    opus-tools \
    libmp3lame0 \
    && rm -rf /var/lib/apt/lists/*

# Config for ASP.NET Core 8
ENV ASPNETCORE_HTTP_PORTS=8080

ENTRYPOINT ["dotnet", "Carubbi.AudioConverter.Api.dll"]
