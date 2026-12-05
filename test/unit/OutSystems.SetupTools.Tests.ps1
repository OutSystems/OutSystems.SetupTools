Describe 'Module Manifest Tests' {

    BeforeAll {
        $ModuleManifestName = 'OutSystems.SetupTools.psd1'
        $ModuleManifestPath = "$PSScriptRoot\..\..\src\OutSystems.SetupTools\$ModuleManifestName"
    }

    It 'Passes Test-ModuleManifest' {
        Test-ModuleManifest -Path $ModuleManifestPath | Should -Not -BeNullOrEmpty
        $? | Should -Be $true
    }
}

