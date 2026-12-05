Get-Module Outsystems.SetupTools | Remove-Module -Force
Import-Module $PSScriptRoot\..\..\src\Outsystems.SetupTools -Force -ArgumentList $false, '', '', $false

InModuleScope -ModuleName OutSystems.SetupTools {
    Describe 'Test-OSServerSoftwareReqs Tests' {

        # Global mocks
        BeforeAll {
            Mock GetOperatingSystemProductType { return 2 }
            Mock GetOperatingSystemVersion { return "10.0.14393" }

            $assRunGetOperatingSystemProductType = @{ 'CommandName' = 'GetOperatingSystemProductType'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
            $assRunGetOperatingSystemVersion = @{ 'CommandName' = 'GetOperatingSystemVersion'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
            $assNotRunGetOperatingSystemVersion = @{ 'CommandName' = 'GetOperatingSystemVersion'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }
        }

        Context 'When the machine is not a server type' {

            BeforeAll {
                Mock GetOperatingSystemProductType { return 1 }

                $result = Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call GetOperatingSystemProductType' { Should -Invoke @assRunGetOperatingSystemProductType }
            It 'Should not call GetOperatingSystemVersion' { Should -Invoke @assNotRunGetOperatingSystemVersion }
            It 'Should return the right result' {
                $result.Result | Should -Be $false
                $result.Message | Should -Be 'Operating system not supported. Only server editions are supported'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Operating system not supported. Only server editions are supported' }
            It 'Should not throw' { { Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When trying to install OS10' {

            BeforeAll {
                Mock GetOperatingSystemVersion { return "5.0.0.0" }
            }

            It 'Should throw' { { Test-OSServerSoftwareReqs -MajorVersion 10 -ErrorAction SilentlyContinue } | Should -Throw }
        }

        Context 'When trying to install OS11 in an OS less than win2k16' {

            BeforeAll {
                Mock GetOperatingSystemVersion { return "6.1.0.0" }

                $result = Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call GetOperatingSystemProductType' { Should -Invoke @assRunGetOperatingSystemProductType }
            It 'Should call GetOperatingSystemVersion' { Should -Invoke @assRunGetOperatingSystemVersion }
            It 'Should return the right result' {
                $result.Result | Should -Be $false
                $result.Message | Should -Be 'This operating system version is not supported for Outsystems 11'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'This operating system version is not supported for Outsystems 11' }
            It 'Should not throw' { { Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When trying to install OS11 on win2k16' {

            BeforeAll {
                $result = Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call GetOperatingSystemProductType' { Should -Invoke @assRunGetOperatingSystemProductType }
            It 'Should call GetOperatingSystemVersion' { Should -Invoke @assRunGetOperatingSystemVersion }
            It 'Should return the right result' {
                $result.Result | Should -Be $true
                $result.Message | Should -Be 'Operating system was validated for Outsystems 11'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Test-OSServerSoftwareReqs -MajorVersion 11 -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }
    }
}
