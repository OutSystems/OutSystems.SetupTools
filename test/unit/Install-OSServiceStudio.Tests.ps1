Get-Module Outsystems.SetupTools | Remove-Module -Force
Import-Module $PSScriptRoot\..\..\src\Outsystems.SetupTools -Force -ArgumentList $false, '', '', $false

InModuleScope -ModuleName OutSystems.SetupTools {
    Describe 'Install-OSServiceStudio Tests' {

        # Global mocks
        BeforeAll {
            Mock IsAdmin { return $true }
            Mock GetServiceStudioVersion { return '11.55.35.0' }
            Mock GetServiceStudioInstallDir { return 'C:\Program Files\OutSystems\Development Environment 11' }
            Mock DownloadOSSources {}
            Mock Start-Process { return @{ 'Output' = 'All good'; 'ExitCode' = 0} }

            $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
            $assNotRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }
        }

        Context 'When user is not admin' {

            BeforeAll {
                Mock IsAdmin { return $false }
                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'The current user is not Administrator or not running this script in an elevated session'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'The current user is not Administrator or not running this script in an elevated session' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When service studio is installed with a lower version' {

            BeforeAll {
                Mock GetServiceStudioVersion { return '11.55.35.0' }
                $result = Install-OSServiceStudio -Version '11.55.35.1' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems service studio successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.1' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service studio is installed with a higher version' {

            BeforeAll {
                Mock GetServiceStudioVersion { return '11.55.35.2' }
                $result = Install-OSServiceStudio -Version '11.55.35.1' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Outsystems service studio already installed with an higher version 11.55.35.2'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Outsystems service studio already installed with an higher version 11.55.35.2' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.1' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When service studio is already installed with the right version' {

            BeforeAll {
                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems service studio successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }

        }

        Context 'When service studio is already installed with the right version (new versioning)' {

            BeforeAll {
                Mock GetServiceStudioVersion { return '11.7.0.0' }
                $result = Install-OSServiceStudio -Version '11.7.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems service studio successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.7.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }

        }

        Context 'When theres an error downloading the sources from the repo' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock DownloadOSSources { throw "Error" }

                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Error downloading the installer from repository. Check if version is correct'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error downloading the installer from repository. Check if version is correct' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }

        }

        Context 'When the service studio is not installed and installs successfully' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $ArgumentList -eq "/S /D=C:\Program Files\Outsystems\Development Environment 11" } }

                $result = Install-OSServiceStudio -Version '11.45.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems service studio successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service studio is not installed and -FullPathInstallDir is specified' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $ArgumentList -eq "/S /D=C:\Program Files\Outsystems" } }

                $result = Install-OSServiceStudio -Version '11.55.35.0' -InstallDir 'C:\Program Files\Outsystems' -FullPathInstallDir -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems service studio successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When service studio installer returns an error' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { return @{ 'Output' = 'Not good'; 'ExitCode' = 10} }

                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 10
                $result.Message | Should -Be 'Error installing the Outsystems service studio'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error installing the Outsystems service studio. Exit code: 10' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform installer asks for reboot' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { return @{ 'Output' = 'Not good'; 'ExitCode' = 3011} }

                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $true
                $result.ExitCode | Should -Be 3010
                $result.Message | Should -Be 'Outsystems service studio successfully installed but a reboot is needed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the service studio installer throws an exception' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { throw "Big error" }

                $result = Install-OSServiceStudio -Version '11.55.35.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Error starting the service center installation'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error starting the service center installation' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the caller changes the ErrorAction to stop' {

            BeforeAll {
                Mock IsAdmin { return $false }
            }
            It 'Should throw an exception' { { Install-OSServiceStudio -Version '11.55.35.0' -ErrorAction Stop } | Should -Throw }
        }

        Context 'When asked to install an unsupported version' {

            BeforeAll {
                Mock GetServiceStudioVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $result = Install-OSServiceStudio -Version '10.0.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should return the right result' {
                $result.Success = $false
                $result.ExitCode = -1
                $result.Message = 'Unsupported version'
            }

            It 'Should output an error' { $err[-1] | Should -Be 'Unsupported version' }
            It 'Should not throw' { { Install-OSServiceStudio -Version '10.0.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }
    }
}
