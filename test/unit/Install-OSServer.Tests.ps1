Get-Module Outsystems.SetupTools | Remove-Module -Force
Import-Module $PSScriptRoot\..\..\src\Outsystems.SetupTools -Force -ArgumentList $false, '', '', $false

InModuleScope -ModuleName OutSystems.SetupTools {
    Describe 'Install-OSServer Tests' {

        # Global mocks
        BeforeAll {
            Mock IsAdmin { return $true }
            Mock GetServerVersion { return '11.23.0.0' }
            Mock GetServerInstallDir { return 'C:\Program Files\OutSystems\Platform Server' }
            Mock GetLifetimeVersion { return $null }
            Mock DownloadOSSources {}
            Mock Start-Process { return @{ 'Output' = 'All good'; 'ExitCode' = 0} }

            $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context' }
            $assNotRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context' }
        }

        Context 'When user is not admin' {

            BeforeAll {
                Mock IsAdmin { return $false }
                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'The current user is not Administrator or not running this script in an elevated session'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'The current user is not Administrator or not running this script in an elevated session' }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is installed with a lower version' {

            BeforeAll {
                Mock GetServerVersion { return '11.23.0.0' }
                $result = Install-OSServer -Version '11.23.1.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.1.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is installed with a higher version' {

            BeforeAll {
                Mock GetServerVersion { return '11.23.0.2' }
                $result = Install-OSServer -Version '11.23.0.1' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Outsystems platform server already installed with an higher version 11.23.0.2'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Outsystems platform server already installed with an higher version 11.23.0.2' }
            It 'Should not throw' { { Install-OSServer -Version '11.23.1.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is already installed with the right version' {

            BeforeAll {
                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is already installed with the right version but -Force switch is specified' {

            BeforeAll {
                $result = Install-OSServer -Version '11.23.0.0' -Force -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When theres an error downloading the sources from the repo' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock DownloadOSSources { throw "Error" }

                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation' { Should -Invoke @assNotRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Error downloading the installer from repository. Check if version is correct'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error downloading the installer from repository. Check if version is correct' }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }

        }

        Context 'When the platform server is not installed and installs successfully' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is not installed and -FullPathInstallDir is specified' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $ArgumentList -eq "/S /D=C:\Program Files\Outsystems" } }

                $result = Install-OSServer -Version '11.23.0.0' -InstallDir 'C:\Program Files\Outsystems' -FullPathInstallDir -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform server is not installed and -AdditionalParameters is specified' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $ArgumentList -eq "/S TestParam /D=C:\Program Files\Outsystems" } }

                $result = Install-OSServer -Version '11.23.0.0' -InstallDir 'C:\Program Files\Outsystems' -AdditionalParameters "TestParam" -FullPathInstallDir -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 0
                $result.Message | Should -Be 'Outsystems platform server successfully installed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform installer returns an error' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { return @{ 'Output' = 'Not good'; 'ExitCode' = 10} }

                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be 10
                $result.Message | Should -Be 'Error installing the Outsystems platform server'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error installing the Outsystems platform server. Exit code: 10' }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform installer asks for reboot' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { return @{ 'Output' = 'Not good'; 'ExitCode' = 3011} }

                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $true
                $result.RebootNeeded | Should -Be $true
                $result.ExitCode | Should -Be 3010
                $result.Message | Should -Be 'Outsystems platform server successfully installed but a reboot is needed'
            }
            It 'Should not output an error' { $err.Count | Should -Be 0 }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the platform installer throws an exception' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }
                Mock Start-Process { throw "Big error" }

                $result = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation' { Should -Invoke @assRunParams }
            It 'Should return the right result' {
                $result.Success | Should -Be $false
                $result.RebootNeeded | Should -Be $false
                $result.ExitCode | Should -Be -1
                $result.Message | Should -Be 'Error starting the plaform server installation'
            }
            It 'Should output an error' { $err[-1] | Should -Be 'Error starting the plaform server installation' }
            It 'Should not throw' { { Install-OSServer -Version '11.23.0.0' -ErrorAction SilentlyContinue } | Should -Not -Throw }
        }

        Context 'When the caller changes the ErrorAction to stop' {

            BeforeAll {
                Mock IsAdmin { return $false }
            }
            It 'Should throw an exception' { { Install-OSServer -Version '11.23.0.0' -ErrorAction Stop } | Should -Throw }
        }

        Context 'When lifetime switch is specified' {

            BeforeAll {
                Mock GetServerVersion { return $null }

                # Here we are testing also that the version used to compare is the lifetime version and not the platform server version
                Mock GetServerInstallDir { return '11.23.0.0' }
                Mock GetLifetimeVersion { return '11.19.0.0' }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $FilePath -eq "$ENV:TEMP\LifeTimeWithPlatformServer-11.19.1.0.exe" } }

                $null = Install-OSServer -Version '11.19.1.0' -WithLifeTime -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation using the lifetime installer' { Should -Invoke @assRunParams }
        }

        Context 'When lifetime switch is specified with an unsupported version' {

            BeforeAll {
                Mock GetServerVersion { return $null }

                $assNotRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $FilePath -eq "$ENV:TEMP\LifeTimeWithPlatformServer-11.18.0.0.exe" } }

                $null = Install-OSServer -Version '11.18.0.0' -WithLifeTime -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should not run the installation using the lifetime installer' { Should -Invoke @assNotRunParams }
        }

        Context 'When lifetime switch is NOT specified' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 1; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $FilePath -eq "$ENV:TEMP\PlatformServer-11.23.0.0.exe" } }

                $null = Install-OSServer -Version '11.23.0.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation using the normal installer' { Should -Invoke @assRunParams }
        }

        Context 'When lifetime switch is NOT specified but unsupported version for Platform' {

            BeforeAll {
                Mock GetServerVersion { return $null }
                Mock GetServerInstallDir { return $null }

                $assNotRunParams = @{ 'CommandName' = 'Start-Process'; 'Times' = 0; 'Exactly' = $true; 'Scope' = 'Context'; 'ParameterFilter' = { $FilePath -eq "$ENV:TEMP\PlatformServer-11.18.1.0.exe" } }

                $null = Install-OSServer -Version '11.18.1.0' -ErrorVariable err -ErrorAction SilentlyContinue
            }

            It 'Should run the installation using the normal installer' { Should -Invoke @assNotRunParams }
        }
    }
}
