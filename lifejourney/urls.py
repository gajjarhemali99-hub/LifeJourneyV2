
from django.urls import path
from core.views import *
urlpatterns=[path('',home),
             path('expenses/',expenses),
            path(
                'expense/edit/<int:id>/',
                edit_expense,
                name='edit_expense'
            ),

            path(
                'expense/delete/<int:id>/',
                delete_expense,
                name='delete_expense'
            ),
            path(
                'monthly-expenses/',
                monthly_expense,
                name='monthly_expense'
                ),
            path(
                'expense-calendar/',
                expense_calendar,
                name='expense_calendar'
                ),
             path('shopping/',shopping),
             path('travel/',travel),
             path('travel-planner/',travel_planner),
             path('currency-converter/',currency_converter)]
