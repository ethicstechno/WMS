using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using WMS.Model.Master;

namespace WMS.API.oAuthHelper
{
    public class JwtTokenService
    {
        private readonly string? _secretKey;
        private readonly string? _issuer;
        private readonly string? _audience;
        private readonly int _accessTokenMinutes;

        public JwtTokenService(IConfiguration config)
        {
            _secretKey = config["Jwt:Key"];
            _issuer = config["Jwt:Issuer"];
            _audience = config["Jwt:Audience"];
            _accessTokenMinutes = int.Parse(config["Jwt:AccessTokenMinutes"] ?? "120");
        }

        public (string accessToken, DateTime expiresAt, string jti) GenerateAccessToken(UserMaster user)
        {
            var jti = Guid.NewGuid().ToString();
            var expiresAt = DateTime.UtcNow.AddMinutes(_accessTokenMinutes);
            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(_secretKey ?? throw new InvalidOperationException("JWT Key is not configured")));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, user.UserMasterId.ToString()),
                new Claim(JwtRegisteredClaimNames.Jti, jti),
                new Claim("userName", user.UserName ?? string.Empty),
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
