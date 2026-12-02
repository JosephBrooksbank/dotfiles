function dcub {
    param (
        [string]$containerName
    )
    if ($containerName) {
        docker compose -f C:\git\conflict-of-interest\docker-compose\docker-compose.yml --env-file=C:\git\conflict-of-interest\docker-compose\.env up --build -d $containerName
    }
    else {
        docker compose -f C:\git\conflict-of-interest\docker-compose\docker-compose.yml --env-file=C:\git\conflict-of-interest\docker-compose\.env up --build -d
    }
}

function dcui {
    docker compose -f C:\git\conflict-of-interest\docker-compose\docker-compose.yml --env-file=C:\git\conflict-of-interest\docker-compose\.env up coi-ui --buid -d
}

function morn {
	[CmdletBinding()]
	param(
	    [string]$Auth
	)

    navex aws login;
    if ($Auth -eq "Auth0") {
    	C:\git\conflict-of-interest/Tools/MockEverything/Switch-AuthMode.ps1 -Mode Start
    }
    docker compose -f C:\git\authz-service\docker-compose.yml up -d; 
    C:\git\conflict-of-interest\.Setup\loginAndRun.ps1 up;
}

function Get-NavexTenantId {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Alias,
        [Parameter(Mandatory = $true)]
        [ValidateSet('prodUS', 'prodEU', 'stageUS', 'stageEU', 'int-stable')]
        [string]$Context
    )
    $rootdomain = @{"prodUS" = "navexone.com"; "prodEU" = "navexone.eu"; "stageUS" = "navex-stage.com"; "stageEU" = "navex-stage.eu"; "int-stable" = "navex-int.com" }[$Context]
    $url = "https://mobileintake.api.$rootdomain/v4/getClientTenantRelationship"
    Iwr -UseBasicParsing -Uri $url -Method "POST" -ContentType "application/json" -Body (@{"alias" = "$Alias" } | convertto-json) | select -expand content | ConvertFrom-Json
}


Invoke-Expression (&starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# Git Branch Fuzzy Search fzf

function gco {
	$branch = git branch --sort=-committerdate| fzf --height 40% --layout reverse --border
	if ($branch) {
		$branch = $branch.Trim().TrimStart('* ')
		git checkout $branch
	}
}

# run integration test from terminal
# use: Run-CoiTest PTReuseResponseTest
# or:  Run-CoiTest 
# which prompts for a test name
function Run-CoiTest {
      param(
          [Parameter(Position=0)]
          [string]$TestName
      )

      if ([string]::IsNullOrWhiteSpace($TestName)) {
          $TestName = Read-Host "Enter test name"
      }

      $originalLocation = Get-Location
      try {
          Set-Location "C:\git\conflict-of-interest"
          dotnet test Navex.Coi.Integration.Tests/ --filter "FullyQualifiedName~$TestName"
      }
      finally {
          Set-Location $originalLocation
      }
  }

# show running docker containers in a nicely formatted table
# requires nushell
function dps {
	nu -c "docker ps --format json | lines |%each { |it| $it | from json } | select Names Status"
}
