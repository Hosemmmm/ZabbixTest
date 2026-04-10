const express = require('express');
const router = express.Router();
const db = require('../db');

// Group name patterns to restrict data to (case-insensitive search in DB)
const GROUP_SEARCH_PATTERNS = ['mikrotik', 'ruiji', 'zabbix'];
const PAGE_SIZE = 10;

/**
 * Helper: Build filter for allowed group patterns
 */
function buildGroupPatternFilter() {
  const patterns = GROUP_SEARCH_PATTERNS.map(p => `LOWER(hg.name) LIKE ?`).join(' OR ');
  return `(${patterns})`;
}

function getGroupPatternParams() {
  return GROUP_SEARCH_PATTERNS.map(p => `%${p}%`);
}

/**
 * Sanitize and validate search input to prevent SQL injection
 */
function validateSearchInput(input) {
  if (!input || typeof input !== 'string') return '';
  // Allow only alphanumeric, spaces, hyphens, underscores
  return input.trim().replace(/[^a-zA-Z0-9\s\-_]/g, '').substring(0, 100);
}

/**
 * Validate group name against allowed patterns
 */
function validateGroupName(input) {
  if (!input || typeof input !== 'string') return '';
  const clean = input.trim().substring(0, 100);
  // Check if it matches one of our allowed patterns
  const isAllowed = GROUP_SEARCH_PATTERNS.some(pattern => 
    clean.toLowerCase().includes(pattern.toLowerCase())
  );
  return isAllowed ? clean : '';
}

/**
 * Validate page number
 */
function validatePageNumber(page) {
  const num = parseInt(page, 10);
  return isNaN(num) || num < 1 ? 1 : num;
}

/**
 * Format duration in seconds to human-readable string
 * e.g. 20 => "20s", 773 => "12m 53s", 5045 => "1h 24m 5s"
 */
function formatDuration(seconds) {
  if (seconds === null || seconds === undefined) return null;
  const s = parseInt(seconds, 10);
  if (isNaN(s) || s < 0) return null;

  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const sec = s % 60;

  if (h > 0) {
    return `${h}h ${m}m ${sec}s`;
  } else if (m > 0) {
    return `${m}m ${sec}s`;
  } else {
    return `${sec}s`;
  }
}

/**
 * Map numeric priority to label
 */
function priorityLabel(priority) {
  const map = {
    0: 'Not classified',
    1: 'Information',
    2: 'Warning',
    3: 'Average',
    4: 'High',
    5: 'Disaster',
  };
  return map[priority] || 'Unknown';
}

/**
 * GET /api/problems
 * Returns event list with host info
 */
router.get('/', async (req, res) => {
  try {
    const page = validatePageNumber(req.query.page);
    const search = validateSearchInput(req.query.search);
    const groupFilter = validateGroupName(req.query.group);
    const offset = (page - 1) * PAGE_SIZE;

    // Build dynamic WHERE clause
    let whereConditions = ['e.source = 0', 'e.object = 0', 'e.value = 1']; // e.value = 1 filters for ACTIVE problems only
    let params = [];

    // For now, skip the group pattern filter to test if basic query works
    // whereConditions.push(buildGroupPatternFilter());
    // params.push(...getGroupPatternParams());

    // If user selects a specific group filter
    if (groupFilter) {
      whereConditions.push('LOWER(hg.name) LIKE ?');
      params.push(`%${groupFilter}%`);
    }

    if (search) {
      whereConditions.push('(h.name LIKE ? OR hg.name LIKE ?)');
      params.push(`%${search}%`, `%${search}%`);
    }

    const whereClause = whereConditions.join(' AND ');

    // ULTRA-SIMPLE WORKING QUERY: Minimal joins to avoid performance issues
    const sql = `
      SELECT
        e.eventid,
        t.triggerid,
        t.description AS problem,
        t.priority AS severity_num,
        h.name AS host,
        GROUP_CONCAT(DISTINCT hg.name SEPARATOR ', ') AS host_group,
        CASE WHEN e.value = 1 THEN 'PROBLEM' ELSE 'RESOLVED' END AS alert_status,
        FROM_UNIXTIME(e.clock) AS occurred_time,
        e.clock AS timestamp_utc,
        e.value,
        TIMESTAMPDIFF(SECOND, FROM_UNIXTIME(e.clock), NOW()) AS duration_seconds
      FROM events e
      JOIN triggers t ON e.objectid = t.triggerid
      LEFT JOIN functions f ON t.triggerid = f.triggerid
      LEFT JOIN items i ON f.itemid = i.itemid
      LEFT JOIN hosts h ON i.hostid = h.hostid
      LEFT JOIN hosts_groups hgr ON h.hostid = hgr.hostid
      LEFT JOIN hstgrp hg ON hgr.groupid = hg.groupid
      WHERE ${whereClause}
      GROUP BY e.eventid, t.triggerid, h.hostid
      ORDER BY e.clock DESC
      LIMIT ? OFFSET ?
    `;

    // Prepare query params - include filter params before LIMIT
    const queryParams = [...params, PAGE_SIZE, offset];

    const [rows] = await db.query(sql, queryParams);

    // All rows are part of this page (we limited exactly to PAGE_SIZE)
    const pageData = rows;
    
    // Estimate total pages: if we got PAGE_SIZE records, assume there could be more pages
    // If we got less than PAGE_SIZE, we know we're on the last page
    const isLastPage = pageData.length < PAGE_SIZE;
    let totalCount;
    let totalPages;
    
    if (isLastPage) {
      // We're on the last page - calculate exact total
      totalCount = offset + pageData.length;
      totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));
    } else {
      // We got a full page - assume there could be many more pages
      // Show at least 10 pages, or more if user has scrolled far
      totalCount = offset + (PAGE_SIZE * 10); // Estimate for total records
      totalPages = Math.max(10, offset / PAGE_SIZE + 10);
    }
    
    const startRecord = pageData.length > 0 ? offset + 1 : 0;
    const endRecord = offset + pageData.length;

    // Transform rows
    const data = pageData.map(row => {
      const recoveryTime = row.value === 0 ? row.timestamp_utc : null;
      return {
        event_id: row.eventid,
        host: row.host || 'Unknown',
        host_group: row.host_group,
        problem: row.problem,
        severity: priorityLabel(row.severity_num),
        severity_num: row.severity_num,
        alert_status: row.alert_status,
        problem_time: row.value === 1 ? row.occurred_time : null,
        recovery_time: row.value === 0 ? row.occurred_time : null,
        recovery_timestamp: recoveryTime,
        duration: formatDuration(row.duration_seconds),
        duration_seconds: row.duration_seconds,
      };
    });

    return res.json({
      data,
      pagination: {
        current_page: page,
        total_pages: totalPages,
        total_records: totalCount,
        start_record: startRecord,
        end_record: endRecord,
        page_size: PAGE_SIZE,
      },
    });
  } catch (err) {
    console.error('Error fetching problems:', err.message);
    // Return explicit error response with proper HTTP status code
    return res.status(500).json({
      error: 'Failed to fetch problems',
      message: err.message,
      data: [],
      pagination: {
        current_page: 1,
        total_pages: 1,
        total_records: 0,
        start_record: 0,
        end_record: 0,
        page_size: PAGE_SIZE,
      },
    });
  }
});

/**
 * GET /api/problems/groups
 * Returns available host groups that match allowed patterns
 */
router.get('/groups', async (req, res) => {
  try {
    // First try to get groups with pattern filter
    const whereFilter = buildGroupPatternFilter();
    const patterns = getGroupPatternParams();
    
    const sql = `
      SELECT DISTINCT hg.name
      FROM hstgrp hg
      INNER JOIN hosts_groups hgr ON hg.groupid = hgr.groupid
      INNER JOIN hosts h ON hgr.hostid = h.hostid
      WHERE ${whereFilter}
      ORDER BY hg.name ASC
    `;
    const [rows] = await db.query(sql, patterns);
    const groups = rows.map(r => r.name);
    
    console.log(`[Groups API] Found ${groups.length} groups: ${groups.join(', ')}`);
    return res.json({ groups });
  } catch (err) {
    console.error('Error fetching groups:', err.message);
    return res.status(500).json({ 
      error: 'Failed to fetch groups',
      message: err.message,
      groups: [] 
    });
  }
});

/**
 * GET /api/problems/stats
 * Returns summary stats for allowed groups
 */
router.get('/stats', async (req, res) => {
  try {
    const whereFilter = buildGroupPatternFilter();
    const patterns = getGroupPatternParams();
    
    const sql = `
      SELECT
        COUNT(DISTINCT e.eventid) AS total_events,
        SUM(CASE WHEN e.value = 1 THEN 1 ELSE 0 END) AS active_problems,
        SUM(CASE WHEN e.value = 0 THEN 1 ELSE 0 END) AS resolved,
        SUM(CASE WHEN t.priority = 5 AND e.value = 1 THEN 1 ELSE 0 END) AS disaster_count,
        SUM(CASE WHEN t.priority = 4 AND e.value = 1 THEN 1 ELSE 0 END) AS high_count,
        SUM(CASE WHEN t.priority = 3 AND e.value = 1 THEN 1 ELSE 0 END) AS average_count
      FROM events e
      JOIN triggers t ON e.objectid = t.triggerid
      JOIN functions f ON t.triggerid = f.triggerid
      JOIN items i ON f.itemid = i.itemid
      JOIN hosts h ON i.hostid = h.hostid
      JOIN hosts_groups hgr ON h.hostid = hgr.hostid
      JOIN hstgrp hg ON hgr.groupid = hg.groupid
      WHERE e.source = 0 AND e.object = 0
        AND ${whereFilter}
      LIMIT 1
    `;

    const [rows] = await db.query(sql, patterns);
    return res.json(rows[0] || {
      total_events: 0,
      active_problems: 0,
      resolved: 0,
      disaster_count: 0,
      high_count: 0,
      average_count: 0
    });
  } catch (err) {
    console.error('Error fetching stats:', err.message);
    return res.status(500).json({
      error: 'Failed to fetch stats',
      message: err.message,
      total_events: 0,
      active_problems: 0,
      resolved: 0,
      disaster_count: 0,
      high_count: 0,
      average_count: 0
    });
  }
});

module.exports = router;