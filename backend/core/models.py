from django.db import models
import uuid

class Package(models.Model):
    package_id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    name = models.CharField(max_length=255)

    # dimensions in cm
    height = models.IntegerField()
    width = models.IntegerField()
    length = models.IntegerField()

    # weight in kg
    weight = models.IntegerField()
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.package_id} - {self.name} - {self.height}x{self.width}x{self.length} - {self.weight}kg"