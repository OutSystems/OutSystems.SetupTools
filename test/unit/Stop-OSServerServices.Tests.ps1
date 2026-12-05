Get-Module Outsystems.SetupTools | Remove-Module -Force
Import-Module $PSScriptRoot\..\..\src\Outsystems.SetupTools -Force -ArgumentList $false, '', '', $false

InModuleScope -ModuleName OutSystems.SetupTools {
    Describe 'Stop-OSServerServices Tests' {

        # Global mocks
        BeforeAll {
            Mock IsAdmin { return $true }
            Mock Get-Service { [PSCustomObject]@{ Name = 'OutSystems Log Service'; Status = 'Running'; StopType = 'Automatic' } }
            Mock Stop-Service {}

            [System.Diagnostics.CodeAnalysis.SuppressMessage('PSUseDeclaredVarsMoreThanAssigments', '')]
            $OSServices = @( "OutSystems Log Service" )
        }

        Context 'When user is not admin' {

            BeforeAll {
                Mock IsAdmin { return $false }

                $assRunGetService = @{ 'CommandName' = 'Get-Service'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }
                $assRunRestartService = @{ 'CommandName' = 'Stop-Service'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }

                Stop-OSServerServices -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not call Get-Services' { Should -Invoke @assRunGetService }
            It 'Should not call Stop-Services' { Should -Invoke @assRunRestartService }
            It 'Should output an error' { $err[-1] | Should -Be 'The current user is not Administrator or not running this script in an elevated session' }
            It 'Should not throw' { { Stop-OSServerServices -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service is successfully stopped' {

            BeforeAll {
                $assRunGetService = @{ 'CommandName' = 'Get-Service'; 'Times' = 2; 'Exactly' = $true; 'Scope' = 'Context' }
                $assRunRestartService = @{ 'CommandName' = 'Stop-Service'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }

                Stop-OSServerServices -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call Get-Services' { Should -Invoke @assRunGetService }
            It 'Should call Stop-Services' { Should -Invoke @assRunRestartService }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Stop-OSServerServices -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service is disabled' {

            BeforeAll {
                Mock Get-Service { [PSCustomObject]@{ Name = 'OutSystems Log Service'; Status = 'Stopped'; StartType = 'Disabled' } }

                $assRunGetService = @{ 'CommandName' = 'Get-Service'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
                $assRunRestartService = @{ 'CommandName' = 'Stop-Service'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }

                Stop-OSServerServices -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call Get-Services' { Should -Invoke @assRunGetService }
            It 'Should call Stop-Services' { Should -Invoke @assRunRestartService }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Stop-OSServerServices -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service doesnt exist' {

            BeforeAll {
                Mock Get-Service { }

                $assRunGetService = @{ 'CommandName' = 'Get-Service'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
                $assRunRestartService = @{ 'CommandName' = 'Stop-Service'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }

                Stop-OSServerServices -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call Get-Services' { Should -Invoke @assRunGetService }
            It 'Should call Stop-Services' { Should -Invoke @assRunRestartService }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Stop-OSServerServices -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When theres an error stopping the service' {

            BeforeAll {
                Mock Stop-Service { throw "Error" }

                $assRunGetService = @{ 'CommandName' = 'Get-Service'; 'Times' = 2; 'Exactly' = $true; 'Scope' = 'Context' }
                $assRunRestartService = @{ 'CommandName' = 'Stop-Service'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }

                Stop-OSServerServices -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should call Get-Services' { Should -Invoke @assRunGetService }
            It 'Should call Stop-Services' { Should -Invoke @assRunRestartService }
            It 'Should output an error' { $err[-1] | Should -Be 'Error stopping the service OutSystems Log Service' }
            It 'Should not throw' { { Stop-OSServerServices -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }
    }
}
