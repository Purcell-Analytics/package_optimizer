"""
FastAPI main application - PackageSorter
Package Classification and Sorting System
"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import List, Literal
import os
import sys
import django

# Add the backend directory to Python path for Django imports
backend_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'backend')
sys.path.insert(0, backend_path)

# Setup Django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'thoughtful.settings')
django.setup()

# Now we can import Django models
from core.models import Package as DjangoPackage

app = FastAPI(
    title="PackageSorter API",
    description="Package classification and sorting system",
    version="1.0.0"
)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",  # Vite dev server default
        "http://127.0.0.1:5173",
        "http://localhost:5174",  # Vite alternative port
        "http://127.0.0.1:5174",
        "http://localhost:3000",  # Alternative React dev
        "http://127.0.0.1:3000",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Pydantic Models
class Package(BaseModel):
    name: str
    height: float = Field(gt=0, description="Height in cm")
    width: float = Field(gt=0, description="Width in cm")
    length: float = Field(gt=0, description="Length in cm")
    weight: float = Field(gt=0, description="Weight in kg")

class ClassifiedPackage(Package):
    volume: float
    category: Literal["STANDARD", "SPECIAL", "REJECTED"]
    isBulky: bool
    isHeavy: bool

class SortRequest(BaseModel):
    packages: List[Package]

class SortResponse(BaseModel):
    packages: List[ClassifiedPackage]

class PackageResponse(BaseModel):
    package_id: str
    name: str
    height: int
    width: int
    length: int
    weight: int

# Classification Logic
def classify_package(package: Package) -> ClassifiedPackage:
    """
    Classify a package based on its dimensions and weight.

    Rules:
    - Bulky: volume >= 1,000,000 cm³ OR any dimension >= 150 cm
    - Heavy: weight >= 20 kg
    - STANDARD: not bulky and not heavy
    - SPECIAL: bulky OR heavy (but not both)
    - REJECTED: bulky AND heavy
    """
    volume = package.height * package.width * package.length

    # Check if bulky
    is_bulky = (
        volume >= 1_000_000 or
        package.height >= 150 or
        package.width >= 150 or
        package.length >= 150
    )

    # Check if heavy
    is_heavy = package.weight >= 20

    # Determine category
    if is_bulky and is_heavy:
        category = "REJECTED"
    elif is_bulky or is_heavy:
        category = "SPECIAL"
    else:
        category = "STANDARD"

    return ClassifiedPackage(
        name=package.name,
        height=package.height,
        width=package.width,
        length=package.length,
        weight=package.weight,
        volume=volume,
        category=category,
        isBulky=is_bulky,
        isHeavy=is_heavy
    )

# Routes
@app.get("/")
async def root():
    return {
        "message": "PackageSorter API",
        "version": "1.0.0",
        "endpoints": {
            "/packages/sort/": "POST - Sort and classify packages",
            "/packages/": "GET/POST - CRUD operations for packages",
            "/packages/{package_id}/": "GET/PUT/DELETE - Individual package operations"
        }
    }

@app.post("/packages/sort/", response_model=SortResponse)
async def sort_packages(request: SortRequest):
    """
    Sort and classify packages based on their dimensions and weight.

    Returns classified packages with:
    - volume calculation
    - bulky flag
    - heavy flag
    - category (STANDARD, SPECIAL, REJECTED)
    """
    if not request.packages:
        raise HTTPException(status_code=400, detail="No packages provided")

    classified_packages = [classify_package(pkg) for pkg in request.packages]

    return SortResponse(packages=classified_packages)

@app.get("/packages/")
async def list_packages():
    """
    List all packages from Django database.
    """
    packages = DjangoPackage.objects.all()
    return [
        {
            "package_id": str(pkg.package_id),
            "name": pkg.name,
            "height": pkg.height,
            "width": pkg.width,
            "length": pkg.length,
            "weight": pkg.weight,
            "created_at": pkg.created_at.isoformat(),
            "updated_at": pkg.updated_at.isoformat(),
        }
        for pkg in packages
    ]

@app.post("/packages/")
async def create_package(package: Package):
    """
    Create a new package in Django database.
    """
    django_package = DjangoPackage.objects.create(
        name=package.name,
        height=int(package.height),
        width=int(package.width),
        length=int(package.length),
        weight=int(package.weight)
    )

    return {
        "package_id": str(django_package.package_id),
        "name": django_package.name,
        "height": django_package.height,
        "width": django_package.width,
        "length": django_package.length,
        "weight": django_package.weight,
        "created_at": django_package.created_at.isoformat(),
        "updated_at": django_package.updated_at.isoformat(),
    }

@app.get("/packages/{package_id}/")
async def get_package(package_id: str):
    """
    Get a specific package by ID.
    """
    try:
        package = DjangoPackage.objects.get(package_id=package_id)
        return {
            "package_id": str(package.package_id),
            "name": package.name,
            "height": package.height,
            "width": package.width,
            "length": package.length,
            "weight": package.weight,
            "created_at": package.created_at.isoformat(),
            "updated_at": package.updated_at.isoformat(),
        }
    except DjangoPackage.DoesNotExist:
        raise HTTPException(status_code=404, detail="Package not found")

@app.put("/packages/{package_id}/")
async def update_package(package_id: str, package: Package):
    """
    Update a package by ID.
    """
    try:
        django_package = DjangoPackage.objects.get(package_id=package_id)
        django_package.name = package.name
        django_package.height = int(package.height)
        django_package.width = int(package.width)
        django_package.length = int(package.length)
        django_package.weight = int(package.weight)
        django_package.save()

        return {
            "package_id": str(django_package.package_id),
            "name": django_package.name,
            "height": django_package.height,
            "width": django_package.width,
            "length": django_package.length,
            "weight": django_package.weight,
            "created_at": django_package.created_at.isoformat(),
            "updated_at": django_package.updated_at.isoformat(),
        }
    except DjangoPackage.DoesNotExist:
        raise HTTPException(status_code=404, detail="Package not found")

@app.delete("/packages/{package_id}/")
async def delete_package(package_id: str):
    """
    Delete a package by ID.
    """
    try:
        package = DjangoPackage.objects.get(package_id=package_id)
        package.delete()
        return {"message": "Package deleted successfully"}
    except DjangoPackage.DoesNotExist:
        raise HTTPException(status_code=404, detail="Package not found")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
