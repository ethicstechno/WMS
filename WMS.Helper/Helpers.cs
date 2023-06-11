using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.Extensions.Configuration;
using System;
using System.Collections.Generic;
using System.Drawing.Imaging;
using System.Drawing;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using QRCoder;

namespace WMS.Helper
{
    public class Helpers
    {
        public static IConfiguration StaticConfig { get; set; }
        public static  IHostingEnvironment hostingEnvironment;


        public static string DateFormat => StaticConfig.GetSection("DateFormat").Value.ToString(); 
        public static string CrystalReportURL => StaticConfig.GetSection("CrystalReportURL").Value.ToString(); 
        public static string TimeFormat => StaticConfig.GetSection("TimeFormat").Value.ToString(); 
        public static string DateTimeFormat => DateFormat + " " + TimeFormat;
        public static string JsDateFormat => StaticConfig.GetSection("JsDateFormat").Value.ToString(); 
        public static string JsTimeFormat => StaticConfig.GetSection("JsTimeFormat").Value.ToString();
        public static string JsDateTimeFormat => JsDateFormat + " " + JsTimeFormat;
        #region ConnetionString
        public static string ConnectionString
        {
            get
            {
                return StaticConfig.GetConnectionString("WMSConnectionString");
            }
        }
        #endregion
        public static string Version
        {
            get { return StaticConfig.GetSection("Version").Value.ToString(); }
        }

        #region Exception
        public static string GetExceptionMessage(Exception ex)
        {
            string message = "";
            if (ex.InnerException != null)
            {
                if (ex.InnerException.Message != null)
                {
                    message = ex.InnerException.Message;
                }
            }
            message += "---->" + ex.Message;
            message += "---->" + ex.StackTrace.ToString();
            return message;
        }
        #endregion
        #region UPLOAD DOCUMENT
        public static string RandomNumber(int min, int max)
        {

            Random random = new Random();
            return random.Next(min, max).ToString();
        }
        public static string UploadAttachment(string logoBase64, string fileName, string folderName,string subFolderName,
                                            bool isTemp, string additionalName, bool IsUrlPath = false)
        {
            if (string.IsNullOrEmpty(fileName)) return string.Empty;
            string extension = Path.GetExtension(fileName);
            string base64 = logoBase64.Substring(logoBase64.IndexOf(',') + 1);
            string randomNumber =
                randomNumber = fileName.Replace(".", "");

            randomNumber = fileName.Replace(".", "");
            randomNumber = randomNumber.Replace("select", "-");
            randomNumber = randomNumber.Replace(";", "-");
            randomNumber = randomNumber.Replace("update", "-");
            randomNumber = randomNumber.Replace("drop", "-");
            randomNumber = randomNumber.Replace("delete", "-");
            randomNumber = randomNumber.Replace("insert", "-");


            randomNumber = randomNumber.Replace("{", "-");
            randomNumber = randomNumber.Replace("}", "-");

            randomNumber = randomNumber.Replace("[", "-");
            randomNumber = randomNumber.Replace("]", "-");

            randomNumber = randomNumber.Replace("(", "-");
            randomNumber = randomNumber.Replace(")", "-");

            randomNumber = randomNumber.Replace("@", "-");
            randomNumber = randomNumber.Replace("#", "-");
            randomNumber = randomNumber.Replace("$", "-");
            randomNumber = randomNumber.Replace("%", "-");
            randomNumber = randomNumber.Replace("^", "-");
            randomNumber = randomNumber.Replace("&", "-");
            randomNumber = randomNumber.Replace("*", "-");
            randomNumber = randomNumber.Replace("!", "-");
            randomNumber = randomNumber.Replace("~", "-");
            randomNumber = randomNumber.Replace("`", "-");
            randomNumber = randomNumber.Replace("'", "-");
            randomNumber = randomNumber.Replace("\"", "-");
            randomNumber = randomNumber.Replace(":", "-");
            randomNumber = randomNumber.Replace("?", "-");

            randomNumber = randomNumber.Replace("<", "-");
            randomNumber = randomNumber.Replace(">", "-");
            randomNumber = randomNumber.Replace("+", "-");
            randomNumber = randomNumber.Replace("=", "-");
            randomNumber = randomNumber.Replace("/", "-");
            randomNumber = randomNumber.Replace("_", "-");
            randomNumber = randomNumber.Replace("|", "-");
            randomNumber = randomNumber.Replace("\\", "-");

            randomNumber = randomNumber.Replace(" ", "-");

            randomNumber = randomNumber.Replace("..", "-");
            randomNumber = randomNumber.Replace("--", "-");
            if (randomNumber.Length > 50)
            {
                randomNumber = randomNumber.Substring(0, 49);
            }
            randomNumber = "-" + RandomNumber(100, 999) + "-" + randomNumber;
            base64 = base64.Trim('\0');
            string filePath = "";
            if (isTemp)
            {
                filePath = String.Format("~/Attachment/files/Temp/temp-{0}{1}{2}{3}", additionalName,
                                         DateTime.Now.ToString("yyyyMMddHHmmssfff"), randomNumber, extension);
            }
            else
            {
                filePath = String.Format("~/Attachment/files/{0}", folderName);
                if (!string.IsNullOrEmpty(subFolderName))
                {
                    filePath = String.Format("~/Attachment/files/{0}/{1}", folderName,subFolderName);
                }
                //var dirPath = HttpContext.Current.Server.MapPath(filePath);
                string dirPath = Path.Combine(hostingEnvironment.WebRootPath, filePath).Replace("~/", "/");
                if (!Directory.Exists(dirPath))
                {
                    Directory.CreateDirectory(dirPath);
                }

                filePath = String.Format(filePath + "/attachment-{0}{1}{2}{3}", additionalName,
                                         DateTime.Now.ToString("yyyyMMddHHmmssfff"), randomNumber, extension);
            }
            string path = Path.Combine(hostingEnvironment.WebRootPath, filePath).Replace("~/", "/"); ;
            var bytes = Convert.FromBase64String(base64);
            using (var imageFile = new FileStream(path, FileMode.OpenOrCreate))
            {
                imageFile.Write(bytes, 0, bytes.Length);
                imageFile.Flush();
            }
            filePath = filePath.Replace("~", "");
            if (!IsUrlPath)
            {
                return filePath;
            }
            return filePath;
        }

        #endregion

        #region QRCode
        public static string QRCodeGenerate(string value,string name = "", string fileName = "", string folderName = "",string subFolderName = "",
                                            bool isTemp = false, string additionalName = "", bool IsUrlPath = false)
        {
            using var qrGenerator = new QRCoder.QRCodeGenerator();
            using var qrCode = qrGenerator.CreateQrCode(value, QRCoder.QRCodeGenerator.ECCLevel.Q);
            using var qrCodeImage = new QRCode(qrCode);
            Bitmap QrBitmap = qrCodeImage.GetGraphic(20);
            using var graphics = Graphics.FromImage(QrBitmap);

            var textLines = new List<string>
    {
        folderName.Replace("Master",""),
        string.Format("{0} - {1}","Name",name),
        string.Format("{0} - {1}","Code",value)
    };
            // Add text at the bottom of the QR code
            var font = new Font(FontFamily.GenericSansSerif, 12, FontStyle.Regular);
            var brush = new SolidBrush(Color.Black);
            var format = new StringFormat
            {
                Alignment = StringAlignment.Center,
                LineAlignment = StringAlignment.Far
            };
            var lineHeight = font.GetHeight(graphics);
            var textRect = new Rectangle(0, QrBitmap.Height - 60, QrBitmap.Width, 20);
            foreach (var line in textLines)
            {
                graphics.DrawString(line, font, brush, textRect, format);
                textRect.Offset(0, (int)lineHeight);
            }

            byte[] BitmapArray = BitmapToByteArray(QrBitmap);
            string QrUri = string.Format("data:image/png;base64,{0}", Convert.ToBase64String(BitmapArray));
            return UploadAttachment(QrUri, fileName, folderName,subFolderName, isTemp, additionalName, IsUrlPath); 
        }
        private static byte[] BitmapToByteArray(Bitmap img)
        {
            using (MemoryStream stream = new MemoryStream())
            {
                img.Save(stream, System.Drawing.Imaging.ImageFormat.Png);
                return stream.ToArray();
            }
        }
        #endregion

        public static string GetModelErrorList(ModelStateDictionary ModelState, string objectName)
        {
            return String.Join("\\n", ModelState.Values.SelectMany(v => v.Errors)
                                                           .Select(v => v.ErrorMessage + " " + v.Exception));
           
        }
        public static DateTime GetDate(string value)
        {
            if(string.IsNullOrEmpty(value))
            {
                value = DateTime.Now.ToString(DateFormat);
            }
            string[] validDateFormats =
                       {
                        @"d/M/yyyy", @"d/MM/yyyy",
                        @"dd/M/yyyy", @"dd/MM/yyyy",
                        @"d-M-yyyy", @"d-MM-yyyy",
                        @"dd-M-yyyy", @"dd-MM-yyyy",
                        @"d.MM.yyyy", @"d.MM.yyyy",
                        @"dd.M.yyyy", @"dd.MM.yyyy",
                        @"yyyy-MM-dd",@"yyyy/MM/dd",
                        @"d/M/yyyy hh:mm:ss", @"d/MM/yyyy hh:mm:ss",
                        @"dd/M/yyyy hh:mm:ss", @"dd/MM/yyyy hh:mm:ss",
                        @"d-M-yyyy hh:mm:ss", @"d-MM-yyyy hh:mm:ss",
                        @"dd-M-yyyy hh:mm:ss", @"dd-MM-yyyy hh:mm:ss",
                        @"d.MM.yyyy hh:mm:ss", @"d.MM.yyyy hh:mm:ss",
                        @"dd.M.yyyy hh:mm:ss", @"dd.MM.yyyy hh:mm:ss",
                        @"yyyy-MM-dd hh:mm:ss",@"yyyy/MM/dd hh:mm:ss",
                        @"d/M/yyyy hh:mm:ss tt", @"d/MM/yyyy hh:mm:ss tt",
                        @"dd/M/yyyy hh:mm:ss tt", @"dd/MM/yyyy hh:mm:ss tt",
                        @"d-M-yyyy hh:mm:ss tt", @"d-MM-yyyy hh:mm:ss tt",
                        @"dd-M-yyyy hh:mm:ss tt", @"dd-MM-yyyy hh:mm:ss tt",
                        @"d.MM.yyyy hh:mm:ss tt", @"d.MM.yyyy hh:mm:ss tt",
                        @"dd.M.yyyy hh:mm:ss tt", @"dd.MM.yyyy hh:mm:ss tt",
                        @"yyyy-MM-dd hh:mm:ss tt",@"yyyy/MM/dd hh:mm:ss tt",


                        };
            //ExceptionLog.WriteInfoLog("DateFormate"+value,"Helper","GetDate()");
            return DateTime.ParseExact(value, validDateFormats, System.Globalization.CultureInfo.InvariantCulture, DateTimeStyles.None);
            //return DateTime.ParseExact(value, validDateFormats, null);
        }
    }
}
