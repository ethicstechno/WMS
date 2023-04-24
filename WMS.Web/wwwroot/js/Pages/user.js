var UserDetails = null;
var UserDetailsURL = '';
var UserEditURL = '';
var UserDeleteURL = '';
var DropDownURL = '';
var UserMasterGodownMasterURL = '';
var wms = wms || {}
wms.UserMaster = (function () {
    var init = function () {
        console.log('bansi');
        console.log(wms.helper.GetNumericValue('GodownMasterId'));
        loadGridData();
        //if (wms.helper.GetNumericValue('hdnUserMasterId') > 0) {
        //    getGodownMaster(wms.helper.GetNumericValue('ddlBranchGodownMasterId option:selected'));
        //}
        $("#ddlBranchGodownMasterId").on('change', function () {
            getGodownMaster(wms.helper.GetNumericValue('ddlBranchGodownMasterId option:selected'));
        })
    }
    var getGodownMaster = function (id) {
        console.log(UserMasterGodownMasterURL + " nisargi");
        var param = $.param({ 'type': 'GodownMaster', 'searchcretiria': 'And BranchGodownMasterId ='+id })
        wms.ajax.htmlGet(UserMasterGodownMasterURL + "?" + param,
            function (response) {
                console.log(response);
                console.log(wms.helper.GetNumericValue('GodownMasterId'));
                if (response.code === 200) {
                    BindDropDownListSelect2('ddlGodownMaster', response.data, 'value', 'displayName', '', '')
                }
                else {
                    wms.dialog.ShowToaster(response.message);
                }
            },
            function (error) { })
    }
    var deleteData = function (id) {
        swal({
            title: "Are you sure?",
            text: "Are you sure, you want to in Delete this User?",
            type: "warning",
            showCancelButton: true,
            confirmButtonClass: "btn-danger",
            confirmButtonText: "Yes, Delete it!",
            closeOnConfirm: false
        },
            function () {
                wms.ajax.jsonGet(UserDeleteURL + "?id=" + id, function (response) {
                    if (response.code == "200") {
                        swal({
                            title: "Completed!",
                            text: response.message,
                            type: "success"
                        },
                            function () {
                                UserDetails.ajax.reload();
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
        console.log("nisargi" + UserDetailsURL);
        UserDetails = $("#tblUserMaster").DataTable({
            "processing": true, // for show progress bar
            "bDestroy": true,
            "serverSide": false, // for process server side
            "filter": true, // this is for disable filter (search box)
            "orderMulti": false, // for disable multiple column at once
            "pageLength": 10,
            //"scrollX": true,
            responsive: true,
            "ajax": {
                "url": UserDetailsURL,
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

                //{ "data": "employeeName", "name": "employeeName", "autoWidth": true },
                //{ "data": "userRole", "name": "userRole", "autoWidth": true },
                { "data": "userName", "name": "userName", "autoWidth": true },
                {
                    "className": "text-center",
                    "render": function (data, type, full) {
                        return wms.helper.ActiveInActiveIcon(full.deActivated);
                    }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    "render": function (data, type, full, meta) { return '<a class="btn btn-sm btn-info allowEdit" href="' + UserEditURL + '/' + full.userMasterId + '"><i class="fa fa-pencil-square-o"></i></a>'; }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    data: null,
                    render: function (data, type, row) {
                        return "<a href='#' class='btn  btn-sm btn-danger allowDelete' onclick=wms.UserMaster.DeleteData('" + row.userMasterId + "'); ><i class='fa fa-ban'></i></a>";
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