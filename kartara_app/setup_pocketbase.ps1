# PocketBase Collection Setup Script for Kartara App
$baseUrl = "http://127.0.0.1:8090"

# Login
$loginBody = '{"identity":"whiterayan251@gmail.com","password":"melonmadu666"}'
$authResponse = Invoke-RestMethod -Uri "$baseUrl/api/collections/_superusers/auth-with-password" -Method POST -Body $loginBody -ContentType "application/json"
$token = $authResponse.token
$headers = @{ "Authorization" = "Bearer $token" }

Write-Host "=== Kartara PocketBase Setup ===" -ForegroundColor Cyan

# 1. PRODUCTS Collection
Write-Host "`n[1/7] Creating 'products' collection..." -ForegroundColor Yellow
$productsSchema = @{
    name = "products"
    type = "base"
    fields = @(
        @{ name = "name"; type = "text"; required = $true }
        @{ name = "slug"; type = "text"; required = $true }
        @{ name = "category"; type = "text"; required = $true }
        @{ name = "description"; type = "editor"; required = $false }
        @{ name = "price"; type = "number"; required = $true; min = 0 }
        @{ name = "stock"; type = "number"; required = $true; min = 0 }
        @{ name = "weight_gram"; type = "number"; required = $true; min = 0 }
        @{ name = "images"; type = "file"; maxSelect = 5; maxSize = 5242880 }
        @{ name = "tags"; type = "json"; required = $false }
        @{ name = "is_active"; type = "bool" }
        @{ name = "rating"; type = "number"; min = 0; max = 5 }
        @{ name = "total_reviews"; type = "number"; min = 0 }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $productsSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: products created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: products (may already exist)" -ForegroundColor DarkYellow
}

# 2. CART_ITEMS Collection
Write-Host "[2/7] Creating 'cart_items' collection..." -ForegroundColor Yellow
$cartSchema = @{
    name = "cart_items"
    type = "base"
    fields = @(
        @{ name = "user"; type = "relation"; collectionId = "_pb_users_auth_"; required = $true; maxSelect = 1 }
        @{ name = "product"; type = "relation"; collectionId = ""; required = $true; maxSelect = 1 }
        @{ name = "quantity"; type = "number"; required = $true; min = 1 }
        @{ name = "note"; type = "text"; required = $false }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $cartSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: cart_items created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: cart_items (may already exist)" -ForegroundColor DarkYellow
}

# 3. ADDRESSES Collection
Write-Host "[3/7] Creating 'addresses' collection..." -ForegroundColor Yellow
$addressSchema = @{
    name = "addresses"
    type = "base"
    fields = @(
        @{ name = "user"; type = "relation"; collectionId = "_pb_users_auth_"; required = $true; maxSelect = 1 }
        @{ name = "label"; type = "text"; required = $true }
        @{ name = "recipient_name"; type = "text"; required = $true }
        @{ name = "phone"; type = "text"; required = $true }
        @{ name = "address"; type = "text"; required = $true }
        @{ name = "city"; type = "text"; required = $true }
        @{ name = "province"; type = "text"; required = $true }
        @{ name = "postal_code"; type = "text"; required = $true }
        @{ name = "is_default"; type = "bool" }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $addressSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: addresses created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: addresses (may already exist)" -ForegroundColor DarkYellow
}

# 4. ORDERS Collection
Write-Host "[4/7] Creating 'orders' collection..." -ForegroundColor Yellow
$ordersSchema = @{
    name = "orders"
    type = "base"
    fields = @(
        @{ name = "user"; type = "relation"; collectionId = "_pb_users_auth_"; required = $true; maxSelect = 1 }
        @{ name = "order_number"; type = "text"; required = $true }
        @{ name = "items"; type = "json"; required = $true }
        @{ name = "subtotal"; type = "number"; required = $true }
        @{ name = "shipping_cost"; type = "number"; required = $true }
        @{ name = "discount"; type = "number" }
        @{ name = "total"; type = "number"; required = $true }
        @{ name = "status"; type = "text"; required = $true }
        @{ name = "payment_method"; type = "text"; required = $true }
        @{ name = "payment_bank"; type = "text" }
        @{ name = "payment_status"; type = "text"; required = $true }
        @{ name = "shipping_address"; type = "json"; required = $true }
        @{ name = "courier"; type = "text" }
        @{ name = "tracking_number"; type = "text" }
        @{ name = "notes"; type = "text" }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $ordersSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: orders created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: orders (may already exist)" -ForegroundColor DarkYellow
}

# 5. CHAT_MESSAGES Collection
Write-Host "[5/7] Creating 'chat_messages' collection..." -ForegroundColor Yellow
$chatSchema = @{
    name = "chat_messages"
    type = "base"
    fields = @(
        @{ name = "user"; type = "relation"; collectionId = "_pb_users_auth_"; required = $true; maxSelect = 1 }
        @{ name = "session_id"; type = "text"; required = $true }
        @{ name = "content"; type = "editor"; required = $true }
        @{ name = "role"; type = "text"; required = $true }
        @{ name = "is_read"; type = "bool" }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $chatSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: chat_messages created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: chat_messages (may already exist)" -ForegroundColor DarkYellow
}

# 6. PROMOS Collection
Write-Host "[6/7] Creating 'promos' collection..." -ForegroundColor Yellow
$promosSchema = @{
    name = "promos"
    type = "base"
    fields = @(
        @{ name = "title"; type = "text"; required = $true }
        @{ name = "description"; type = "text"; required = $true }
        @{ name = "discount_percent"; type = "number"; min = 0; max = 100 }
        @{ name = "min_purchase"; type = "number"; min = 0 }
        @{ name = "is_active"; type = "bool" }
        @{ name = "valid_until"; type = "date" }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $promosSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: promos created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: promos (may already exist)" -ForegroundColor DarkYellow
}

# 7. REVIEWS Collection
Write-Host "[7/7] Creating 'reviews' collection..." -ForegroundColor Yellow
$reviewsSchema = @{
    name = "reviews"
    type = "base"
    fields = @(
        @{ name = "user"; type = "relation"; collectionId = "_pb_users_auth_"; required = $true; maxSelect = 1 }
        @{ name = "product"; type = "relation"; collectionId = ""; required = $true; maxSelect = 1 }
        @{ name = "rating"; type = "number"; required = $true; min = 1; max = 5 }
        @{ name = "comment"; type = "text" }
    )
} | ConvertTo-Json -Depth 5

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method POST -Body $reviewsSchema -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  OK: reviews created" -ForegroundColor Green
} catch {
    Write-Host "  SKIP: reviews (may already exist)" -ForegroundColor DarkYellow
}

Write-Host "`n=== Setup Complete ===" -ForegroundColor Cyan

# Now add sample products
Write-Host "`n[SEED] Adding sample products..." -ForegroundColor Yellow

$sampleProducts = @(
    @{
        name = "Krupuk Tengiri Original"
        slug = "krupuk-tengiri-original"
        category = "krupuk_ikan"
        description = "Krupuk tengiri asli Jepara, dibuat dari ikan tengiri segar pilihan. Renyah dan gurih, cocok untuk teman makan atau camilan."
        price = 25000
        stock = 100
        weight_gram = 250
        tags = '["bestseller","original"]'
        is_active = $true
        rating = 4.8
        total_reviews = 120
    },
    @{
        name = "Krupuk Tengiri Pedas"
        slug = "krupuk-tengiri-pedas"
        category = "krupuk_ikan"
        description = "Varian pedas dari krupuk tengiri legendaris. Sensasi pedas yang pas dengan rasa ikan tengiri yang khas."
        price = 28000
        stock = 75
        weight_gram = 250
        tags = '["pedas","populer"]'
        is_active = $true
        rating = 4.6
        total_reviews = 85
    },
    @{
        name = "Krupuk Tengiri Jumbo"
        slug = "krupuk-tengiri-jumbo"
        category = "krupuk_ikan"
        description = "Ukuran jumbo dengan kandungan ikan tengiri lebih banyak. Cocok untuk acara keluarga atau oleh-oleh spesial."
        price = 45000
        stock = 50
        weight_gram = 500
        tags = '["jumbo","premium"]'
        is_active = $true
        rating = 4.9
        total_reviews = 65
    },
    @{
        name = "Paket Hemat Keluarga"
        slug = "paket-hemat-keluarga"
        category = "paket"
        description = "Paket isi 3 bungkus krupuk tengiri (Original, Pedas, Bawang) dengan harga hemat. Cocok untuk stok di rumah."
        price = 70000
        stock = 30
        weight_gram = 750
        tags = '["paket","hemat"]'
        is_active = $true
        rating = 4.7
        total_reviews = 42
    },
    @{
        name = "Krupuk Tengiri Bawang"
        slug = "krupuk-tengiri-bawang"
        category = "krupuk_ikan"
        description = "Perpaduan sempurna krupuk tengiri dengan aroma bawang putih goreng. Favorit baru pelanggan Kartara."
        price = 28000
        stock = 60
        weight_gram = 250
        tags = '["bawang","baru"]'
        is_active = $true
        rating = 4.5
        total_reviews = 30
    },
    @{
        name = "Krupuk Tengiri Mini (Snack)"
        slug = "krupuk-tengiri-mini"
        category = "snack"
        description = "Ukuran mini siap makan, cocok untuk camilan di perjalanan atau bekal sekolah anak."
        price = 15000
        stock = 200
        weight_gram = 100
        tags = '["mini","snack"]'
        is_active = $true
        rating = 4.4
        total_reviews = 55
    }
)

foreach ($product in $sampleProducts) {
    $body = $product | ConvertTo-Json -Depth 3
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/collections/products/records" -Method POST -Body $body -ContentType "application/json" -Headers $headers | Out-Null
        Write-Host "  + $($product.name)" -ForegroundColor Green
    } catch {
        Write-Host "  ! Failed: $($product.name)" -ForegroundColor Red
    }
}

# Add a sample promo
Write-Host "`n[SEED] Adding sample promo..." -ForegroundColor Yellow
$promoBody = @{
    title = "Diskon Spesial Mei"
    description = "Diskon 10% untuk pembelian di atas Rp 100.000. Berlaku hingga akhir Mei 2026."
    discount_percent = 10
    min_purchase = 100000
    is_active = $true
    valid_until = "2026-05-31 23:59:59"
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "$baseUrl/api/collections/promos/records" -Method POST -Body $promoBody -ContentType "application/json" -Headers $headers | Out-Null
    Write-Host "  + Diskon Spesial Mei" -ForegroundColor Green
} catch {
    Write-Host "  ! Failed to create promo" -ForegroundColor Red
}

Write-Host "`n=== DONE! Refresh the app to see products ===" -ForegroundColor Cyan
