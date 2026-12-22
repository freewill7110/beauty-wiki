# Local server for outputs/visuals: http://localhost:8766/ (flow), http://localhost:8766/budget
param([int]$Port = 8766)
$root = [IO.Path]::GetFullPath($PSScriptRoot)
$routes = @{'' = (Join-Path $root '미국 출시 준비 업무 흐름도.html'); 'budget' = (Join-Path $root '1년차 마케팅 예산 배분.html')}
$types = @{'.html'='text/html; charset=utf-8';'.jpg'='image/jpeg';'.woff2'='font/woff2'}
$l = New-Object Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Output "http://localhost:$Port/"
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/')
    if ($routes.ContainsKey($rel)) { $f = $routes[$rel] } else { $f = [IO.Path]::GetFullPath((Join-Path $root $rel)) }
    $ext = [IO.Path]::GetExtension($f).ToLower()
    if ($f.StartsWith($root + '\') -and $types.ContainsKey($ext) -and (Test-Path -LiteralPath $f -PathType Leaf)) {
      $b = [IO.File]::ReadAllBytes($f)
      $c.Response.ContentType = $types[$ext]
      $c.Response.Headers.Add('Cache-Control','no-cache')
      $c.Response.OutputStream.Write($b, 0, $b.Length)
    } else { $c.Response.StatusCode = 404 }
  } catch {} finally { try { $c.Response.Close() } catch {} }
}
