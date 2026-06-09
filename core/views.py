
from django.shortcuts import render, redirect
from .forms import *
from .models import *

CURRENCY_LIST = [
    ("USD", "US Dollar"),
    ("EUR", "Euro"),
    ("GBP", "British Pound"),
    ("JPY", "Japanese Yen"),
    ("AUD", "Australian Dollar"),
    ("CAD", "Canadian Dollar"),
    ("SGD", "Singapore Dollar"),
    ("AED", "UAE Dirham"),
    ("CHF", "Swiss Franc"),
    ("CNY", "Chinese Yuan"),
    ("HKD", "Hong Kong Dollar"),
    ("NZD", "New Zealand Dollar"),
    ("THB", "Thai Baht"),
    ("MYR", "Malaysian Ringgit"),
    ("SAR", "Saudi Riyal"),
    ("QAR", "Qatari Riyal"),
    ("KRW", "South Korean Won"),
    ("IDR", "Indonesian Rupiah"),
    ("PHP", "Philippine Peso"),
    ("VND", "Vietnamese Dong"),
]


def _currency_converter_context(request):
    import json
    import urllib.error
    import urllib.request
    from decimal import Decimal, InvalidOperation, ROUND_HALF_UP

    context = {
        "currencies": CURRENCY_LIST,
        "selected_currency": "USD",
        "amount": "",
        "converted": None,
        "rate": None,
        "rate_date": None,
        "error": None,
    }

    if request.method != "POST":
        return context

    selected = request.POST.get("currency", "USD")
    raw_amount = (request.POST.get("amount") or "").strip()
    context["selected_currency"] = selected
    context["amount"] = raw_amount

    try:
        amount = Decimal(raw_amount)
        if amount < 0:
            raise InvalidOperation
    except (InvalidOperation, ValueError):
        context["error"] = "Please enter a valid positive amount."
        return context

    url = f"https://api.frankfurter.app/latest?from={selected}&to=INR"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "LifeJourney/1.0"},
    )
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode())
        rate = Decimal(str(data["rates"]["INR"]))
        converted = (amount * rate).quantize(
            Decimal("0.01"), rounding=ROUND_HALF_UP
        )
        context["converted"] = f"{converted:,.2f}"
        context["rate"] = f"{rate:,.4f}".rstrip("0").rstrip(".")
        context["rate_date"] = data.get("date")
    except (urllib.error.URLError, KeyError, json.JSONDecodeError):
        context["error"] = (
            "Could not fetch exchange rates. Please try again later."
        )

    return context


def home(request):
    return render(request, "home.html")


from django.shortcuts import render,redirect
from .models import Expense

def expenses(request):

    if request.method=="POST":

        item_id=request.POST.get("item_id")

        if item_id:

            item=Expense.objects.get(
                id=item_id
            )

            item.name=request.POST.get(
                "name"
            )

            item.note=request.POST.get(
                "note"
            )

            item.save()

        else:

            Expense.objects.create(

                name=request.POST.get(
                    "name"
                ),

                note=request.POST.get(
                    "note"
                ),

                expense_type=request.POST.get(
                    "expense_type"
                )
            )

        return redirect(
            "/expenses/"
        )

    needs=Expense.objects.filter(
        expense_type="Need"
    )

    wants=Expense.objects.filter(
        expense_type="Want"
    )

    return render(
        request,
        "expenses.html",
        {
            "needs":needs,
            "wants":wants
        }
    )
from django.shortcuts import render,redirect,get_object_or_404
from .models import Expense

def edit_expense(request,id):

    item=get_object_or_404(
        Expense,
        id=id
    )

    if request.method=="POST":

        item.name=request.POST.get(
            'name'
        )

        item.note=request.POST.get(
            'note'
        )

        item.save()

        return redirect(
            '/expenses/'
        )

    return render(
        request,
        'edit_expense.html',
        {'item':item}
    )


def delete_expense(request,id):

    item=get_object_or_404(
        Expense,
        id=id
    )

    item.delete()

    return redirect(
        '/expenses/'
    )


from .models import MonthlyNote, YearlyMonthSummary

def monthly_expense(request):

    months=[
        "January",
        "February",
        "March",
        "April",
        "May",
        "June",
        "July",
        "August",
        "September",
        "October",
        "November",
        "December"
    ]

    selected=request.GET.get(
        "month",
        "January"
    )

    note_obj=MonthlyNote.objects.filter(
        month=selected
    ).first()


    if request.method=="POST":

        month=request.POST.get(
            "month"
        )

        note=request.POST.get(
            "note"
        )

        obj,created=MonthlyNote.objects.get_or_create(
            month=month
        )

        obj.note=note

        obj.save()

        return redirect(
            f"/monthly-expenses/?month={month}"
        )


    return render(
        request,
        "monthly_notes.html",
        {
            "months":months,
            "selected":selected,
            "note_obj":note_obj
        }
    )


def expense_calendar(request):
    """
    Year selector (2026–2046) -> for each month show
    expense + saving + note in a table grid.
    """
    years = list(range(2026, 2047))
    try:
        selected_year = int(request.GET.get("year", years[0]))
    except ValueError:
        selected_year = years[0]

    months = [
        ("January", "jan"),
        ("February", "feb"),
        ("March", "mar"),
        ("April", "apr"),
        ("May", "may"),
        ("June", "jun"),
        ("July", "jul"),
        ("August", "aug"),
        ("September", "sep"),
        ("October", "oct"),
        ("November", "nov"),
        ("December", "dec"),
    ]

    summaries = {
        obj.month: obj
        for obj in YearlyMonthSummary.objects.filter(year=selected_year)
    }

    from decimal import Decimal, InvalidOperation

    def parse_amount(v):
        s = (v or "").strip().replace("₹", "").replace(",", "")
        if not s:
            return Decimal("0.00")
        try:
            return Decimal(s)
        except (InvalidOperation, ValueError):
            return Decimal("0.00")

    if request.method == "POST":
        action = request.POST.get("action", "save_all")
        post_year = int(request.POST.get("year", selected_year))

        if action == "save_month":
            month_name = request.POST.get("month")
            month_key = request.POST.get("month_key", "")
            obj, _ = YearlyMonthSummary.objects.get_or_create(
                year=post_year, month=month_name
            )
            obj.expense = parse_amount(request.POST.get("expense"))
            obj.saving = parse_amount(request.POST.get("saving"))
            obj.note = request.POST.get("note", "")
            obj.save()
            anchor = f"#month-{month_key}" if month_key else ""
            return redirect(f"/expense-calendar/?year={post_year}&saved=1{anchor}")

        for full, key in months:
            exp_key = f"expense_{key}"
            sav_key = f"saving_{key}"
            note_key = f"note_{key}"

            exp_val = parse_amount(request.POST.get(exp_key))
            sav_val = parse_amount(request.POST.get(sav_key))
            note_val = request.POST.get(note_key, "")

            obj, _ = YearlyMonthSummary.objects.get_or_create(
                year=post_year, month=full
            )
            obj.expense = exp_val
            obj.saving = sav_val
            obj.note = note_val
            obj.save()

        return redirect(f"/expense-calendar/?year={post_year}&saved=1")

    # Build a list for template: each month with its current values
    month_rows = []
    for full, key in months:
        obj = summaries.get(full)
        month_rows.append(
            {
                "full": full,
                "key": key,
                "expense": obj.expense if obj else "",
                "saving": obj.saving if obj else "",
                "note": obj.note if obj else "",
            }
        )

    return render(
        request,
        "expense_calendar.html",
        {
            "years": years,
            "selected_year": selected_year,
            "month_rows": month_rows,
        },
    )

def shopping(r):
 f=ShoppingForm(r.POST or None)
 if f.is_valid():f.save();return redirect('/shopping/')
 return render(r,'shopping.html',{'f':f,'items':Shopping.objects.all()})
def travel(r):
 f=TravelForm(r.POST or None)
 if f.is_valid():f.save();return redirect('/travel/')
 return render(r,'travel.html',{'f':f,'items':Travel.objects.all()})

def travel_planner(request):
    from .models import TravelDestination, TravelExpense, TravelBudget, PackingList, TripPlace, TripOther

    selected_tab = request.GET.get('tab', 'Notes')
    selected_region = request.GET.get('region', 'India')
    selected_destination = request.GET.get('destination')

    # Amount fields are DecimalFields; sanitize input to prevent crashes
    # when user submits empty/invalid values (e.g. “” from the browser).
    from decimal import Decimal, InvalidOperation

    def parse_amount(raw):
        s = (raw or '').strip()
        s = s.replace('“', '').replace('”', '')
        s = s.replace('₹', '').replace(',', '')
        if s == '' or s.lower() == 'none':
            return Decimal('0.00')
        try:
            return Decimal(s)
        except (InvalidOperation, ValueError):
            return Decimal('0.00')

    india_destinations = TravelDestination.objects.filter(region='India')
    foreign_destinations = TravelDestination.objects.filter(region='Foreign')

    destination_obj = None
    expenses = []
    budgets = []
    packing_items = []
    trip_places = []
    trip_others = []

    expense_total = Decimal('0.00')
    budget_total = Decimal('0.00')

    if selected_destination:
        destination_obj = TravelDestination.objects.filter(id=selected_destination).first()
        if destination_obj:
            from django.db.models import Sum
            expenses = TravelExpense.objects.filter(destination=destination_obj)
            budgets = TravelBudget.objects.filter(destination=destination_obj)
            packing_items = PackingList.objects.filter(destination=destination_obj)
            trip_places = TripPlace.objects.filter(destination=destination_obj)
            trip_others = TripOther.objects.filter(destination=destination_obj)
            agg_exp = expenses.aggregate(total=Sum('amount'))['total']
            agg_bud = budgets.aggregate(total=Sum('amount'))['total']
            expense_total = agg_exp if agg_exp is not None else Decimal('0.00')
            budget_total = agg_bud if agg_bud is not None else Decimal('0.00')

    if request.method == "POST":
        action = request.POST.get('action')
        region = request.POST.get('region', selected_region)

        if action == 'add_destination':
            dest = TravelDestination.objects.create(
                name=request.POST.get('name'),
                region=region,
                note=request.POST.get('note', '')
            )
            # After adding, go back to the listing page.
            # User can click the place name to open its Places/Expenses/etc tabs.
            return redirect('/travel-planner/')

        elif action == 'edit_destination':
            dest_id = request.POST.get('dest_id')
            dest = TravelDestination.objects.filter(id=dest_id).first()
            if dest:
                dest.name = request.POST.get('name', dest.name)
                dest.note = request.POST.get('note', dest.note)
                dest.save()
            return redirect(f'/travel-planner/')

        elif action == 'delete_destination':
            dest_id = request.POST.get('destination_id')
            TravelDestination.objects.filter(id=dest_id).delete()
            return redirect(f'/travel-planner/')

        elif action == 'save_notes' and destination_obj:
            destination_obj.note = request.POST.get('trip_notes', '')
            destination_obj.save()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Notes')

        elif action == 'add_expense' and destination_obj:
            TravelExpense.objects.create(
                destination=destination_obj,
                name=request.POST.get('exp_name'),
                amount=parse_amount(request.POST.get('exp_amount')),
                note=request.POST.get('exp_note', '')
            )
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Expenses')

        elif action == 'add_budget' and destination_obj:
            TravelBudget.objects.create(
                destination=destination_obj,
                category=request.POST.get('bud_category'),
                amount=parse_amount(request.POST.get('bud_amount')),
                note=request.POST.get('bud_note', '')
            )
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Budget')

        elif action == 'add_packing' and destination_obj:
            PackingList.objects.create(
                destination=destination_obj,
                item=request.POST.get('pack_item'),
                note=request.POST.get('pack_note', '')
            )
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Packing List')

        elif action == 'toggle_packed' and destination_obj:
            item = PackingList.objects.filter(id=request.POST.get('item_id')).first()
            if item:
                item.packed = not item.packed
                item.save()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Packing List')

        elif action == 'delete_expense' and destination_obj:
            TravelExpense.objects.filter(id=request.POST.get('item_id')).delete()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Expenses')

        elif action == 'delete_budget' and destination_obj:
            TravelBudget.objects.filter(id=request.POST.get('item_id')).delete()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Budget')

        elif action == 'delete_packing' and destination_obj:
            PackingList.objects.filter(id=request.POST.get('item_id')).delete()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Packing List')

        elif action == 'add_place' and destination_obj:
            TripPlace.objects.create(
                destination=destination_obj,
                name=request.POST.get('place_name'),
                note=request.POST.get('place_note', '')
            )
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Places')

        elif action == 'toggle_visited' and destination_obj:
            pl = TripPlace.objects.filter(id=request.POST.get('item_id')).first()
            if pl:
                pl.visited = not pl.visited
                pl.save()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Places')

        elif action == 'delete_place' and destination_obj:
            TripPlace.objects.filter(id=request.POST.get('item_id')).delete()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Places')

        elif action == 'add_other' and destination_obj:
            TripOther.objects.create(
                destination=destination_obj,
                title=request.POST.get('other_title'),
                note=request.POST.get('other_note', '')
            )
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Others')

        elif action == 'delete_other' and destination_obj:
            TripOther.objects.filter(id=request.POST.get('item_id')).delete()
            return redirect(f'/travel-planner/?destination={destination_obj.id}&tab=Others')

    return render(request, 'travel_planner.html', {
        'selected_tab': selected_tab,
        'selected_region': selected_region,
        'india_destinations': india_destinations,
        'foreign_destinations': foreign_destinations,
        'selected_destination': selected_destination,
        'destination_obj': destination_obj,
        'expenses': expenses,
        'expense_total': expense_total,
        'budgets': budgets,
        'budget_total': budget_total,
        'packing_items': packing_items,
        'trip_places': trip_places,
        'trip_others': trip_others,
    })


def currency_converter(request):
    context = _currency_converter_context(request)
    return render(request, "currency_converter.html", context)
