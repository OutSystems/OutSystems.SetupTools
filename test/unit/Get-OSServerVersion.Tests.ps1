Get-Module Outsystems.SetupTools | Remove-Module -Force
Import-Module $PSScriptRoot\..\..\src\Outsystems.SetupTools -Force -ArgumentList $false, '', '', $false

InModuleScope -ModuleName OutSystems.SetupTools {
    Describe 'Get-OSServerVersion Tests' {

        # Global mocks
        BeforeAll {
            Mock GetServerVersion { return '11.23.0' }
        }

        Context 'When platform is not installed' {

            BeforeAll {
                Mock GetServerVersion { return $null }

                Get-OSServerVersion -ErrorAction SilentlyContinue -ErrorVariable err
            }

            It 'Should output an error' { $err[-1] | Should -Be 'Outsystems platform is not installed' }
            It 'Should not throw' { { Get-OSServerVersion -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is installed' {

            It 'Should return the version' { Get-OSServerVersion | Should -Be '11.23.0' }
            It 'Should call the GetServerVersion only once' {

                $assMParams = @{
                    'CommandName' = 'GetServerVersion'
                    'Times'       = 1
                    'Exactly'     = $true
                    'Scope'       = 'Context'
                }
                Should -Invoke @assMParams
            }
        }
    }
}
