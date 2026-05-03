from urllib import request
from django.contrib.auth import get_user_model
from rest_framework import generics
from rest_framework import status
from .models import User,Banner,Category,Product,Cart,Payment,Favorite
from .serializers import RegisterSerializer
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework_simplejwt.views import TokenObtainPairView
from .serializers import CustomTokenObtainPairSerializer,BannerSerializer,CategorySerializer,ProductSerializer,CartSerializer,PaymentSerializer,FavoriteSerializer
from rest_framework.generics import ListAPIView,ListCreateAPIView,RetrieveUpdateAPIView,RetrieveUpdateDestroyAPIView

from rest_framework.decorators import api_view, permission_classes
from rest_framework.exceptions import APIException
from rest_framework import serializers

from django.utils import timezone
from .serializers import PrivacySerializer
from .models import Category

from .models import Receipt
from .serializers import ReceiptSerializer

from .models import Address
from .serializers import AddressSerializer

from rest_framework.permissions import IsAuthenticated

import os
import logging
from dotenv import load_dotenv
from bakong_khqr import KHQR

load_dotenv()
logger = logging.getLogger(__name__)

RBK_TOKEN = os.getenv("BAKONG_TOKEN")
khqr = KHQR(RBK_TOKEN) if RBK_TOKEN else None

MERCHANT_ACCOUNT = os.getenv("BAKONG_MERCHANT_ACCOUNT")
MERCHANT_NAME = os.getenv("BAKONG_MERCHANT_NAME", "KissMe")
MERCHANT_CITY = os.getenv("BAKONG_MERCHANT_CITY", "Phnom Penh")



class CustomLoginView(TokenObtainPairView):
    serializer_class = CustomTokenObtainPairSerializer



class ProfileView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user

        return Response({
            "email": user.email,
            "name": user.name,
            "phone_number": user.phone_number,
            "address": user.address,
            "profile_image": request.build_absolute_uri(user.profile_image.url)
            if user.profile_image else None
        })

    def patch(self, request):

        user = request.user

        # update normal fields
        name = request.data.get("name")
        phone = request.data.get("phone_number")
        address = request.data.get("address")

        if name:
            user.name = name

        if phone:
            user.phone_number = phone

        if address:
            user.address = address

        # IMPORTANT: read uploaded image
        if "profile_image" in request.FILES:
            user.profile_image = request.FILES["profile_image"]

        user.save()

        return Response({
            "message": "Profile updated successfully",
            "profile_image": request.build_absolute_uri(user.profile_image.url)
            if user.profile_image else None
        }, status=status.HTTP_200_OK)


class PrivacySettingsView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        serializer = PrivacySerializer(request.user)
        return Response(serializer.data)

    def patch(self, request):
        serializer = PrivacySerializer(
            request.user,
            data=request.data,
            partial=True
        )

        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)

        return Response(serializer.errors, status=400)

class QRRequestSerializer(serializers.Serializer):
    amount = serializers.FloatField()
    currency = serializers.CharField(max_length=10)
    bill_number = serializers.CharField(max_length=120)
    expiration_days = serializers.IntegerField(required=False, min_value=1, max_value=30)


class ForgotPasswordSerializer(serializers.Serializer):
    email = serializers.EmailField()
    new_password = serializers.CharField(min_length=6, write_only=True)



@api_view(["POST"])
@permission_classes([IsAuthenticated])
def generate_qr(request):
    serializer = QRRequestSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    data = serializer.validated_data
    expiration_days = data.get("expiration_days")
    if expiration_days is None:
        try:
            expiration_days = int(os.getenv("BAKONG_QR_EXPIRATION_DAYS", "2"))
        except ValueError:
            expiration_days = 2

    if not khqr:
        raise APIException("BAKONG_TOKEN not configured. Set BAKONG_TOKEN in .env")

    if not MERCHANT_ACCOUNT:
        raise APIException("BAKONG_MERCHANT_ACCOUNT not configured in .env")

    try:
        # Validate currency (Bakong supports USD and KHR)
        currency = data["currency"].upper()
        if currency not in ["USD", "KHR"]:
            raise APIException(f"Invalid currency: {currency}. Supported: USD, KHR")

        amount = float(data["amount"])
        user_phone = request.user.phone_number or "855966773567"
        
        # Log the QR parameters for debugging
        logger.info(f"🔄 Generating QR: account={MERCHANT_ACCOUNT}, amount={amount} {currency}, bill={data['bill_number']}, phone={user_phone}")
        
        qr = khqr.create_qr(
            bank_account=MERCHANT_ACCOUNT,
            merchant_name=MERCHANT_NAME,
            merchant_city=MERCHANT_CITY,
            amount=amount,
            currency=currency,
            store_label=MERCHANT_NAME,
            phone_number=user_phone,
            bill_number=data["bill_number"],
            terminal_label="Cashier-01",
            static=False,
        )

        logger.info(f"✅ QR generated successfully: {qr[:50]}...")
        md5 = khqr.generate_md5(qr)

        # Save or update Payment with md5 so we can track paid status
        order_id = request.data.get('order_id') or md5
        payment, created = Payment.objects.get_or_create(
            bakong_md5=md5,
            defaults={
                'user': request.user,
                'order_id': order_id,
                'amount': data['amount'],
                'status': 'pending'
            }
        )

        if not created:
            payment.amount = data['amount']
            payment.order_id = order_id
            payment.save()

        return Response(
            {
                "qr": qr,
                "md5": md5,
                "expiration_days": expiration_days,
                "generated_at": timezone.now().isoformat(),
            },
            status=status.HTTP_201_CREATED,
        )

    except Exception as e:
        logger.error(f"QR Generation Error: {str(e)}", exc_info=True)
        raise APIException(f"Failed to generate QR: {str(e)}")


@api_view(["GET"])
@permission_classes([IsAuthenticated])
def check_payment(request, md5):
    if not khqr:
        raise APIException("BAKONG_TOKEN not configured. Set BAKONG_TOKEN in .env")

    try:
        result = khqr.check_payment(md5)

        is_paid = False
        if isinstance(result, str):
            is_paid = result.upper() == "PAID"
        elif isinstance(result, dict):
            status_value = result.get("data", {}).get("transactionStatus")
            if status_value and status_value.upper() in ["SUCCESS", "PAID"]:
                is_paid = True

        payment = Payment.objects.filter(bakong_md5=md5).first()
        if payment and is_paid and payment.status != 'paid':
            payment.status = 'paid'
            payment.paid_at = timezone.now()
            payment.save()

        return Response({"success": True, "is_paid": is_paid, "raw": result})

    except Exception as e:
        raise APIException(str(e))


@api_view(["POST"])
def forgot_password(request):
    serializer = ForgotPasswordSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    email = serializer.validated_data["email"].strip().lower()
    new_password = serializer.validated_data["new_password"]

    user = get_user_model().objects.filter(email__iexact=email).first()
    if not user:
        return Response(
            {"error": "No account found for that email address."},
            status=status.HTTP_404_NOT_FOUND,
        )

    user.set_password(new_password)
    user.save(update_fields=["password"])

    return Response({"message": "Password reset successfully."}, status=status.HTTP_200_OK)


class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = RegisterSerializer





class BannerListView(ListAPIView):
    queryset = Banner.objects.filter(is_active=True)
    serializer_class = BannerSerializer

    def get_serializer_context(self):
        return {'request': self.request}
    




@api_view(['GET'])
def get_categories(request):
    categories = Category.objects.all()
    serializer = CategorySerializer(categories, many=True)
    return Response(serializer.data)

from rest_framework.generics import ListAPIView, RetrieveAPIView


class ProductListView(ListAPIView):
    serializer_class = ProductSerializer

    def get_queryset(self):
        queryset = Product.objects.filter(is_active=True)

        category_id = self.request.query_params.get('category')

        if category_id:
            queryset = queryset.filter(category__categoryId=category_id)

        return queryset

    def get_serializer_context(self):
        return {'request': self.request}


class ProductDetailView(RetrieveAPIView):
    queryset = Product.objects.filter(is_active=True)
    serializer_class = ProductSerializer
    lookup_field = 'id'

    def get_serializer_context(self):
        return {'request': self.request}





class CartListCreateView(ListCreateAPIView):
    serializer_class = CartSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Cart.objects.filter(user=self.request.user)

    def create(self, request, *args, **kwargs):
        product_id = request.data.get("product")
        quantity = int(request.data.get("quantity", 1))

        cart_item = Cart.objects.filter(
            user=request.user,
            product_id=product_id
        ).first()

        # If product already exists → increase quantity
        if cart_item:
            cart_item.quantity += quantity
            cart_item.save()

            serializer = self.get_serializer(cart_item)
            return Response(serializer.data, status=status.HTTP_200_OK)

        # If product not in cart → create new
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        serializer.save(user=request.user)

        return Response(serializer.data, status=status.HTTP_201_CREATED)
        
class CartDetailView(RetrieveUpdateDestroyAPIView):
    serializer_class = CartSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Cart.objects.filter(user=self.request.user)


class FavoriteListCreateView(ListCreateAPIView):
    serializer_class = FavoriteSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Favorite.objects.filter(user=self.request.user).order_by('-created_at')

    def create(self, request, *args, **kwargs):
        product_id = request.data.get("product")

        favorite = Favorite.objects.filter(
            user=request.user,
            product_id=product_id
        ).first()

        if favorite:
            serializer = self.get_serializer(favorite)
            return Response(serializer.data, status=status.HTTP_200_OK)

        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        serializer.save(user=request.user)

        return Response(serializer.data, status=status.HTTP_201_CREATED)


class FavoriteDetailView(RetrieveUpdateDestroyAPIView):
    serializer_class = FavoriteSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Favorite.objects.filter(user=self.request.user)
    

class PaymentListCreateView(ListCreateAPIView):
    serializer_class = PaymentSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Payment.objects.filter(user=self.request.user).order_by('-paid_at')

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class PaymentUpdateView(RetrieveUpdateAPIView):
    serializer_class = PaymentSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Payment.objects.filter(user=self.request.user)

class ChangePasswordView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):

        user = request.user
        old_password = request.data.get("old_password")
        new_password = request.data.get("new_password")

        if not user.check_password(old_password):
            return Response(
                {"error": "Old password is incorrect"},
                status=status.HTTP_400_BAD_REQUEST
            )

        user.set_password(new_password)
        user.save()

        return Response({"message": "Password updated successfully"})


class CreateReceipt(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):

        serializer = ReceiptSerializer(
            data=request.data,
            context={"request": request}
        )

        if serializer.is_valid():

            receipt = serializer.save()

            return Response({
                "receipt_id": receipt.id
            })

        print(serializer.errors)

        return Response(serializer.errors, status=400)




class UserReceiptsView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        receipts = Receipt.objects.filter(user=request.user).order_by("-created_at")
        serializer = ReceiptSerializer(receipts, many=True)
        return Response(serializer.data)


class AddressListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        addresses = Address.objects.filter(user=request.user)
        serializer = AddressSerializer(addresses, many=True)
        return Response(serializer.data)