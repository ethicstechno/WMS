using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Caching.Memory;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.API.Services;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/pallets")]
    public class PalletsController : BaseApiController
    {
        private const string CacheKey = "wms_pallets_all";
        private readonly IMemoryCache _cache;
        private readonly IDapperContext _dapper;
        private readonly int _cacheAbsoluteMinutes;
        private readonly int _cacheSlidingMinutes;

        public PalletsController(ICurrentUserService currentUser, IMemoryCache cache, IDapperContext dapper, IConfiguration config) : base(currentUser)
        {
            _cache = cache;
            _dapper = dapper;
            _cacheAbsoluteMinutes = config.GetValue<int?>("Cache:DropdownAbsoluteMinutes")
                ?? throw new InvalidOperationException("Configuration key 'Cache:DropdownAbsoluteMinutes' is not configured.");
            _cacheSlidingMinutes = config.GetValue<int?>("Cache:DropdownSlidingMinutes")
                ?? throw new InvalidOperationException("Configuration key 'Cache:DropdownSlidingMinutes' is not configured.");
        }

        private List<PalletMaster> GetCachedPallets()
        {
            if (_cache.TryGetValue(CacheKey, out List<PalletMaster>? cached) && cached != null)
            {
                return cached;
            }

            var result = new BLLPalletMaster().Get();
            var list = result.Code == (int)HttpStatusCode.OK && result.Data is List<PalletMaster> rows
                ? rows
                : new List<PalletMaster>();

            _cache.Set(CacheKey, list, new MemoryCacheEntryOptions
            {
                // Absolute: force cache refresh from DB after N minutes even if actively used.
                // Sliding: clear cache if unused for N minutes.
                AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(_cacheAbsoluteMinutes),
                SlidingExpiration = TimeSpan.FromMinutes(_cacheSlidingMinutes)
            });

            return list;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetAll()
        {
            return Ok(new { code = (int)HttpStatusCode.OK, data = GetCachedPallets() });
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<PalletMaster>(
                "WMS_PalletMasterGet",
                request,
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:int}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(int id)
        {
            var result = new BLLPalletMaster().GetPalletObj(id);
            var model = result.Data as PalletMaster ?? new PalletMaster();

            if (id == 0)
            {
                model.PalletCode = AutoGenerateMasterCode((short)CurrentFormId);
            }

            result.Code = (int)HttpStatusCode.OK;
            result.Data = model;
            return FromGetByIdWithValidation(result, id);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] PalletMaster model)
        {
            model.EntryUserMasterId = UserMasterId;
            model.FormId = (short)CurrentFormId;
            var result = new BLLPalletMaster().InsertUpdate(model, CurrentFormId);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                _cache.Remove(CacheKey);
            }
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id)
        {
            var result = new BLLPalletMaster().Delete(id, (long)UserMasterId, CurrentFormId);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                _cache.Remove(CacheKey);
            }
            return FromStatusCode(result);
        }
    }
}
