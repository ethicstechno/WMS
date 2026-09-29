

//import { debug } from "util";

//import { debug } from "util";

/* Jquery Custom Confirmation Dialog*/
function WMSConfirmation(message, cancelFunctionCallBack, okFunctionCallBack) {

    $('#dialog-confirm').html(message);
    $('#dialog-confirm').dialog({
        resizable: false,
        modal: true,
        title: 'Confirmation',
        height: 170,
        width: 600,
        buttons: {
            'NO': cancelFunctionCallBack,
            'YES': okFunctionCallBack
        }
    });
};

function ErrorFunction(request, status, error) {
    try {
        if (status = 'parseerror')
            window.location = homePage;
        else {
            if (error.message != '' && error.message != null && error.message != undefined)
                alert(error.message);
        }
    }
    catch (e) {
        if (error != '' && error != null && error != undefined)
            alert(error);
    }
}

var AjaxHelper = {
    config: {
        url: '',
        type: 'POST',
        contentType: 'application/json; charset=utf-8',
        dataType: 'json',
        data: '',
        success: function () { },
        error: ErrorFunction,
        async: false
    },

    init: function (config) {
        $.extend(this.config, config);
        $.ajax(this.config);
    }
};

function IsObjectNullOrEmpty(obj) {
    try {

        if ((obj != undefined) && (obj != null) && (obj.toString().trim() != '')) {
            return false;
        }
        else {
            return true;
        }
    }
    catch (err) {
        return true;
    }
}

function BindDropDownListSelect2(ddlId, jsonData, valueField, textField, defaultValue, defaultText) {
    $('#' + ddlId + '').select2('destroy');
    $('#' + ddlId + '').empty();
    if (!IsObjectNullOrEmpty(defaultText) && !IsObjectNullOrEmpty(defaultText))
        $('#' + ddlId + '').append($('<option></option>').val(defaultValue).html(defaultText));
    if (!IsObjectNullOrEmpty(jsonData)) {
        $.each(jsonData, function (i, item) {
            $('#' + ddlId + '').append($('<option></option>').val(item[valueField]).html(item[textField]));
        });
    }
    $('#' + ddlId + '').select2();
}



function SortList(list, fielName, asc) {
    asc = asc == undefined || asc == null ? true : asc;
    list.sort(function (a, b) {
        if (asc)
            return ((a[fielName] < b[fielName]) ? -1 : ((a[fielName] > b[fielName]) ? 1 : 0));
        else
            return ((a[fielName] > b[fielName]) ? -1 : ((a[fielName] < b[fielName]) ? 1 : 0));
    });
    return list;
}



var DataTableHelper = {

    config: {
        data: null,
        columns: null,
        'processing': true,
        'serverSide': false,
        'responsive': true,
        'sort': false,
        'paging': true,
        'dom': '',
        'filter': true,
        'pageLength': 10,
        "orderMulti": false,
        'language': {
            'emptyTable': 'No Records Found'
        }
    },

    init: function (config) {
        $.extend(this.config, config);
        if (config.type == 'track') { this.config.sort = true; this.config.filter = true; this.config.paging = true; }
        if (config.ajaxUrl != undefined) this.config.ajax = { 'url': config.ajaxUrl, 'type': 'get', 'datatype': 'json' };
        var dt = $('#' + config.id).DataTable(this.config);
        $('#' + config.id).addClass('table table-bordered table-hover dataTable table-responsive');
        return dt;
    }
};


var GridHelper = {
    config: {
        id: '',//table id
        deleteAll: false,//if collection to be allowed empty for delete all row
        actionIndex: 0,//index of column in which add/delete buttons will be places
        deleteBtn: true, //if true, delete button will be added in action index column
        addBtn: true, //if true, add button will be added in action index column
        rowFunc: function () { }//function will be called once add/remove row completed to perform any event
    },

    init: function (config) {
        $.extend(this.config, config);
        InitGrid(this.config.id, this.config.deleteAll, this.config.actionIndex, this.config.rowFunc, this.config.addBtn, this.config.deleteBtn);
    }
};

var configParamsObjSelect2DropDown = {
    minimumResultsForSearch: 3, // Overrides default of 15 set above
    matcher: function (params, data) {
        // If there are no search terms, return all of the data
        if ($.trim(params.term) === '') {
            return data;
        }

        // `params.term` should be the term that is used for searching
        // `data.text` is the text that is displayed for the data object
        if (data.text.toLowerCase().startsWith(params.term.toLowerCase())) {
            var modifiedData = $.extend({}, data, true);
            // You can return modified objects from here
            // This includes matching the `children` how you want in nested data sets
            return modifiedData;
        }

        // Return `null` if the term should not be displayed
        return null;
    }
};

function CheckDuplicatesInTable(tableId, fieldIds, fieldName, obj, callerId) {
    if (obj.val() != '') {
        fieldIds = fieldIds.split(',');

        var duplicateCount = 0;
        var fieldId1 = fieldIds[0];
        var fieldId2 = fieldIds.length > 1 ? fieldIds[1] : '';
        var fieldId3 = fieldIds.length > 2 ? fieldIds[2] : '';

        var objTr = obj.closest('tr');
        var obj1 = objTr.find('[id*=' + obj.Id.replace(callerId, fieldId1) + ']');
        var obj2 = fieldId2 == '' ? null : objTr.find('[id*=' + obj.Id.replace(callerId, fieldId2) + ']');
        var obj3 = fieldId3 == '' ? null : objTr.find('[id*=' + obj.Id.replace(callerId, fieldId3) + ']');

        $('#' + tableId + ' tr:not(:first)').each(function (i, item) {
            var ele1 = $(this).find('[id*=' + fieldId1 + ']');
            var ele2 = null, ele3 = null;
            if (fieldId2 != '')
                ele2 = $(this).find('[id*=' + fieldId2 + ']');
            if (fieldId3 != '')
                ele3 = $(this).find('[id*=' + fieldId3 + ']');

            if (ele1.length > 0 && ele1.Id != obj1.Id && ele1.val() != '') {
                if (obj1.val() == ele1.val() && (obj2 == null || (obj2.val() == ele2.val())) && (obj3 == null || (obj3.val() == ele3.val())))
                    duplicateCount++;
            }
        });
        if (duplicateCount > 0) {
            ShowError('Please remove Duplicate ' + fieldName);
            obj.val('');
            obj.focus();
            return false;
        }
    }
    return true;
}

function ShowSuccess(message, header) {
    header = IsObjectNullOrEmpty(header) ? '' : header;
    swal(header, message, "success");
}

function ShowError(message, header) {
    header = IsObjectNullOrEmpty(header) ? '' : header;
    swal('', message, "error");
}

function ShowWarning(message, header) {
    header = IsObjectNullOrEmpty(header) ? '' : header;
    swal(header, message, "warning");
}

function validAlphaonly(e) {
    debugger;
    var code;
    var reg = /^[a-zA-Z]/;
    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    if (code != 9 && code != 8 && code != 37 && code != 39 && ((code < 65 || code > 90) && (code < 97 || code > 123) && code != 32)) return false;
    else return true;
};
function premissionAccess(name) {
    if ('allowView' === name) {
        document.querySelectorAll('.' + name).forEach((premission) => {
            premission.remove();
        });
    } else {
        document.querySelectorAll('.' + name).forEach((premission) => {
            premission.parentElement.remove();
        });
    }

}
$(function () {
    commonfunction();
})
function commonfunction() {
    if (allowAdd == 'False') {
        premissionAccess('allowAdd')
    }
    if (allowDelete == 'False') {
        premissionAccess('allowDelete')
    }
    if (allowEdit == 'False') {
        premissionAccess('allowEdit')
    }
    if (allowView == 'False') {

        premissionAccess('allowView')
    }
    $(".alpha").on('keypress', function (e) {
        //var code;
        //if (!e) var e = window.event;
        //if (e.keyCode)
        //    code = e.keyCode;
        //else if (e.which)
        //    code = e.which;
        //if ((code >= 48) && (code <= 57) || (code <= 64)) {
        //    return false;
        //}
        //else return true;
        validAlfaNum(e);
    }
    )

    $(".numeric").on('keypress', function (e) {
        return validInt(e);
    }
    )
    $(".numericdecimal").on('keypress', function (e) {
        return validFloat(e, $(this).val());
    })
    $(".numericdecimalnegativeallow").on('keypress', function (e) {
        return validAllowNegetiveFloat(e, $(this).val());
    })
    $(".emailValidation").on('change', function (e) {
        return validateEmail($(this).val());
    })
    disableDiv();

    // Disable submit/save buttons on click to prevent multiple submissions
    $(document).off('click.sysBtnDisable').on('click.sysBtnDisable', 'button[type="submit"], input[type="submit"], button[id*="Submit"], button[id*="btnSave"]', function (e) {
        var btn = $(this);
        if (btn.hasClass('disabled-by-system')) {
            e.preventDefault();
            return false;
        }
        btn.addClass('disabled-by-system');
        setTimeout(function () {
            btn.prop('disabled', true);
        }, 5);
    });
}
function validInt(e) {
    var code;
    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;

    if (code == 13 || code == 8 || code == 9 || code == 37)// || code == 39)
        return true;

    let key = Number(e.key)
    if (isNaN(key) || e.key === null || e.key === ' ') {
        return false;
    }
    else {
        return true;
    }

    //if ((e.keyCode >= 48 && e.keyCode <= 57) || (e.keyCode >= 96 && e.keyCode <= 105)) {
    //    return true;
    //}
    //else {
    //    return false;
    //}


    //if ((code < 48 || code > 57) || ((code < 96 || code > 105))) {
    //    code = 0;
    //    return false;
    //}
};
function validMobile(e) {
    var code;
    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;

    if (code == 13 || code == 8 || code == 9 || code == 32 || code == 43 || code == 37 || code == 39) /*43 is for + sign and 32 is for space*/
        return true;

    if (code < 48 || code > 57) {
        code = 0;
        return false;
    }
};
function validFloat(e, txt) {
    var code;
    //var tb = txtid;
    //var txt = txt;

    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;

    if (code == 13 || code == 8 || code == 9 || code == 37 || code == 39)
        return true;

    if (code == 46)
        if (txt.indexOf('.') != -1)
            code = 0;

    if ((code < 46 || code > 57) || code == 47) { code = 0; return false; }
    else {
        return true;
    }
};
function validAllowNegetiveInt(e,txt) {
    var code;
    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;

    if (code == 13 || code == 8 || code == 9 || code == 37 || code == 39)
        return true;


    if (txt.length == 1 && code == 45) {
        if (txt.indexOf('-') != -1)
            code = 0;
    }

    if (code == 45)
        if (txt.indexOf('-') != -1)
            code = 0;

    if (code < 48 || code > 57) {
        code = 0;
        return false;
    }
}

function validAllowNegetiveFloat(e, txt) {
    var code;
    //var tb = txtid;
    //var txt = tb.value;

    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;
    if (code == 13 || code == 8 || code == 9 || code == 37 || code == 39) // 45 for minus allow
        return true;

    if (code == 46)
        if (txt.indexOf('.') != -1)
            code = 0;

    if (txt.length == 1 && code == 45) {
        if (txt.indexOf('-') != -1)
            code = 0;
    }

    if (code == 45)
        if (txt.indexOf('-') != -1)
            code = 0;

    if ((code < 45 || code > 57) || code == 47) { code = 0; return false; }
    else {
        return true;
    }
};
function validMinusFloat(e, txt) {
    var code;
    //var tb = txtid;
    //var txt = tb.value;

    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;


    if (code == 13 || code == 8 || code == 9 || code == 37 || code == 39) // 45 for minus allow
        return true;

    if (code == 46)
        if (txt.indexOf('.') != -1)
            code = 0;


    if ((code < 45 || code > 57) || code == 47) { code = 0; return false; }
    else {
        return true;
    }
};
// this function assignment in keypress doesn't allow any special character other than alfa-num.
function validAlfaNum(e) {
    var code;
    if (!e) var e = window.event;
    if (e.keyCode)
        code = e.keyCode;
    else if (e.which)
        code = e.which;
    else
        return true;

    if (code == 13 || code == 8 || code == 9 || code == 32 || code == 37 || code == 39)
        return true;

    if (code < 48) {
        code = 0; return false;
    }
    if (code > 122) {
        code = 0; return false;
    }
    if (code > 92 && code < 97) {
        code = 0; return false;
    }

    if (code > 57 && code < 65) {
        code = 0; return false;
    }
};

var DatePicker = {
    config: {
        id: '',//textbox id
        futureDate: false,
        pastDate: true,
        blank: false,
        minDate: null,
        maxDate: null,
        defaultDate: null
    },

    init: function (config) {
        $.extend(this.config, config);
        var dateFormat = 'DD/MM/YYYY';
        var currentDate = moment(this.config.defaultDate, dateFormat);
        var minDate = (IsObjectNullOrEmpty(this.config.minDate)) ? currentDate : moment(this.config.minDate, dateFormat);
        var maxDate = (IsObjectNullOrEmpty(this.config.maxDate)) ? currentDate : moment(this.config.maxDate, dateFormat);
        if (!this.config.futureDate && maxDate > currentDate) maxDate = currentDate;
        if (!this.config.pastDate && minDate > currentDate) minDate = currentDate;

        $('#' + this.config.id).datepicker({
            format: 'dd/mm/yyyy',
            endDate: maxDate.format(dateFormat),
            startDate: minDate.format(dateFormat)
        });
        if (this.config.blank) $('#' + this.config.id).val('');
        else $('#' + this.config.id).val(currentDate.format(dateFormat));
    }
};


var DateTimePicker = {
    config: {
        id: '',//textbox id
        futureDate: false,
        pastDate: true,
        blank: false,
        minDate: null,
        maxDate: null,
        defaultDate: null
    },

    init: function (config) {
        $.extend(this.config, config);
        var dateFormat = 'dd-MM-yyyy HH:mm';
        var currentDate = moment(this.config.defaultDate, dateFormat);
        var minDate = (IsObjectNullOrEmpty(this.config.minDate)) ? currentDate : moment(this.config.minDate, dateFormat);
        var maxDate = (IsObjectNullOrEmpty(this.config.maxDate)) ? currentDate : moment(this.config.maxDate, dateFormat);
        if (!this.config.futureDate && maxDate > currentDate) maxDate = currentDate;
        if (!this.config.pastDate && minDate > currentDate) minDate = currentDate;

        $('#' + this.config.id).datepicker({
            format: 'dd-MM-yyyy HH:mm',
            endDate: maxDate.format(dateFormat),
            startDate: minDate.format(dateFormat)
        });
        if (this.config.blank) $('#' + this.config.id).val('');
        else $('#' + this.config.id).val(currentDate.format(dateFormat));
    }
};
function AddRequired(obj, erroMessage) {
    RemoveRequired(obj);
    obj.rules('add', { required: true, messages: { required: erroMessage } });
}

function RemoveRequired(obj) {
    obj.rules('remove', 'required');
}

function AddRange(obj, erroMessage, min, max) {
    if (max == null)
        max = 9999999999;
    obj.rules('add', { range: [min, max], messages: { range: erroMessage } });
}

function RemoveRange(obj) {
    obj.rules('remove', 'range');
}

function IsFormValid(form) {
    var hasError = false;
    var inputs = $(":text(:visible),select,textarea");
    var elements = form.find(inputs);
    $(elements).each(function () {
        if (!$(this).hasAttr('disabled')) {
            var isValid = form.validate().element($(this));
            if (!isValid) { hasError = true; }
        }
    });
    return !hasError;
}
/* Select 2 */
function getCustomerWithSelect2() {
    var _pageSize = 5;
    $('.customer-Select').select2({
        multiple: false,
        placeholder: 'Search for a customer',
        minimumInputLength: 0,
        allowClear: true,
        ajax: {
            url: '/CustomerMaster/GetCustomer',
            type: "GET",
            delay: 250,
            dataType: 'json',
            data: function (params) {
                params.page = params.page || 1;
                return {
                    searchTerm: params.term == null ? "" : params.term,
                    pageSize: _pageSize,
                    pageNumber: params.page
                };
            },
            processResults: function (data, params) {
                params.page = params.page || 1;
                return {

                    results: $.map(data.data, function (obj) {
                        obj.text = obj.Customer_Name;
                        obj.id = obj.Customer_Code;
                        return obj;
                    }),
                    pagination: {
                        more: (params.page * _pageSize) < data.Total
                    }
                };
            },
            cache: false
        },
        escapeMarkup: function (markup) { return markup; },
        templateResult: formatRepo,
        templateSelection: formatRepoSelection
    });
};

function formatRepo(repo) {
    if (repo.loading) {
        return repo.text;
    }
    var markup = "";
    var markup = "<table style='width:100%'><tr>";
    if (repo.Customer_Name !== undefined) {
        markup += "<td style='width:90px'>" + repo.Customer_Code + "</td>";
        markup += "<td>" + repo.Customer_Name + "</td>";
    }
    markup += "</td></tr></table>"
    return markup;
};
function formatRepoSelection(repo) {
    if (repo.Customer_Name !== undefined) {
        return repo.Customer_Code + " : " + repo.Customer_Name;
    }
    else {
        return repo.text;
    }
};

function GetSearchUrlByEntity(entityName) {
    if (entityName == 'Customer')
        return {
            Url: '/CustomerMaster/GetCustomer', Id: 'Customer_Code', Name: 'Customer_Name', Func: function () { return [{ Key: 'type', Value: 'C' }] }
        };
    else if (entityName == 'Supplier')
        return {
            Url: '/CustomerMaster/GetCustomer', Id: 'Customer_Code', Name: 'Customer_Name', Func: function () { return [{ Key: 'type', Value: 'S' }] }
        };
    else if (entityName == 'Transporter')
        return {
            Url: '/CustomerMaster/GetCustomer', Id: 'Customer_Code', Name: 'Customer_Name', Func: function () { return [{ Key: 'type', Value: 'T' }] }
        };
    else if (entityName == 'SKU')
        return { Url: '/SKUMaster/GetSKU', Id: 'SKU_Code', Name: 'SKU_Name' };
    else
        return '';
}

function GetSelect2RequestData(request, prefixText, pageSize, additionalFilterFunction) {
    var requestData = {};
    request.page = request.page || 1;
    requestData[prefixText] = request.term == null ? "" : request.term.split(':')[0].trim();
    requestData.pageSize = pageSize;
    requestData.pageNumber = request.page;
    if (!IsObjectNullOrEmpty(additionalFilterFunction)) {
        var additionalFilter = additionalFilterFunction();
        for (var i = 0; i < additionalFilter.length; i++) {
            requestData[additionalFilter[i].Key] = additionalFilter[i].Value;
        }
    }
    return requestData;
}

function InitSelect2(selecter, entityName, url, additionalFilterFunction) {
    var _pageSize = 5;
    var master = GetSearchUrlByEntity(entityName);
    var fieldId = master.Id;
    var fieldName = master.Name;
    additionalFilterFunction
    var fn = additionalFilterFunction == undefined || additionalFilterFunction == null ? master.Func : additionalFilterFunction;
    var url = url == undefined || url == null ? master.Url : url;
    $(selecter).select2({
        multiple: false,
        placeholder: 'Search for a ' + entityName,
        minimumInputLength: 2,
        allowClear: true,
        ajax: {
            url: url,
            type: "GET",
            delay: 250,
            dataType: 'json',
            data: function (params) {
                return GetSelect2RequestData(params, 'searchTerm', _pageSize, fn)
            },
            processResults: function (data, params) {
                params.page = params.page || 1;
                return {
                    results: $.map(data.data, function (obj) {
                        obj.text = obj[fieldName];
                        obj.id = obj[fieldId];
                        return obj;
                    }),
                    pagination: {
                        more: (params.page * _pageSize) < data.Total
                    }
                };
            },
            cache: false
        },
        escapeMarkup: function (markup) { return markup; },
        templateResult: function (repo) {
            if (repo.loading) {
                return repo.text;
            }
            var markup = "";
            var markup = "<table style='width:100%'><tr>";
            if (repo[fieldName] !== undefined) {
                markup += "<td style='width:90px'>" + repo[fieldId] + "</td>";
                markup += "<td>" + repo[fieldName] + "</td>";
            }
            markup += "</td></tr></table>"
            return markup;
        },
        templateSelection: function (repo) {
            if (repo[fieldName] !== undefined) {
                return repo[fieldId] + " : " + repo[fieldName];
            }
            else {
                if (repo["id"] != undefined && repo["id"] != '')
                    return repo.id + ' : ' + repo.text;
                else
                    return repo.text;
            }
        }
    });
};

function compareDate(fDate, sDate, type) {
    var startDate = new Date(fDate.getFullYear(), fDate.getMonth(), fDate.getDate(), 0, 0, 0);
    var EndtDate = new Date(sDate.getFullYear(), sDate.getMonth(), sDate.getDate(), 0, 0, 0);
    if (type == 'greater') {
        if (startDate > EndtDate) {
            return true;
        }
        else {
            return false;
        }
    }
    else if (type == 'lesser') {
        if (startDate < EndtDate) {
            return true;
        }
        else {
            return false;
        }
    }
};
var showLoader = function () {
    $("#loading").css('display', 'block');
}
var hideLoader = function () {
    $("#loading").css('display', 'none');
}


var documentAutoGenerateNoURL = '';
function AutoGenerateDocumentNo(tableName, companyMasterId, categoryMasterId, txtId, documentDate ='') {
    var param = $.param({ 'tableName': tableName, 'companyMasterId': companyMasterId, 'categoryMasterId': categoryMasterId, 'documentDate': documentDate });
    wms.ajax.jsonGet(documentAutoGenerateNoURL + "?" + param,
        function (response) {
            if (response.code == 200) {
                wms.helper.SetValue(txtId, response.data);
            }
            else {
                wms.dialog.ShowToaster(DialogType.Error, response.error.message);
            }
        },
        function (error) {
        }
    )
}
function validateEmail(email_id) {
    const regex_pattern = /^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;

    if (regex_pattern.test(email_id)) {
        console.log('The email address is valid');
    }
    else {
        console.log('The email address is not valid');
    }
}

function disableDiv() {
    $('.disableDiv input').prop('disabled', true);
    $('.disableDiv select').prop('disabled', true);
    $('.disableDiv button').prop('disabled', true);
    $('.disableDiv textarea').prop('disabled', true);
    $('.disableDiv').find('a').attr('OnClick', '');
    $('.disableDiv tr').prop('disabled', true);
}

function printImage(imageLink) {
    var printWindow = window.open(imageLink.href, "_blank");
    printWindow.onload = function () {
        printWindow.print();
    };
}