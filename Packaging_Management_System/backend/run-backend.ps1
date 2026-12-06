param(
    [string]$DatabaseUrl = "jdbc:oracle:thin:@localhost:1521/FREEPDB1",
    [string]$DatabaseUsername = "PACKAGING_ADMIN",
    [string]$DatabasePassword,
    [int]$ServerPort = 8081,
    [string]$JwtSecret = "packaging-management-development-secret-at-least-32-bytes"
)

if ([string]::IsNullOrWhiteSpace($DatabasePassword)) {
    $securePassword = Read-Host "Enter Oracle password for $DatabaseUsername" -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    try {
        $DatabasePassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    }
}

$env:DB_URL = $DatabaseUrl
$env:DB_USERNAME = $DatabaseUsername
$env:DB_PASSWORD = $DatabasePassword
$env:SERVER_PORT = "$ServerPort"
$env:JWT_SECRET = $JwtSecret

Write-Host "Starting Packaging Management backend..."
Write-Host "Database URL: $DatabaseUrl"
Write-Host "Database user: $DatabaseUsername"
Write-Host "Server port: $ServerPort"

mvn spring-boot:run
