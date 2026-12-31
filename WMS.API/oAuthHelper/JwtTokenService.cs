using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using WMS.Model.Master;

namespace WMS.API.oAuthHelper
{
    public class JwtTokenService
    {
        private readonly string _secretKey;
        private readonly string _issuer;
        private readonly string _audience;
        private readonly int _accessTokenMinutes;
        private readonly int _idleTimeoutMinutes;
        private readonly int _warningCountdownSeconds;

        public JwtTokenService(IConfiguration config)
        {
            _secretKey = GetRequiredString(config, "Jwt:Key");
            _issuer = GetRequiredString(config, "Jwt:Issuer");
            _audience = GetRequiredString(config, "Jwt:Audience");
            _accessTokenMinutes = GetRequiredInt(config, "Jwt:AccessTokenMinutes");
            _idleTimeoutMinutes = GetRequiredInt(config, "Jwt:IdleTimeoutMinutes");
            _warningCountdownSeconds = GetRequiredInt(config, "Jwt:WarningCountdownSeconds");
        }

        private static string GetRequiredString(IConfiguration config, string key)
        {
            var value = config[key];
            if (string.IsNullOrWhiteSpace(value))
            {
                throw new InvalidOperationException($"Configuration key '{key}' is missing or empty in appsettings.json.");
            }
            return value;
        }

        private static int GetRequiredInt(IConfiguration config, string key)
        {
            var raw = config[key];
            if (!int.TryParse(raw, out var value) || value <= 0)
            {
                throw new InvalidOperationException($"Configuration key '{key}' must be a positive integer in appsettings.json.");
            }
            return value;
        }

        public (string accessToken, DateTime expiresAt, string jti) GenerateAccessToken(UserMaster user)
        {
            var jti = Guid.NewGuid().ToString();
            var expiresAt = DateTime.UtcNow.AddMinutes(_accessTokenMinutes);
            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_secretKey));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new List<Claim>
            {
                new(JwtRegisteredClaimNames.Sub, user.UserMasterId.ToString()),
                new(JwtRegisteredClaimNames.Jti, jti),
                new("userMasterId", user.UserMasterId.ToString()),
                new("userName", user.UserName ?? string.Empty),
                new("userRoleId", user.UserRoleId.ToString()),
                new("companyMasterId", user.CompanyMasterId.ToString()),
                new("companyName", user.CompanyName ?? string.Empty),
                new("branchGodownMasterId", user.BranchGodownMasterId.ToString()),
                new("branchGodownName", user.BranchGodownName ?? string.Empty),
                new("godownMasterId", user.GodownMasterId.ToString()),
                new("godownName", user.GodownName ?? string.Empty),
                new("idleTimeoutMinutes", _idleTimeoutMinutes.ToString()),
                new("warningCountdownSeconds", _warningCountdownSeconds.ToString()),
            };

            var token = new JwtSecurityToken(
                issuer: _issuer,
                audience: _audience,
                claims: claims,
                expires: expiresAt,
                signingCredentials: creds
            );

            return (new JwtSecurityTokenHandler().WriteToken(token), expiresAt, jti);
        }
    }
}
