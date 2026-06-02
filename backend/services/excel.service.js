const ExcelJS = require('exceljs');

const exportKeExcel = async (data, columns, sheetName) => {
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet(sheetName);

    //nge definisiin kolom
    sheet.columns = columns;

    //tambahin baris data dari arraynya object
    // data = [{name: 'makanan', desc: ''} ..]
    data.forEach(row => sheet.addRow(row));

    //auto ngefilter
    sheet.autoFilter = {
        from: {row: 1, column: 1},
        to: {row:1, column: columns.length}
    };

    return workbook;
}

module.exports = {exportKeExcel};