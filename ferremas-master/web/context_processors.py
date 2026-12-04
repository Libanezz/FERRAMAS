from django.db.models import Sum
from .models import Producto

def cart_count(request):
    count = Producto.objects.aggregate(total=Sum('cantidad'))['total'] or 0
    return {'cart_count': count}
