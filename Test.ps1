$testPath = (Join-Path $PSScriptRoot 'tests')
Invoke-Pester -Output Detailed -Path $testPath