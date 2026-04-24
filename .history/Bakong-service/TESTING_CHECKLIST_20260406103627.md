# ✅ Bakong Service Demo - Testing Checklist

## Pre-Flight Checklist

- [ ] Python 3.8+ installed: `python --version`
- [ ] Virtual environment activated
- [ ] Dependencies installed: `pip install fastapi uvicorn bakong-khqr python-dotenv requests`
- [ ] `.env` file exists and has `BAKONG_TOKEN`
- [ ] Server starts without errors
- [ ] Can access http://127.0.0.1:8000/docs

---

## Test Execution Checklist

### Phase 1: Server & Connectivity ✅
- [ ] FastAPI server starts: `python -m uvicorn bakong_service:app --reload`
- [ ] API docs accessible at http://127.0.0.1:8000/docs
- [ ] ReDoc accessible at http://127.0.0.1:8000/redoc
- [ ] No startup errors in console

### Phase 2: Manual Endpoint Tests ✅
- [ ] **Generate QR (KHR):**
  ```bash
  curl -X POST http://127.0.0.1:8000/generate \
    -H "Content-Type: application/json" \
    -d '{"bank_account":"ly_hour3@bkrt","merchant_name":"KissMe","merchant_city":"Phnom Penh","amount":10.50,"currency":"KHR","bill_number":"MANUAL_01"}'
  ```
  - [ ] HTTP 200 response
  - [ ] Returns `qr` and `md5` fields
  - [ ] QR starts with `00020101`
  - [ ] MD5 is 32 characters
  
- [ ] **Generate QR (USD):**
  - [ ] HTTP 200 response
  - [ ] Different currency code in QR
  
- [ ] **Check Payment:**
  ```bash
  curl http://127.0.0.1:8000/check/{MD5}
  ```
  - [ ] HTTP 200 response
  - [ ] Returns `is_paid`, `success`, `raw` fields
  - [ ] Initially shows `is_paid: false`

### Phase 3: Automated Test Suite ✅
- [ ] Run: `python test_demo.py`
- [ ] Test execution completes
- [ ] All 5 test categories pass:
  - [ ] TEST 1: Different Amounts (✅ 5/5)
  - [ ] TEST 2: Different Currencies (✅ 2/2)
  - [ ] TEST 3: Payment Status Check (✅ 1/1)
  - [ ] TEST 4: QR Format Validation (✅ All checks pass)
  - [ ] TEST 5: Concurrent Generation (✅ 5/5)
- [ ] Final success rate is 100%

### Phase 4: QR Code Validation ✅
- [ ] Generate a QR code
- [ ] Scan with phone camera
- [ ] Verify it's recognized as valid payment QR
- [ ] Try scanning with Bakong app if available
- [ ] Confirm payment details are correct

### Phase 5: Payment Flow Testing ✅
- [ ] Generate QR via endpoint
- [ ] Note the MD5
- [ ] Attempt payment via Bakong app
- [ ] Poll payment status with: `curl http://127.0.0.1:8000/check/{MD5}`
- [ ] Verify `is_paid` changes to true after payment

---

## Error Scenarios – Testing

### Scenario 1: Invalid Token
- [ ] Replace BAKONG_TOKEN with invalid value
- [ ] Server should fail to initialize with error message
- [ ] Restore valid token

### Scenario 2: Invalid Currency
- [ ] Try generating with currency "XYZ"
- [ ] Should fail gracefully
- [ ] Use only USD or KHR

### Scenario 3: Missing Parameters
- [ ] Try POST to /generate without required fields
- [ ] Should return 422 validation error
- [ ] Provide all required fields

### Scenario 4: Invalid MD5
- [ ] Try to check payment with fake MD5
- [ ] Should return error or not found
- [ ] Use actual generated MD5

### Scenario 5: Server Timeout
- [ ] Verify requests timeout gracefully after 10 seconds
- [ ] No hanging connections

---

## Performance Checklist

### Load Testing ✅
- [ ] Generate 10 QR codes sequentially
  - [ ] All succeed
  - [ ] Response times consistent
  - [ ] No memory leaks
  
- [ ] Generate 50 QR codes concurrently
  - [ ] All complete successfully
  - [ ] Server remains responsive
  - [ ] No crashes

### Response Time Verification ✅
- [ ] QR Generation: < 2 seconds
- [ ] Payment Check: < 1 second
- [ ] Concurrent operations: < 5 seconds total

---

## Integration Testing

### Django Integration ✅
- [ ] Can call Bakong endpoints from Django views
- [ ] Payment data stored correctly in database
- [ ] QR displayed in payment page
- [ ] Payment check polling works

### Flutter Integration ✅
- [ ] App receives QR correctly
- [ ] QrImageView displays it properly
- [ ] Payment polling updates status
- [ ] App handles errors gracefully

---

## Final Verification

### API Response Validation ✅
- [ ] Generate QR response:
  ```json
  {
    "qr": "00020101...",
    "md5": "8c8a3930e71ca357babaf2ee162965e6"
  }
  ```
  - [ ] `qr` is valid EMV KHQR string
  - [ ] `md5` is valid hex string
  
- [ ] Payment check response:
  ```json
  {
    "success": true,
    "is_paid": false,
    "raw": "NOT_PAID"
  }
  ```
  - [ ] All fields present
  - [ ] Types correct (boolean, string)

### Format Validation ✅
- [ ] QR code format:
  - [ ] Starts with `00020101` (EMV header)
  - [ ] Contains merchant account `ly_hour3@bkrt`
  - [ ] Length between 100-200 chars
  - [ ] Can be parsed by QR scanner
  
- [ ] MD5 hash:
  - [ ] Exactly 32 characters
  - [ ] Hexadecimal (0-9, a-f)
  - [ ] Unique for each QR

---

## Security Checklist

- [ ] BAKONG_TOKEN is kept secret (not in Git)
- [ ] `.env` is in `.gitignore`
- [ ] API accepts only valid payment amounts
- [ ] No SQL injection vulnerabilities
- [ ] CORS properly configured (if using)
- [ ] Input validation on all endpoints
- [ ] Error messages don't leak sensitive data

---

## Documentation Verification

- [ ] README_DEMO.md is accurate
- [ ] DEMO_GUIDE.md covers all scenarios
- [ ] Code comments are clear
- [ ] API documentation auto-generated properly
- [ ] Examples work as written

---

## Sign-Off

**Test Execution Date:** ________________  
**Tester Name:** ________________________  
**Status:** ☐ PASS ☐ FAIL  

**Issues Found:**
```
[List any issues found during testing]
```

**Notes:**
```
[Additional observations or recommendations]
```

---

**Demo is Ready for:** 
- ☐ Client Presentation
- ☐ Production Deployment
- ☐ Integration Testing
- ☐ Performance Benchmarking

---

**Version:** 1.0  
**Last Updated:** April 6, 2026
