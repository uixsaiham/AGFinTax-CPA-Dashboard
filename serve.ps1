# Simple PowerShell HTTP Server for Datacake App
$port = 8080
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try {
    $listener.Start()
    Write-Host "Server started. Open http://localhost:$port/ in your browser."
    Write-Host "Press Ctrl+C to stop."
    
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response
            
            $urlPath = $request.Url.LocalPath
            if ($urlPath -eq "/") {
                $urlPath = "/index.html"
            }
            
            # Map url path to local file path
            # Remove leading slash and decode URL path
            $relativePath = [System.Uri]::UnescapeDataString($urlPath.TrimStart('/'))
            $filePath = Join-Path (Get-Location) $relativePath
            
            if (Test-Path $filePath -PathType Leaf) {
                $bytes = [System.IO.File]::ReadAllBytes($filePath)
                
                $contentType = "application/octet-stream"
                $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
                switch ($extension) {
                        ".html" { $contentType = "text/html; charset=utf-8" }
                        ".htm"  { $contentType = "text/html; charset=utf-8" }
                        ".css"  { $contentType = "text/css" }
                        ".js"   { $contentType = "application/javascript" }
                        ".png"  { $contentType = "image/png" }
                        ".jpg"  { $contentType = "image/jpeg" }
                        ".jpeg" { $contentType = "image/jpeg" }
                        ".gif"  { $contentType = "image/gif" }
                        ".svg"  { $contentType = "image/svg+xml" }
                        ".json" { $contentType = "application/json" }
                    }
                }
                
                $response.ContentType = $contentType
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $response.StatusCode = 404
                $errorMessage = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $urlPath")
                $response.ContentType = "text/plain"
                $response.ContentLength64 = $errorMessage.Length
                $response.OutputStream.Write($errorMessage, 0, $errorMessage.Length)
            }
        } catch {
            Write-Warning $_.Exception.Message
        } finally {
            if ($null -ne $response) {
                $response.Close()
            }
        }
    }
} catch {
    Write-Error "Failed to start listener: $_"
} finally {
    if ($null -ne $listener) {
        $listener.Stop()
    }
}
