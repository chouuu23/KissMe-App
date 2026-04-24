from rest_framework import serializers
from .models import User, Banner,Category,Product,Cart,ProductImage,Favorite
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from .models import Address
from .models import Category
from .models import Payment



class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):

    def validate(self, attrs):
        data = super().validate(attrs)

        return {
            "access_token": data["access"],
            "refresh_token": data["refresh"],
        }


from django.contrib.auth import get_user_model
from rest_framework import serializers
from .models import Address

User = get_user_model()

from django.contrib.auth import get_user_model
from rest_framework import serializers
from .models import Address

User = get_user_model()


class RegisterSerializer(serializers.ModelSerializer):

    city = serializers.CharField(write_only=True)
    country = serializers.CharField(write_only=True)

    class Meta:
        model = User
        fields = [
            "email",
            "name",
            "phone_number",
            "address",
            "city",
            "country",
            "password"
        ]

    def create(self, validated_data):

        city = validated_data.pop("city")
        country = validated_data.pop("country")
        street = validated_data.pop("address")

        user = User.objects.create_user(**validated_data)

        Address.objects.create(
            user=user,
            name="Home",
            recipient_name=user.name,
            phone=user.phone_number,
            street=street,
            city=city,
            state=city,
            zip_code="",
            country=country,
            type="Home",
            is_default=True
        )

        return user
    




class BannerSerializer(serializers.ModelSerializer):
    image = serializers.SerializerMethodField()

    class Meta:
        model = Banner
        fields = ['id', 'title', 'image', 'is_active', 'created_at']

    def get_image(self, obj):
        request = self.context.get('request')
        if obj.image:
            return request.build_absolute_uri(obj.image.url)
        return None
    


class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = ['categoryId', 'categoryName']




class ProductImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProductImage
        fields = ['id','image','color','price','description']


class ProductSerializer(serializers.ModelSerializer):
    images = ProductImageSerializer(many=True, read_only=True)

    class Meta:
        model = Product
        fields = '__all__'



class CartSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)
    product_price = serializers.CharField(source="product.price", read_only=True)
    product_image = serializers.ImageField(source="product.image", read_only=True)

    class Meta:
        model = Cart
        fields = [
            "id",
            "product",
            "product_name",
            "product_price",
            "product_image",
            "quantity"
        ]


class FavoriteSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)
    product_price = serializers.CharField(source="product.price", read_only=True)
    product_image = serializers.ImageField(source="product.image", read_only=True)

    class Meta:
        model = Favorite
        fields = [
            "id",
            "product",
            "product_name",
            "product_price",
            "product_image",
            "created_at"
        ]




class PaymentSerializer(serializers.ModelSerializer):
    receipt_image = serializers.ImageField(required=False)

    class Meta:
        model = Payment
        fields = [
            'id',
            'order_id',
            'amount',
            'qr_code',
            'bakong_md5',
            'receipt_image',
            'status',
            'created_at',
            'paid_at'
        ]
        read_only_fields = ('status', 'created_at', 'paid_at')


class PrivacySerializer(serializers.ModelSerializer):

    class Meta:
        model = User
        fields = [
            "profile_visibility",
            "show_email",
            "allow_messaging",
            "receive_notifications"
        ]


from rest_framework import serializers
from .models import Receipt, ReceiptItem

from rest_framework import serializers
from .models import Receipt, ReceiptItem

class ReceiptItemSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)

    class Meta:
        model = ReceiptItem
        fields = ["product", "product_name", "quantity", "price"]


class ReceiptSerializer(serializers.ModelSerializer):

    items = ReceiptItemSerializer(many=True)

    class Meta:
        model = Receipt
        fields = [
            "id",
            "subtotal",
            "delivery_fee",
            "total",
            "status",
            "address",
            "phone",
            "items"
        ]

    def create(self, validated_data):

        items_data = validated_data.pop("items")

        receipt = Receipt.objects.create(
            user=self.context["request"].user,
            **validated_data
        )

        for item in items_data:
            ReceiptItem.objects.create(receipt=receipt, **item)

        return receipt
    


class AddressSerializer(serializers.ModelSerializer):
    class Meta:
        model = Address
        fields = "__all__"