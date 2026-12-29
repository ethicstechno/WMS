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
            _secretKey = config["Jwt:Key"] ?? throw new InvalidOperationException("JWT Key is not configured");
            _issuer = config["Jwt:Issuer"] ?? "WMS.API";
            _audience = config["Jwt:Audience"] ?? "WMS.UI";
            _accessTokenMinutes = int.TryParse(config["Jwt:AccessTokenMinutes"], out var mins) ? mins : 120;
            _idleTimeoutMinutes = int.TryParse(config["Jwt:IdleTimeoutMinutes"], out var idle) ? idle : 120;
            _warningCountdownSeconds = int.TryParse(config["Jwt:WarningCountdownSeconds"], out var warn) ? warn : 120;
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
