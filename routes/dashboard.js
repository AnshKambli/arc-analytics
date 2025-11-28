const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const authMiddleware = require('../middleware/authMiddleware');

// No role-based filters - all users see all data
const getRoleFilters = (user) => {
  return {}; // Return empty filters for all roles
};

// GET /api/dashboard/kpis - Main KPI metrics
router.get('/kpis', authMiddleware, async (req, res) => {
  try {
    const { role } = req.user;

    const connection = await pool.getConnection();

    // Main KPIs - No filtering, all users see all data
    const [kpiRows] = await connection.query(`
      SELECT 
        SUM(CASE WHEN vou_status = 'REALIZED' THEN total_payment ELSE 0 END) as total_collection,
        COUNT(*) as total_cases,
        SUM(CASE WHEN vou_status = 'REALIZED' THEN 1 ELSE 0 END) as realized_cases,
        SUM(CASE WHEN vou_status = 'PENDING' THEN 1 ELSE 0 END) as pending_cases,
        SUM(CASE WHEN vou_status = 'CANCELLED' THEN 1 ELSE 0 END) as cancelled_cases,
        AVG(CASE WHEN vou_status = 'REALIZED' THEN total_payment ELSE NULL END) as avg_collection,
        MIN(CASE WHEN vou_status = 'REALIZED' THEN total_payment ELSE NULL END) as min_collection,
        MAX(CASE WHEN vou_status = 'REALIZED' THEN total_payment ELSE NULL END) as max_collection
      FROM receipt_transactions
    `);

    // Top Agencies
    const [topAgencies] = await connection.query(`
      SELECT 
        agency_allocated as agency_name, 
        SUM(total_payment) as collection, 
        COUNT(*) as cases,
        SUM(CASE WHEN vou_status = 'REALIZED' THEN 1 ELSE 0 END) as realized_cases
      FROM receipt_transactions
      WHERE agency_allocated IS NOT NULL
      GROUP BY agency_allocated
      ORDER BY collection DESC
      LIMIT 10
    `);

    // Top Trusts
    const [topTrusts] = await connection.query(`
      SELECT 
        trust_name, 
        SUM(total_payment) as collection, 
        COUNT(*) as cases,
        SUM(CASE WHEN vou_status = 'REALIZED' THEN 1 ELSE 0 END) as realized_cases
      FROM receipt_transactions
      WHERE trust_name IS NOT NULL
      GROUP BY trust_name
      ORDER BY collection DESC
      LIMIT 10
    `);

    // Mode of Payment breakdown
    const [paymentModes] = await connection.query(`
      SELECT 
        mode_of_payment, 
        SUM(total_payment) as collection, 
        COUNT(*) as cases
      FROM receipt_transactions
      WHERE mode_of_payment IS NOT NULL
      GROUP BY mode_of_payment
      ORDER BY collection DESC
    `);

    // Legal vs Retail
    const [recoveryModes] = await connection.query(`
      SELECT 
        mode_of_recovery, 
        SUM(total_payment) as collection, 
        COUNT(*) as cases
      FROM receipt_transactions
      WHERE mode_of_recovery IS NOT NULL
      GROUP BY mode_of_recovery
    `);

    connection.release();

    const kpis = kpiRows[0];
    kpis.realization_rate = kpis.total_cases > 0 ? ((kpis.realized_cases / kpis.total_cases) * 100).toFixed(2) : 0;
    kpis.pending_rate = kpis.total_cases > 0 ? ((kpis.pending_cases / kpis.total_cases) * 100).toFixed(2) : 0;

    res.json({
      kpis,
      top_agencies: topAgencies,
      top_trusts: topTrusts,
      payment_modes: paymentModes,
      recovery_modes: recoveryModes,
      role_context: role
    });

  } catch (error) {
    console.error('Dashboard KPI Error:', error);
    res.status(500).json({ error: 'Failed to fetch KPIs' });
  }
});

// GET /api/dashboard/daily-collections - Daily trend
router.get('/daily-collections', authMiddleware, async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query(`
      SELECT 
        DATE(collection_date) as date, 
        SUM(total_payment) as collection, 
        COUNT(*) as cases,
        SUM(CASE WHEN vou_status = 'REALIZED' THEN total_payment ELSE 0 END) as realized_amount
      FROM receipt_transactions
      WHERE collection_date IS NOT NULL
      GROUP BY DATE(collection_date)
      ORDER BY date DESC
      LIMIT 30
    `);
    connection.release();
    res.json({ daily_data: rows });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch daily data' });
  }
});

// GET /api/dashboard/weekly-collections - Weekly trend
router.get('/weekly-collections', authMiddleware, async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query(`
      SELECT 
        YEARWEEK(collection_date) as week,
        WEEK(collection_date) as week_number,
        SUM(total_payment) as collection, 
        COUNT(*) as cases
      FROM receipt_transactions
      WHERE collection_date IS NOT NULL
      GROUP BY YEARWEEK(collection_date), WEEK(collection_date)
      ORDER BY week DESC
      LIMIT 12
    `);
    connection.release();
    res.json({ weekly_data: rows });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch weekly data' });
  }
});

// GET /api/dashboard/monthly-collections - Monthly trend
router.get('/monthly-collections', authMiddleware, async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query(`
      SELECT 
        DATE_FORMAT(collection_date, '%Y-%m') as month,
        SUM(total_payment) as collection, 
        COUNT(*) as cases,
        SUM(CASE WHEN mode_of_recovery = 'LEGAL_COLLECTION' THEN total_payment ELSE 0 END) as legal_collection,
        SUM(CASE WHEN mode_of_recovery = 'RETAIL_COLLECTION' THEN total_payment ELSE 0 END) as retail_collection
      FROM receipt_transactions
      WHERE collection_date IS NOT NULL
      GROUP BY DATE_FORMAT(collection_date, '%Y-%m')
      ORDER BY month DESC
      LIMIT 12
    `);
    connection.release();
    res.json({ monthly_data: rows });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch monthly data' });
  }
});

// GET /api/dashboard/agency-summary - Detailed agency performance
router.get('/agency-summary', authMiddleware, async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query(`
      SELECT 
        agency_allocated as agency,
        trust_name,
        SUM(total_payment) as total_collection,
        COUNT(*) as total_cases
      FROM receipt_transactions
      WHERE agency_allocated IS NOT NULL AND trust_name IS NOT NULL
      GROUP BY agency_allocated, trust_name
      ORDER BY total_collection DESC
    `);
    connection.release();
    res.json({ agency_summary: rows });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch agency summary' });
  }
});

module.exports = router;
