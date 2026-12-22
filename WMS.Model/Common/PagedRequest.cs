namespace WMS.Model.Common
{
    /// <summary>
    /// Standard server-side pagination, search, and sorting request compatible with DataTables.
    /// </summary>
    public class PagedRequest
    {
        private const int MaxPageSize = 200;
        private int _pageSize = 25;

        public int Draw { get; set; } = 1;
        public int PageNumber { get; set; } = 1;

        public int PageSize
        {
            get => _pageSize;
            set => _pageSize = value <= 0 ? 25 : (value > MaxPageSize ? MaxPageSize : value);
        }

        public string? SearchText { get; set; }
        public string SortColumn { get; set; } = "DocumentDate";
        public string SortDirection { get; set; } = "DESC";

        /// <summary>
        /// Builds a PagedRequest from DataTables query/form parameters (start, length, search, order).
        /// </summary>
        public static PagedRequest FromDataTables(int draw, int start, int length, string? searchValue, string? sortColumn, string? sortDirection)
        {
            int size = length <= 0 ? 25 : (length > MaxPageSize ? MaxPageSize : length);
            int page = (start / size) + 1;
            string dir = string.Equals(sortDirection, "asc", StringComparison.OrdinalIgnoreCase) ? "ASC" : "DESC";

            return new PagedRequest
            {
                Draw = draw,
                PageNumber = page,
                PageSize = size,
                SearchText = string.IsNullOrWhiteSpace(searchValue) ? null : searchValue.Trim(),
                SortColumn = string.IsNullOrWhiteSpace(sortColumn) ? "DocumentDate" : sortColumn.Trim(),
                SortDirection = dir
            };
        }
    }
}
