var PalletTransferDetails = null;
var PalletTransferDetailsURL = '';
var PalletTransferEditURL = '';
var PalletTransferDeleteURL = '';
var PalletTransferPalletURL = '';
var PalletTransferLocationURL = '';
var PalletTransferItemURL = '';
var PalletTransferSaveURL = '';
var PalletTransferDetailsDataURL = '';
var CompanyMasterId = 0;
var BranchGodownMasterId = 0;
var CompanyName = '';
var BranchGodownName = '';
var table = null;

var wms = wms || {}
wms.PalletTransfer = (function () {
   
    var init = function () {
       
        var editMode = wms.helper.GetBooleanAttribute('hdnFormMode', 'data-editmode');
        if (editMode && wms.helper.GetNumericValue('hdnHeaderLock') != 0) {
            $("#txtDocumentDate").prop('disabled', true);
            $("#txtFromPalletName").prop('disabled', true);
            $("#txtToPalletName").prop('disabled', true);
            $("#btnScanPallet").prop('disabled', true);
            $("#btnScanToPallet").prop('disabled', true);
            $("#btnSearchDetail").prop('disabled', true);
            $("#txtToLocationName").prop('disabled', true);
            $("#txtItemNameHeader").prop('disabled', true);
            $("#btnScanItemHeader").prop('disabled', true);
            $("#txtBatchNoHeader").prop('disabled', true);
            $("#txtFromLocationName").prop('disabled', true);
            $("#selectAll").prop('disabled', true)
            $(".clsSelect").prop('disabled', true)
            $("#selectAll").iCheck('check');
            $(".clsSelect").iCheck('check');
        } else if (editMode) {
            $("#txtFromPalletName").prop('disabled', true);
            $("#txtDocumentDate").prop('disabled', true);
            $("#btnSearchDetail").prop('disabled', true);
            $("#selectAll").prop('disabled', true)
            $(".clsSelect").prop('disabled', true)
            $("#selectAll").iCheck('check');
            $(".clsSelect").iCheck('check');
            $("#btnScanPallet").prop('disabled', true);
            $("#txtToLocationName").prop('disabled', true);
            $("#txtItemNameHeader").prop('disabled', true);
            $("#btnScanItemHeader").prop('disabled', true);
            $("#txtBatchNoHeader").prop('disabled', true);
            $("#txtFromLocationName").prop('disabled', true);
        }
        $("#txtDocumentDate").prop('disabled', true);
        wms.helper.SetValue('hdnCompanyMasterId', CompanyMasterId);
        wms.helper.SetValue('hdnBranchGodownMasterId', BranchGodownMasterId);
        $(".clscompanyname").html(CompanyName);
        $(".clsbranchname").html(BranchGodownName);
        $("#btnSearch").on('click', function () {
            loadGrid();
        })
        //$("#btnSearchDetail").off('click').on('click', function () {
        //    loadDetailsGrid();
        //})
        loadGrid();
        autoComplete();
        $("#ddlCategory").on('change', function () {
            getDocumentNo();
        })
        $("#txtDocumentDate").on('change', function () {
            getDocumentNo();
        })
        $("#ddlCompany").on('change', function () {
            getDocumentNo();
        })
        getDocumentNo();
        $("#txtDocumentNo").prop('disabled', true);
       
       // $("#txtToLocationName").prop('disabled', true);
        $("#btnPalletTransferSubmit").off('click').on('click', function () {
            wms.PalletTransfer.SaveDetails();
        });
        $("#btnScanPallet").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtFromPalletName', 'frompallet');
        })
        $("#btnScanToPallet").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtToPalletName', 'topallet');
        })
        $("#btnScanFromPalletMain").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtFromPalletNameMain', 'fromPalletMain');
        })
        $("#btnScanToPalletMain").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtToPalletNameMain', 'toPalletMain');
        })
        $("#btnScanFromLocationMain").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtFromLocationNameMain', 'fromLocationMain');
        })
        $("#btnScanToLocationMain").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtToLocationNameMain', 'toLocationMain');
        })
        $("#btnScan").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtItemNameMain', 'item');
        })
        $("#btnScanItemHeader").off('click').on('click', function () {
            $("#livestream_scanner").modal('show');
            wms.PalletTransfer.QrcodeScanner('txtItemNameHeader', 'itemHeader');
        })
        //$("#txtItemNameMain").on('change', function () {
        //    var itemName = $("#txtItemNameMain").val().trim();
        //    itemName.trim().length
        //    var itemCode = itemName.slice(0, 10).trim();
        //    var itemBatch = itemName.substr(10, 40).trim();
        //    if (itemCode.length == 10) {
        //        var param = $.param({ 'itemname': itemCode, 'type': 1, 'batchNo': itemBatch })
        //        wms.ajax.htmlGet(PalletTransferItemURL + "?" + param, function (result) {
        //            var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
        //            $(params).each(function (index, val) {

        //                if ($('td #hdnItemMasterId', this).val() == result[0].itemMasterId &&
        //                    $('td #txtBatchNo', this).val() == itemBatch
        //                ) {
        //                    $('td #chkSelect', this).prop("checked", true);
        //                }
        //            });

        //        })
        //    }
        //})
    }
    var getDocumentNo = function () {
        var editMode = wms.helper.GetBooleanAttribute('hdnFormMode', 'data-editmode');
        if (!editMode) {
            AutoGenerateDocumentNo('PalletTransfer', CompanyMasterId, 0, 'txtDocumentNo', wms.helper.GetString('txtDocumentDate'));
        }
    }
    var dataTable = function (){
    table = $('#dtPalletItemDetails').DataTable({
        "pageLength": 10,
        initComplete: function () {
            this.api().columns().every(function () {
                var that = this;
                $('input', this).on('keyup change clear', function () {
                    if (that.search() !== this.value) {
                        that.search(this.value, true, false).draw();
                    }
                });
            });
        }
    });
    }
    var autoComplete = function () {
        $(".frompalletsearchmain").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'palletName': request.term, 'type': 1, 'Unallocated': 1 })
                wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.palletName,
                            val: item.palletMasterId,
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtFromPalletNameMain', i.item.label);
                wms.helper.SetValue('hdnFromPalletMasterIdMain', i.item.val);
            },
            minLength: 1
        })
        $(".topalletsearchmain").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'palletName': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.palletName,
                            val: item.palletMasterId
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtToPalletNameMain', i.item.label);
                wms.helper.SetValue('hdnToPalletMasterIdMain', i.item.val);
            },
            minLength: 1
        })
        $(".fromlocationsearchmain").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'locationName': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferLocationURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.locationName,
                            val: item.locationMasterId,
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtFromLocationNameMain', i.item.label);
                wms.helper.SetValue('hdnFromLocationMasterIdMain', i.item.val);
            },
            minLength: 1
        })
        $(".tolocationsearchmain").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'locationName': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferLocationURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.locationName,
                            val: item.locationMasterId
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtToLocationNameMain', i.item.label);
                wms.helper.SetValue('hdnToLocationMasterIdMain', i.item.val);
            },
            minLength: 1
        })
        $(".itemsearchmain").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'itemname': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferItemURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.itemName,
                            val: item.itemMasterId,
                            unit: item.unit
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtItemNameMain', i.item.label);
                wms.helper.SetValue('hdnItemMasterIdMain', i.item.val);
            },
            minLength: 1
        })
        $(".frompalletsearch").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var itemmasterid = wms.helper.GetNumericValue('hdnItemMasterIdHeader');
                var batchno = wms.helper.GetString('txtBatchNoHeader');
                var param = $.param({ 'palletName': request.term, 'palletMasterId': 0, 'type': 1, 'dataFlag': 1, 'Unallocated': 1, 'itemmasterid': itemmasterid, 'batchno': batchno })
                wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.palletName,
                            val: item.palletMasterId,
                            locationMasterId: item.locationMasterId,
                            locationName: item.locationName,
                            prevLocationName: item.prevLocationName,
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtFromPalletName', i.item.label);
                wms.helper.SetValue('hdnFromPalletMasterId', i.item.val);
                wms.helper.SetValue('hdnFromLocationMasterId', i.item.locationMasterId);
                wms.helper.SetValue('txtFromLocationName', i.item.locationName);
                wms.helper.SetText('lblPrevLocationName', 'Prev Location: ' + i.item.prevLocationName);
                $("#divDetails").empty();
                loadDetailsGrid();
            },
            minLength: 1
        })
        $(".topalletsearch").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'palletName': request.term, 'type': 1, 'dataFlag': 0 })
                wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.palletName,
                            val: item.palletMasterId,
                            locationMasterId: item.locationMasterId,
                            locationName: item.locationName,
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtToPalletName', i.item.label);
                wms.helper.SetValue('hdnToPalletMasterId', i.item.val);               
                wms.helper.SetValue('hdnToLocationMasterId', i.item.locationMasterId);
                wms.helper.SetValue('txtToLocationName', i.item.locationName);               
                if (i.item.locationMasterId > 0) {
                    $("#txtToLocationName").prop('disabled', true);
                }
                else {
                    $("#txtToLocationName").prop('disabled', false);
                }
            },
            change: function (e, i) {
                if (i.item == null) {
                    wms.helper.SetValue('txtToPalletName', "");
                    wms.helper.SetValue('hdnToPalletMasterId', 0);                    
                    wms.helper.SetValue('hdnToLocationMasterId', 0);
                    wms.helper.SetValue('txtToLocationName', "");  
                    $("#txtToLocationName").prop('disabled', false);
                }
                else {
                    wms.helper.SetValue('txtToPalletName', i.item.label);
                    wms.helper.SetValue('hdnToPalletMasterId', i.item.val);
                    wms.helper.SetValue('hdnToLocationMasterId', i.item.locationMasterId);
                    wms.helper.SetValue('txtToLocationName', i.item.locationName);
                    if (i.item.locationMasterId > 0) {
                        $("#txtToLocationName").prop('disabled', true);
                    }
                    else {
                        $("#txtToLocationName").prop('disabled', false);
                    }
                }
            },
            minLength: 1
        })
        $(".tolocationsearch").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'locationName': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferLocationURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.locationName,
                            val: item.locationMasterId,
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                wms.helper.SetValue('txtToLocationName', i.item.label);
                wms.helper.SetValue('hdnToLocationMasterId', i.item.val);
            },
            change: function (e, i) {
                if (i.item == null) {
                    wms.helper.SetValue('txtToLocationName',"");
                    wms.helper.SetValue('hdnToLocationMasterId',0);
                } else {
                    wms.helper.SetValue('txtToLocationName', i.item.label);
                    wms.helper.SetValue('hdnToLocationMasterId', i.item.val);
                }
            },
            minLength: 1
        })
        $(".itemsearch").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'itemname': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferItemURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.itemName,
                            val: item.itemMasterId,
                            unit: item.unit
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                var selectedId = this.id.split('_')[1];
                //wms.helper.SetValue('txtItemname_' + selectedId, i.item.label);
                //wms.helper.SetValue('hdnItemMasterId_' + selectedId, i.item.val);
                //wms.helper.SetValue('txtUnit_' + selectedId, i.item.unit);
                var selecteditemmasterid = i.item.val;
                var itemmatchstatus = false;
                var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
                $(params).each(function (index, val) {
                   
                    if ($('td #hdnItemMasterId', this).val() == selecteditemmasterid) {
                        $('td #chkSelect', this).iCheck('check');
                        itemmatchstatus = true;
                        return false;
                    }
                });
                if (itemmatchstatus) {
                    $("#txtItemNameMain").val('');
                }
            },
            minLength: 1
        });
        $(".itemheadersearch").autocomplete({
            maxShowItems: 10,
            source: function (request, response) {
                var param = $.param({ 'itemname': request.term, 'type': 1 })
                wms.ajax.jsonGet(PalletTransferItemURL + "?" + param, function (result) {
                    response($.map(result, function (item) {
                        return {
                            label: item.itemName,
                            val: item.itemMasterId
                        };
                    }))
                }, function (error) { })
            },
            select: function (e, i) {
                var selectedId = this.id.split('_')[1];
                wms.helper.SetValue('txtItemNameHeader', i.item.label);
                wms.helper.SetValue('hdnItemMasterIdHeader', i.item.val);
               
            },
            change: function (e, i) {
                if (i.item == null) {
                    $("#hdnItemMasterIdHeader").val("0");
                    $("#txtItemNameHeader").val("");
                } else {
                    $("#hdnItemMasterIdHeader").val(i.item.val);
                    $("#txtItemNameHeader").val(i.item.label);
                }
            },
            minLength: 1
        });
    }
    var loadGrid = function () {
        setIds();
        var param = $.param({
            "formdate": wms.helper.GetString('txtFromDate'),
            "todate": wms.helper.GetString('txtToDate'),
            "fromPalletMasterId": wms.helper.GetString('hdnFromPalletMasterIdMain'),
            "toPalletMasterId": wms.helper.GetString('hdnToPalletMasterIdMain'),
            "fromLocationMasterId": wms.helper.GetString('hdnFromLocationMasterIdMain'),
            "toLocationMasterId": wms.helper.GetString('hdnToLocationMasterIdMain'),
            "itemMasterId": wms.helper.GetString('hdnItemMasterIdMain')
        })

        PalletTransferDetails = $("#tblPalletTransfer").DataTable({
            "processing": true, // for show progress bar
            "bDestroy": true,
            "serverSide": false, // for process server side
            "filter": true, // this is for disable filter (search box)
            "orderMulti": false, // for disable multiple column at once
            "pageLength": 10,
            //"scrollX": true,
            responsive: true,
            order: [[0, 'desc']],
            "ajax": {
                "url": PalletTransferDetailsURL + "?" + param,
                "type": "get",
                "datatype": "json",
                "dataSrc": function (json) {
                    return json;
                }
            },
            "language": {
                "emptyTable": wms.helper.DataNotFound()
            },
            'drawCallback': function () {
                commonfunction();
            },
            "footerCallback": function (row, data, start, end, display) {
                var api = this.api(), data;

                // converting to interger to find total
                var intVal = function (i) {
                    return typeof i === 'string' ?
                        i.replace(/[\$,]/g, '') * 1 :
                        typeof i === 'number' ?
                            i : 0;
                };

                // computing column Total of the complete result 

                var totalQuantity = api
                    .column(6)
                    .data()
                    .reduce(function (a, b) {
                        return intVal(a) + intVal(b);
                    }, 0);

                // Update footer by showing the total with the reference of the column index 
                $(api.column(0).footer()).html('Total');
                $(api.column(6).footer()).html(parseFloat(totalQuantity).toFixed(3));

            },
            "columns": [
                { "data": "documentNo", "name": "documentNo", "autoWidth": true },
                { "data": "documentDate", "name": "documentDate", "autoWidth": true },
                { "data": "fromPalletName", "name": "fromPalletName", "autoWidth": true },
                { "data": "toPalletName", "name": "toPalletName", "autoWidth": true },
                { "data": "fromLocationName", "name": "fromLocationName", "autoWidth": true },
                { "data": "toLocationName", "name": "toLocationName", "autoWidth": true },
                { "data": "totalQuantity", "name": "totalQuantity", "width": "50px", "className": "numeric" },
                /* { "data": "itemName", "name": "itemName", "autoWidth": true },*/
                {
                    "className": "text-center",
                    "orderable": false,
                    "render": function (data, type, full, meta) { return '<div><a class="btn btn-sm btn-info allowEdit" href="' + PalletTransferEditURL + '/' + full.palletTransferId + '"><i class="fa fa-pencil-square-o"></i></a></div>'; }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    data: null,
                    render: function (data, type, row) {
                        if (row.usedQuantity == 0)
                            return "<div><a href='#' class='btn  btn-sm btn-danger allowDelete' onclick=wms.PalletTransfer.DeleteData('" + row.palletTransferId + "'); ><i class='fa fa-ban'></i></a></div>";
                        else
                            return "<div><a href='#' style='background-color: #dd9188;pointer-events: none;'  class='btn  btn-sm btn-danger allowDelete' onclick=wms.PalletTransfer.DeleteData('" + row.palletTransferId + "'); ><i class='fa fa-ban'></i></a></div>";
                    }
                }
            ]
        });
    }

    var loadDetailsGrid = function () {
        setIds();
        if (wms.helper.GetNumericValue('hdnFromPalletMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter From Pallet");
            return;
        }
        var param = $.param({
            "palletMasterId": wms.helper.GetString('hdnFromPalletMasterId'),
            "itemname": wms.helper.GetString('txtItemNameHeader'),
            "batchno": wms.helper.GetString('txtBatchNoHeader'),
        })
        wms.ajax.htmlGet(PalletTransferDetailsDataURL + "?" + param, function (response) {

            $("#divDetails").empty();
           
            $("#divDetails").append(response);
            dataTable();
            //$('#dtPalletItemDetails').dataTable({ "sPaginationType": "full_numbers" });
            //$('#selectAll').iCheck('check');
            //$('#selectAll').iCheck('uncheck');
            var tr = $('#dtPalletItemDetails').DataTable().row(':first').nodes().to$();
            if (tr != '') {
                $("#txtFromPalletName").prop('disabled', true);
                $("#txtFromLocationName").prop('disabled', true);
                $("#txtItemNameHeader").prop('disabled', true);
                $("#btnScanItemHeader").prop('disabled', true);
                $("#txtBatchNoHeader").prop('disabled', true);
            }
            $('#dtPalletItemDetails').find('input[type="checkbox"], input[type="radio"]').iCheck({
                checkboxClass: "icheckbox_minimal-blue",
                radioClass: "iradio_minimal-blue"
            });
            $(".clsSelect").on('ifChanged', function (event) {
                var tr = $(this).closest('tr')[0];
                var chk = $(tr).find('td').find('.clsSelect').is(":checked");
                if (chk) {
                    $(tr).find('.quantity').val($(tr).find('.hdnQuantity').val());
                }
                else {
                    $(tr).find('.quantity').val(0);
                }
            });
            $("#selectAll").on('ifChanged', function (event) {
                var selected = $("#selectAll").prop("checked");
                var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
                if (selected) {
                    $(params).each(function (index, val) {
                        $('td #chkSelect', this).iCheck('check');
                        $(this).find('.quantity').val($(this).find('.hdnQuantity').val());

                    });
                } else {
                    $(params).each(function (index, val) {
                        $('td #chkSelect', this).iCheck('uncheck');
                        $(this).find('.quantity').val(0);
                    });
                }
            });
        }, function (error) {
            wms.dialog.ShowToaster(DialogType.Error, error);
        })


    }
    var setIds = function () {

        if (wms.helper.GetString('txtFromPalletNameMain') == '') {
            wms.helper.SetValue('hdnFromPalletMasterIdMain', 0);
        }
        if (wms.helper.GetString('txtToPalletNameMain') == '') {
            wms.helper.SetValue('hdnToPalletMasterIdMain', 0);
        }
        if (wms.helper.GetString('txtFromLocationNameMain') == '') {
            wms.helper.SetValue('hdnFromLocationMasterIdMain', 0);
        }
        if (wms.helper.GetString('txtToLocationNameMain') == '') {
            wms.helper.SetValue('hdnToLocationMasterIdMain', 0);
        }
        if (wms.helper.GetString('txtItemNameMain') == '') {
            wms.helper.SetValue('hdnItemMasterIdMain', 0);
        }
        if (wms.helper.GetString('txtFromPalletName') == '') {
            wms.helper.SetValue('hdnFromPalletMasterId', 0);
        }
        if (wms.helper.GetString('txtToPalletName') == '') {
            wms.helper.SetValue('hdnToPalletMasterId', 0);
        }
        if (wms.helper.GetString('txtFromLocationName') == '') {
            wms.helper.SetValue('hdnFromLocationMasterId', 0);
        }
        if (wms.helper.GetString('txtToLocationName') == '') {
            wms.helper.SetValue('hdnToLocationMasterId', 0);
        }

    }

    var saveDetails = function () {
        setIds();
        var palletTransferDetails = [];

        if (wms.helper.GetNumericValue('hdnCompanyMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Company Name not found. Please reload the form and try again.");
            return;
        }
        if (wms.helper.GetNumericValue('hdnBranchGodownMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Branch Name not found. Please reload the form and try again.");
            return;
        }

        if (wms.helper.GetNumericValue('txtDocumentNo') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter Document No");
            return;
        }
        if (wms.helper.GetString('txtDocumentDate').trim() == "") {
            wms.dialog.ShowToaster(DialogType.Error, "Please Select Document Date");
            return;
        }
        if (wms.helper.GetNumericValue('hdnFromPalletMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter From Pallet");
            return;
        }
        if (wms.helper.GetNumericValue('hdnFromLocationMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter FromLocation");
            return;
        }
        if (wms.helper.GetNumericValue('hdnToPalletMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter To Pallet");
            return;
        }
        if (wms.helper.GetNumericValue('hdnToLocationMasterId') == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter ToLocation");
            return;
        }


        if (wms.helper.GetNumericValue('hdnFromPalletMasterId') == wms.helper.GetNumericValue('hdnToPalletMasterId')) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Enter Another To Pallet");
            return;
        }
        var isValidRow = true;
        var rowMessage = [];
        var count = 0
        var qtycount = 0
        var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
        $(params).each(function (index, val) {
            if ($('td #chkSelect', this).is(":checked")) {
                count = count + 1
                qtycount += parseFloat($('td #txtQuantity', this).val());
                if (parseFloat($('td #txtQuantity', this).val()) == 0 && parseFloat($('td #hdnPalletTransferDetailsId', this).val()) == 0) {
                    isValidRow = false;
                    rowMessage.push('Please enter a quantity greater than 0 At th Row ' + (parseFloat($(val).attr('id')) + 1));
                    return;
                }
                if ($('td #hdnPalletTransferDetailsId', this).val() == 0 &&
                    (parseFloat($('td #txtPendingQuantity', this).text()) < parseFloat($('td #txtQuantity', this).val()))) {
                    isValidRow = false;
                    rowMessage.push('Please enter a quantity less greater than pending quantity At th Row ' + (parseFloat($(val).attr('id')) + 1));
                    return;
                }
                if (parseFloat($('td #hdnPalletTransferDetailsId', this).val()) > 0 &&
                    (parseFloat($('td #hdnPreQuantity', this).val()) + parseFloat($('td #hdnPreDocumentPendingQuantity', this).val())) < parseFloat($('td #txtQuantity', this).val())
                ) {
                    isValidRow = false;
                    rowMessage.push('Please enter a quantity less greater than pending quantity At th Row ' + (parseFloat($(val).attr('id')) + 1));
                    return;
                }
                if (parseFloat($('td #hdnPalletTransferDetailsId', this).val()) > 0 &&
                    parseFloat($('td #hdnUsedQuantity', this).val()) > parseFloat($('td #txtQuantity', this).val())) {
                    isValidRow = false;
                    rowMessage.push('Please enter a quantity greater than used quantity At th Row ' + (parseFloat($(val).attr('id')) + 1));
                    return;
                }
            }
            if (!isValidRow) {
                return;
            }

        });
        if (!isValidRow) {
            wms.dialog.ShowToaster(DialogType.Error, rowMessage.join(','));
            return;
        }

        var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
        $(params).each(function (index, val) {
            if ($('td #chkSelect', this).is(":checked")) {
                palletTransferDetails.push({
                    Select: $('td #chkSelect', this).is(":checked"),
                    PalletTransferDetailsId: $('td #hdnPalletTransferDetailsId', this).val(),
                    PalletTransferId: wms.helper.GetNumericValue('hdnPalletTransferId'),
                    DocumentDetailsId: $('td #hdnDocumentDetailsId', this).val(),
                    DocumentType: $('td #hdnDocumentType', this).val(),
                    PendingQuantity: $('td #txtPendingQuantity', this).text(),
                    ReferanceBatchDetailsStockId: $('td #hdnReferanceBatchDetailsStockId', this).val(),
                    ReferanceType: $('td #hdnReferanceType', this).val(),
                    ItemName: $('td #txtItemname', this).val(),
                    ItemMasterId: $('td #hdnItemMasterId', this).val(),
                    Quantity: $('#chkSelect', this).is(":checked") == true ? $('td #txtQuantity', this).val() : 0,
                    PreQuantity: $('td #hdnPreQuantity', this).val(),
                    Unit: $('td #txtUnit', this).text().trim(),
                    BatchNo: $('td #txtBatchNo', this).text().trim(),
                    Remarks: $('td #txtRemarks', this).val(),
                    DivisionMasterId: $('td #hdnDivisionMasterId', this).val()
                })
            }
        })
        if (palletTransferDetails.length == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Select Atleast one Item");
            return;
        }
        if (count == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Select Atleast one Item");
            return;
        }
        if (qtycount == 0) {
            wms.dialog.ShowToaster(DialogType.Error, "Please Select Atleast one Item having quantity greater than 0");
            return;
        }
        var palletTransfer =
        {
            PalletTransferId: wms.helper.GetNumericValue('hdnPalletTransferId'),
            GodownMasterId: wms.helper.GetNumericValue('hdnGodownMasterId'),
            FromPalletMasterId: wms.helper.GetNumericValue('hdnFromPalletMasterId'),
            ToPalletMasterId: wms.helper.GetNumericValue('hdnToPalletMasterId'),
            FromLocationMasterId: wms.helper.GetNumericValue('hdnFromLocationMasterId'),
            ToLocationMasterId: wms.helper.GetNumericValue('hdnToLocationMasterId'),
            DocumentNo: wms.helper.GetNumericValue('txtDocumentNo'),
            DocumentDate: wms.helper.GetString('txtDocumentDate'),
            ItemTransferDetails: palletTransferDetails,

        };
        wms.ajax.jsonPost(PalletTransferSaveURL, { 'model': palletTransfer },
            function (response) {
                if (response.code == 200) {
                    wms.dialog.ShowToaster(DialogType.Success, response.message);
                    window.location.href = "/PalletTransfer";
                } else if (response.code == 500 && response.error != null) {
                    wms.dialog.ShowToaster(DialogType.Error, response.error.message);
                }
                else {
                    wms.dialog.ShowToaster(DialogType.Error, response.message);
                }
            },
            function (error) {

                wms.dialog.ShowToaster(DialogType.Error, error.responseText);

            })
    }
    ////////////////////////////////// Scanner code start
    var qrStopCodeScanner = function () {
        if (qrCode.isScanning) {
            qrCode.stop().then(ingnore => {
                clearInterval(intervalId);
            }).catch(err => console.log(err));
        }
    }
    var qrcodeScanner = function (dynamicID, bind) {
        deviceId = 0;
        if (qrCode.isScanning) {
            qrCode.stop().then(ingnore => {
            }).catch(err => console.log(err));
        }
        Html5Qrcode.getCameras()
            .then(devices => {
                if (devices && devices.length) {

                    if (deviceId == 0 && devices.length > 1) {
                        deviceId = devices.length - 1;
                    }
                    else {
                        deviceId = 0;
                    }
                    setID = dynamicID;
                    bindevent = bind;
                    qrCode.start({ deviceId: { exact: devices[deviceId].id } }, config, qrCodeSuccessCallback);
                    intervalId = setInterval(() => {
                        if (counter === 0) {
                            wms.PalletTransfer.QRStopCodeScanner();
                        }
                        else {
                            counter--;
                        }
                    }, 8000);
                }
            })
            .catch(err => {
            });
    }
    var onScanSuccess = function (decodedText, decodedResult) {
        // handle the scanned code as you like, for example:
        $("#livestreamscanner").modal('hide');
        if (bindevent === 'frompallet') {
            var itemmasterid = wms.helper.GetNumericValue('hdnItemMasterIdHeader');
            var batchno = wms.helper.GetString('txtBatchNoHeader');
            var param = $.param({ 'palletName': decodedText, 'palletMasterId': 0, 'type': 1, 'dataFlag': 1, 'Unallocated': 1, 'itemmasterid': itemmasterid, 'batchno': batchno })
            wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('txtFromPalletName', result[0].palletName);
                    wms.helper.SetValue('hdnFromPalletMasterId', result[0].palletMasterId);
                    wms.helper.SetValue('hdnFromLocationMasterId', result[0].locationMasterId);
                    wms.helper.SetValue('txtFromLocationName', result[0].locationName);
                    wms.helper.SetText('lblPrevLocationName', 'Prev Location: ' + result[0].prevLocationName);
                    $("#divDetails").empty();
                    loadDetailsGrid();
                }
                else {
                    wms.helper.SetValue('txtFromPalletName', '');
                    wms.helper.SetValue('hdnFromPalletMasterId', 0);
                    wms.helper.SetValue('txtFromLocationName', '');
                    wms.helper.SetValue('hdnFromLocationMasterId', 0);
                    wms.helper.SetText('lblPrevLocationName', '');
                    $("#divDetails").empty();
                }
            }, function (error) { })
        }
        else if (bindevent === 'topallet') {
            var param = $.param({ 'palletName': decodedText, 'type': 1, 'dataFlag': 0 })
            wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('hdnToPalletMasterId', result[0].palletMasterId);
                    wms.helper.SetValue('txtToPalletName', result[0].palletName);
                    //if (result[0].locationMasterId == 0) {
                    //    wms.helper.SetValue('hdnToLocationMasterId', wms.helper.GetNumericValue('hdnFromLocationMasterId'));
                    //    wms.helper.SetValue('txtToLocationName', wms.helper.GetString('txtFromLocationName'));
                    //}
                    //else {
                        wms.helper.SetValue('txtToLocationName', result[0].locationName);
                        wms.helper.SetValue('hdnToLocationMasterId', result[0].locationMasterId);
                    //}
                    if (result[0].locationMasterId > 0) {
                        $("#txtToLocationName").prop('disabled', true);
                    }
                    else {
                        $("#txtToLocationName").prop('disabled', false);
                    }

                }
                else {
                    wms.helper.SetValue('txtToLocationName', '');
                    wms.helper.SetValue('hdnToLocationMasterId', 0);
                    wms.helper.SetValue('hdnToPalletMasterId', 0);
                    wms.helper.SetValue('txtToPalletName', '');
                    $("#txtToLocationName").prop('disabled', false);
                }

            }, function (error) { })
        }
        else if (bindevent === 'fromPalletMain') {
            var param = $.param({ 'palletName': decodedText, 'type': 1 })
            wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('txtFromPalletNameMain', result[0].palletName);
                    wms.helper.SetValue('hdnFromPalletMasterIdMain', result[0].palletMasterId);
                }
                else {
                    wms.helper.SetValue('txtFromPalletNameMain', '');
                    wms.helper.SetValue('hdnFromPalletMasterIdMain', 0);
                }

            }, function (error) { })
        }
        else if (bindevent === 'toPalletMain') {
            var param = $.param({ 'palletName': decodedText, 'type': 1 })
            wms.ajax.jsonGet(PalletTransferPalletURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('txtToPalletNameMain', result[0].palletName);
                    wms.helper.SetValue('hdnToPalletMasterIdMain', result[0].palletMasterId);
                }
                else {
                    wms.helper.SetValue('txtToPalletNameMain', '');
                    wms.helper.SetValue('hdnToPalletMasterIdMain', 0);
                }

            }, function (error) { })
        }
        else if (bindevent === 'fromLocationMain') {
            var param = $.param({ 'locationName': decodedText, 'type': 1 })
            wms.ajax.jsonGet(PalletTransferLocationURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('txtFromLocationNameMain', result[0].locationName);
                    wms.helper.SetValue('hdnFromLocationMasterIdMain', result[0].locationMasterId);
                }
                else {
                    wms.helper.SetValue('txtFromLocationNameMain', '');
                    wms.helper.SetValue('hdnFromLocationMasterIdMain', 0);
                }

            }, function (error) { })
        }
        else if (bindevent === 'toLocationMain') {
            var param = $.param({ 'locationName': decodedText, 'type': 1 })
            wms.ajax.jsonGet(PalletTransferLocationURL + "?" + param, function (result) {
                if (result.length > 0) {
                    wms.helper.SetValue('txtToLocationNameMain', result[0].locationName);
                    wms.helper.SetValue('hdnToLocationMasterIdMain', result[0].locationMasterId);
                }
                else {
                    wms.helper.SetValue('txtToLocationNameMain', '');
                    wms.helper.SetValue('hdnToLocationMasterIdMain', 0);
                }

            }, function (error) { })
        }
        else if (bindevent === 'itemHeader') {
            var itemName = decodedText;
            itemName.trim().length
            var itemCode = itemName.slice(0, 10).trim();
            var itemBatch = itemName.substr(10, 40).trim();
            if (itemCode.length == 10) {
                var param = $.param({ 'itemname': itemCode, 'type': 1 })
                wms.ajax.htmlGet(PalletTransferItemURL + "?" + param, function (result) {
                    if (result.length > 0) {
                        wms.helper.SetValue('txtItemNameHeader', result[0].itemName);
                        wms.helper.SetValue('hdnItemMasterIdHeader', result[0].itemMasterId);
                        wms.helper.SetValue('txtBatchNoHeader', itemBatch);
                    }
                    else {
                        wms.helper.SetValue('txtItemNameHeader', '');
                        wms.helper.SetValue('hdnItemMasterIdHeader',0);
                        wms.helper.SetValue('txtBatchNoHeader', '');
                    }

                })
            }
        }
        else if (bindevent === 'item') {

            var itemName = decodedText;
            itemName.trim().length
            var itemCode = itemName.slice(0, 10).trim();
            var itemBatch = itemName.substr(10, 40).trim();
            if (itemCode.length == 10) {
                var param = $.param({ 'itemname': itemCode, 'type': 1 })
                wms.ajax.htmlGet(PalletTransferItemURL + "?" + param, function (result) {
                    var params = $('#dtPalletItemDetails').DataTable().$('input[type="checkbox"]').closest('tr');
                    $(params).each(function (index, val) {

                        if ($('td #hdnItemMasterId', this).val() == result[0].itemMasterId &&
                            $('td #txtBatchNo', this).text().trim() == itemBatch
                        ) {
                            $('td #chkSelect', this).prop("checked", true);
                        }
                    });

                })
            }
        }
    }
    const qrCodeSuccessCallback = (decodedText, decodeResult) => {
        //add set qr code text 
        $("#" + setID).val(decodedText)
        wms.PalletTransfer.QRStopCodeScanner();

        onScanSuccess(decodedText, decodeResult)
        /*   qrCode.stop()
        .then(ingnore => {
                       
            clearInterval(intervalId);
        })
        .catch(err => {
        });
        */
    }
    ////////////////////////////////// Scanner code end
    var deleteData = function (id) {
        swal({
            title: "Are you sure?",
            text: "Are you sure want to in Delete this PalletTransfer?",
            type: "warning",
            showCancelButton: true,
            confirmButtonClass: "btn-danger",
            confirmButtonText: "Yes, Delete it!",
            closeOnConfirm: false
        },
            function () {
                wms.ajax.jsonGet(PalletTransferDeleteURL + "?id=" + id, function (response) {
                    if (response.code == "200") {
                        swal({
                            title: "Completed!",
                            text: response.message,
                            type: "success"
                        },
                            function () {
                                PalletTransferDetails.ajax.reload();
                            });
                    }
                    else {
                        wms.dialog.ShowToaster(DialogType.Error, response.message);
                    }

                }, function (error) {
                    wms.dialog.ShowToaster(DialogType.Error, error);
                })
            });
    }

    return {
        Init: init,
        DeleteData: deleteData,
        AutoComplete: autoComplete,
        SaveDetails: saveDetails,
        QrcodeScanner: qrcodeScanner,
        QRStopCodeScanner: qrStopCodeScanner,
    }

}())