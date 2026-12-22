namespace WMS.Model.Common
{
    /// <summary>
    /// Standard paginated response wrapper for APIs and DataTables server-side processing.
    /// </summary>
    public class PagedResult<T>
    {
        public int Draw { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int RecordsTotal { get; set; }
        public int RecordsFiltered { get; set; }
        public IReadOnlyList<T> Data { get; set; } = Array.Empty<T>();

        public int TotalPages => PageSize > 0 ? (int)Math.Ceiling((double)RecordsFiltered / PageSize) : 0;
    }
}
