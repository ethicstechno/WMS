var PalletDetails = null;
var PalletDetailsURL = '';
var PalletEditURL = '';
var PalletDeleteURL = '';
var GodownDropDownURL = '';
var wms = wms || {}
wms.PalletMaster = (function () {
    var init = function () {
        loadGridData();
        if (wms.helper.GetString('PalletCode') != "") {
            wms.helper.SetAttribute('PalletCode', 'readonly', 'readonly')
        }
    }
    var deleteData = function (id) {
        swal({
            title: "Are you sure?",
            text: "Are you sure, you want to in Delete this Pallet?",
            type: "warning",
            showCancelButton: true,
            confirmButtonClass: "btn-danger",
            confirmButtonText: "Yes, Delete it!",
            closeOnConfirm: false
        },
            function () {
                wms.ajax.jsonGet(PalletDeleteURL + "?id=" + id, function (response) {
                    if (response.code == "200") {
                        swal({
                            title: "Completed!",
                            text: response.message,
                            type: "success"
                        },
                            function () {
                                PalletDetails.ajax.reload();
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
    var loadGridData = function () {
        PalletDetails = $("#tblPalletMaster").DataTable({
            "processing": true, // for show progress bar
            "bDestroy": true,
            "serverSide": false, // for process server side
            "filter": true, // this is for disable filter (search box)
            "orderMulti": false, // for disable multiple column at once
            "pageLength": 10,
            //"scrollX": true,
            responsive: true,
            "ajax": {
                "url": PalletDetailsURL,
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
            "columns": [
                {
                    "className": "text-center",
                    "orderable": false,
                    "autoWidth":"70px",
                    "render": function (data, type, full, meta) {
                        if (full.qrCodeUrl) {
                            return '<a  href="' + full.qrCodeUrl + '" onclick="printImage(this); return false;"><img src="' + full.qrCodeUrl + '" style="max-width: 33px;"></img></a>';
                        }
                        return '';
                    }
                },
                { "data": "palletCode", "name": "palletCode", "autoWidth": true },
                { "data": "palletName", "name": "palletName", "autoWidth": true },
                {
                    "className": "text-center",
                    "render": function (data, type, full) {
                        return wms.helper.ActiveInActiveIcon(full.deActivated);
                    }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    "render": function (data, type, full, meta) { return '<a class="btn btn-sm btn-info allowEdit" href="' + PalletEditURL + '/' + full.palletMasterId + '"><i class="fa fa-pencil-square-o"></i></a>'; }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    data: null,
                    render: function (data, type, row) {
                        return "<a href='#' class='btn  btn-sm btn-danger allowDelete' onclick=wms.PalletMaster.DeleteData('" + row.palletMasterId + "'); ><i class='fa fa-ban'></i></a>";
                    }
                }
            ]
        });
    }
    return {
        Init: init,
        DeleteData: deleteData
    }
}())