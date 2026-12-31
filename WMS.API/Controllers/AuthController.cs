using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Caching.Memory;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.API.Services;
using WMS.BLL.Master;
using WMS.Model.Master;

namespace WMS.API.Controllers
{
    [ApiController]
    [Route("api/auth")]
    public class AuthController : ControllerBase
    {
        private readonly JwtTokenService _jwtTokenService;
        private readonly ICurrentUserService _currentUser;
        private readonly IMemoryCache _cache;
        private readonly string _defaultProfilePic;

        public AuthController(
            JwtTokenService jwtTokenService,
            ICurrentUserService currentUser,
            IMemoryCache cache,
            IConfiguration config)
        {
            _jwtTokenService = jwtTokenService;
            _currentUser = currentUser;
            _cache = cache;
            _defaultProfilePic = config["Defaults:ProfilePic"]
                ?? throw new InvalidOperationException("Configuration key 'Defaults:ProfilePic' is not configured.");
        }

        [AllowAnonymous]
        [EnableRateLimiting("login")]
        [HttpPost("login")]
        public IActionResult Login([FromBody] LoginUser login)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(new
                {
                    code = 400,
                    message = "Please enter valid username and password."
                });
            }

            // Uses existing WMS login logic as-is (no password check change)
            var bllLogin = new BLLlogin();
            var userDetails = bllLogin.CheckUser(login.Username, login.Password);

            if (userDetails.Code == (int)HttpStatusCode.OK && userDetails.Data is UserMaster userMaster)
            {
                if (string.IsNullOrWhiteSpace(userMaster.ProfilePic))
                {
                    userMaster.ProfilePic = _defaultProfilePic;
                }

                var (accessToken, expiresAt, _) = _jwtTokenService.GenerateAccessToken(userMaster);

                var bllMenuMaster = new BLLMenuMaster();
                var menuResult = bllMenuMaster.GetMenuByUserId(userMaster.UserRoleId);
                var menus = menuResult.Code == (int)HttpStatusCode.OK && menuResult.Data is List<MenuMaster> list
                    ? list
                    : new List<MenuMaster>();

    
                return Ok(new
                {
                    code = 200,
                    message = "Login successful",
                    data = new
                    {
                        token = accessToken,
                        expiresAt,
                        user = new
                        {
                            userMasterId = userMaster.UserMasterId,
                            userName = userMaster.UserName,
                            userRoleId = userMaster.UserRoleId,
                            profilePic = userMaster.ProfilePic,
                            companyMasterId = userMaster.CompanyMasterId,
                            companyName = userMaster.CompanyName,
                            branchGodownMasterId = userMaster.BranchGodownMasterId,
                            branchGodownName = userMaster.BranchGodownName,
                            godownMasterId = userMaster.GodownMasterId,
                            godownName = userMaster.GodownName
                        },
                        menus
                    }
                });
            }

            return Unauthorized(new
            {
                code = 401,
                message = "User not found, please enter valid username or password"
            });
        }

        [Authorize]
        [HttpGet("me")]
        public IActionResult Me()
        {
            var bllMenuMaster = new BLLMenuMaster();
            var menuResult = bllMenuMaster.GetMenuByUserId(_currentUser.UserRoleId);
            var menus = menuResult.Code == (int)HttpStatusCode.OK && menuResult.Data is List<MenuMaster> list
                ? list
                : new List<MenuMaster>();

            string profilePic = _defaultProfilePic;
            var userResult = new BLLUserMaster().GetUserObj((int)_currentUser.UserMasterId);
            if (userResult.Code == (int)HttpStatusCode.OK && userResult.Data is UserMaster um && !string.IsNullOrWhiteSpace(um.ProfilePic))
            {
                profilePic = um.ProfilePic;
            }

            return Ok(new
            {
                code = 200,
                message = "OK",
                data = new
                {
                    user = new
                    {
                        userMasterId = _currentUser.UserMasterId,
                        userName = _currentUser.UserName,
                        userRoleId = _currentUser.UserRoleId,
                        profilePic,
                        companyMasterId = _currentUser.CompanyMasterId,
                        companyName = _currentUser.CompanyName,
                        branchGodownMasterId = _currentUser.BranchGodownMasterId,
                        branchGodownName = _currentUser.BranchGodownName,
                        godownMasterId = _currentUser.GodownMasterId,
                        godownName = _currentUser.GodownName
                    },
                    menus
                }
            });
        }

        [Authorize]
        [HttpPost("logout")]
        public IActionResult Logout()
        {
            return Ok(new { code = 200, message = "Logged out successfully" });
        }
    }
}
