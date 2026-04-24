from django.contrib import admin
from django.contrib.auth.admin import UserAdmin

from .models import (
User,
Banner,
Category,
Product,
ProductImage,
Cart,
Payment,
Receipt,
ReceiptItem,
Order,
OrderItem
)

class CustomUserAdmin(UserAdmin):
    model = User


list_display = (
    "email",
    "name",
    "profile_visibility",
    "show_email",
    "allow_messaging",
    "receive_notifications",
    "is_staff",
    "is_active",
)

list_filter = ("is_staff", "is_active")

ordering = ("email",)

fieldsets = (
    (None, {"fields": ("email", "password")}),

    ("Personal Info", {
        "fields": (
            "name",
            "phone_number",
            "address",
            "profile_image",
            "profile_visibility",
            "show_email",
            "allow_messaging",
            "receive_notifications",
        )
    }),

    ("Permissions", {
        "fields": (
            "is_staff",
            "is_active",
            "is_superuser",
            "groups",
            "user_permissions",
        )
    }),

    ("Important Dates", {"fields": ("last_login",)}),
)

add_fieldsets = (
    (None, {
        "classes": ("wide",),
        "fields": (
            "email",
            "name",
            "password1",
            "password2",
            "profile_image",
            "is_staff",
            "is_active",
        ),
    }),
)

search_fields = ("email",)


admin.site.register(User, CustomUserAdmin)

# Banner

@admin.register(Banner)
class BannerAdmin(admin.ModelAdmin):
    list_display = ("id", "title", "is_active", "created_at")
    list_filter = ("is_active",)
    search_fields = ("title",)

# Category

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("categoryId", "categoryName")
    search_fields = ("categoryName",)

# Product Images inline

class ProductImageInline(admin.TabularInline):
    model = ProductImage
    extra = 3

# Product

@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    inlines = [ProductImageInline]

# Cart

@admin.register(Cart)
class CartAdmin(admin.ModelAdmin):
    list_display = ("user", "product", "quantity", "created_at")

# Payment

@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ("order_id", "user", "amount", "status", "created_at")
    list_filter = ("status",)
    search_fields = ("order_id", "user__email")

# Receipt

class ReceiptItemInline(admin.TabularInline):
    model = ReceiptItem
    extra = 0

@admin.register(Receipt)
class ReceiptAdmin(admin.ModelAdmin):
    list_display = ("id", "user", "total", "status", "created_at")
    inlines = [ReceiptItemInline]

admin.site.register(ReceiptItem)

# Order

admin.site.register(Order)
admin.site.register(OrderItem)
