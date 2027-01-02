$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$studioJava = 'C:\Program Files\Android\Android Studio\jbr'
if (Test-Path "$studioJava\bin\java.exe") {
    $env:JAVA_HOME = $studioJava
    $env:Path = "$studioJava\bin;$env:Path"
}
$cli = "..\course-tools\node_modules\.bin\firebase.cmd"
$arguments = @('emulators:start','--only','auth,firestore','--project','demo-playon')
if (Test-Path $cli) {
    & $cli @arguments
} else {
    npx.cmd --yes firebase-tools@16.0.1 @arguments
}
exit $LASTEXITCODE