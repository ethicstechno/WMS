using Microsoft.AspNetCore.Mvc;
using QRCoder;
using System.Drawing;
using System.Net;
using WMS.Helper;
using WMS.Model;

namespace WMS.Web.Controllers
{
    public class QRCodeController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }
        [HttpPost]
        public IActionResult GenerateQRCode(string data)
        {
            /*using var qrGenerator = new QRCoder.QRCodeGenerator();
            using var qrCode = qrGenerator.CreateQrCode(data, QRCoder.QRCodeGenerator.ECCLevel.Q);
            using var qrCodeImage = new QRCode(qrCode);
            Bitmap QrBitmap = qrCodeImage.GetGraphic(60);
            byte[] BitmapArray = BitmapToByteArray(QrBitmap);
            string QrUri = string.Format("data:image/png;base64,{0}", Convert.ToBase64String(BitmapArray));
            ViewBag.QrCodeUri = QrUri;*/
            StatusCode response = new StatusCode();
            response.Data = Helpers.QRCodeGenerate(data,"", "QRCode.png", FloderName.PalletMaster.ToString());
            response.Code = (int)HttpStatusCode.OK;
            return Json(response);
        }
        private byte[] BitmapToByteArray(Bitmap img)
        {
            using (MemoryStream stream = new MemoryStream())
            {
                img.Save(stream, System.Drawing.Imaging.ImageFormat.Png);
                return stream.ToArray();
            }
        }
    }
}

