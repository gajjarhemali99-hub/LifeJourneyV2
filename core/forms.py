
from django import forms
from .models import *
class ExpenseForm(forms.ModelForm):
 class Meta:model=Expense;fields='__all__'
class ShoppingForm(forms.ModelForm):
 class Meta:model=Shopping;fields='__all__'
class TravelForm(forms.ModelForm):
 class Meta:model=Travel;fields='__all__'
