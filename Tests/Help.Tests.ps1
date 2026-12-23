$modulePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1'
Import-Module $modulePath -Force
$exceptions = @(Get-Content (Join-Path $PSScriptRoot 'Help.Exceptions.txt'))
$commandCases = @(Get-Command -Module IPv4Toolbox -CommandType Function | Where-Object Name -NotIn $exceptions | ForEach-Object { @{ CommandName = $_.Name } })

Describe 'Public command help' {
  BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
    $commonParameters = @('Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable', 'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable')
  }

  It '<CommandName> has a description and example' -TestCases $commandCases {
    param($CommandName)
    $help = Get-Help $CommandName -Full
    $help.Synopsis | Should -Not -BeLike '*`[`<CommonParameters`>`]*'
    $help.Description | Should -Not -BeNullOrEmpty
    $help.Examples.Example[0].Code | Should -Not -BeNullOrEmpty
    $help.Examples.Example[0].Remarks.Text | Should -Not -BeNullOrEmpty
  }

  It '<CommandName> documents its parameters accurately' -TestCases $commandCases {
    param($CommandName)
    $command = Get-Command $CommandName
    $help = Get-Help $CommandName -Full
    $parameters = @($command.ParameterSets.Parameters | Where-Object Name -NotIn $commonParameters | Sort-Object Name -Unique)
    foreach ($parameter in $parameters) {
      $parameterHelp = @($help.Parameters.Parameter | Where-Object Name -EQ $parameter.Name)
      $parameterHelp.Count | Should -Be 1 -Because "$CommandName should document $($parameter.Name)"
      $parameterHelp[0].Description.Text | Should -Not -BeNullOrEmpty -Because "$CommandName should describe $($parameter.Name)"
      $parameterHelp[0].Required | Should -Be $parameter.IsMandatory.ToString() -Because "$CommandName should document whether $($parameter.Name) is mandatory"
      $parameterHelp[0].ParameterValue.Trim() | Should -Be $parameter.ParameterType.Name -Because "$CommandName should document the type of $($parameter.Name)"
    }
    foreach ($parameterHelp in $help.Parameters.Parameter) {
      $parameterHelp.Name | Should -BeIn $parameters.Name -Because "$CommandName should not document nonexistent parameters"
    }
  }
}
