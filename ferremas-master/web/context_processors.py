from .models import Producto
from django.db.models import Sum
from django.db.models.functions import Coalesce

def cart_count(request):
    total = Producto.objects.aggregate(total=Coalesce(Sum('cantidad'), 0))['total']
    return {'cart_count': total}
