[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $Path
)

$ErrorActionPreference = 'Stop'

if ( ! $env:CODESIGN_IDENT ) {
    throw 'Sign-Windows.ps1 requires the DigiCert keypair alias in CODESIGN_IDENT'
}

# smctl picks the signing tool by file extension. Inno Setup hands over its uninstaller and its
# temporary self-copy under a name smctl does not know, so those are signed as a copy named .exe.
$SignPath = $Path

if ( [System.IO.Path]::GetExtension($Path) -ne '.exe' ) {
    $SignPath = "${Path}.exe"
    Copy-Item -LiteralPath $Path -Destination $SignPath -Force
}

smctl sign --keypair-alias $env:CODESIGN_IDENT --exit-non-zero-on-fail --input $SignPath
$Result = $LASTEXITCODE

if ( $SignPath -ne $Path ) {
    if ( $Result -eq 0 ) {
        Copy-Item -LiteralPath $SignPath -Destination $Path -Force
    }

    Remove-Item -LiteralPath $SignPath
}

exit $Result
