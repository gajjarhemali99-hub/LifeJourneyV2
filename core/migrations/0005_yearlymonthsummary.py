from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('core', '0004_tripplace_tripother'),
    ]

    operations = [
        migrations.CreateModel(
            name='YearlyMonthSummary',
            fields=[
                ('id', models.AutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('year', models.IntegerField(choices=[(y, str(y)) for y in range(2026, 2047)])),
                ('month', models.CharField(choices=[('January', 'January'), ('February', 'February'), ('March', 'March'), ('April', 'April'), ('May', 'May'), ('June', 'June'), ('July', 'July'), ('August', 'August'), ('September', 'September'), ('October', 'October'), ('November', 'November'), ('December', 'December')], max_length=20)),
                ('expense', models.DecimalField(decimal_places=2, default=0, max_digits=12)),
                ('saving', models.DecimalField(decimal_places=2, default=0, max_digits=12)),
                ('note', models.TextField(blank=True)),
            ],
            options={
                'unique_together': {('year', 'month')},
            },
        ),
    ]

