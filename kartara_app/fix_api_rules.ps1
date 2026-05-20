# Fix PocketBase API Rules for Kartara
$baseUrl = "http://127.0.0.1:8090"

# Login
$loginBody = '{"identity":"whiterayan251@gmail.com","password":"melonmadu666"}'
$authResponse = Invoke-RestMethod -Uri "$baseUrl/api/collections/_superusers/auth-with-password" -Method POST -Body $loginBody -ContentType "application/json"
$token = $authResponse.token
$headers = @{ "Authorization" = "Bearer $token" }

Write-Host "=== Fixing API Rules ===" -ForegroundColor Cyan

# Get all collections to find their IDs
$collections = Invoke-RestMethod -Uri "$baseUrl/api/collections" -Method GET -Headers $headers

foreach ($col in $collections.items) {
    $name = $col.name
    $id = $col.id
    
    $rules = $null
    
    switch ($name) {
        "products" {
            # Products: public read, admin-only write
            $rules = @{
                listRule = ""
                viewRule = ""
                createRule = $null
                updateRule = $null
                deleteRule = $null
            }
        }
        "promos" {
            # Promos: public read
            $rules = @{
                listRule = ""
                viewRule = ""
                createRule = $null
                updateRule = $null
                deleteRule = $null
            }
        }
        "cart_items" {
            # Cart: authenticated user can CRUD their own items
            $rules = @{
                listRule = "@request.auth.id != '' && user = @request.auth.id"
                viewRule = "@request.auth.id != '' && user = @request.auth.id"
                createRule = "@request.auth.id != ''"
                updateRule = "@request.auth.id != '' && user = @request.auth.id"
                deleteRule = "@request.auth.id != '' && user = @request.auth.id"
            }
        }
        "addresses" {
            # Addresses: authenticated user can CRUD their own
            $rules = @{
                listRule = "@request.auth.id != '' && user = @request.auth.id"
                viewRule = "@request.auth.id != '' && user = @request.auth.id"
                createRule = "@request.auth.id != ''"
                updateRule = "@request.auth.id != '' && user = @request.auth.id"
                deleteRule = "@request.auth.id != '' && user = @request.auth.id"
            }
        }
        "orders" {
            # Orders: authenticated user can read their own, create
            $rules = @{
                listRule = "@request.auth.id != '' && user = @request.auth.id"
                viewRule = "@request.auth.id != '' && user = @request.auth.id"
                createRule = "@request.auth.id != ''"
                updateRule = $null
                deleteRule = $null
            }
        }
        "chat_messages" {
            # Chat: authenticated user can CRUD their own
            $rules = @{
                listRule = "@request.auth.id != '' && user = @request.auth.id"
                viewRule = "@request.auth.id != '' && user = @request.auth.id"
                createRule = "@request.auth.id != ''"
                updateRule = "@request.auth.id != '' && user = @request.auth.id"
                deleteRule = "@request.auth.id != '' && user = @request.auth.id"
            }
        }
        "reviews" {
            # Reviews: public read, authenticated create
            $rules = @{
                listRule = ""
                viewRule = ""
                createRule = "@request.auth.id != ''"
                updateRule = "@request.auth.id != '' && user = @request.auth.id"
                deleteRule = "@request.auth.id != '' && user = @request.auth.id"
            }
        }
    }

    if ($null -ne $rules) {
        try {
            $body = $rules | ConvertTo-Json -Depth 3
            Invoke-RestMethod -Uri "$baseUrl/api/collections/$id" -Method PATCH -Body $body -ContentType "application/json" -Headers $headers | Out-Null
            Write-Host "  OK: $name rules updated" -ForegroundColor Green
        } catch {
            Write-Host "  FAIL: $name - $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

Write-Host "`n=== API Rules Fixed! Refresh the app now ===" -ForegroundColor Cyan
