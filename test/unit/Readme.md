# Requirements

The tests need `Pester` 6.0.0 or later.

```
Get-Module Pester -ListAvailable
```

By default `Windows PowerShell` comes with 3.4.0, so install a current `Pester` next to it. The
`-SkipPublisherCheck` is needed because the version that ships with Windows is signed by Microsoft
and the one on the gallery is not.

```
Install-Module Pester -MinimumVersion 6.0.0 -Scope CurrentUser -Force -SkipPublisherCheck
```

------

# How to run tests

To execute tests, we need to use `Invoke-Pester` with the test file.

For example:

```
Invoke-Pester .\Install-OSServer.Tests.ps1
```

`Invoke-Pester` writes the result object only when asked for it, so add `-PassThru` when you want to
inspect the result in the console:

```
$result = Invoke-Pester .\Install-OSServer.Tests.ps1 -PassThru
$result.Result
```

To run a single test, filter by its name:

```
Invoke-Pester .\Install-OSServer.Tests.ps1 -FullNameFilter '*Should not throw*'
```

# Cleanup

You can remove the `Pester` module from the `PowerShell` by executing the following command:


```
Uninstall-Module Pester -AllVersions
```

You may need to close the `PowerShell` that was executing the tests.

Note: This will leave 3.4.0 which is the default by `PowerShell`
