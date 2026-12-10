[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('New','Verify','Backup','Build','BuildQA','BuildPlaytest')][string]$Action,
    [string]$SigningDirectory=(Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Moonburrow/Signing'),
    [string]$JavaHome=$env:JAVA_HOME,
    [string]$BackupDirectory,
    [Security.SecureString]$BackupPassword,
    [string]$OutputApk,
    [ValidateRange(0,2000000000)][int]$QaVersionCode=0,
    # Isolated packages only: build although the suite has not passed on this game.
    [switch]$AcceptUnverified
)
$ErrorActionPreference='Stop'
if($Action -in @('Build','BuildQA','BuildPlaytest')){
    $moonSessionPython=(Get-Command python -ErrorAction Stop).Source
    & $moonSessionPython (Join-Path $PSScriptRoot 'agent_session.py') assert-owner
    if($LASTEXITCODE -ne 0){throw 'Claim the exclusive Moonburrow agent session and run this build through agent_session.py run.'}
    # Playtest 30 must not happen again: stop here if the sources, their import
    # settings, the package identity or the suite's pass are not in order.
    if($AcceptUnverified -and $Action -eq 'Build'){throw 'The game itself is never built unverified. Run tools/run_checks.ps1 first.'}
    $moonPreflightArgs=@((Join-Path $PSScriptRoot 'preflight.py'),'source')
    if($Action -ne 'Build'){$moonPreflightArgs+=@('--variant',$(if($Action -eq 'BuildPlaytest'){'playtest'}else{'qa'}),'--code',"$QaVersionCode")}
    if($AcceptUnverified){$moonPreflightArgs+='--accept-unverified'}
    & $moonSessionPython @moonPreflightArgs | Out-Host
    if($LASTEXITCODE -ne 0){throw 'Preflight found something that would not work. Nothing was built.'}
}
if([Environment]::OSVersion.Platform -ne 'Win32NT'){throw 'This local secret store uses Windows current-user DPAPI.'}
try {Add-Type -AssemblyName System.Security.Cryptography.ProtectedData} catch {Add-Type -AssemblyName System.Security}
$moonRoot=[IO.Path]::GetFullPath((Split-Path $PSScriptRoot -Parent))
$moonSigning=[IO.Path]::GetFullPath($SigningDirectory)
if($moonSigning.StartsWith($moonRoot+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase) -or $moonSigning -eq $moonRoot){throw 'Keep permanent signing material outside the repository.'}
if(-not $JavaHome){throw 'Set JAVA_HOME or pass -JavaHome pointing to the JDK.'}
$moonKeytool=Join-Path $JavaHome 'bin/keytool.exe'
if(-not (Test-Path -LiteralPath $moonKeytool)){throw 'JDK keytool not found.'}
$moonKeystore=Join-Path $moonSigning 'moonburrow-release.p12'
$moonPasswordFile=Join-Path $moonSigning 'password.dpapi'
$moonMetadataFile=Join-Path $moonSigning 'identity.json'
$moonEntropy=[Text.Encoding]::UTF8.GetBytes('Moonburrow release signing v1')
$moonPassword=$null
$moonBackupText=$null
$moonEnvNames=@('MOONBURROW_SIGNING_PASSWORD','MOONBURROW_BACKUP_PASSWORD','GODOT_ANDROID_KEYSTORE_RELEASE_PATH','GODOT_ANDROID_KEYSTORE_RELEASE_USER','GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD','JAVA_HOME')
$moonOldEnv=@{}
foreach($name in $moonEnvNames){$moonOldEnv[$name]=[Environment]::GetEnvironmentVariable($name,'Process')}

function Write-NewBytes([string]$Path,[byte[]]$Data){
    $stream=[IO.File]::Open($Path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try {$stream.Write($Data,0,$Data.Length)} finally {$stream.Dispose()}
}
function Write-NewText([string]$Path,[string]$Text){Write-NewBytes $Path ([Text.Encoding]::UTF8.GetBytes($Text))}
function Protect-Directory([string]$Path){
    $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl=[Security.AccessControl.DirectorySecurity]::new()
    $acl.SetOwner($sid)
    $acl.SetAccessRuleProtection($true,$false)
    foreach($identity in @($sid,[Security.Principal.SecurityIdentifier]::new('S-1-5-18'))){
        $rule=[Security.AccessControl.FileSystemAccessRule]::new($identity,[Security.AccessControl.FileSystemRights]::FullControl,[Security.AccessControl.InheritanceFlags]'ContainerInherit,ObjectInherit',[Security.AccessControl.PropagationFlags]::None,[Security.AccessControl.AccessControlType]::Allow)
        $acl.AddAccessRule($rule)
    }
    Set-Acl -LiteralPath $Path -AclObject $acl
}
function Invoke-PrivateProgram([string]$Program,[string[]]$Arguments,[string]$LogPath=''){
    if(-not (Test-Path -LiteralPath $Program -PathType Leaf)){throw "Signing tool not found: $Program"}
    # Capture native stderr before it can be emitted as a PowerShell error.
    $ErrorActionPreference='Continue'
    $global:LASTEXITCODE=$null
    $lines=& $Program @Arguments 2>&1
    $code=$global:LASTEXITCODE
    $message=($lines | ForEach-Object {$_.ToString()}) -join "`n"
    foreach($secret in @($moonPassword,$moonBackupText)){
        if($secret){$message=$message.Replace($secret,'[redacted]')}
    }
    if($LogPath){[IO.File]::WriteAllText($LogPath,$message,[Text.UTF8Encoding]::new($false))}
    if(($null -eq $code -or $code -ne 0) -and $LogPath){throw "Native build tool failed (exit $code); redacted log: $LogPath"}
    if($null -eq $code -or $code -ne 0){throw "Native signing tool failed (exit $code): $message"}
    return $message
}
function Get-CertificateFingerprint([string]$Keystore,[string]$Alias,[string]$PasswordEnvironment){
    $pem=Invoke-PrivateProgram $moonKeytool @('-exportcert','-rfc','-keystore',$Keystore,'-storetype','PKCS12','-alias',$Alias,'-storepass:env',$PasswordEnvironment)
    $match=[regex]::Match($pem,'(?s)-----BEGIN CERTIFICATE-----\s*(.*?)\s*-----END CERTIFICATE-----')
    if(-not $match.Success){throw 'No public certificate returned by keytool.'}
    $der=[Convert]::FromBase64String(($match.Groups[1].Value -replace '\s',''))
    $sha=[Security.Cryptography.SHA256]::Create()
    try {return ([BitConverter]::ToString($sha.ComputeHash($der))).Replace('-','').ToLowerInvariant()} finally {$sha.Dispose()}
}
function Get-ApkSha256([string]$Path){
    # Native .NET also works on minimal Windows PowerShell hosts without
    # Get-FileHash/module autoload; stream the APK rather than allocating it.
    $sha=[Security.Cryptography.SHA256]::Create()
    $stream=[IO.File]::OpenRead($Path)
    try {return ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-','').ToLowerInvariant()}
    finally {$stream.Dispose();$sha.Dispose()}
}
function Verify-PrivateIdentity([string]$Keystore,[string]$Alias,[string]$PasswordEnvironment,[string]$ExpectedFingerprint){
    $fingerprint=Get-CertificateFingerprint $Keystore $Alias $PasswordEnvironment
    if($fingerprint -ne $ExpectedFingerprint){throw 'Certificate fingerprint differs from the recorded permanent identity.'}
    # A certificate request proves access to the private key, not only the cert.
    $null=Invoke-PrivateProgram $moonKeytool @('-certreq','-keystore',$Keystore,'-storetype','PKCS12','-alias',$Alias,'-storepass:env',$PasswordEnvironment,'-keypass:env',$PasswordEnvironment)
}
function Unwrap-SecureText([Security.SecureString]$Value){
    $pointer=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($Value)
    try {return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)} finally {[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)}
}

try {
    [Environment]::SetEnvironmentVariable('JAVA_HOME',$JavaHome,'Process')
    if($Action -eq 'New'){
        if(Test-Path -LiteralPath $moonSigning){throw 'Signing directory already exists. Refusing to overwrite or rotate any identity; use Verify.'}
        $null=New-Item -ItemType Directory -Path $moonSigning
        Protect-Directory $moonSigning
        $bytes=New-Object byte[] 24
        $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
        try {$rng.GetBytes($bytes);$moonPassword=[Convert]::ToBase64String($bytes)} finally {$rng.Dispose();[Array]::Clear($bytes,0,$bytes.Length)}
        $plain=[Text.Encoding]::UTF8.GetBytes($moonPassword)
        try {$protected=[Security.Cryptography.ProtectedData]::Protect($plain,$moonEntropy,[Security.Cryptography.DataProtectionScope]::CurrentUser)} finally {[Array]::Clear($plain,0,$plain.Length)}
        # Persist protected recovery material before key generation. On a partial
        # failure preserve the directory; never replace its key/password blindly.
        Write-NewBytes $moonPasswordFile $protected
        [Environment]::SetEnvironmentVariable('MOONBURROW_SIGNING_PASSWORD',$moonPassword,'Process')
        $alias='moonburrow-release'
        $null=Invoke-PrivateProgram $moonKeytool @('-genkeypair','-keystore',$moonKeystore,'-storetype','PKCS12','-alias',$alias,'-keyalg','RSA','-keysize','3072','-sigalg','SHA256withRSA','-validity','10950','-dname','CN=Moonburrow Developer,O=Moonburrow','-storepass:env','MOONBURROW_SIGNING_PASSWORD','-keypass:env','MOONBURROW_SIGNING_PASSWORD','-noprompt')
        $fingerprint=Get-CertificateFingerprint $moonKeystore $alias 'MOONBURROW_SIGNING_PASSWORD'
        Verify-PrivateIdentity $moonKeystore $alias 'MOONBURROW_SIGNING_PASSWORD' $fingerprint
        $identity=[ordered]@{format=1;alias=$alias;certificate_sha256=$fingerprint;algorithm='RSA-3072 / SHA256withRSA';validity_days=10950;created_utc=[DateTime]::UtcNow.ToString('o');password_protection='Windows DPAPI CurrentUser; no plaintext password file';portable_backup='Pending user-chosen recovery password and separate storage'}
        Write-NewText $moonMetadataFile (($identity|ConvertTo-Json)+"`n")
        Write-Output 'Created permanent local identity. Portable backup is still required before release.'
    } else {
        if(-not (Test-Path -LiteralPath $moonMetadataFile)){throw 'No recorded permanent identity. Create it once with -Action New.'}
        $identity=Get-Content -LiteralPath $moonMetadataFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $plain=[Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($moonPasswordFile),$moonEntropy,[Security.Cryptography.DataProtectionScope]::CurrentUser)
        try {$moonPassword=[Text.Encoding]::UTF8.GetString($plain)} finally {[Array]::Clear($plain,0,$plain.Length)}
        [Environment]::SetEnvironmentVariable('MOONBURROW_SIGNING_PASSWORD',$moonPassword,'Process')
        Verify-PrivateIdentity $moonKeystore $identity.alias 'MOONBURROW_SIGNING_PASSWORD' $identity.certificate_sha256
    }
    if($Action -eq 'Backup'){
        if(-not $BackupDirectory){throw 'Pass a new private -BackupDirectory outside the repository.'}
        $backup=[IO.Path]::GetFullPath($BackupDirectory)
        if($backup.StartsWith($moonRoot+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase) -or $backup -eq $moonRoot){throw 'Never put a signing backup inside the repository.'}
        if(Test-Path -LiteralPath $backup){throw 'Backup directory exists; choose a new destination. No files overwritten.'}
        if($null -eq $BackupPassword){
            $BackupPassword=Read-Host 'Choose a portable backup password; save it in your password manager' -AsSecureString
            $confirmation=Read-Host 'Confirm the backup password' -AsSecureString
            $moonBackupText=Unwrap-SecureText $BackupPassword
            if($moonBackupText -cne (Unwrap-SecureText $confirmation)){throw 'Backup passwords differ; no backup files written.'}
        } else {$moonBackupText=Unwrap-SecureText $BackupPassword}
        if($moonBackupText.Length -lt 16){throw 'Use at least 16 characters for the portable backup password.'}
        $null=New-Item -ItemType Directory -Path $backup
        Protect-Directory $backup
        [Environment]::SetEnvironmentVariable('MOONBURROW_BACKUP_PASSWORD',$moonBackupText,'Process')
        $backupKey=Join-Path $backup 'moonburrow-release.p12'
        $null=Invoke-PrivateProgram $moonKeytool @('-importkeystore','-srckeystore',$moonKeystore,'-srcstoretype','PKCS12','-srcalias',$identity.alias,'-srcstorepass:env','MOONBURROW_SIGNING_PASSWORD','-srckeypass:env','MOONBURROW_SIGNING_PASSWORD','-destkeystore',$backupKey,'-deststoretype','PKCS12','-destalias',$identity.alias,'-deststorepass:env','MOONBURROW_BACKUP_PASSWORD','-destkeypass:env','MOONBURROW_BACKUP_PASSWORD','-noprompt')
        Verify-PrivateIdentity $backupKey $identity.alias 'MOONBURROW_BACKUP_PASSWORD' $identity.certificate_sha256
        Write-NewText (Join-Path $backup 'README.txt') ("Moonburrow permanent signing backup`nAlias: $($identity.alias)`nCertificate SHA-256: $($identity.certificate_sha256)`nPKCS12; store and key password are the recovery password you chose. Keep that password separately. This copy does not require this computer's DPAPI. Store a verified copy on separate private media before release.`n")
        Write-Output 'Portable key copy and private-key access verified. No recovery password stored. Separate-media backup remains your responsibility.'
    }
    if($Action -in @('Build','BuildQA','BuildPlaytest')){
        $moonBuildProject=$moonRoot
        $moonBuildPreset='Android'
        $moonExpectedPackage='org.moonburrow.sanctuary'
        $moonExportLog=Join-Path $moonRoot '.tools/release-export.log'
        if($Action -in @('BuildQA','BuildPlaytest')){
            # Both are isolated packages with their own app data; the variant
            # decides the package, preset, entry scene and artifact name.
            $moonVariant=if($Action -eq 'BuildPlaytest'){'playtest'}else{'qa'}
            $moonVariantPackage=if($Action -eq 'BuildPlaytest'){'org.moonburrow.sanctuary.playtest'}else{'org.moonburrow.sanctuary.qa'}
            $moonVariantPreset=if($Action -eq 'BuildPlaytest'){'Android Playtest'}else{'Android Physical QA'}
            $moonQaStamp=[DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss-fffffff')
            $moonStage=Join-Path $moonRoot ('.tools/android-release-qa/stage-'+$moonVariant+'-'+$moonQaStamp)
            $moonPython=(Get-Command python -ErrorAction Stop).Source
            $moonStageArgs=@((Join-Path $moonRoot 'tools/stage_android_release_qa.py'),'--output',$moonStage,'--variant',$moonVariant)
            if($QaVersionCode -gt 0){$moonStageArgs+=@('--version-code',"$QaVersionCode")}
            $moonStageResult=Invoke-PrivateProgram $moonPython $moonStageArgs
            $moonStageInfo=$moonStageResult | ConvertFrom-Json
            if($moonStageInfo.package -ne $moonVariantPackage -or $moonStageInfo.project -ne $moonStage){throw 'Unexpected isolated QA staging result.'}
            $moonBuildProject=$moonStage
            $moonBuildPreset=$moonVariantPreset
            $moonExpectedPackage=$moonVariantPackage
            $moonExportLog=Join-Path $moonRoot ('.tools/release-qa-export-'+$moonQaStamp+'.log')
            if(-not $OutputApk){
                $moonQaVersionName=[regex]::Replace($moonStageInfo.version_name,'[^A-Za-z0-9._-]','_')
                $OutputApk=Join-Path $moonRoot ("build/release-qa/moonburrow-$moonQaVersionName-$moonVariant-$($moonStageInfo.version_code).apk")
            }
            if(Test-Path -LiteralPath $OutputApk){throw 'Refusing to overwrite an isolated QA artifact; choose a new output path.'}
        }
        [Environment]::SetEnvironmentVariable('GODOT_ANDROID_KEYSTORE_RELEASE_PATH',$moonKeystore,'Process')
        [Environment]::SetEnvironmentVariable('GODOT_ANDROID_KEYSTORE_RELEASE_USER',$identity.alias,'Process')
        [Environment]::SetEnvironmentVariable('GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD',$moonPassword,'Process')
        if(-not $OutputApk){$OutputApk=Join-Path $moonRoot 'build/moonburrow-release-candidate.apk'}
        $OutputApk=[IO.Path]::GetFullPath($OutputApk)
        if([IO.Path]::GetExtension($OutputApk) -ne '.apk'){throw 'Release output must be an APK.'}
        $null=[IO.Directory]::CreateDirectory((Split-Path $OutputApk -Parent))
        $godot=Join-Path $moonRoot '.tools/godot/Godot_v4.5.2-stable_win64_console.exe'
        if($Action -in @('BuildQA','BuildPlaytest')){
            # Import a fresh copied project to completion before exporting it.
            # Keep each redacted log; a failed importer must stop the build.
            $moonImportPath=Join-Path $moonRoot ('.tools/release-qa-import-'+$moonQaStamp+'.log')
            $moonImportLog=Invoke-PrivateProgram $godot @('--headless','--editor','--path',$moonBuildProject,'--import') $moonImportPath
            if($moonImportLog -match 'ERROR:|Parse Error'){throw 'QA import reported errors; inspect the redacted local log.'}
            & $moonPython (Join-Path $moonRoot 'tools/preflight.py') 'stage' $moonBuildProject | Out-Host
            if($LASTEXITCODE -ne 0){throw 'The copied game does not work. Nothing was exported.'}
        }
        $log=Invoke-PrivateProgram $godot @('--headless','--path',$moonBuildProject,'--export-release',$moonBuildPreset,$OutputApk) $moonExportLog
        if($log -match 'ERROR:|Export failed'){throw 'Release export reported errors; inspect the redacted local log.'}
        $signer=Join-Path $moonRoot '.tools/android-sdk/build-tools/35.0.0/apksigner.bat'
        $audit=Invoke-PrivateProgram $signer @('verify','--verbose','--print-certs',$OutputApk)
        $match=[regex]::Match($audit,'certificate SHA-256 digest:\s*([a-fA-F0-9]+)')
        if(-not $match.Success -or $match.Groups[1].Value.ToLowerInvariant() -ne $identity.certificate_sha256){throw 'APK is not signed by the permanent identity.'}
        if($audit -notmatch 'Verified using v2 scheme .*: true' -or $audit -notmatch 'Verified using v3 scheme .*: true'){throw 'APK v2/v3 signature verification did not pass.'}
        $badging=Invoke-PrivateProgram (Join-Path $moonRoot '.tools/android-sdk/build-tools/35.0.0/aapt.exe') @('dump','badging',$OutputApk)
        if($badging -notmatch ("^package: name='"+[regex]::Escape($moonExpectedPackage)+"'") -or $badging -match 'application-debuggable'){throw 'Unexpected package identity or a debuggable release APK.'}
        $permissions=[regex]::Matches($badging,"uses-permission: name='([^']+)'")
        if($permissions.Count -ne 1 -or $permissions[0].Groups[1].Value -ne 'android.permission.VIBRATE'){throw 'Unexpected release permissions.'}
        $moonApkArgs=@((Join-Path $moonRoot 'tools/preflight.py'),'apk',$OutputApk)
        if($Action -in @('BuildQA','BuildPlaytest')){$moonApkArgs+=@('--stage',$moonStage)}
        & $moonSessionPython @moonApkArgs | Out-Host
        if($LASTEXITCODE -ne 0){throw 'The package does not match its sources. Do not install it.'}
        Write-Output "Signed development candidate: $OutputApk"
        if($Action -eq 'BuildQA'){Write-Output 'Isolated QA package with read-only test instrumentation; production project is unchanged.'}
        if($Action -eq 'BuildPlaytest'){Write-Output 'Isolated playtest package (fresh and established sanctuaries); production project and other packages are unchanged.'}
        Write-Output "APK SHA-256: $(Get-ApkSha256 $OutputApk)"
        Write-Output 'No installation or release publication performed; human QA/backup/update acceptance remain separate.'
    }
    [pscustomobject]@{SigningDirectory=$moonSigning;Alias=$identity.alias;CertificateSha256=$identity.certificate_sha256;Algorithm=$identity.algorithm;PortableBackup=$identity.portable_backup}
} finally {
    foreach($name in $moonEnvNames){[Environment]::SetEnvironmentVariable($name,$moonOldEnv[$name],'Process')}
    $moonPassword=$null;$moonBackupText=$null
}
