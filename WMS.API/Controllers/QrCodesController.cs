using Microsoft.AspNetCore.Mvc;
using System.Net;
using WMS.API.Services;
using WMS.Helper;
using WMS.Model;

namespace WMS.API.Controllers
{
    [Route("api/qr-codes")]
    public class QrCodesController : BaseApiController
    {
        private readonly IWebHostEnvironment _env;

        public QrCodesController(ICurrentUserService currentUser, IWebHostEnvironment env) : base(currentUser)
        {
            _env = env;
        }

        [HttpPost("generate")]
        public IActionResult Generate([FromBody] GenerateQrRequest request)
        {
            if (string.IsNullOrWhiteSpace(request.Data))
            {
                return BadRequest(new { code = 400, message = "QR data is required." });
            }

            // Use existing QRCoder logic returning base64 PNG data URL (no dependency on obsolete IHostingEnvironment)
            using var qrGenerator = new QRCoder.QRCodeGenerator();
            using var qrCode = qrGenerator.CreateQrCode(request.Data, QRCoder.QRCodeGenerator.ECCLevel.Q);
            using var pngQr = new QRCoder.PngByteQRCode(qrCode);
            var bytes = pngQr.GetGraphic(20);
            var dataUrl = $"data:image/png;base64,{Convert.ToBase64String(bytes)}";

            return Ok(new StatusCode
            {
                Code = (int)HttpStatusCode.OK,
                Message = "QR code generated",
                Data = dataUrl
            });
        }
    }

    public class GenerateQrRequest
    {
        public string Data { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
        public string FolderName { get; set; } = nameof(FloderName.PalletMaster);
    }
}
