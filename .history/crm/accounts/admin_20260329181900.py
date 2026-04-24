

from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth import get_user_model

from .models import  Banner, Category, Cart, Payment, Product, ProductImage, Receipt, ReceiptItem,Address,Favorite

User = get_user_model()


class CustomUserAdmin(UserAdmin):
    model = User

    list_display = (
        'email',
        'name',
        'profile_visibility',
        'show_email',
        'allow_messaging',
        'receive_notifications',
        'is_staff',
        'is_active'
    )

    list_filter = ('is_staff', 'is_active')

    ordering = ('email',)

    fieldsets = (
        (None, {'fields': ('email', 'password')}),

        ('Personal Info', {
            'fields': (
                'name',
                'phone_number',
                'address',
                'profile_image',
                'profile_visibility',
                'show_email',
                'allow_messaging',
                'receive_notifications'
            )
        }),

        ('Permissions', {
            'fields': (
                'is_staff',
                'is_active',
                'is_superuser',
                'groups',
                'user_permissions'
            )
        }),

        ('Important Dates', {'fields': ('last_login',)}),
    )

    add_fieldsets = (
        (None, {
            'classes': ('wide',),
            'fields': (
                'email',
                'name',
                'password1',
                'password2',
                'profile_image',
                'is_staff',
                'is_active'
            )
        }),
    )

    search_fields = ('email',)
admin.site.register(User, CustomUserAdmin)



@admin.register(Banner)
class BannerAdmin(admin.ModelAdmin):
    list_display = ('id', 'title', 'is_active', 'created_at')
    list_filter = ('is_active',)
    search_fields = ('title',)


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ('categoryId', 'categoryName')
    search_fields = ('categoryName',)





from .models import Product

class ProductImageInline(admin.TabularInline):
    model = ProductImage
    extra = 3

@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    inlines = [ProductImageInline]



@admin.register(Cart)
class CartAdmin(admin.ModelAdmin):
    list_display = ('user', 'product', 'quantity', 'created_at')


@admin.register(Favorite)
class FavoriteAdmin(admin.ModelAdmin):
    list_display = ('user', 'product', 'created_at')




@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ('order_id', 'user', 'amount', 'status', 'created_at')
    list_filter = ('status',)
    search_fields = ('order_id', 'user__email')


from django.contrib import admin
from .models import Receipt, ReceiptItem


class ReceiptItemInline(admin.TabularInline):
    model = ReceiptItem
    extra = 0


@admin.register(Receipt)
class ReceiptAdmin(admin.ModelAdmin):
    list_display = ("id", "user", "total", "status", "created_at")
    inlines = [ReceiptItemInline]


admin.site.register(ReceiptItem)

@admin.register(Address)
class AddressAdmin(admin.ModelAdmin):
    list_display = ("id", "user", "name", "city", "country", "is_default")







