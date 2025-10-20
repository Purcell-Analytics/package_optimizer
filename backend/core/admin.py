from django.contrib import admin
from .models import Package

@admin.register(Package)
class PackageAdmin(admin.ModelAdmin):
    list_display = ['package_id', 'name', 'height', 'width', 'length', 'weight']
    list_filter = ['package_id', 'name']
    search_fields = ['package_id', 'name']