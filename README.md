# Magento Mobile App

A premium Flutter e-commerce application connected to Magento 2 REST API with Clean Architecture.

## Features

### ✅ Implemented (Priority 1)

#### 1. Authentication
- Login with email and password
- User registration
- Token-based authentication (Bearer token)
- Persistent login state
- Biometric authentication support (local_auth)

#### 2. Product Catalog
- Browse products with pagination
- Search products
- Filter by category
- Product details view
- Product images with caching
- Stock status display

#### 3. Shopping Cart
- Add products to cart
- Update quantities
- Remove items
- View cart total
- Checkout functionality

#### 4. Order Management
- View order history
- Order details
- Reorder functionality (add all items from previous order to cart)

#### 5. Favorites
- Save favorite products locally (Hive)
- Persistent favorites storage
- Quick access to favorite products

#### 6. User Profile
- View user information
- Logout functionality
- Access to orders

### 🔧 Technical Stack

- **State Management**: Riverpod
- **HTTP Client**: Dio with interceptors
- **Navigation**: GoRouter
- **Local Storage**: Hive + SharedPreferences
- **Image Caching**: cached_network_image
- **Fonts**: Google Fonts (Poppins)
- **Design**: Material Design 3 with dark mode

## Architecture

```
lib/
├── core/
│   ├── constants/          # API URLs, strings, storage keys
│   ├── network/            # DioClient with Bearer token interceptor
│   ├── theme/              # AppTheme (dark/light mode)
│   ├── widgets/            # Reusable widgets (CustomButton, ProductCard, etc.)
│   └── router/             # GoRouter configuration
├── features/
│   ├── auth/               # Authentication (login, register)
│   ├── catalog/            # Products, categories, search
│   ├── cart/               # Shopping cart, checkout
│   ├── orders/             # Order history, reorder
│   ├── favorites/          # Favorite products
│   ├── profile/            # User profile
│   └── home/               # Home page
└── main.dart
```

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (>=3.0.0)
- Magento 2 instance running
- Integration token from Magento admin

### 2. Configuration

Edit `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://localhost:32773'; // Your Magento URL
```

### 3. Magento Setup

#### Option A: Customer Authentication (Default)
This app uses customer login (email/password). No manual token setup needed:
1. Ensure customer accounts are enabled in Magento
2. Users login via the app and receive an authentication token automatically
3. The token is stored in `SharedPreferences` with key `'auth_token'`
4. Token is automatically injected into API requests via interceptors in:
   - `lib/core/network/dio_client.dart` (line 29-31)
   - `lib/core/graphql/graphql_client.dart` (line 29-31)

#### Option B: Integration Token (For Testing/Development)
If you need a static integration token for development:
1. Go to Magento Admin Panel
2. Navigate to **System > Extensions > Integrations**
3. Click **Add New Integration**
4. Fill in Name (e.g., "Mobile App")
5. In the **API** tab, grant permissions:
   - Catalog > Products (read)
   - Sales > Orders (read/write)
   - Carts (read/write)
   - Customers (read/write)
6. Click **Save**
7. Click **Activate** on the integration
8. Copy the **Access Token** shown
9. To use this token instead of customer auth, modify `lib/core/network/dio_client.dart`:
   ```dart
   // Replace line 29 with your integration token:
   const token = 'YOUR_INTEGRATION_TOKEN_HERE';
   if (token.isNotEmpty) {
     options.headers['Authorization'] = 'Bearer $token';
   }
   ```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

```bash
flutter run
```

## API Endpoints Used

### Authentication
- `POST /rest/V1/integration/customer/token` - Login
- `POST /rest/V1/customers` - Register
- `GET /rest/V1/customers/me` - Get customer info

### Products
- `GET /rest/V1/products` - List products
- `GET /rest/V1/products/{sku}` - Product details
- `GET /rest/V1/categories` - Categories

### Cart
- `POST /rest/V1/carts/mine` - Create cart
- `GET /rest/V1/carts/mine` - Get cart
- `POST /rest/V1/carts/mine/items` - Add to cart
- `PUT /rest/V1/carts/mine/items/{itemId}` - Update cart item
- `DELETE /rest/V1/carts/mine/items/{itemId}` - Remove from cart
- `PUT /rest/V1/carts/mine/order` - Place order

### Orders
- `GET /rest/V1/orders` - Order history

## UI/UX Features

- **Dark Mode**: Default theme with premium design
- **Accent Color**: Blue (#2563EB)
- **Font**: Poppins (Google Fonts)
- **Animations**: Smooth transitions and fade effects
- **States**: Loading, error, and empty states for all screens
- **Responsive**: Grid layouts for products
- **Pull to Refresh**: On product lists and orders

## Navigation Structure

```
/login              → Login Page
/register           → Register Page
/                   → Home Page (with bottom nav)
/catalog            → Catalog Page (with bottom nav)
/catalog/product/:sku → Product Details
/cart               → Cart Page (with bottom nav)
/favorites          → Favorites Page (with bottom nav)
/profile            → Profile Page (with bottom nav)
```

## Key Components

### DioClient
- Automatic Bearer token injection
- Error handling with user-friendly messages
- Request/response logging (PrettyDioLogger)
- 401 auto-logout

### State Management
- Riverpod providers for all features
- AsyncValue for loading/error states
- StateNotifier for complex state

### Local Storage
- SharedPreferences: Auth token, user data
- Hive: Favorites (persistent)

## Testing

### Test Credentials
Use your Magento customer credentials or create a new account through the register page.

### Sample Flow
1. Launch app → Login/Register
2. Browse products on Home or Catalog
3. View product details
4. Add to cart
5. View cart and checkout
6. View orders in Profile
7. Reorder from order history
8. Add products to favorites

## Future Enhancements (Priority 2)

- [ ] Reward points integration (Mirasvit GraphQL)
- [ ] Price alerts
- [ ] Referral program
- [ ] Internal credit system
- [ ] "New stock today" section
- [ ] Push notifications (FCM)
- [ ] Product reviews and ratings
- [ ] Wishlist sync with Magento
- [ ] Multiple addresses
- [ ] Payment gateway integration

## Troubleshooting

### Common Issues

**1. Connection Error**
- Verify Magento URL in `api_constants.dart`
- Check if Magento is running
- Ensure network connectivity

**2. 401 Unauthorized**
- Check if integration token is valid
- Verify API permissions in Magento admin

**3. Products Not Loading**
- Ensure products exist in Magento
- Check product visibility settings
- Verify API response format

**4. Cart Issues**
- Clear app data and login again
- Check Magento cart API permissions

## License

This project is for demonstration purposes.

## Support

For issues related to:
- **Magento API**: Check Magento DevDocs
- **Flutter**: Check Flutter documentation
- **App Issues**: Review logs and error messages
