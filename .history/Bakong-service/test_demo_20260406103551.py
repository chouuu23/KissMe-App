#!/usr/bin/env python3
"""
🧪 Bakong Service Demo Test Suite
Test script for validating QR code generation and payment checking
"""

import requests
import json
import time
from datetime import datetime
from typing import Dict, Optional

# Configuration
BASE_URL = "http://127.0.0.1:8000"
TEST_RESULTS = []


class Colors:
    """ANSI color codes for terminal output"""
    GREEN = '\033[92m'
    RED = '\033[91m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    BOLD = '\033[1m'
    END = '\033[0m'


def print_header(title: str):
    """Print a formatted header"""
    print(f"\n{Colors.BOLD}{Colors.BLUE}{'='*60}")
    print(f"  {title}")
    print(f"{'='*60}{Colors.END}\n")


def print_success(message: str):
    """Print a success message"""
    print(f"{Colors.GREEN}✅ {message}{Colors.END}")


def print_error(message: str):
    """Print an error message"""
    print(f"{Colors.RED}❌ {message}{Colors.END}")


def print_warning(message: str):
    """Print a warning message"""
    print(f"{Colors.YELLOW}⚠️  {message}{Colors.END}")


def print_info(message: str):
    """Print an info message"""
    print(f"{Colors.BLUE}ℹ️  {message}{Colors.END}")


def test_generate_qr(amount: float, currency: str, bill_number: str) -> Optional[Dict]:
    """Test QR generation endpoint"""
    try:
        payload = {
            "bank_account": "ly_hour3@bkrt",
            "merchant_name": "KissMe",
            "merchant_city": "Phnom Penh",
            "amount": amount,
            "currency": currency,
            "bill_number": bill_number
        }
        
        response = requests.post(
            f"{BASE_URL}/generate",
            json=payload,
            timeout=10
        )
        
        if response.status_code == 200:
            data = response.json()
            qr = data.get("qr", "")
            md5 = data.get("md5", "")
            
            # Validate QR format
            is_valid_qr = (
                qr.startswith("00020101") and
                len(qr) > 100 and
                "ly_hour3@bkrt" in qr and
                md5 and len(md5) == 32
            )
            
            if is_valid_qr:
                print_success(f"Generated valid QR for {amount} {currency}")
                print_info(f"QR Length: {len(qr)} chars | MD5: {md5}")
                return data
            else:
                print_error(f"Generated QR is invalid format")
                return None
        else:
            print_error(f"Failed to generate QR: {response.status_code}")
            print_info(f"Response: {response.text}")
            return None
            
    except requests.exceptions.ConnectionError:
        print_error("Cannot connect to server. Is it running on http://127.0.0.1:8000?")
        return None
    except Exception as e:
        print_error(f"Error: {str(e)}")
        return None


def test_check_payment(md5: str) -> Optional[Dict]:
    """Test payment check endpoint"""
    try:
        response = requests.get(
            f"{BASE_URL}/check/{md5}",
            timeout=10
        )
        
        if response.status_code == 200:
            data = response.json()
            is_paid = data.get("is_paid", False)
            
            status_text = "PAID ✓" if is_paid else "NOT PAID"
            print_success(f"Payment status checked: {status_text}")
            print_info(f"Raw response: {data.get('raw', 'N/A')}")
            return data
        else:
            print_error(f"Failed to check payment: {response.status_code}")
            return None
            
    except requests.exceptions.ConnectionError:
        print_error("Cannot connect to server")
        return None
    except Exception as e:
        print_error(f"Error: {str(e)}")
        return None


def test_qr_with_different_amounts():
    """Test QR generation with various amounts"""
    print_header("TEST 1: QR Generation with Different Amounts")
    
    test_amounts = [0.50, 5.00, 10.50, 100.00, 9999.99]
    
    for amount in test_amounts:
        bill_num = f"TEST_AMOUNT_{amount}".replace(".", "_")
        result = test_generate_qr(amount, "KHR", bill_num)
        if result:
            TEST_RESULTS.append({
                "test": "Different Amounts",
                "amount": amount,
                "status": "PASS",
                "timestamp": datetime.now().isoformat()
            })
        else:
            TEST_RESULTS.append({
                "test": "Different Amounts",
                "amount": amount,
                "status": "FAIL",
                "timestamp": datetime.now().isoformat()
            })


def test_qr_with_different_currencies():
    """Test QR generation with different currencies"""
    print_header("TEST 2: QR Generation with Different Currencies")
    
    currencies = ["KHR", "USD"]
    
    for currency in currencies:
        bill_num = f"TEST_CURRENCY_{currency}"
        result = test_generate_qr(10.00, currency, bill_num)
        if result:
            TEST_RESULTS.append({
                "test": "Different Currencies",
                "currency": currency,
                "status": "PASS",
                "timestamp": datetime.now().isoformat()
            })
        else:
            TEST_RESULTS.append({
                "test": "Different Currencies",
                "currency": currency,
                "status": "FAIL",
                "timestamp": datetime.now().isoformat()
            })


def test_payment_status_check():
    """Test payment status checking"""
    print_header("TEST 3: Payment Status Checking")
    
    # Generate a QR first
    result = test_generate_qr(5.50, "KHR", "TEST_PAYMENT_CHECK")
    
    if result:
        md5 = result.get("md5")
        print_info(f"Generated QR with MD5: {md5}")
        
        # Check payment status multiple times
        print_info("Checking payment status (should be not paid)...")
        check_result = test_check_payment(md5)
        
        if check_result:
            TEST_RESULTS.append({
                "test": "Payment Status",
                "md5": md5,
                "status": "PASS",
                "timestamp": datetime.now().isoformat()
            })
        else:
            TEST_RESULTS.append({
                "test": "Payment Status",
                "status": "FAIL",
                "timestamp": datetime.now().isoformat()
            })


def test_qr_format_validation():
    """Test QR format validation"""
    print_header("TEST 4: QR Format Validation")
    
    result = test_generate_qr(15.00, "KHR", "TEST_FORMAT_VALIDATION")
    
    if result:
        qr = result.get("qr", "")
        md5 = result.get("md5", "")
        
        validations = {
            "Starts with EMV header": qr.startswith("00020101"),
            "Contains merchant account": "ly_hour3@bkrt" in qr,
            "Length > 100 chars": len(qr) > 100,
            "MD5 is 32 chars": len(md5) == 32,
            "MD5 is hex": all(c in "0123456789abcdef" for c in md5.lower()),
        }
        
        all_valid = True
        for check, result in validations.items():
            if result:
                print_success(f"Format check passed: {check}")
            else:
                print_error(f"Format check failed: {check}")
                all_valid = False
        
        TEST_RESULTS.append({
            "test": "QR Format Validation",
            "status": "PASS" if all_valid else "FAIL",
            "timestamp": datetime.now().isoformat()
        })


def test_concurrent_qr_generation():
    """Test generating multiple QR codes"""
    print_header("TEST 5: Multiple QR Generation")
    
    print_info("Generating 5 QR codes...")
    
    successful = 0
    for i in range(5):
        result = test_generate_qr(
            amount=10.00 + i,
            currency="KHR",
            bill_number=f"CONCURRENT_TEST_{i+1}"
        )
        if result:
            successful += 1
    
    print_info(f"Successfully generated {successful}/5 QR codes")
    
    TEST_RESULTS.append({
        "test": "Concurrent QR Generation",
        "generated": successful,
        "total": 5,
        "status": "PASS" if successful == 5 else "FAIL",
        "timestamp": datetime.now().isoformat()
    })


def print_test_summary():
    """Print test summary"""
    print_header("TEST SUMMARY")
    
    passed = sum(1 for r in TEST_RESULTS if r.get("status") == "PASS")
    failed = sum(1 for r in TEST_RESULTS if r.get("status") == "FAIL")
    total = len(TEST_RESULTS)
    
    print(f"{Colors.BOLD}Results:{Colors.END}")
    print_success(f"Passed: {passed}/{total}")
    
    if failed > 0:
        print_error(f"Failed: {failed}/{total}")
    
    print(f"\n{Colors.BOLD}Details:{Colors.END}")
    for i, result in enumerate(TEST_RESULTS, 1):
        test_name = result.get("test", "Unknown")
        status = result.get("status", "UNKNOWN")
        status_color = Colors.GREEN if status == "PASS" else Colors.RED
        print(f"{i}. {test_name}: {status_color}{status}{Colors.END}")
    
    success_rate = (passed / total * 100) if total > 0 else 0
    print(f"\n{Colors.BOLD}Success Rate: {success_rate:.1f}%{Colors.END}")
    
    return passed, failed, total


def main():
    """Run all tests"""
    print(f"\n{Colors.BOLD}{Colors.BLUE}")
    print("╔═══════════════════════════════════════╗")
    print("║  🧪 BAKONG SERVICE DEMO TEST SUITE  ║")
    print(f"║  Started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}         ║")
    print("╚═══════════════════════════════════════╝")
    print(f"{Colors.END}\n")
    
    # Check server connectivity
    print_info("Checking server connectivity...")
    try:
        response = requests.get(f"{BASE_URL}/docs", timeout=5)
        if response.status_code == 200:
            print_success("Server is running and accessible")
        else:
            print_warning("Server responded but status is not 200")
    except:
        print_error("Cannot connect to server. Please start it with:")
        print(f"python -m uvicorn bakong_service:app --reload")
        return
    
    # Run all tests
    test_qr_with_different_amounts()
    test_qr_with_different_currencies()
    test_payment_status_check()
    test_qr_format_validation()
    test_concurrent_qr_generation()
    
    # Print summary
    passed, failed, total = print_test_summary()
    
    print(f"\n{Colors.BOLD}{Colors.BLUE}")
    print("╔═══════════════════════════════════════╗")
    print(f"║  Tests Completed                      ║")
    print(f"║  Ended: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}           ║")
    print("╚═══════════════════════════════════════╝")
    print(f"{Colors.END}\n")
    
    # Exit with appropriate code
    exit(0 if failed == 0 else 1)


if __name__ == "__main__":
    main()
