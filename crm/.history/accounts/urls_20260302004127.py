from django.urls import path
from .views import RegisterView, ProfileView, CustomLoginView,BannerListView,CategoryListCreateView,ProductListView,ProductDetailView,CartListCreateView,CartDeleteView,PaymentListCreateView,PaymentUpdateView
from rest_framework_simplejwt.views import (
    TokenRefreshView,PaymentUpdateView
)

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', CustomLoginView.as_view(), name='login'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('profile/', ProfileView.as_view(), name='profile'),
    path('banners/', BannerListView.as_view(), name='banner-list'),
    path('categories/', CategoryListCreateView.as_view(), name='category-list-create'),
    path('products/', ProductListView.as_view(), name='product-list'),
    path('products/<int:id>/', ProductDetailView.as_view(), name='product-detail'),
    path('cart/', CartListCreateView.as_view(), name='cart-list-create'),
    path('cart/<int:pk>/', CartDeleteView.as_view(), name='cart-delete'),
    path('payments/', PaymentListCreateView.as_view(), name='payment-list-create'),
    path('payments/<int:pk>/', PaymentUpdateView.as_view(), name='payment-update'),
]