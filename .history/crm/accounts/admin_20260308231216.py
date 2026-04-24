from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User,Banner,Category,Cart,Payment
from .models import ProductImage


from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User


class CustomUserAdmin(UserAdmin):
    model = User

    list_display = (
        'email',
        'name',
        'is_staff',
        'is_active',
        'push_notifications',
        'email_notifications',
        'profile_private'
    )

    list_filter = (
        'is_staff',
        'is_active',
        'push_notifications',
        'email_notifications',
        'profile_private'
    )

    ordering = ('email',)

    fieldsets = (
        (None, {
            'fields': ('email', 'password')
        }),

        ('Personal Info', {
            'fields': (
                'name',
                'phone_number',
                'address',
                'profile_image'
            )
        }),

        ('Privacy Settings', {
            'fields': (
                'push_notifications',
                'email_notifications',
                'profile_private',
                'show_online_status'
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

        ('Important Dates', {
            'fields': ('last_login',)
        }),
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
            ),
        }),
    )

    search_fields = ('email', 'name')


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




@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ('order_id', 'user', 'amount', 'status', 'created_at')
    list_filter = ('status',)
    search_fields = ('order_id', 'user__email')






