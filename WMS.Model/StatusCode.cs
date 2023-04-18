using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model
{
    public class StatusCode
    {
        public int Code { get; set; }
        public object Data { get; set; }
        public string Message { get; set; }
        public Error Error { get; set; }

        public StatusCode()
        {
            Error = new Error();
        }
    }
    public class Error
    {
        public string Code { get; set; }
        public string Message { get; set; }
        public string Origin { get; set; }
    }
}
