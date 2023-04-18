var UserRoleDetails = null;
var UserRoleDetailsURL = '';
var UserRoleEditURL = '';
var UserRoleDeleteURL = '';
var UserMenuURL = '';
var JsonMenuMaster;
var wms = wms || {}
wms.UserRole = (function () {
    var init = function () {
        loadGridData();
    }
    var loadGridData = function () {
        UserRoleDetails = $("#tblUserRole").DataTable({
            "processing": true, // for show progress bar
            "bDestroy": true,
            "serverSide": false, // for process server side
            "filter": true, // this is for disable filter (search box)
            "orderMulti": false, // for disable multiple column at once
            "pageLength": 10,
            //"scrollX": true,
            responsive: true,
            "ajax": {
                "url": UserRoleDetailsURL,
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
                { "data": "userRoleName", "name": "userRoleName", "autoWidth": true },
                {
                    "className": "text-center",
                    "render": function (data, type, full, meta) {
                        return wms.helper.ActiveInActiveIcon(full.deActivated);
                    }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    "render": function (data, type, full, meta) { return '<a class="btn btn-sm btn-info allowEdit" href="' + UserRoleEditURL + '/' + full.userRoleId + '"><i class="fa fa-pencil-square-o"></i></a>'; }
                },
                {
                    "className": "text-center",
                    "orderable": false,
                    data: null,
                    render: function (data, type, row) {
                        return "<a href='#' class='btn  btn-sm btn-danger allowDelete' onclick=wms.UserRole.DeleteData('" + row.userRoleId + "'); ><i class='fa fa-ban'></i></a>";
                    }
                }
            ]
        });
    }
    var deleteData = function (id) {
        swal({
            title: "Are you sure?",
            text: "Are you sure want to in Delete this UserRole?",
            type: "warning",
            showCancelButton: true,
            confirmButtonClass: "btn-danger",
            confirmButtonText: "Yes, Delete it!",
            closeOnConfirm: false
        },
            function () {
                wms.ajax.jsonGet(UserRoleDeleteURL + "?id=" + id, function (response) {
                    if (response.code == "200") {
                        swal({
                            title: "Completed!",
                            text: response.message,
                            type: "success"
                        },
                            function () {
                                UserRoleDetails.ajax.reload();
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
    var loadUserWiseMenu = function () {
        $('#tree').jstree({
            'core': {
                'data': JsonMenuMaster,
                'themes': {
                    'name': 'proton',
                    'responsive': true
                }
            }
        });
    }
    return {
        Init: init,
        DeleteData: deleteData,
        LoadUserWiseMenu: loadUserWiseMenu
    }
}
    ())