const express = require('express');
const router = express.Router();
const multer = require('multer');
const xlsx = require('xlsx');
const pool = require('../config/database');
const authMiddleware = require('../middleware/authMiddleware');

// Configure Multer for file upload
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/')
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + '-' + file.originalname)
    }
});
const upload = multer({ storage: storage });

// Helper function to parse Excel date
function parseExcelDate(excelDate) {
    if (!excelDate) return null;
    if (excelDate instanceof Date) return excelDate;
    if (typeof excelDate === 'number') {
        // Excel date serial number
        const date = new Date((excelDate - 25569) * 86400 * 1000);
        return date;
    }
    if (typeof excelDate === 'string') {
        const parsed = new Date(excelDate);
        return isNaN(parsed) ? null : parsed;
    }
    return null;
}

// POST /api/upload/receipt-report
router.post('/receipt-report', authMiddleware, upload.single('file'), async (req, res) => {
    if (req.user.role !== 'UPLOAD_MANAGER' && req.user.role !== 'CEO') {
        return res.status(403).json({ error: 'Unauthorized. Only Upload Manager or CEO can upload.' });
    }

    if (!req.file) {
        return res.status(400).json({ error: 'No file uploaded' });
    }

    try {
        const workbook = xlsx.readFile(req.file.path);
        const sheetName = workbook.SheetNames[0];
        const worksheet = workbook.Sheets[sheetName];
        const data = xlsx.utils.sheet_to_json(worksheet);

        console.log(`📊 Processing ${data.length} rows from Excel file`);
        console.log(`📋 Sample row keys:`, data[0] ? Object.keys(data[0]) : 'No data');

        const connection = await pool.getConnection();
        await connection.beginTransaction();

        let inserted = 0;
        let updated = 0;
        let errors = [];

        for (let i = 0; i < data.length; i++) {
            const row = data[i];

            // Map Excel columns to database columns (case-insensitive)
            const rowData = {};
            for (const key in row) {
                const lowerKey = key.toLowerCase().trim();
                rowData[lowerKey] = row[key];
            }

            // Required fields validation
            const voucherId = rowData['voucher id'] || rowData['voucher_id'] || rowData['voucherid'];
            const totalPayment = rowData['total payment'] || rowData['total_payment'] || rowData['totalpayment'];

            if (!voucherId || !totalPayment) {
                errors.push({
                    row: i + 1,
                    error: 'Missing required fields: voucher_id or total_payment',
                    data: Object.keys(rowData).slice(0, 5) // Show first 5 column names
                });
                continue;
            }

            try {
                // Extract all fields with flexible column name matching
                const customerName = rowData['customer name'] || rowData['customer_name'] || rowData['customername'] || 'Unknown';
                const collectionDate = parseExcelDate(rowData['collection date'] || rowData['collection_date'] || rowData['collectiondate']) || new Date();
                const depositedDate = parseExcelDate(rowData['deposited date'] || rowData['deposited_date'] || rowData['depositeddate']);
                const createdDate = parseExcelDate(rowData['created date'] || rowData['created_date'] || rowData['createddate']);
                const vouStatus = rowData['vou status'] || rowData['vou_status'] || rowData['voustatus'] || 'PENDING';
                const modeOfPayment = rowData['mode of payment'] || rowData['mode_of_payment'] || rowData['modeofpayment'];
                const trustName = rowData['trust name'] || rowData['trust_name'] || rowData['trustname'];
                const modeOfRecovery = rowData['mode of recovery'] || rowData['mode_of_recovery'] || rowData['modeofrecovery'];
                const agencyAllocated = rowData['agency allocated'] || rowData['agency_allocated'] || rowData['agencyallocated'];
                const collectedBy = rowData['collected by'] || rowData['collected_by'] || rowData['collectedby'];
                const bankStatementRefNo = rowData['bank statement ref no'] || rowData['bank_statement_ref_no'] || rowData['bankstatementrefno'];
                const accountNumber = rowData['account number'] || rowData['account_number'] || rowData['accountnumber'];

                // Check if exists
                const [existing] = await connection.query(
                    'SELECT transaction_id FROM receipt_transactions WHERE voucher_id = ?',
                    [voucherId]
                );

                if (existing.length > 0) {
                    // Update
                    await connection.query(`
            UPDATE receipt_transactions SET 
              total_payment = ?,
              customer_name = ?,
              collection_date = ?,
              deposited_date = ?,
              vou_status = ?,
              mode_of_payment = ?,
              trust_name = ?,
              mode_of_recovery = ?,
              agency_allocated = ?,
              collected_by = ?,
              bank_statement_ref_no = ?,
              account_number = ?,
              updated_by = ?,
              updated_at = NOW()
            WHERE voucher_id = ?
          `, [
                        totalPayment, customerName, collectionDate, depositedDate,
                        vouStatus, modeOfPayment, trustName, modeOfRecovery,
                        agencyAllocated, collectedBy, bankStatementRefNo, accountNumber,
                        req.user.userId, voucherId
                    ]);
                    updated++;
                } else {
                    // Insert
                    await connection.query(`
            INSERT INTO receipt_transactions 
            (voucher_id, customer_name, total_payment, collection_date, deposited_date, created_date,
             vou_status, mode_of_payment, trust_name, mode_of_recovery, agency_allocated, 
             collected_by, bank_statement_ref_no, account_number, created_by)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          `, [
                        voucherId, customerName, totalPayment, collectionDate, depositedDate, createdDate,
                        vouStatus, modeOfPayment, trustName, modeOfRecovery, agencyAllocated,
                        collectedBy, bankStatementRefNo, accountNumber, req.user.userId
                    ]);
                    inserted++;
                }
            } catch (err) {
                errors.push({
                    row: i + 1,
                    error: err.message,
                    voucher_id: voucherId
                });
            }
        }

        await connection.commit();
        connection.release();

        console.log(`✅ Upload complete: ${inserted} inserted, ${updated} updated, ${errors.length} failed`);

        res.json({
            success: true,
            summary: {
                total_rows: data.length,
                inserted,
                updated,
                failed: errors.length
            },
            errors: errors.slice(0, 10), // Return first 10 errors only
            sample_columns: data[0] ? Object.keys(data[0]) : []
        });

    } catch (error) {
        console.error('Upload Error:', error);
        res.status(500).json({ error: 'Upload processing failed: ' + error.message });
    }
});

module.exports = router;
