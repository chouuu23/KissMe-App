from django.urls import path
from .views import AddressListView, ChangePasswordView, CreateReceipt, PrivacySettingsView, RegisterView, ProfileView, CustomLoginView, BannerListView, UserReceiptsView, get_categories, ProductListView, ProductDetailView, CartListCreateView, CartDetailView, FavoriteListCreateView, FavoriteDetailView, PaymentListCreateView, PaymentUpdateView, generate_qr, check_payment, forgot_password
from rest_framework_simplejwt.views import (
    TokenRefreshView,
)

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', CustomLoginView.as_view(), name='login'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('forgot-password/', forgot_password, name='forgot-password'),
    path('profile/', ProfileView.as_view(), name='profile'),
    path('banners/', BannerListView.as_view(), name='banner-list'),
    path('categories/', get_categories),
    path('products/', ProductListView.as_view(), name='product-list'),
    path('products/<int:id>/', ProductDetailView.as_view(), name='product-detail'),
    path('cart/', CartListCreateView.as_view(), name='cart-list-create'),
    path('cart/<int:pk>/', CartDetailView.as_view(), name='cart-detail'),
    path('favorites/', FavoriteListCreateView.as_view(), name='favorite-list-create'),
    path('favorites/<int:pk>/', FavoriteDetailView.as_view(), name='favorite-detail'),
    path('payments/', PaymentListCreateView.as_view(), name='payment-list-create'),
    path('payments/<int:pk>/', PaymentUpdateView.as_view(), name='payment-update'),
    path('bakong/generate/', generate_qr, name='bakong-generate'),
    path('bakong/check/<str:md5>/', check_payment, name='bakong-check'),
    path("privacy-settings/", PrivacySettingsView.as_view()),
    path("change-password/", ChangePasswordView.as_view()),
    path("receipts/create/", CreateReceipt.as_view()),
    path("receipts/", UserReceiptsView.as_view()),
    path('addresses/', AddressListView.as_view(), name='addresses'),
]