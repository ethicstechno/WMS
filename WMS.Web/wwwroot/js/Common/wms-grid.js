/**
 * WMS Unified Server-Side DataGrid & Remote Lookup Helper
 * Provides 300ms debounced search, server-side paging/sorting, and AJAX Select2 lookups.
 */
window.wmsGrid = (function ($) {
    'use strict';

    function debounce(fn, delay) {
        var timer = null;
        return function () {
            var context = this;
            var args = arguments;
            clearTimeout(timer);
            timer = setTimeout(function () {
                fn.apply(context, args);
            }, delay || 300);
        };
    }

    /**
     * Initializes a high-performance server-side DataTable wired to a PagedResult<T> endpoint.
     */
    function initServerSide(options) {
        var tableEl = $(options.selector);
        if (!tableEl.length || !$.fn.DataTable) {
            return null;
        }

        var dt = tableEl.DataTable({
            processing: true,
            serverSide: true,
            deferRender: true,
            stateSave: options.stateSave !== false,
            pageLength: options.pageLength || 25,
            lengthMenu: [[10, 25, 50, 100], [10, 25, 50, 100]],
            order: options.order || [[0, 'desc']],
            ajax: {
                url: options.url,
                type: options.method || 'POST',
                data: function (d) {
                    var sortColIdx = d.order && d.order.length ? d.order[0].column : 0;
                    var sortColName = (d.columns && d.columns[sortColIdx] && d.columns[sortColIdx].data) || 'DocumentDate';
                    var sortDir = d.order && d.order.length ? d.order[0].dir : 'desc';

                    var payload = {
                        draw: d.draw,
                        start: d.start,
                        length: d.length,
                        searchValue: d.search ? d.search.value : '',
                        sortColumn: sortColName,
                        sortDirection: sortDir
                    };

                    if (typeof options.extraData === 'function') {
                        $.extend(payload, options.extraData());
                    }
                    return payload;
                }
            },
            columns: options.columns || [],
            language: {
                processing: '<span class="text-primary"><i class="fa fa-spinner fa-spin"></i> Loading...</span>',
                emptyTable: 'No records found.'
            }
        });

        // Apply 300ms debounce to the DataTables search box
        var filterInput = $(options.selector + '_filter input');
        if (filterInput.length) {
            filterInput.off('keyup.DT input.DT').on('input.wmsDebounce', debounce(function () {
                dt.search(this.value).draw();
            }, 300));
        }

        return dt;
    }

    /**
     * Initializes a Select2 dropdown backed by paginated AJAX search.
     */
    function initRemoteSelect2(selector, url, placeholder) {
        var el = $(selector);
        if (!el.length || !$.fn.select2) {
            return;
        }
        el.select2({
            placeholder: placeholder || 'Search...',
            allowClear: true,
            minimumInputLength: 1,
            ajax: {
                url: url,
                dataType: 'json',
                delay: 300,
                data: function (params) {
                    return {
                        q: params.term || '',
                        page: params.page || 1,
                        pageSize: 20
                    };
                },
                processResults: function (data, params) {
                    params.page = params.page || 1;
                    return {
                        results: data.items || data,
                        pagination: {
                            more: Boolean(data.hasMore)
                        }
                    };
                },
                cache: true
            }
        });
    }

    return {
        initServerSide: initServerSide,
        initRemoteSelect2: initRemoteSelect2
    };
})(jQuery);
