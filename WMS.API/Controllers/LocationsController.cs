using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Caching.Memory;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.API.Services;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/locations")]
    public class LocationsController : BaseApiController
    {
        private const string CacheKey = "wms_locations_all";
        private readonly IMemoryCache _cache;
        private readonly IDapperContext _dapper;

        public LocationsController(ICurrentUserService currentUser, IMemoryCache cache, IDapperContext dapper) : base(currentUser)
        {
            _cache = cache;
            _dapper = dapper;
        }

        private List<LocationMaster> GetCachedLocations()
        {
            if (_cache.TryGetValue(CacheKey, out List<LocationMaster>? cached) && cached != null)
            {
                return cached;
            }

            var result = new BLLLocationMaster().Get();
            var list = result.Code == (int)HttpStatusCode.OK && result.Data is List<LocationMaster> rows
                ? rows
                : new List<LocationMaster>();

            _cache.Set(CacheKey, list, new MemoryCacheEntryOptions
            {
                AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(10),
                SlidingExpiration = TimeSpan.FromMinutes(5)
            });

            return list;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetAll()
        {
            return Ok(new { code = (int)HttpStatusCode.OK, data = GetCachedLocations() });
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<LocationMaster>(
                "WMS_LocationMasterGet",
                request,
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:int}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(int id)
        {
            var result = new BLLLocationMaster().GetLocationObj(id);
            var model = result.Data as LocationMaster ?? new LocationMaster();

            if (result.Code == (int)HttpStatusCode.OK && id > 0)
            {
                var checkDelete = BLLCommonAttribute.CheckMasterValidation("LocationMaster", "LocationMaster", id);
                if (checkDelete.Code == (int)HttpStatusCode.OK && checkDelete.Data.ToBool())
                {
                    model.AllowDelete = Convert.ToBoolean(checkDelete.Data);
                }
            }

            if (id == 0)
            {
                model.LocationCode = AutoGenerateMasterCode((short)CurrentFormId);
            }

            result.Code = (int)HttpStatusCode.OK;
            result.Data = model;
            return FromGetByIdWithValidation(result, id);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] LocationMaster model)
        {
            model.EntryUserMasterId = UserMasterId;
            model.FormId = (short)CurrentFormId;
            var result = new BLLLocationMaster().InsertUpdate(model, CurrentFormId);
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
            var result = new BLLLocationMaster().Delete(id, (long)UserMasterId, CurrentFormId);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                _cache.Remove(CacheKey);
            }
            return FromStatusCode(result);
        }
    }
}
