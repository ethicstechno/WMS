using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Global
{
    public class DeleteValidationModel
    {
        public string TableName { get; set; }
        public string IgnoreTablelist { get; set; }
        public decimal ReferenceId { get; set; }

        public void GetView(string tableName,string ignoreTablelist,decimal referenceId)
        {
            this.TableName = tableName;
            this.IgnoreTablelist = ignoreTablelist;
            this.ReferenceId = referenceId;
        }

    }
}
