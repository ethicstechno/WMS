using Microsoft.AspNetCore.Mvc.ModelBinding;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Helper
{
    public static class ExtensionHelper
    {
        public static string ToString(this object obj)
        {
            return Convert.ToString(obj).Trim();
        }


        public static byte ToByte(this object obj)
        {
            byte result;
            try
            {
                byte num;
                byte.TryParse(obj.ToString(), out num);
                result = num;
            }
            catch
            {
                result = 0;
            }
            return result;
        }

        public static short ToShort(this object obj)
        {
            short result;
            try
            {
                result = Convert.ToInt16(obj);
            }
            catch
            {
                result = 0;
            }
            return result;
        }

        public static int ToInt(this object obj)
        {
            int result;
            try
            {
                result = Convert.ToInt32(obj);
            }
            catch
            {
                result = 0;
            }
            return result;
        }

        public static long ToLong(this object obj)
        {
            long result;
            try
            {
                result = Convert.ToInt64(obj);
            }
            catch
            {
                result = 0L;
            }
            return result;
        }

        public static decimal ToDecimal(this object obj)
        {
            decimal result;
            try
            {
                result = Convert.ToDecimal(obj);
            }
            catch (Exception)
            {
                result = 0m;
            }
            return result;
        }

        public static double ToDouble(this object obj)
        {
            double result;
            try
            {
                result = Convert.ToDouble(obj);
            }
            catch (Exception)
            {
                result = 0.0;
            }
            return result;
        }

        public static float ToFloat(this object obj)
        {
            float result;
            try
            {
                float num;
                float.TryParse(obj.ToString(), out num);
                result = num;
            }
            catch (Exception)
            {
                result = 0f;
            }
            return result;
        }

        public static bool ToBool(this object obj)
        {
            bool result;
            try
            {
                result = Convert.ToBoolean(obj);
            }
            catch (Exception)
            {
                result = false;
            }
            return result;
        }

        public static DateTime ConvertToDateTime(this object obj)
        {
            DateTime result;
            try
            {
                if (DateTime.TryParse((obj ?? "").ToString(), out result))
                {
                    return result;
                }
                else
                {
                    return DateTime.Now;
                }
            }
            catch (Exception)
            {
                result = DateTime.Now;
            }
            return result;
        }
        public static string ToDateYYYYMMDD(this string obj)
        {
            DateTime result;

            if (DateTime.TryParse((obj ?? "").ToString(), out result))
            {
                return result.ToString("yyyy-MM-dd");
            }
            else
            {
                return DateTime.Now.ToString("yyyy-MM-dd");
            }
        }
        public static string GetModelStateError<T>(this ModelStateDictionary modelState)
        {
            var error = new List<string>();
            Type myType = typeof(T);
            PropertyInfo[] propInfo = myType.GetProperties();
            foreach (PropertyInfo prop in propInfo)
            {
                if (modelState[prop.Name] != null && modelState[prop.Name].ValidationState.ToString().ToLower() == "InValid".ToLower())
                {
                    error.Add(modelState[prop.Name].Errors.Select(x => x.ErrorMessage).First().ToString());
                }
            }
            return  string.Join("\\n", error);
        }
        public static bool IsNumeric(this string s)
        {
            foreach (char c in s)
            {
                if (!char.IsDigit(c) && c != '.')
                {
                    return false;
                }
            }

            return true;
        }
        public static T ToEnumValue<T>(this string value)
        {
            return (T)Enum.Parse(typeof(T), value, true);
        }
       
    }
}
