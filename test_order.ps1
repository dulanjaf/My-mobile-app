$uri = "http://localhost:5001/api/orders/create"
$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    items = @(
        @{
            foodId = 1
            name = "Pizza"
            price = 10.99
            quantity = 2
            totalPrice = 21.98
        }
    )
    subtotal = 21.98
    deliveryFee = 2.99
    tax = 2.40
    total = 27.37
    userEmail = "test@example.com"
    deliveryAddress = "123 Main St, City, State 12345"
    phoneNumber = "555-1234"
} | ConvertTo-Json

Write-Host "Sending request to: $uri"
Write-Host "Body: $body"

try {
    $response = Invoke-WebRequest -Uri $uri -Method Post -Headers $headers -Body $body
    Write-Host "Response Status: $($response.StatusCode)"
    Write-Host "Response Body: $($response.Content)"
} catch {
    Write-Host "Error: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $errorStream = $_.Exception.Response.GetResponseStream()
        $errorReader = New-Object System.IO.StreamReader($errorStream)
        $errorBody = $errorReader.ReadToEnd()
        Write-Host "Error Response: $errorBody"
    }
}
