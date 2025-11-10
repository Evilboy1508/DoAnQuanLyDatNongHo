using System.Text.Json;
using NetTopologySuite.Geometries;
using NetTopologySuite.IO;

var builder = WebApplication.CreateBuilder(args);

// Thêm dịch vụ OpenAPI nếu dùng Swagger
builder.Services.AddOpenApi();

// Thêm CORS nếu gọi từ Flutter hoặc client khác
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi(); // Swagger UI
}

app.UseCors();
app.UseHttpsRedirection();

// Sample WeatherForecast route
var summaries = new[]
{
    "Freezing", "Bracing", "Chilly", "Cool", "Mild",
    "Warm", "Balmy", "Hot", "Sweltering", "Scorching"
};

app.MapGet("/weatherforecast", () =>
{
    var forecast = Enumerable.Range(1, 5).Select(index =>
        new WeatherForecast
        (
            DateOnly.FromDateTime(DateTime.Now.AddDays(index)),
            Random.Shared.Next(-20, 55),
            summaries[Random.Shared.Next(summaries.Length)]
        ))
        .ToArray();
    return forecast;
})
.WithName("GetWeatherForecast");

// 👉 Endpoint POST /intersect: nhận polygon nông hộ và polygon rừng
app.MapPost("/intersect", async (HttpRequest request) =>
{
    try
    {
        using var reader = new StreamReader(request.Body);
        var body = await reader.ReadToEndAsync();
        var jsonDoc = JsonDocument.Parse(body);
        var root = jsonDoc.RootElement;

        var geoJsonReader = new GeoJsonReader();

        var drawnPolygon = geoJsonReader.Read<Polygon>(root.GetProperty("drawnPolygon").ToString());
        var forestPolygon = geoJsonReader.Read<Polygon>(root.GetProperty("forestPolygon").ToString());

        var intersection = drawnPolygon.Intersection(forestPolygon);

        if (intersection.IsEmpty)
        {
            return Results.Ok(new { hasIntersection = false });
        }

        var geoJsonWriter = new GeoJsonWriter();
        return Results.Ok(new
        {
            hasIntersection = true,
            intersectionArea = intersection.Area,
            intersectionGeoJson = geoJsonWriter.Write(intersection)
        });
    }
    catch (Exception ex)
    {
        return Results.BadRequest(new { error = ex.Message });
    }
});

app.Run();

// Model đơn giản cho weather
record WeatherForecast(DateOnly Date, int TemperatureC, string? Summary)
{
    public int TemperatureF => 32 + (int)(TemperatureC / 0.5556);
}
