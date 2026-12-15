param([ValidateSet('assembleHap','previewBuild','test','testPreview','tasks')][string]$Task = 'assembleHap')
$ErrorActionPreference = 'Stop'
$taskStudio = 'C:/Program Files/Huawei/DevEco Studio'
$env:DEVECO_SDK_HOME = "$taskStudio/sdk"
$env:JAVA_HOME = "$taskStudio/jbr"
$env:PATH = "$taskStudio/sdk/default/hms/toolchains/lib;$taskStudio/sdk/default/openharmony/previewer/common/bin;$taskStudio/tools/node;" + $env:PATH
Set-Location -LiteralPath (Join-Path $PSScriptRoot '..')
& "$taskStudio/tools/node/node.exe" "$taskStudio/tools/hvigor/bin/hvigorw.js" --mode module -p product=default -p module=entry@default $Task --no-daemon --no-parallel --no-incremental
exit $LASTEXITCODE
