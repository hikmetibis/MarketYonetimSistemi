
using MySqlConnector;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseRouting();
app.UseAuthorization();

app.MapStaticAssets();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}")
    .WithStaticAssets();

// MySQL veritabani baglanti testi
if (app.Environment.IsDevelopment())
{
    app.MapGet("/db-test", async () =>
    {
        var connectionString = new MySqlConnectionStringBuilder
        {
            Server = builder.Configuration["MySql:Server"],
            Port = 3306,
            Database = builder.Configuration["MySql:Database"],
            UserID = builder.Configuration["MySql:User"],
            Password = builder.Configuration["MySql:Password"]
        };

        await using var connection =
            new MySqlConnection(connectionString.ConnectionString);

        await connection.OpenAsync();

        await using var command =
            new MySqlCommand("SELECT COUNT(*) FROM Urunler", connection);

        var sonuc = await command.ExecuteScalarAsync();

        return $"MySQL bağlantısı başarılı! Ürün sayısı: {sonuc}";
    });
}

app.Run();
