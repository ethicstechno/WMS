var LocationDetails = null;
var LocationDetailsURL = '';
var LocationEditURL = '';
var LocationDeleteURL = '';
var wms = wms || {}
wms.LocationMaster = (function () {

    console.log("nisargi");
    var init = function () {
        console.log("nisargi 1");
        console.log("nisargi" + LocationDetailsURL);
        loadGridData();
        if (wms.helper.GetString('LocationCode') != "") {
            wms.helper.SetAttribute('LocationCode', 'readonly', 'readonly')
        }
    }
    var deleteData = function (id) {
        swal({
            title: "Are you sure?",
            text: "Are you sure, you want to in Delete this Location?",
            type: "warning",
            showCancelButton: true,
            confirmButtonClass: "btn-danger",
            confirmButtonText: "Yes, Delete it!",
            closeOnConfirm: false
        },
            function () {
                wms.ajax.jsonGet(LocationDeleteURL + "?id=" + id, function (response) {
                    if (response.code == "200") {
                        swal({
                            title: "Completed!",
                            text: response.message,
                            type: "success"
                        },
                            function () {
                                LocationDetails.ajax.reload();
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
        console.log("nisargi" + LocationDetailsURL);
        LocationDetails = $("#tblLocationMaster").DataTable({
            "processing": true, // for show progress bar
            "bDestroy": true,
            "serverSide": false, // for process server side
            "filter": true, // this is for disable filter (search box)
            "orderMulti": false, // for disable multiple column at once
            "pageLength": 10,
            //"scrollX": true,
            responsive: true,
            "ajax": {
                "url": LocationDetailsURL,
                "type": "get",
                "datatype": "json",
                "dataSrc": function (json) {
                    console.log(json);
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

                { "data": "locationCode", "name": "locationCode", "autoWidth": true },
                { "data": "locationName", "name": "locationName", "autoWidth": true },
                { "data": "godownName", "name": "godownName", "autoWidth": true },
                {
                    "className": "text-center",
                    "render": function (data, type, full) {
                        return wms.helper.ActiveInActiveIcon(full.deActivated);
                    }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    "render": function (data, type, full, meta) { return '<a class="btn btn-sm btn-info allowEdit" href="' + LocationEditURL + '/' + full.locationMasterId + '"><i class="fa fa-pencil-square-o"></i></a>'; }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    data: null,
                    render: function (data, type, row) {
                        return "<a href='#' class='btn  btn-sm btn-danger allowDelete' onclick=wms.LocationMaster.DeleteData('" + row.locationMasterId + "'); ><i class='fa fa-ban'></i></a>";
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