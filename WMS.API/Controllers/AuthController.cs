using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Caching.Memory;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.BLL.Master;
using WMS.Model.Master;

namespace WMS.API.Controllers
{
    [ApiController]
    [Route("api/auth")]
    public class AuthController : ControllerBase
    {
        private readonly JwtTokenService _jwtTokenService;
        private readonly IMemoryCache _cache;
        private readonly string _defaultProfilePic;

        public AuthController(
            JwtTokenService jwtTokenService,
            IMemoryCache cache,
            IConfiguration config)
        {
            _jwtTokenService = jwtTokenService;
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
        public IActionResult Me([FromQuery] decimal userMasterId = 0, [FromQuery] decimal userRoleId = 0)
        {
            if (userMasterId <= 0)
            {
                return Unauthorized(new { code = 401, message = "userMasterId is required." });
            }

            var userResult = new BLLUserMaster().GetUserObj((int)userMasterId);
            if (userResult.Code != (int)HttpStatusCode.OK || userResult.Data is not UserMaster um)
            {
                return Unauthorized(new { code = 401, message = "User not found." });
            }

            var effectiveRoleId = userRoleId > 0 ? userRoleId : um.UserRoleId;
            var bllMenuMaster = new BLLMenuMaster();
            var menuResult = bllMenuMaster.GetMenuByUserId(effectiveRoleId);
            var menus = menuResult.Code == (int)HttpStatusCode.OK && menuResult.Data is List<MenuMaster> list
                ? list
                : new List<MenuMaster>();

            string profilePic = !string.IsNullOrWhiteSpace(um.ProfilePic) ? um.ProfilePic : _defaultProfilePic;

            return Ok(new
            {
                code = 200,
                message = "OK",
                data = new
                {
                    user = new
                    {
                        userMasterId = um.UserMasterId,
                        userName = um.UserName,
                        userRoleId = um.UserRoleId,
                        profilePic,
                        companyMasterId = um.CompanyMasterId,
                        companyName = um.CompanyName,
                        branchGodownMasterId = um.BranchGodownMasterId,
                        branchGodownName = um.BranchGodownName,
                        godownMasterId = um.GodownMasterId,
                        godownName = um.GodownName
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
