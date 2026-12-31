using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.IO.Compression;
using System.Text;
using System.Text.Json;
using System.Threading.RateLimiting;
using WMS.API.oAuthHelper;
using WMS.API.Services;
using WMS.Helper;
using WMS.Repository;

var builder = WebApplication.CreateBuilder(args);

// Controllers + Global Error Logging Filter + CamelCase JSON (matching EthicsConnect.API)
builder.Services.AddControllers(options =>
{
    // Prevent spurious 400 "field is required" errors on optional empty [FromQuery] strings (e.g. ?batchNo=&searchText=)
    options.SuppressImplicitRequiredAttributeForNonNullableReferenceTypes = true;
    options.Filters.Add<GlobalErrorLoggingFilter>();
})
.AddJsonOptions(options =>
{
    options.JsonSerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase;
    options.JsonSerializerOptions.DictionaryKeyPolicy = JsonNamingPolicy.CamelCase;
});

builder.Services.AddMemoryCache();
builder.Services.AddResponseCompression(options =>
{
    options.EnableForHttps = true;
    options.Providers.Add<BrotliCompressionProvider>();
    options.Providers.Add<GzipCompressionProvider>();
});
builder.Services.Configure<BrotliCompressionProviderOptions>(options => options.Level = CompressionLevel.Fastest);
builder.Services.Configure<GzipCompressionProviderOptions>(options => options.Level = CompressionLevel.Fastest);
builder.Services.AddHttpClient();
builder.Services.AddSingleton<IHttpContextAccessor, HttpContextAccessor>();
builder.Services.AddScoped<IDapperContext, DapperContext>();

// Auth & User Services
builder.Services.AddSingleton<JwtTokenService>();
builder.Services.AddScoped<ICurrentUserService, CurrentUserService>();

// JWT Authentication (matching EthicsConnect.API)
builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidIssuer = builder.Configuration["Jwt:Issuer"] ?? throw new InvalidOperationException("Configuration key 'Jwt:Issuer' is not configured."),
        ValidAudience = builder.Configuration["Jwt:Audience"] ?? throw new InvalidOperationException("Configuration key 'Jwt:Audience' is not configured."),
        IssuerSigningKey = new SymmetricSecurityKey(
            Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"] ?? throw new InvalidOperationException("Configuration key 'Jwt:Key' is not configured."))
        ),
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        // Grace period after token expiry to tolerate minor server clock differences
        ClockSkew = TimeSpan.FromMinutes(builder.Configuration.GetValue<int?>("Jwt:ClockSkewMinutes")
            ?? throw new InvalidOperationException("Configuration key 'Jwt:ClockSkewMinutes' is not configured."))
    };

    options.Events = new JwtBearerEvents
    {
        OnChallenge = async context =>
        {
            context.HandleResponse();
            context.Response.StatusCode = 401;
            context.Response.ContentType = "application/json";
            await context.Response.WriteAsJsonAsync(new
            {
                code = 401,
                message = "SESSION_EXPIRED",
                detail = "Your session has expired. Please login again."
            });
        }
    };
});

builder.Services.AddAuthorization();

// Rate Limiting for login brute-force protection
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddPolicy("login", httpContext =>
        RateLimitPartition.GetFixedWindowLimiter(
            partitionKey: httpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown",
            factory: _ => new FixedWindowRateLimiterOptions
            {
                // Max login attempts allowed per IP within the time window (brute-force protection)
                PermitLimit = builder.Configuration.GetValue<int?>("RateLimiting:LoginPermitLimit")
                    ?? throw new InvalidOperationException("Configuration key 'RateLimiting:LoginPermitLimit' is not configured."),
                Window = TimeSpan.FromMinutes(builder.Configuration.GetValue<int?>("RateLimiting:LoginWindowMinutes")
                    ?? throw new InvalidOperationException("Configuration key 'RateLimiting:LoginWindowMinutes' is not configured.")),
                QueueLimit = 0
            }));
    options.OnRejected = async (context, token) =>
    {
        context.HttpContext.Response.ContentType = "application/json";
        await context.HttpContext.Response.WriteAsJsonAsync(new
        {
            code = 429,
            message = "Too many login attempts. Please try again after 1 minute."
        }, token);
    };
});

// Swagger + JWT Bearer Support
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Version = "v1",
        Title = "WMS API",
        Description = "WMS .NET 8 Web API (EthicsConnect Pattern)"
    });

    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Enter: Bearer {your token}"
    });

    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

// CORS (configured origins with credentials — matching EthicsConnect.API)
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? Array.Empty<string>();
builder.Services.AddCors(options =>
{
    options.AddPolicy("CorsPolicy", policy =>
    {
        if (builder.Environment.IsDevelopment())
        {
            policy.SetIsOriginAllowed(_ => true)
                  .AllowAnyMethod()
                  .AllowAnyHeader()
                  .AllowCredentials();
        }
        else if (allowedOrigins.Length > 0)
        {
            policy.WithOrigins(allowedOrigins)
                  .AllowAnyMethod()
                  .AllowAnyHeader()
                  .AllowCredentials();
        }
    });
});

var webRootPath = Path.Combine(builder.Environment.ContentRootPath, "wwwroot");
Directory.CreateDirectory(webRootPath);
builder.Environment.WebRootPath ??= webRootPath;

var app = builder.Build();

Helpers.StaticConfig = app.Configuration;
Helpers.hostingEnvironment = app.Services.GetRequiredService<Microsoft.AspNetCore.Hosting.IHostingEnvironment>();

// Global exception handler so production never leaks raw stack traces
app.UseExceptionHandler(errorApp =>
{
    errorApp.Run(async context =>
    {
        var ex = context.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
        context.Response.StatusCode = 500;
        context.Response.ContentType = "application/json";
        await context.Response.WriteAsJsonAsync(new
        {
            code = 500,
            message = app.Environment.IsDevelopment() && ex != null
                ? ex.Message
                : "An unexpected error occurred. Please contact administrator.",
            error = new
            {
                code = "500",
                message = app.Environment.IsDevelopment() && ex != null ? ex.Message : "Internal Server Error"
            }
        });
    });
});

// Security headers & block direct access to config/binary/hidden files
app.Use(async (context, next) =>
{
    var path = context.Request.Path.Value ?? string.Empty;
    if (path.Contains("appsettings", StringComparison.OrdinalIgnoreCase) ||
        path.EndsWith("web.config", StringComparison.OrdinalIgnoreCase) ||
        path.StartsWith("/.", StringComparison.Ordinal) ||
        path.EndsWith(".dll", StringComparison.OrdinalIgnoreCase) ||
        path.EndsWith(".pdb", StringComparison.OrdinalIgnoreCase) ||
        path.EndsWith(".exe", StringComparison.OrdinalIgnoreCase))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        return;
    }

    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    context.Response.Headers["X-Frame-Options"] = "SAMEORIGIN";
    context.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
    context.Response.Headers["X-Permitted-Cross-Domain-Policies"] = "none";
    context.Response.Headers.Remove("X-Powered-By");
    await next();
});

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.RoutePrefix = "swagger";
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "WMS API v1");
    });
}
// Disabled for HTTP-only single-port hosting (enable if HTTPS binding is configured)
// if (!app.Environment.IsDevelopment())
// {
//     app.UseHttpsRedirection();
// }

app.UseResponseCompression();
app.UseCors("CorsPolicy");
app.UseStaticFiles(); // Serves wwwroot (e.g. /Attachment, /uploads)

var webUiPath = Path.Combine(app.Environment.WebRootPath, "WEB");
if (Directory.Exists(webUiPath))
{
    var webFileProvider = new Microsoft.Extensions.FileProviders.PhysicalFileProvider(webUiPath);
    app.UseDefaultFiles(new DefaultFilesOptions { FileProvider = webFileProvider });
    app.UseStaticFiles(new StaticFileOptions { FileProvider = webFileProvider });
}
else
{
    app.UseDefaultFiles();
}

app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
if (Directory.Exists(webUiPath))
{
    app.MapFallback(async context =>
    {
        var indexPath = Path.Combine(webUiPath, "index.html");
        if (File.Exists(indexPath))
        {
            context.Response.ContentType = "text/html";
            await context.Response.SendFileAsync(indexPath);
        }
        else
        {
            context.Response.StatusCode = 404;
        }
    });
}
else
{
    app.MapFallbackToFile("index.html");
}

app.Run();
