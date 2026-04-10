# Deployment Guide & Security Checklist

## Pre-Deployment Security Checklist

### ✅ Completed Fixes

- [x] **CORS Security** - Restricted to approved origins (not '*')
- [x] **Input Validation** - Search, group, and page number validation added
- [x] **Error Handling** - Proper HTTP status codes (500) for errors
- [x] **JSON Validation** - Response format validated before parsing
- [x] **Unused Dependencies** - Removed shimmer package
- [x] **Search Debounce** - Increased from 500ms to 800ms to reduce backend load
- [x] **Stats Error Tracking** - Separate error state for stats endpoint
- [x] **Retry Logic** - Added automatic retry with exponential backoff
- [x] **Environment Configuration** - CORS_ORIGIN configured via .env

---

## Environment Variables Setup

### Backend (.env file)

```env
# Database Configuration
DB_HOST=192.168.201.31          # Your Zabbix database host
DB_USER=ojt                      # Database user
DB_PASSWORD=@p0ll02k25          # Database password (use secure password)
DB_NAME=zabbixv6_v3             # Zabbix database name

# Server Configuration
PORT=8080                        # API server port

# CORS Configuration
# For local development: http://localhost:3000
# For mobile APK: your_server_ip:port or domain
CORS_ORIGIN=http://localhost:3000
```

### Flutter Web Build

```bash
# Build with custom API URL (optional)
flutter build web --dart-define=API_BASE_URL=http://your-server-ip:8080
```

### Flutter APK Build

```bash
# Build with custom API URL for mobile
flutter build apk --dart-define=API_BASE_URL=http://your-server-ip:8080
```

---

## Deployment Steps

### 1. Backend Deployment

```bash
# Install dependencies
cd backend
npm install

# Start backend server (production)
npm start

# Or use PM2 for process management
npm install -g pm2
pm2 start src/index.js --name "zabbix-api"
```

### 2. Web Frontend Deployment

```bash
# Build release version
flutter build web

# Output location: build/web/
# Deploy to any web server (nginx, Apache, etc.)
```

### 3. Mobile APK Deployment

```bash
# Build release APK
flutter build apk --release \
  --dart-define=API_BASE_URL=http://your-server-ip:8080 \
  --dart-define=API_TIMEOUT=60

# Output: build/app/outputs/flutter-app.apk
```

---

## CORS Configuration for Production

Edit `backend/.env` and set `CORS_ORIGIN` to your frontend domain:

```env
# For web deployment on domain
CORS_ORIGIN=https://zabbix-monitor.example.com

# For mobile app - use your server IP (not localhost)
CORS_ORIGIN=http://192.168.201.31:8080

# For multiple origins, update backend/src/index.js ALLOWED_ORIGINS array
```

---

## Security Recommendations

### 🔴 Critical (Must Do)

1. **Change Default Database Password**
   - Update DB_PASSWORD in .env
   - Use strong password (min 16 chars, mix of upper/lower/numbers/symbols)

2. **Enable HTTPS in Production**
   - Use SSL/TLS certificates
   - Redirect HTTP to HTTPS
   - Update all API URLs to use https://

3. **Add API Authentication**
   - Consider adding API key or JWT authentication
   - Validate all requests with authentication token

4. **Database Backups**
   - Regular automated backups
   - Test restore procedures

### 🟡 Important (Should Do)

5. **Rate Limiting**
   - Implement rate limiting to prevent abuse
   - Example: 100 requests/minute per IP

6. **Input Sanitization**
   - Server-side validation already implemented
   - Review periodically for new attack vectors

7. **CORS Whitelist**
   - Only allow your specific frontend domain
   - Never use '*' in production

8. **Database User Permissions**
   - Use least-privilege principle
   - API user should only have read access

### 🟢 Nice to Have

9. **Logging & Monitoring**
   - Log all API requests
   - Monitor error rates
   - Set up alerts for failures

10. **Performance**
    - Enable gzip compression
    - Add caching headers
    - Monitor response times

---

## Troubleshooting

### Connection Error on Mobile

If app can't reach backend:
1. Verify backend is running: `curl http://server-ip:8080/health`
2. Check firewall allows port 8080
3. Ensure mobile device is on same network or has firewall access
4. Update `API_BASE_URL` with correct server IP (not localhost)

### CORS Error in Browser

If getting "CORS blocked" error:
1. Check `CORS_ORIGIN` in `backend/.env`
2. Restart backend server after changing .env
3. Check browser console for exact origin that was blocked
4. Add that origin to `ALLOWED_ORIGINS` in `backend/src/index.js` if needed

### Database Connection Failed

If API returns 500 with "DB connection failed":
1. Verify database is running
2. Check DB credentials in .env
3. Verify network connectivity to database server
4. Check database user has SELECT permissions
5. Review database logs for errors

### Search Not Working

If search returns empty results:
1. Check search input is not too short
2. Search is filtered to allowed patterns (mikrotik, ruiji, zabbix)
3. Update allowed patterns in `backend/src/routes/problems.js` if needed
4. Increase search debounce delay (currently 800ms) if backend is slow

---

## Testing Endpoints

Use curl to test API endpoints:

```bash
# Health check
curl http://localhost:8080/health

# Get problems (page 1)
curl "http://localhost:8080/api/problems?page=1"

# Search problems
curl "http://localhost:8080/api/problems?page=1&search=backup"

# Filter by group
curl "http://localhost:8080/api/problems?page=1&group=mikrotik"

# Get groups
curl http://localhost:8080/api/problems/groups

# Get stats
curl http://localhost:8080/api/problems/stats
```

---

## Performance Optimization

### Backend Optimization

1. Add database indexes for frequently searched columns
2. Implement response caching (Redis recommended)
3. Paginate responses (already implemented - 10 per page)
4. Monitor database query performance

### Frontend Optimization

1. Enable production mode: `flutter build web --release`
2. Common issues already fixed:
   - Removed unused shimmer dependency
   - Optimized widget tree (removed problematic scrolling)
   - Added proper responsive layout
   - Increased search debounce to reduce backend calls

---

## Rollback Procedure

If issues occur after deployment:

```bash
# Stop current backend
pm2 stop zabbix-api

# Restore previous version from git
git checkout previous-commit-hash
npm install
pm2 restart zabbix-api

# Verify health
curl http://localhost:8080/health
```

---

## Support & Monitoring

### Logs to Monitor

- Backend: Check logs for SQL errors, connection failures
- Frontend: Check browser console for API errors
- Database: Monitor query performance and errors

### Metrics to Track

- API response time (should be <500ms)
- Error rate (should be <1%)
- Database query time (should be <100ms)
- User count/concurrency

---

**Last Updated:** April 10, 2026
**Version:** 1.0 - Secure Production Ready
