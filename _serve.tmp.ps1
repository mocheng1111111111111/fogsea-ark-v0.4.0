$root='e:\fogsea-ark-v0.4.0'
$listener=[System.Net.HttpListener]::new()
$listener.Prefixes.Add('http://localhost:8123/')
$listener.Start()
Write-Host 'Serving on http://localhost:8123/'
$mime=@{'.html'='text/html; charset=utf-8';'.js'='text/javascript; charset=utf-8';'.css'='text/css; charset=utf-8';'.png'='image/png';'.jpg'='image/jpeg';'.svg'='image/svg+xml';'.csv'='text/csv';'.md'='text/plain; charset=utf-8';'.json'='application/json';'.ico'='image/x-icon'}
while($listener.IsListening){
  $ctx=$listener.GetContext()
  $path=$ctx.Request.Url.AbsolutePath
  if($path -eq '/'){$path='/index.html'}
  $file=Join-Path $root ($path.TrimStart('/') -replace '/','\')
  try{
    if(Test-Path $file -PathType Leaf){
      $bytes=[System.IO.File]::ReadAllBytes($file)
      $ext=[System.IO.Path]::GetExtension($file).ToLower()
      $ct=$mime[$ext]; if(-not $ct){$ct='application/octet-stream'}
      $ctx.Response.ContentType=$ct
      $ctx.Response.ContentLength64=$bytes.Length
      $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)
    }else{$ctx.Response.StatusCode=404}
  }catch{$ctx.Response.StatusCode=500}
  $ctx.Response.Close()
}