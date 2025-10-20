#!/usr/bin/env python3
"""
Quick API test script for PackageSorter
Tests the /packages/sort/ endpoint with sample data
"""

import requests
import json

API_URL = "http://localhost:8000"

def test_sort_endpoint():
    """Test the package sorting endpoint"""
    print("🧪 Testing PackageSorter API...")
    print(f"API URL: {API_URL}")
    print("-" * 50)

    # Sample packages
    test_packages = {
        "packages": [
            {
                "name": "Small Box",
                "height": 10,
                "width": 10,
                "length": 10,
                "weight": 5
            },
            {
                "name": "Heavy Box",
                "height": 50,
                "width": 50,
                "length": 50,
                "weight": 25
            },
            {
                "name": "Bulky Box",
                "height": 160,
                "width": 50,
                "length": 50,
                "weight": 15
            },
            {
                "name": "Rejected Package",
                "height": 200,
                "width": 100,
                "length": 100,
                "weight": 30
            }
        ]
    }

    try:
        # Test the sort endpoint
        response = requests.post(
            f"{API_URL}/packages/sort/",
            json=test_packages,
            headers={"Content-Type": "application/json"}
        )

        if response.status_code == 200:
            print("✅ API is working!")
            print("\nResults:")
            print("=" * 50)

            results = response.json()
            for pkg in results['packages']:
                print(f"\n📦 {pkg['name']}")
                print(f"   Dimensions: {pkg['height']}×{pkg['width']}×{pkg['length']} cm")
                print(f"   Weight: {pkg['weight']} kg")
                print(f"   Volume: {pkg['volume']:,} cm³")
                print(f"   Bulky: {'Yes' if pkg['isBulky'] else 'No'}")
                print(f"   Heavy: {'Yes' if pkg['isHeavy'] else 'No'}")
                print(f"   ➡️  Category: {pkg['category']}")

            # Summary
            print("\n" + "=" * 50)
            print("Summary:")
            standard = sum(1 for p in results['packages'] if p['category'] == 'STANDARD')
            special = sum(1 for p in results['packages'] if p['category'] == 'SPECIAL')
            rejected = sum(1 for p in results['packages'] if p['category'] == 'REJECTED')

            print(f"  STANDARD: {standard}")
            print(f"  SPECIAL: {special}")
            print(f"  REJECTED: {rejected}")

        else:
            print(f"❌ API Error: {response.status_code}")
            print(response.text)

    except requests.exceptions.ConnectionError:
        print("❌ Connection Error!")
        print("Make sure the API server is running:")
        print("  Run: ./start.sh")
        print(f"  Or: cd api && uvicorn main:app --reload --port 8000")

    except Exception as e:
        print(f"❌ Error: {e}")

if __name__ == "__main__":
    test_sort_endpoint()
