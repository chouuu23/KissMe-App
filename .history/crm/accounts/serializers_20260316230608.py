from rest_framework import serializers
from .models import User, Banner,Category,Product,Cart,ProductImage
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

from rest_framework import serializers
from .models import Address


class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):

    def validate(self, attrs):
        data = super().validate(attrs)

        return {
            "access_token": data["access"],
            "refresh_token": data["refresh"],
        }


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True)

    class Meta:
        model = User
        fields = ['email', 'name', 'phone_number', 'address', 'password']

    def create(self, validated_data):
        password = validated_data.pop('password')

        user = User(
            email=validated_data['email'],
            name=validated_data['name'],
            phone_number=validated_data.get('phone_number'),
            address=validated_data.get('address')
        )

        user.set_password(password)  # VERY IMPORTANT
        user.save()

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
    



from rest_framework import serializers
from .models import Category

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

from .models import Payment
from rest_framework import serializers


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
    class Meta:
        model = ReceiptItem
        fields = ["product", "quantity", "price"]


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