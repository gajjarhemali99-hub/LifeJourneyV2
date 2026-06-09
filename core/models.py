
from django.db import models
class Expense(models.Model):

    TYPE_CHOICES = (
        ('Need','Need'),
        ('Want','Want')
    )

    name=models.CharField(max_length=100)

    expense_type=models.CharField(
        max_length=20,
        choices=TYPE_CHOICES
    )

    note=models.TextField(blank=True)

    def __str__(self):
        return self.name

from django.db import models

class MonthlyNote(models.Model):

    MONTHS=(
        ('January','January'),
        ('February','February'),
        ('March','March'),
        ('April','April'),
        ('May','May'),
        ('June','June'),
        ('July','July'),
        ('August','August'),
        ('September','September'),
        ('October','October'),
        ('November','November'),
        ('December','December')
    )

    month=models.CharField(
        max_length=20,
        choices=MONTHS
    )

    note=models.TextField()

    created=models.DateTimeField(
        auto_now_add=True
    )

    def __str__(self):
        return self.month

class Shopping(models.Model):
 item=models.CharField(max_length=100)
 kind=models.CharField(max_length=20)

class Travel(models.Model):
 destination=models.CharField(max_length=100)
 country=models.CharField(max_length=20)

class TravelDestination(models.Model):
    REGION_CHOICES = (
        ('India','India'),
        ('Foreign','Foreign')
    )
    name=models.CharField(max_length=100)
    region=models.CharField(max_length=20, choices=REGION_CHOICES)
    note=models.TextField(blank=True)
    created=models.DateTimeField(auto_now_add=True)
    def __str__(self):
        return self.name

class TravelExpense(models.Model):
    destination=models.ForeignKey(TravelDestination, on_delete=models.CASCADE, related_name='expenses')
    name=models.CharField(max_length=100)
    amount=models.DecimalField(max_digits=10, decimal_places=2)
    note=models.TextField(blank=True)
    def __str__(self):
        return f"{self.name} - {self.amount}"

class TravelBudget(models.Model):
    destination=models.ForeignKey(TravelDestination, on_delete=models.CASCADE, related_name='budgets')
    category=models.CharField(max_length=100)
    amount=models.DecimalField(max_digits=10, decimal_places=2)
    note=models.TextField(blank=True)
    def __str__(self):
        return f"{self.category} - {self.amount}"

class PackingList(models.Model):
    destination=models.ForeignKey(TravelDestination, on_delete=models.CASCADE, related_name='packing_items')
    item=models.CharField(max_length=100)
    packed=models.BooleanField(default=False)
    note=models.TextField(blank=True)
    def __str__(self):
        return self.item

class TripPlace(models.Model):
    destination=models.ForeignKey(TravelDestination, on_delete=models.CASCADE, related_name='trip_places')
    name=models.CharField(max_length=100)
    visited=models.BooleanField(default=False)
    note=models.TextField(blank=True)
    def __str__(self):
        return self.name

class TripOther(models.Model):
    destination=models.ForeignKey(TravelDestination, on_delete=models.CASCADE, related_name='trip_others')
    title=models.CharField(max_length=100)
    note=models.TextField(blank=True)
    def __str__(self):
        return self.title


class YearlyMonthSummary(models.Model):
    """
    Stores total expense & saving for a given year+month.
    Used by the Expense Manager calendar view.
    """
    YEAR_CHOICES = [(y, str(y)) for y in range(2026, 2047)]
    MONTHS = (
        ('January', 'January'),
        ('February', 'February'),
        ('March', 'March'),
        ('April', 'April'),
        ('May', 'May'),
        ('June', 'June'),
        ('July', 'July'),
        ('August', 'August'),
        ('September', 'September'),
        ('October', 'October'),
        ('November', 'November'),
        ('December', 'December'),
    )

    year = models.IntegerField(choices=YEAR_CHOICES)
    month = models.CharField(max_length=20, choices=MONTHS)
    expense = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    saving = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    note = models.TextField(blank=True)

    class Meta:
        unique_together = ('year', 'month')

    def __str__(self):
        return f"{self.month} {self.year}"
