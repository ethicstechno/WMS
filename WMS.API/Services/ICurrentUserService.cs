using System.Security.Claims;

namespace WMS.API.Services
{
    public interface ICurrentUserService
    {
        decimal UserMasterId { get; }
        string UserName { get; }
        decimal UserRoleId { get; }
        decimal CompanyMasterId { get; }
        string CompanyName { get; }
        decimal BranchGodownMasterId { get; }
        string BranchGodownName { get; }
        decimal GodownMasterId { get; }
        string GodownName { get; }
        bool IsAuthenticated { get; }
    }

    public class CurrentUserService : ICurrentUserService
    {
        private readonly IHttpContextAccessor _httpContextAccessor;

        public CurrentUserService(IHttpContextAccessor httpContextAccessor)
        {
            _httpContextAccessor = httpContextAccessor;
        }

        private ClaimsPrincipal? User => _httpContextAccessor.HttpContext?.User;

        private string GetClaim(string type) => User?.FindFirst(type)?.Value ?? string.Empty;

        private decimal GetDecimalClaim(string type)
            => decimal.TryParse(GetClaim(type), out var value) ? value : 0;

        public bool IsAuthenticated => User?.Identity?.IsAuthenticated ?? false;
        public decimal UserMasterId => GetDecimalClaim("userMasterId");
        public string UserName => GetClaim("userName");
        public decimal UserRoleId => GetDecimalClaim("userRoleId");
        public decimal CompanyMasterId => GetDecimalClaim("companyMasterId");
        public string CompanyName => GetClaim("companyName");
        public decimal BranchGodownMasterId => GetDecimalClaim("branchGodownMasterId");
        public string BranchGodownName => GetClaim("branchGodownName");
        public decimal GodownMasterId => GetDecimalClaim("godownMasterId");
        public string GodownName => GetClaim("godownName");
    }
}
