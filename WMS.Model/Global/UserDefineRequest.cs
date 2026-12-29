namespace WMS.Model.Global
{
    public class UserDefineRequest
    {
        public decimal ReferenceFormId { get; set; }
        public decimal ReferenceId { get; set; }
        public string Actions { get; set; } = string.Empty;
        public decimal UserMasterId { get; set; }
        public string EntryVersion { get; set; } = string.Empty;
        public string CreatedDeviceId { get; set; } = string.Empty;
    }
}
